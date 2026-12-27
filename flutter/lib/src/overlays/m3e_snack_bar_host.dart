/*
 * Copyright 2020 The Android Open Source Project
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *      http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 *
 * Modified for m3e_ui_kit: a Dart port of the SnackbarHost and
 * SnackbarHostState of androidx.compose.material3 1.5.0 (SnackbarHost.kt),
 * showing the kit's M3EFloatingSnackBar over the host's child. The springs
 * are the theme's (M3EMotionScheme); under reduced motion the snack bar
 * appears and goes at once.
 */

import 'dart:async';
import 'dart:collection';

import 'package:material_ui/material_ui.dart';

import '../theme/m3e_motion.dart';
import '../theme/m3e_springs.dart';
import 'm3e_floating_snack_bar.dart';

/// How a snack bar shown with [showM3ESnackBar] ended: Compose's
/// `SnackbarResult`.
enum M3ESnackBarResult {
  /// Its action button was pressed.
  actionPerformed,

  /// It timed out, was dismissed, or its host went away.
  dismissed,
}

/// Shows [message] in an [M3EFloatingSnackBar] at the bottom of the nearest
/// [M3ESnackBarHost], and completes when it has ended.
///
/// The host shows one snack bar at a time: one asked for while another
/// shows waits for it to end, as in Compose's `SnackbarHostState`.
///
/// It leaves by itself after [duration]: 4 seconds by default, Compose's
/// `SnackbarDuration.Short`. With an [actionLabel] and no [duration] it
/// stays until the action is pressed or it is dismissed, also as in Compose.
/// One with an action does not time out while a screen reader is on.
///
/// ```dart
/// final result = await showM3ESnackBar(
///   context,
///   message: 'Deleted',
///   actionLabel: 'Undo',
///   duration: const Duration(seconds: 10),
/// );
/// if (result == M3ESnackBarResult.actionPerformed) restore();
/// ```
Future<M3ESnackBarResult> showM3ESnackBar(
  BuildContext context, {
  required String message,
  IconData? icon,
  String? actionLabel,
  Duration? duration,
}) => M3ESnackBarHost.of(context).show(
  message: message,
  icon: icon,
  actionLabel: actionLabel,
  duration: duration,
);

/// Shows the snack bars of [showM3ESnackBar] over the bottom of [child].
///
/// Put it around a page, or once around the app in `MaterialApp.builder` for
/// snack bars that stay while pages change:
///
/// ```dart
/// MaterialApp(
///   builder: (context, child) => M3ESnackBarHost(child: child!),
///   home: const HomePage(),
/// )
/// ```
///
/// A snack bar fades in as it grows from 80%, and back, on the theme's fast
/// springs. It sits [bottomClearance] above the system's navigation bar, or
/// 16dp above the keyboard while that is open.
class M3ESnackBarHost extends StatefulWidget {
  /// Creates a host over [child].
  const M3ESnackBarHost({
    super.key,
    this.bottomClearance = 96,
    required this.child,
  });

  /// The space below a snack bar, above the system's navigation bar.
  /// Defaults to 96, which clears the kit's floating navigation bar; 16 suits
  /// a page without one.
  final double bottomClearance;

  /// What the snack bars show over.
  final Widget child;

  /// The state of the nearest host around [context]. Throws when there is
  /// none.
  static M3ESnackBarHostState of(BuildContext context) {
    final host = maybeOf(context);
    if (host == null) {
      throw FlutterError.fromParts([
        ErrorSummary('No M3ESnackBarHost found.'),
        ErrorDescription(
          'showM3ESnackBar and M3ESnackBarHost.of need an M3ESnackBarHost '
          'above the context they are given.',
        ),
        ErrorHint(
          'Put one around the app, in MaterialApp.builder, or around the '
          'page.',
        ),
        context.describeElement('The context was'),
      ]);
    }
    return host;
  }

  /// The state of the nearest host around [context], or null when there is
  /// none.
  static M3ESnackBarHostState? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_SnackBarHostScope>()?.state;

  @override
  State<M3ESnackBarHost> createState() => M3ESnackBarHostState();
}

class _SnackBarHostScope extends InheritedWidget {
  const _SnackBarHostScope({required this.state, required super.child});

  final M3ESnackBarHostState state;

  @override
  bool updateShouldNotify(_SnackBarHostScope oldWidget) =>
      state != oldWidget.state;
}

class _SnackBarEntry {
  _SnackBarEntry(this.message, this.icon, this.actionLabel, this.duration);

  final String message;
  final IconData? icon;
  final String? actionLabel;
  final Duration? duration;
  final Completer<M3ESnackBarResult> completer = Completer();
}

/// The state of an [M3ESnackBarHost], which shows its snack bars: Compose's
/// `SnackbarHostState`. Get it with [M3ESnackBarHost.of], to show a snack bar
/// after the context that asked for it is gone.
class M3ESnackBarHostState extends State<M3ESnackBarHost> {
  final Queue<_SnackBarEntry> _queue = Queue();
  _SnackBarEntry? _current;
  // The current entry, and those still fading out.
  final List<_SnackBarEntry> _shown = [];
  Timer? _timer;

