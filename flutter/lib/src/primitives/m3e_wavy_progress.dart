/*
 * Copyright 2024 The Android Open Source Project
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
 * Modified for m3e_ui_kit: a Dart port of WavyProgressIndicator.kt from
 * androidx.compose.material3 1.5.0 (LinearWavyProgressIndicator and
 * CircularWavyProgressIndicator, determinate and indeterminate, and
 * WavyProgressIndicatorDefaults), with the indeterminate animation specs of
 * ProgressIndicator.kt (Copyright 2022 The Android Open Source Project) and
 * IncreaseVerticalSemanticsBounds of internal/AccessibilityUtil.kt. The values
 * of ProgressIndicatorTokens, LinearProgressIndicatorTokens,
 * CircularProgressIndicatorTokens and MotionTokens are inlined. The drawing
 * (the internal wavy progress modifiers) is in
 * m3e_wavy_progress_drawing.dart. Each indicator runs its animations from
 * one clock, which stops when the platform asks for reduced motion and where
 * tickers are off.
 */

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/m3e_motion.dart';
import 'm3e_wavy_progress_drawing.dart';

// MotionTokens.DurationLong2: the amplitude's change, and
// WavyProgressIndicatorDefaults.ProgressAnimationSpec.
const Duration _durationLong2 = Duration(milliseconds: 500);

// ProgressIndicator.kt: the indeterminate linear indicator's two lines.
const double _linearAnimationDuration = 1750;
const int _firstLineHeadDuration = 1000;
const int _firstLineTailDuration = 1000;
const int _secondLineHeadDuration = 850;
const int _secondLineTailDuration = 850;
const int _firstLineHeadDelay = 0;
const int _firstLineTailDelay = 250;
const int _secondLineHeadDelay = 650;
const int _secondLineTailDelay = 900;

// ProgressIndicator.kt: the indeterminate circular indicator.
const double _circularIndeterminateMinProgress = 0.1;
const double _circularIndeterminateMaxProgress = 0.87;
const double _circularAnimationProgressDuration = 6000;
const double _circularAnimationAdditionalRotationDelay = 1500;
const double _circularAnimationAdditionalRotationDuration = 300;
const double _circularGlobalRotationDegreesTarget = 1080;

// The frames the indeterminate indicators hold under reduced motion, where
// Compose has none: one line from 15% to 41% of the track, and 87% of the
// ring, its longest.
const double _linearStillFrameMs = 750;
const double _circularStillFrameMs = 3000;

// internal/AccessibilityUtil.kt: VerticalSemanticsBoundsPadding.
const double _verticalSemanticsBoundsPadding = 10;

/// Compose's `WavyProgressIndicatorDefaults`: the default sizes, strokes,
/// wavelengths, colors and amplitude of [M3ELinearWavyProgressIndicator] and
/// [M3ECircularWavyProgressIndicator], from Compose's progress indicator
/// tokens.
abstract final class M3EWavyProgressIndicatorDefaults {
  /// How long a determinate indicator's progress should take to change, as
  /// Compose's `ProgressAnimationSpec` (a 500ms tween), with
  /// [progressAnimationCurve].
  ///
  /// The indicators do not animate their `value` themselves, as in Compose;
  /// animate it with these, in a [TweenAnimationBuilder] for example.
  static const Duration progressAnimationDuration = _durationLong2;

  /// The curve of `ProgressAnimationSpec`: Compose's
  /// `EasingLinearCubicBezier`, [Easing.linear].
  static const Curve progressAnimationCurve = Easing.linear;

  /// The default active indicator color: the color scheme's primary
  /// (`ProgressIndicatorTokens.ActiveIndicatorColor`).
  static Color indicatorColor(BuildContext context) =>
      Theme.of(context).colorScheme.primary;

  /// The default track color: the color scheme's secondaryContainer
  /// (`ProgressIndicatorTokens.TrackColor`).
  static Color trackColor(BuildContext context) =>
      Theme.of(context).colorScheme.secondaryContainer;

  /// The linear active indicator's stroke width: 4
  /// (`linearIndicatorStroke`, `LinearProgressIndicatorTokens.ActiveThickness`).
  static const double linearIndicatorStrokeWidth = 4;

  /// The linear track's stroke width: 4 (`linearTrackStroke`,
  /// `LinearProgressIndicatorTokens.TrackThickness`).
  static const double linearTrackStrokeWidth = 4;

  /// The circular active indicator's stroke width: 4
  /// (`circularIndicatorStroke`,
  /// `CircularProgressIndicatorTokens.ActiveThickness`).
  static const double circularIndicatorStrokeWidth = 4;

