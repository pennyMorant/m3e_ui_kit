import 'package:material_ui/material_ui.dart';

import '../platform/m3e_haptics.dart';
import '../platform/m3e_strings.dart';
import '../primitives/m3e_hoisted_text.dart';
import '../primitives/m3e_state_layer.dart';
import '../primitives/m3e_touch_target.dart';
import '../theme/m3e_colors.dart';
import '../theme/m3e_typography.dart';

/// A borderless floating search capsule on `insetSurfaceColor`
/// (`surfaceContainerHigh`): the KMP kit's `M3ESearchBar`.
///
/// A single-line field, fully round and 50dp high, as wide as it may be,
/// with a 20dp search icon 16dp in from the start and, while [query] is not
/// empty, a clear button at the end: a 28dp `surfaceContainerHighest` circle
/// in a 48dp touch target, 16dp in from the end.
///
/// [query] is the source of truth: each edit goes to [onChanged], and once
/// the app has rebuilt, the field shows the query it then has, so an app may
/// reject or trim an edit. [hintText], shown in `onSurfaceVariant` (Compose's
/// placeholder colour) while the field is empty, is also the field's name
/// for assistive tech, which it keeps once a query is typed. The clear
/// button is a button named [clearSemanticLabel].
///
/// With [enabled] false, as the KMP bar's `enabled = false`, the field
/// cannot be focused or edited nor the clear button tapped, and assistive
/// tech hears that they are disabled. The capsule stays; its icon, text,
/// hint and clear icon are in Compose's disabled colour, `onSurface` at 38%,
/// as in Compose's disabled search field.
class M3ESearchBar extends StatefulWidget {
  /// Creates a search bar that shows [query].
  const M3ESearchBar({
    super.key,
    required this.query,
    required this.onChanged,
    this.hintText,
    this.clearSemanticLabel,
    this.onSearch,
    this.focusNode,
    this.enabled = true,
  });

  /// The text the field shows.
  final String query;

  /// Called with the field's new text on each edit, and with `''` when the
  /// clear button is tapped (after a selection haptic): the KMP bar's
  /// `onQueryChange`.
  ///
  /// The field does not keep an edit itself: rebuild the bar with the new
  /// [query].
  final ValueChanged<String> onChanged;

  /// The hint shown while the field is empty, and the field's name: the KMP
  /// bar's `placeholder`.
  ///
  /// `null`, the default, is "Search...", or in Chinese "搜索" / "搜尋": the
  /// app's language picks it. Pass the app's own translation for others.
  final String? hintText;

  /// The clear button's name for assistive tech, as the KMP bar's
  /// `clearContentDescription`.
  ///
  /// `null`, the default, is "Clear", or in Chinese "清除", picked as
  /// [hintText]'s.
  final String? clearSemanticLabel;

  /// Called with the field's text when the keyboard's search key is pressed,
  /// as the KMP bar's `onSearch` (Compose's `SearchBarDefaults.InputField`'s).
  ///
  /// The keyboard shows a search key whether it is given or not, and stays
  /// open when it is pressed, as Compose's search field's does.
  final ValueChanged<String>? onSearch;

  /// The field's focus, to move the keyboard to it or away: the KMP bar's
  /// `Modifier.focusRequester`.
  final FocusNode? focusNode;

  /// Whether the field can be focused and edited, and the clear button
  /// tapped: the KMP bar's `enabled`. Defaults to true.
  final bool enabled;

  /// The bar's height, in logical pixels: 50.
  static const double height = 50;

  @override
  State<M3ESearchBar> createState() => _M3ESearchBarState();
}