  static const Duration _short = Duration(seconds: 4);

  /// Shows or queues a snack bar, as [showM3ESnackBar].
  Future<M3ESnackBarResult> show({
    required String message,
    IconData? icon,
    String? actionLabel,
    Duration? duration,
  }) {
    final entry = _SnackBarEntry(
      message,
      icon,
      actionLabel,
      duration ?? (actionLabel == null ? _short : null),
    );
    if (!mounted) return Future.value(M3ESnackBarResult.dismissed);
    _queue.add(entry);
    if (_current == null) _next();
    return entry.completer.future;
  }

  /// Dismisses the snack bar that shows, if any; the next in line follows.
  void dismissCurrent() {
    final current = _current;
    if (current != null) _end(current, M3ESnackBarResult.dismissed);
  }

  void _next() {
    _timer?.cancel();
    _timer = null;
    setState(() {
      _current = _queue.isEmpty ? null : _queue.removeFirst();
      if (_current case final current?) _shown.add(current);
    });
    _startTimer();
  }

  void _startTimer() {
    final current = _current;
    final duration = current?.duration;
    if (current == null || duration == null) return;
    _timer = Timer(duration, () => _timedOut(current));
  }

  void _timedOut(_SnackBarEntry entry) {
    // Compose asks the accessibility service how long to show controls;
    // Flutter's own snack bar keeps one with an action, as here.
    if (entry.actionLabel != null &&
        MediaQuery.accessibleNavigationOf(context)) {
      return;
    }
    _end(entry, M3ESnackBarResult.dismissed);
  }

  void _end(_SnackBarEntry entry, M3ESnackBarResult result) {
    if (entry != _current) return;
    entry.completer.complete(result);
    _next();
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final entry in [?_current, ..._queue]) {
      entry.completer.complete(M3ESnackBarResult.dismissed);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final navigationBar = MediaQuery.viewPaddingOf(context).bottom;
    final keyboardOpen = keyboard > navigationBar;
    return _SnackBarHostScope(
      state: this,
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          widget.child,
          for (final entry in _shown)
            Positioned(
              key: ObjectKey(entry),
              left: 0,
              right: 0,
              bottom: keyboardOpen ? keyboard : navigationBar,
              child: _FadeInFadeOutWithScale(
                visible: entry == _current,
                onHidden: () => setState(() => _shown.remove(entry)),
                child: M3EFloatingSnackBar(
                  message: entry.message,
                  icon: entry.icon,
                  actionLabel: entry.actionLabel,
                  onAction: () =>
                      _end(entry, M3ESnackBarResult.actionPerformed),
                  onDismiss: () => _end(entry, M3ESnackBarResult.dismissed),
                  bottomClearance: keyboardOpen ? 16 : widget.bottomClearance,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// SnackbarHost.kt's FadeInFadeOutWithScale for one snack bar: its opacity
/// on the fast effects spring and its scale, from 0.8, on the fast spatial
/// one. It is gone once it has faded, wherever the scale is.
class _FadeInFadeOutWithScale extends StatefulWidget {
  const _FadeInFadeOutWithScale({
    required this.visible,
    required this.onHidden,
    required this.child,
  });

  final bool visible;
  final VoidCallback onHidden;
  final Widget child;

  @override
  State<_FadeInFadeOutWithScale> createState() =>
      _FadeInFadeOutWithScaleState();
}

class _FadeInFadeOutWithScaleState extends State<_FadeInFadeOutWithScale>
    with TickerProviderStateMixin {
  late final AnimationController _opacity = AnimationController(vsync: this);
  late final AnimationController _scale = AnimationController.unbounded(
    vsync: this,
    value: 0.8,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _animate();
  }

  @override
  void didUpdateWidget(_FadeInFadeOutWithScale oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.visible != oldWidget.visible) _animate();
  }

  void _animate() {
    final visible = widget.visible;
    final opacity = visible ? 1.0 : 0.0;
    final scale = visible ? 1.0 : 0.8;
    if (m3eReducedMotionOf(context)) {
      _opacity.value = opacity;
      _scale.value = scale;
      if (!visible) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _hidden());
      }
      return;
    }
    final motion = M3EMotionScheme.of(context);
    m3eAnimateSpring(_scale, scale, motion.fastSpatial);
    final fade = m3eAnimateSpring(_opacity, opacity, motion.fastEffects);
    if (!visible) fade.whenComplete(_hidden);
  }

  void _hidden() {
    if (mounted && !widget.visible) widget.onHidden();
  }

  @override
  void dispose() {
    _opacity.dispose();
    _scale.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    ignoring: !widget.visible,
    child: ExcludeSemantics(
      excluding: !widget.visible,
      child: FadeTransition(
        opacity: _opacity,
        child: ScaleTransition(scale: _scale, child: widget.child),
      ),
    ),
  );
}