  /// The circular track's stroke width: 4 (`circularTrackStroke`,
  /// `CircularProgressIndicatorTokens.TrackThickness`).
  static const double circularTrackStrokeWidth = 4;

  /// The cap of every default stroke: [StrokeCap.round].
  static const StrokeCap strokeCap = StrokeCap.round;

  /// The determinate linear indicator's wavelength: 40
  /// (`LinearDeterminateWavelength`).
  static const double linearDeterminateWavelength = 40;

  /// The indeterminate linear indicator's wavelength: 20
  /// (`LinearIndeterminateWavelength`).
  static const double linearIndeterminateWavelength = 20;

  /// The linear indicator's height: 10 (`LinearContainerHeight`,
  /// `LinearProgressIndicatorTokens.WaveHeight`).
  static const double linearContainerHeight = 10;

  /// The linear indicator's width: 240 (`LinearContainerWidth`).
  static const double linearContainerWidth = 240;

  /// The largest size of the linear indicator's stop dot: 4
  /// (`LinearTrackStopIndicatorSize`).
  static const double linearTrackStopIndicatorSize = 4;

  /// The circular indicator's width and height: 48
  /// (`CircularContainerSize`, `CircularProgressIndicatorTokens.WaveSize`).
  static const double circularContainerSize = 48;

  /// The circular indicator's preferred wavelength: 15 (`CircularWavelength`).
  static const double circularWavelength = 15;

  /// The gap between the linear indicator's progress and track: 4
  /// (`LinearIndicatorTrackGapSize`).
  static const double linearIndicatorTrackGapSize = 4;

  /// The gap between the circular indicator's progress and track: 4
  /// (`CircularIndicatorTrackGapSize`).
  static const double circularIndicatorTrackGapSize = 4;

  /// A determinate indicator's amplitude for [progress]
  /// (`indicatorAmplitude`): flat up to 10% and from 95%, a full wave in
  /// between.
  static double indicatorAmplitude(double progress) =>
      progress <= 0.1 || progress >= 0.95 ? 0 : 1;
}

/// Material 3 Expressive's wavy linear progress indicator: Compose's
/// `LinearWavyProgressIndicator`.
///
/// The default constructor shows [value] as a line from the start that
/// waves while it is under way, with the track after a [gapSize] gap and a
/// stop dot at its end; [M3ELinearWavyProgressIndicator.indeterminate] shows
/// two lines that chase each other along the track, waving the whole time.
/// The wave travels at [waveSpeed]. In a right-to-left layout the indicator
/// runs from the right.
///
/// It takes Compose's 240 by 10 logical pixels, or less or more where its
/// constraints say so: give it a width, as with an [Expanded] or a
/// [SizedBox], to change its length. Its colors default to Compose's:
/// primary, on secondaryContainer.
///
/// As in Compose, a change of [value] shows at once; animate it to ease it
/// (see [M3EWavyProgressIndicatorDefaults.progressAnimationDuration]). A
/// change of amplitude eases over 500ms. Under reduced motion the wave holds
/// still and amplitude changes jump; the indeterminate indicator holds one
/// frame. Where tickers are off, as in a hidden tab, it does not animate.
/// The animation repaints only the indicator.
///
/// Screen readers read the determinate indicator as a progress bar at
/// [value], as a percentage, and the indeterminate one as busy, either named
/// by [semanticLabel]. As in Compose, its semantic bounds reach 10 logical
/// pixels above and below it.
class M3ELinearWavyProgressIndicator extends StatefulWidget {
  /// Creates a determinate indicator at [value] (Compose's overload with
  /// `progress`).
  const M3ELinearWavyProgressIndicator({
    super.key,
    required double this.value,
    this.color,
    this.trackColor,
    this.strokeWidth =
        M3EWavyProgressIndicatorDefaults.linearIndicatorStrokeWidth,
    this.trackStrokeWidth =
        M3EWavyProgressIndicatorDefaults.linearTrackStrokeWidth,
    this.strokeCap = M3EWavyProgressIndicatorDefaults.strokeCap,
    this.trackStrokeCap = M3EWavyProgressIndicatorDefaults.strokeCap,
    this.gapSize = M3EWavyProgressIndicatorDefaults.linearIndicatorTrackGapSize,
    this.stopSize =
        M3EWavyProgressIndicatorDefaults.linearTrackStopIndicatorSize,
    double Function(double progress) this.amplitude =
        M3EWavyProgressIndicatorDefaults.indicatorAmplitude,
    this.wavelength =
        M3EWavyProgressIndicatorDefaults.linearDeterminateWavelength,
    this.waveSpeed,
    this.semanticLabel,
  }) : indeterminateAmplitude = null,
       assert(strokeWidth >= 0 && trackStrokeWidth >= 0),
       assert(gapSize >= 0 && stopSize >= 0),
       assert(wavelength > 0),
       assert(waveSpeed == null || waveSpeed >= 0);