class _M3ESearchBarState extends State<M3ESearchBar>
    with M3EHoistedTextState<M3ESearchBar> {
  @override
  String get fieldValue => widget.query;

  @override
  void onFieldEdit(String text) => widget.onChanged(text);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final typography = context.m3eTypography;
    final hint = widget.hintText ?? M3EString.search.of(context);
    final enabled = widget.enabled;
    // Compose's search field's colours: disabled, `onSurface` at 38%.
    final disabled = cs.onSurface.withValues(alpha: 0.38);
    final iconColor = enabled ? cs.onSurfaceVariant : disabled;
    return SizedBox(
      width: double.infinity,
      height: M3ESearchBar.height,
      child: Material(
        color: cs.insetSurfaceColor,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          // 16dp to the clear button's drawn circle: its 48dp touch target
          // reaches 10dp past it.
          padding: const EdgeInsetsDirectional.only(start: 16, end: 6),
          child: Row(
            spacing: 10,
            children: [
              Icon(Icons.search_rounded, size: 20, color: iconColor),
              Expanded(
                child: Stack(
                  alignment: AlignmentDirectional.centerStart,
                  children: [
                    // As Compose's search field: while the field is empty.
                    ValueListenableBuilder<TextEditingValue>(
                      valueListenable: controller,
                      builder: (context, value, _) => value.text.isEmpty
                          // The field says it, as its name.
                          ? ExcludeSemantics(
                              child: Text(
                                hint,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: typography.body.copyWith(
                                  color: iconColor,
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                    // As Compose's search bar names its field
                    // (SearchBar.kt), whether it is empty or not.
                    Semantics(
                      label: hint,
                      child: TextField(
                        controller: controller,
                        focusNode: widget.focusNode,
                        enabled: enabled,
                        maxLines: 1,
                        // A search key, as Compose's search field; pressing it
                        // keeps the keyboard, as Compose's does not take the
                        // key's default action.
                        textInputAction: TextInputAction.search,
                        // iOS corrects the last word as a tap ends the
                        // editing: the query, and the results under the
                        // finger, would change with it.
                        autocorrect: false,
                        onSubmitted: widget.onSearch,
                        onEditingComplete: () {},
                        style: typography.body.copyWith(
                          color: enabled ? cs.onSurface : disabled,
                        ),
                        cursorColor: cs.primary,
                        decoration: _fieldDecoration,
                      ),
                    ),
                  ],
                ),
              ),
              if (widget.query.isNotEmpty)
                _ClearButton(
                  semanticLabel:
                      widget.clearSemanticLabel ?? M3EString.clear.of(context),
                  iconColor: iconColor,
                  onPressed: enabled
                      ? () {
                          M3EHaptics.selectionClick();
                          widget.onChanged('');
                        }
                      : null,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The field draws nothing round its text, whatever the app's input
/// decoration theme says, and is at least 48dp tall with its line in the
/// middle (an uncollapsed, undense decoration centres it in that minimum): a tap just above or
/// below the line focuses it, as Compose stretches the field's touch area to
/// 48dp.
const InputDecoration _fieldDecoration = InputDecoration(
  isDense: false,
  filled: false,
  contentPadding: EdgeInsets.zero,
  border: InputBorder.none,
  enabledBorder: InputBorder.none,
  focusedBorder: InputBorder.none,
  disabledBorder: InputBorder.none,
  errorBorder: InputBorder.none,
  focusedErrorBorder: InputBorder.none,
);

/// The search bar's clear button: a 28dp `surfaceContainerHighest` circle
/// with a 16dp close icon in [iconColor], in a 48dp touch target, as an
/// IconButton's (IconButton.kt), which it takes in the row. A null
/// [onPressed] disables it.
class _ClearButton extends StatelessWidget {
  const _ClearButton({
    required this.semanticLabel,
    required this.iconColor,
    required this.onPressed,
  });

  final String semanticLabel;
  final Color iconColor;
  final VoidCallback? onPressed;

  /// Compose's `StateTokens.PressedStateLayerOpacity`.
  static const double _pressedRippleAlpha = 0.10;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      container: true,
      button: true,
      enabled: onPressed == null ? false : null,
      label: semanticLabel,
      child: M3ETouchTarget(
        minSize: M3ETouchTarget.minSizeOf(context),
        child: Material(
          color: cs.surfaceContainerHighest,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            customBorder: const CircleBorder(),
            // The content colour of the bar's Surface, as Compose's ripple.
            splashColor: cs.onSurface.withValues(alpha: _pressedRippleAlpha),
            highlightColor: Colors.transparent,
            hoverColor: cs.onSurface.withValues(
              alpha: m3eHoverStateLayerOpacity,
            ),
            focusColor: cs.onSurface.withValues(
              alpha: m3eFocusStateLayerOpacity,
            ),
            child: SizedBox.square(
              dimension: 28,
              child: Icon(Icons.close_rounded, size: 16, color: iconColor),
            ),
          ),
        ),
      ),
    );
  }
}