  /// Creates an indeterminate indicator (Compose's overload without
  /// `progress`), whose wave has the fixed [amplitude]: a fraction of the
  /// height from 0 (flat) to 1 (the default), clamped to that range and
  /// kept in [indeterminateAmplitude]. A change of it eases.
  const M3ELinearWavyProgressIndicator.indeterminate({
    super.key,
    this.color,
    this.trackColor,
    this.strokeWidth =
        M3EWavyProgressIndicatorDefaults.linearIndicatorStrokeWidth,
    this.trackStrokeWidth =
        M3EWavyProgressIndicatorDefaults.linearTrackStrokeWidth,
    this.strokeCap = M3EWavyProgressIndicatorDefaults.strokeCap,
    this.trackStrokeCap = M3EWavyProgressIndicatorDefaults.strokeCap,
    this.gapSize = M3EWavyProgressIndicatorDefaults.linearIndicatorTrackGapSize,
    double amplitude = 1,
    this.wavelength =
        M3EWavyProgressIndicatorDefaults.linearIndeterminateWavelength,
    this.waveSpeed,
    this.semanticLabel,
  }) : value = null,
       amplitude = null,
       indeterminateAmplitude = amplitude,
       stopSize = 0,
       assert(strokeWidth >= 0 && trackStrokeWidth >= 0),
       assert(gapSize >= 0),
       assert(wavelength > 0),
       assert(waveSpeed == null || waveSpeed >= 0);

  /// The progress, from 0 to 1, or null for the indeterminate indicator.
  ///
  /// A value outside that range is clamped to it, and NaN shows as 0.
  final double? value;

  /// The progress lines' and stop dot's color; the color scheme's primary
  /// when null.
  final Color? color;

  /// The track's color; the color scheme's secondaryContainer when null.
  final Color? trackColor;

  /// The progress lines' stroke width (Compose's `stroke`); 4 by default.
  final double strokeWidth;

  /// The track's stroke width (Compose's `trackStroke`); 4 by default.
  final double trackStrokeWidth;

  /// The progress lines' stroke cap; round by default.
  final StrokeCap strokeCap;

  /// The track's stroke cap, which also shapes the stop dot (round or
  /// square); round by default.
  final StrokeCap trackStrokeCap;

  /// The gap between a progress line and the track; 4 by default. It
  /// shrinks while the progress has just begun.
  final double gapSize;

  /// The largest size of the stop dot at the end of the track; 4 by
  /// default, and never more than [trackStrokeWidth]. It shrinks away as the
  /// progress reaches it; 0 hides it. Material asks for it when the track's
  /// contrast with what is behind it is below 3:1. Always 0 for the
  /// indeterminate indicator, which has none.
  final double stopSize;

  /// The determinate indicator's amplitude as a function of its progress:
  /// a fraction of the height, from 0 (flat) to 1 (the wave as tall as the
  /// indicator), clamped to that range. Null for the indeterminate
  /// indicator. Defaults to
  /// [M3EWavyProgressIndicatorDefaults.indicatorAmplitude].
  final double Function(double progress)? amplitude;

  /// The indeterminate indicator's fixed amplitude (its constructor's
  /// `amplitude`), or null for the determinate indicator.
  final double? indeterminateAmplitude;

  /// The length of one wave; 40 for the determinate indicator and 20 for
  /// the indeterminate one by default.
  final double wavelength;

  /// How fast the wave travels, in logical pixels per second, while it has
  /// an amplitude; null matches [wavelength], one wave a second. 0 keeps it
  /// still.
  final double? waveSpeed;

  /// What screen readers call the indicator, such as what it is loading.
  final String? semanticLabel;

  @override
  State<M3ELinearWavyProgressIndicator> createState() =>
      _M3ELinearWavyProgressIndicatorState();
}

class _M3ELinearWavyProgressIndicatorState
    extends State<M3ELinearWavyProgressIndicator>
    with TickerProviderStateMixin {
  late final _WavyAnimations _animations = _WavyAnimations(
    this,
    onAmplitudeSettled: _sync,
  );
  final M3EWaveOffset _waveOffset = M3EWaveOffset();
  M3ELinearWavyProgressDrawingCache _cache =
      M3ELinearWavyProgressDrawingCache();
  bool _reducedMotion = false;
  bool _tickersEnabled = true;
  double _cycleOrigin = 0;

  bool get _indeterminate => widget.value == null;

  bool get _animate => !_reducedMotion && _tickersEnabled;

  double get _waveSpeed => widget.waveSpeed ?? widget.wavelength;

  double _targetAmplitude() {
    final value = widget.value;
    return value == null
        ? _unit(widget.indeterminateAmplitude!)
        : _unit(widget.amplitude!(_unit(value)));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reducedMotion = m3eReducedMotionOf(context);
    _tickersEnabled = TickerMode.valuesOf(context).enabled;
    _sync();
  }

  @override
  void didUpdateWidget(covariant M3ELinearWavyProgressIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((oldWidget.value == null) != _indeterminate) {
      // Compose draws the other overload with a node of its own: new paths,
      // an amplitude that starts where it is, a cycle from its start.
      _cache = M3ELinearWavyProgressDrawingCache();
      _animations.resetAmplitude();
      _cycleOrigin = _animations.clock.value;
    }
    _sync();
  }

  /// Sets the amplitude's target and runs the clock while anything moves:
  /// the indeterminate lines always, and the wave while it has an amplitude
  /// (Compose's offset animation also runs while the line is flat, when it
  /// draws nothing different).
  void _sync() {
    final target = _targetAmplitude();
    _animations.setAmplitude(target, animate: _animate);
    final waves =
        _waveSpeed > 0 &&
        (target > 0 ||
            _animations.amplitude > 0 ||
            _animations.amplitudeAnimating);
    _animations.runClock(_animate && (_indeterminate || waves));
  }

  List<double> _progressFractions() {
    final value = widget.value;
    if (value != null) return [0, _unit(value)];
    final ms = _reducedMotion
        ? _linearStillFrameMs
        : ((_animations.clock.value - _cycleOrigin) * 1000) %
              _linearAnimationDuration;
    return _linearIndeterminateFractions(ms);
  }

  @override
  void dispose() {
    _animations.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final value = widget.value;
    final color =
        widget.color ??
        M3EWavyProgressIndicatorDefaults.indicatorColor(context);
    return _LinearProgressSemantics(
      value: value == null ? null : '${(_unit(value) * 100).round()}%',
      label: widget.semanticLabel,
      textDirection: Directionality.maybeOf(context),
      child: SizedBox(
        width: M3EWavyProgressIndicatorDefaults.linearContainerWidth,
        height: M3EWavyProgressIndicatorDefaults.linearContainerHeight,
        // The wave redraws on every frame; the rest of the page does not.
        child: RepaintBoundary(
          child: CustomPaint(
            // New functions each build: a rebuild repaints, and between
            // rebuilds the animations do.
            painter: M3ELinearWavyProgressPainter(
              cache: _cache,
              waveOffset: _waveOffset,
              progressFractions: () => _progressFractions(),
              amplitude: () => _animations.amplitude,
              clockSeconds: () => _animations.clock.value,
              color: color,
              trackColor:
                  widget.trackColor ??
                  M3EWavyProgressIndicatorDefaults.trackColor(context),
              strokeWidth: widget.strokeWidth,
              strokeCap: widget.strokeCap,
              trackStrokeWidth: widget.trackStrokeWidth,
              trackStrokeCap: widget.trackStrokeCap,
              gapSize: widget.gapSize,
              stopSize: value == null ? null : widget.stopSize,
              wavelength: widget.wavelength,
              waveSpeed: _waveSpeed,
              textDirection:
                  Directionality.maybeOf(context) ?? TextDirection.ltr,
              repaint: _animations.repaint,
            ),
          ),
        ),
      ),
    );
  }
}

/// Material 3 Expressive's wavy circular progress indicator: Compose's
/// `CircularWavyProgressIndicator`.
///
/// The default constructor shows [value] as a part of a ring from 12
/// o'clock, clockwise, that turns into a wavy star while it is under way,
/// with the rest of the ring as the track after a [gapSize] gap at each end;
/// [M3ECircularWavyProgressIndicator.indeterminate] shows a wavy arc that
/// grows and shrinks as it spins. The wave travels round at about
/// [waveSpeed]. Neither mirrors in a right-to-left layout, as in Compose.
///
/// It is Compose's 48 logical pixels square, or what its constraints allow.
/// Its colors default to Compose's: primary, on secondaryContainer; a
/// transparent color draws nothing.
///
/// The star has as many points as waves of [wavelength] fit round the ring
/// (at least 5; 9 at the defaults), so its wavelength is near [wavelength]
/// rather than equal to it.
///
/// As in Compose, a change of [value] shows at once; animate it to ease it
/// (see [M3EWavyProgressIndicatorDefaults.progressAnimationDuration]). A
/// change of amplitude morphs the ring into the star, or back, over 500ms.
/// Under reduced motion the wave holds still and amplitude changes jump; the
/// indeterminate indicator holds one frame. Where tickers are off, as in a
/// hidden tab, it does not animate. The animation repaints only the
/// indicator.
///
/// Screen readers read the determinate indicator as a progress bar at
/// [value], as a percentage, and the indeterminate one as busy, either named
/// by [semanticLabel].
class M3ECircularWavyProgressIndicator extends StatefulWidget {
  /// Creates a determinate indicator at [value] (Compose's overload with
  /// `progress`).
  const M3ECircularWavyProgressIndicator({
    super.key,
    required double this.value,
    this.color,
    this.trackColor,
    this.strokeWidth =
        M3EWavyProgressIndicatorDefaults.circularIndicatorStrokeWidth,
    this.trackStrokeWidth =
        M3EWavyProgressIndicatorDefaults.circularTrackStrokeWidth,
    this.strokeCap = M3EWavyProgressIndicatorDefaults.strokeCap,
    this.trackStrokeCap = M3EWavyProgressIndicatorDefaults.strokeCap,
    this.gapSize =
        M3EWavyProgressIndicatorDefaults.circularIndicatorTrackGapSize,
    double Function(double progress) this.amplitude =
        M3EWavyProgressIndicatorDefaults.indicatorAmplitude,
    this.wavelength = M3EWavyProgressIndicatorDefaults.circularWavelength,
    this.waveSpeed,
    this.semanticLabel,
  }) : indeterminateAmplitude = null,
       assert(strokeWidth >= 0 && trackStrokeWidth >= 0),
       assert(gapSize >= 0),
       assert(wavelength > 0),
       assert(waveSpeed == null || waveSpeed >= 0);

  /// Creates an indeterminate indicator (Compose's overload without
  /// `progress`), whose wave has the fixed [amplitude]: from 0 (a plain
  /// arc) to 1 (the default, the full star), clamped to that range and kept
  /// in [indeterminateAmplitude]. As in Compose, a change of it shows at
  /// once.
  const M3ECircularWavyProgressIndicator.indeterminate({
    super.key,
    this.color,
    this.trackColor,
    this.strokeWidth =
        M3EWavyProgressIndicatorDefaults.circularIndicatorStrokeWidth,
    this.trackStrokeWidth =
        M3EWavyProgressIndicatorDefaults.circularTrackStrokeWidth,
    this.strokeCap = M3EWavyProgressIndicatorDefaults.strokeCap,
    this.trackStrokeCap = M3EWavyProgressIndicatorDefaults.strokeCap,
    this.gapSize =
        M3EWavyProgressIndicatorDefaults.circularIndicatorTrackGapSize,
    double amplitude = 1,
    this.wavelength = M3EWavyProgressIndicatorDefaults.circularWavelength,
    this.waveSpeed,
    this.semanticLabel,
  }) : value = null,
       amplitude = null,
       indeterminateAmplitude = amplitude,
       assert(strokeWidth >= 0 && trackStrokeWidth >= 0),
       assert(gapSize >= 0),
       assert(wavelength > 0),
       assert(waveSpeed == null || waveSpeed >= 0);

  /// The progress, from 0 to 1, or null for the indeterminate indicator.
  ///
  /// A value outside that range is clamped to it, and NaN shows as 0.
  final double? value;

  /// The progress's color; the color scheme's primary when null.
  final Color? color;

  /// The track's color; the color scheme's secondaryContainer when null.
  final Color? trackColor;

  /// The progress's stroke width (Compose's `stroke`); 4 by default.
  final double strokeWidth;

  /// The track's stroke width (Compose's `trackStroke`); 4 by default.
  final double trackStrokeWidth;

  /// The progress's stroke cap; round by default.
  final StrokeCap strokeCap;

  /// The track's stroke cap; round by default.
  final StrokeCap trackStrokeCap;

  /// The gap between the progress and the track, at each end; 4 by
  /// default. It shrinks while the progress has just begun.
  final double gapSize;

  /// The determinate indicator's amplitude as a function of its progress,
  /// from 0 (a circle) to 1 (the full star), clamped to that range. Null for
  /// the indeterminate indicator. Defaults to
  /// [M3EWavyProgressIndicatorDefaults.indicatorAmplitude].
  final double Function(double progress)? amplitude;

  /// The indeterminate indicator's fixed amplitude (its constructor's
  /// `amplitude`), or null for the determinate indicator.
  final double? indeterminateAmplitude;

  /// The preferred length of one wave; 15 by default. The star rounds it so
  /// that a whole number of waves fits round the ring.
  final double wavelength;

  /// How fast the wave travels, in logical pixels per second, while it has
  /// an amplitude; null matches [wavelength], about one wave a second. 0
  /// keeps it still.
  final double? waveSpeed;

  /// What screen readers call the indicator, such as what it is loading.
  final String? semanticLabel;

  @override
  State<M3ECircularWavyProgressIndicator> createState() =>
      _M3ECircularWavyProgressIndicatorState();
}

class _M3ECircularWavyProgressIndicatorState
    extends State<M3ECircularWavyProgressIndicator>
    with TickerProviderStateMixin {
  late final _WavyAnimations _animations = _WavyAnimations(
    this,
    onAmplitudeSettled: _sync,
  );
  final M3EWaveOffset _waveOffset = M3EWaveOffset();
  M3ECircularWavyShapes _shapes = M3ECircularWavyShapes();
  M3ECircularWavyProgressDrawingCache _cache =
      M3ECircularWavyProgressDrawingCache();
  bool _reducedMotion = false;
  bool _tickersEnabled = true;
  double _cycleOrigin = 0;

  bool get _indeterminate => widget.value == null;

  bool get _animate => !_reducedMotion && _tickersEnabled;

  double get _waveSpeed => widget.waveSpeed ?? widget.wavelength;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reducedMotion = m3eReducedMotionOf(context);
    _tickersEnabled = TickerMode.valuesOf(context).enabled;
    _sync();
  }

  @override
  void didUpdateWidget(covariant M3ECircularWavyProgressIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((oldWidget.value == null) != _indeterminate) {
      // Compose draws the other overload with a node of its own.
      _shapes = M3ECircularWavyShapes();
      _cache = M3ECircularWavyProgressDrawingCache();
      _animations.resetAmplitude();
      _cycleOrigin = _animations.clock.value;
    }
    _sync();
  }

  /// Sets the determinate amplitude's target and runs the clock while
  /// anything moves: the indeterminate arc always, and the wave while it
  /// has an amplitude (Compose stops its offset animation once the
  /// amplitude has gone to 0).
  void _sync() {
    final value = widget.value;
    if (value == null) {
      final amplitude = _unit(widget.indeterminateAmplitude!);
      // Compose's indeterminate amplitude does not animate.
      _animations.setAmplitude(amplitude, animate: false);
    } else {
      _animations.setAmplitude(
        _unit(widget.amplitude!(_unit(value))),
        animate: _animate,
      );
    }
    final waves =
        _waveSpeed > 0 &&
        (_animations.amplitudeTarget > 0 ||
            _animations.amplitude > 0 ||
            _animations.amplitudeAnimating);
    _animations.runClock(_animate && (_indeterminate || waves));
  }

  /// Where the indeterminate cycle is, in milliseconds.
  double _cycleMs() => _reducedMotion
      ? _circularStillFrameMs
      : ((_animations.clock.value - _cycleOrigin) * 1000) %
            _circularAnimationProgressDuration;

  /// Compose's determinate node asks for the morph once an amplitude
  /// animation has started, and its indeterminate node for an amplitude
  /// between 0 and 1. A determinate amplitude between 0 and 1 that never
  /// animated would draw a circle there; here it draws the morph too.
  bool _requiresMorph() {
    final amplitude = _animations.amplitude;
    return (!_indeterminate && _animations.everAnimated) ||
        (amplitude > 0 && amplitude < 1);
  }

  @override
  void dispose() {
    _animations.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final value = widget.value;
    return Semantics(
      container: true,
      role: value == null
          ? SemanticsRole.loadingSpinner
          : SemanticsRole.progressBar,
      label: widget.semanticLabel,
      minValue: value == null ? null : '0',
      maxValue: value == null ? null : '100',
      value: value == null ? null : '${(_unit(value) * 100).round()}%',
      child: SizedBox.square(
        dimension: M3EWavyProgressIndicatorDefaults.circularContainerSize,
        // The wave redraws on every frame; the rest of the page does not.
        child: RepaintBoundary(
          child: CustomPaint(
            // New functions each build: a rebuild repaints, and between
            // rebuilds the animations do.
            painter: M3ECircularWavyProgressPainter(
              shapes: _shapes,
              cache: _cache,
              waveOffset: _waveOffset,
              progress: () {
                final value = widget.value;
                return value == null
                    ? _circularIndeterminateSweep(_cycleMs())
                    : _unit(value);
              },
              amplitude: () => _animations.amplitude,
              requiresMorph: () => _requiresMorph(),
              clockSeconds: () => _animations.clock.value,
              rotationDegrees: value == null
                  ? () => _circularIndeterminateRotation(_cycleMs())
                  : null,
              color:
                  widget.color ??
                  M3EWavyProgressIndicatorDefaults.indicatorColor(context),
              trackColor:
                  widget.trackColor ??
                  M3EWavyProgressIndicatorDefaults.trackColor(context),
              strokeWidth: widget.strokeWidth,
              strokeCap: widget.strokeCap,
              trackStrokeWidth: widget.trackStrokeWidth,
              trackStrokeCap: widget.trackStrokeCap,
              gapSize: widget.gapSize,
              wavelength: widget.wavelength,
              waveSpeed: _waveSpeed,
              repaint: _animations.repaint,
            ),
          ),
        ),
      ),
    );
  }
}

/// [value] clamped to 0..1, with NaN as 0, as Compose's `fastCoerceIn` and
/// its semantics' NaN check.
double _unit(double value) => value.isNaN ? 0 : value.clamp(0.0, 1.0);

// ------------------------------------------------------------ animations

/// The clock and the amplitude of one indicator.
///
/// The clock is a controller whose value is the seconds it has run: the
/// wave's offset and the indeterminate cycles are read from it, so one
/// ticker drives them all, as Compose's infinite transitions share the
/// frame clock. It runs only while something moves.
///
/// The amplitude follows Compose's `Animatable`: the first target shows at
/// once; a new target eases from where the amplitude is over 500ms
/// (`IncreasingAmplitudeAnimationSpec`, `DecreasingAmplitudeAnimationSpec`);
/// one set while it eases waits for it to end (Compose ignores it until its
/// next draw; here it starts then).
class _WavyAnimations {
  _WavyAnimations(TickerProvider vsync, {required this.onAmplitudeSettled})
    : clock = AnimationController.unbounded(vsync: vsync),
      _amplitude = AnimationController(
        vsync: vsync,
        duration: _durationLong2,
        value: 1,
      ) {
    _amplitude.addStatusListener(_amplitudeStatusChanged);
  }

  final AnimationController clock;
  final AnimationController _amplitude;
  final VoidCallback onAmplitudeSettled;

  late final Listenable repaint = Listenable.merge([clock, _amplitude]);

  double _from = 0;
  double _to = 0;
  Curve _curve = _increasingAmplitudeCurve;
  bool _initialized = false;
  bool _easing = false;

  /// Whether an amplitude change has eased since the last reset.
  bool everAnimated = false;

  /// MotionTokens.EasingStandardCubicBezier.
  static const Curve _increasingAmplitudeCurve = Easing.standard;

  /// MotionTokens.EasingEmphasizedAccelerateCubicBezier.
  static const Curve _decreasingAmplitudeCurve = Easing.emphasizedAccelerate;

  double get amplitude {
    final t = _amplitude.value;
    if (t >= 1) return _to;
    return _from + (_to - _from) * _curve.transform(t);
  }

  double get amplitudeTarget => _to;

  bool get amplitudeAnimating => _amplitude.isAnimating;

  void setAmplitude(double target, {required bool animate}) {
    if (!_initialized) {
      _initialized = true;
      _from = _to = target;
      return;
    }
    if (!animate) {
      if (target == _to && !_amplitude.isAnimating) return;
      _easing = false;
      _amplitude.stop();
      _from = _to = target;
      _amplitude.value = 1;
      return;
    }
    if (target == _to || _amplitude.isAnimating) return;
    final current = amplitude;
    _from = current;
    _to = target;
    _curve = current < target
        ? _increasingAmplitudeCurve
        : _decreasingAmplitudeCurve;
    everAnimated = true;
    _easing = true;
    _amplitude.forward(from: 0);
  }

  /// Forgets the amplitude, so that the next target shows at once.
  void resetAmplitude() {
    _easing = false;
    _amplitude.stop();
    _amplitude.value = 1;
    _initialized = false;
    everAnimated = false;
  }

  void _amplitudeStatusChanged(AnimationStatus status) {
    if (status.isCompleted && _easing) {
      _easing = false;
      onAmplitudeSettled();
    }
  }

  void runClock(bool run) {
    if (run) {
      if (!clock.isAnimating) clock.animateWith(_ClockSimulation(clock.value));
    } else if (clock.isAnimating) {
      clock.stop();
    }
  }

  void dispose() {
    clock.dispose();
    _amplitude.dispose();
  }
}

/// Time itself: the seconds since [start], forever.
class _ClockSimulation extends Simulation {
  _ClockSimulation(this.start);

  final double start;

  @override
  double x(double time) => start + time;

  @override
  double dx(double time) => 1;

  @override
  bool isDone(double time) => false;
}

/// A keyframe of ProgressIndicator.kt's indeterminate linear specs: 0 until
/// [delay], then up to 1 over [duration] on
/// `LinearIndeterminateProgressEasing` (EmphasizedAccelerate), then 1.
double _linearKeyframe(double ms, int delay, int duration) {
  if (ms <= delay) return 0;
  if (ms >= delay + duration) return 1;
  return Easing.emphasizedAccelerate.transform((ms - delay) / duration);
}

/// The indeterminate linear indicator's lines at [ms] into its 1750ms cycle
/// (`linearIndeterminateFirstLineHeadAnimationSpec` and the three others):
/// the first line's tail and head, then the second's.
List<double> _linearIndeterminateFractions(double ms) => [
  _linearKeyframe(ms, _firstLineTailDelay, _firstLineTailDuration),
  _linearKeyframe(ms, _firstLineHeadDelay, _firstLineHeadDuration),
  _linearKeyframe(ms, _secondLineTailDelay, _secondLineTailDuration),
  _linearKeyframe(ms, _secondLineHeadDelay, _secondLineHeadDuration),
];

/// The indeterminate circular indicator's turn at [ms] into its 6000ms
/// cycle, in degrees: Compose's global rotation (1080 degrees a cycle,
/// linear), plus its additional rotation (a quarter turn over 300ms every
/// 1500ms), plus the 90 degrees its node adds.
///
/// The source's keyframes attach EmphasizedDecelerate to the holds between
/// the quarter turns, where it changes nothing, so the turns themselves run
/// linearly, as on Android.
double _circularIndeterminateRotation(double ms) {
  final global =
      _circularGlobalRotationDegreesTarget *
      ms /
      _circularAnimationProgressDuration;
  final step = (ms / _circularAnimationAdditionalRotationDelay).floor().clamp(
    0,
    3,
  );
  final within = ms - step * _circularAnimationAdditionalRotationDelay;
  final additional =
      90.0 * step +
      90 *
          (within / _circularAnimationAdditionalRotationDuration).clamp(
            0.0,
            1.0,
          );
  return global + additional + 90;
}

/// The indeterminate circular indicator's sweep at [ms] into its 6000ms
/// cycle (`circularIndeterminateProgressAnimationSpec`): from 10% of the
/// ring up to 87%, linearly, over the first half, and back on
/// EasingStandard over the second.
double _circularIndeterminateSweep(double ms) {
  const half = _circularAnimationProgressDuration / 2;
  const range =
      _circularIndeterminateMaxProgress - _circularIndeterminateMinProgress;
  if (ms <= half) {
    return _circularIndeterminateMinProgress + range * ms / half;
  }
  return _circularIndeterminateMaxProgress -
      range * Easing.standard.transform(((ms - half) / half).clamp(0.0, 1.0));
}

// ------------------------------------------------------------- semantics

/// The linear indicator's semantics, as Compose's: one node, a progress bar
/// at [value] or a busy indicator when that is null, whose bounds reach 10
/// logical pixels above and below the indicator
/// (`IncreaseVerticalSemanticsBounds`), for a screen reader's focus box.
class _LinearProgressSemantics extends SingleChildRenderObjectWidget {
  const _LinearProgressSemantics({
    required this.value,
    required this.label,
    required this.textDirection,
    super.child,
  });

  final String? value;
  final String? label;
  final TextDirection? textDirection;

  @override
  _RenderLinearProgressSemantics createRenderObject(BuildContext context) =>
      _RenderLinearProgressSemantics(value, label, textDirection);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderLinearProgressSemantics renderObject,
  ) {
    renderObject
      ..value = value
      ..label = label
      ..textDirection = textDirection;
  }
}

class _RenderLinearProgressSemantics extends RenderProxyBox {
  _RenderLinearProgressSemantics(this._value, this._label, this._textDirection);

  String? _value;
  set value(String? value) {
    if (value == _value) return;
    _value = value;
    markNeedsSemanticsUpdate();
  }

  String? _label;
  set label(String? value) {
    if (value == _label) return;
    _label = value;
    markNeedsSemanticsUpdate();
  }

  TextDirection? _textDirection;
  set textDirection(TextDirection? value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsSemanticsUpdate();
  }

  @override
  Rect get semanticBounds => Rect.fromLTRB(
    0,
    -_verticalSemanticsBoundsPadding,
    size.width,
    size.height + _verticalSemanticsBoundsPadding,
  );

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config.isSemanticBoundary = true;
    final value = _value;
    if (value == null) {
      config.role = SemanticsRole.loadingSpinner;
    } else {
      config
        ..role = SemanticsRole.progressBar
        ..minValue = '0'
        ..maxValue = '100'
        ..value = value;
    }
    final label = _label;
    if (label != null) config.label = label;
    config.textDirection = _textDirection;
  }
}
