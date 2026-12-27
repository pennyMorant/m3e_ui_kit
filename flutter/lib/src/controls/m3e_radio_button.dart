// Copyright 2020 The Android Open Source Project
// Copyright 2026 pennyMorant
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.
//
// Ported to Dart, and modified, from androidx material3 1.5.0:
// RadioButton.kt and RadioButtonTokens.kt.

import 'package:material_ui/material_ui.dart';

/// Material's radio button at Compose's size: a ring 20 logical pixels
/// across with a dot of 10, where Flutter's [Radio] is 18 with a dot of 9.
///
/// It is a [Radio], and takes part in a [RadioGroup] above it, which holds
/// the choice.
class M3ERadioButton<T> extends StatelessWidget {
  /// Creates a radio button for [value].
  const M3ERadioButton({
    super.key,
    required this.value,
    this.enabled = true,
    this.selectedColor,
    this.unselectedColor,
    this.focusNode,
    this.autofocus = false,
  });

  /// What [RadioGroup.groupValue] is when this one is selected.
  final T value;

  /// Whether it can be pressed.
  final bool enabled;

  /// The ring and dot when selected. By default [ColorScheme.primary].
  final Color? selectedColor;

  /// The ring when not selected. By default
  /// [ColorScheme.onSurfaceVariant].
  final Color? unselectedColor;

  /// The focus node of the button.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first shows.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Color color(Set<WidgetState> states) {
      if (states.contains(WidgetState.disabled)) {
        return scheme.onSurface.withValues(alpha: 0.38);
      }
      return states.contains(WidgetState.selected)
          ? selectedColor ?? scheme.primary
          : unselectedColor ?? scheme.onSurfaceVariant;
    }

    return Radio<T>(
      value: value,
      enabled: enabled,
      focusNode: focusNode,
      autofocus: autofocus,
      fillColor: WidgetStateProperty.resolveWith(color),
      // Flutter strokes a circle of radius 8; Compose's 2dp ring runs from
      // 8 to 10.
      side: WidgetStateBorderSide.resolveWith(
        (states) => BorderSide(
          color: color(states),
          width: 2,
          strokeAlign: BorderSide.strokeAlignOutside,
        ),
      ),
      // RadioButtonDotSize / 2, less half the stroke.
      innerRadius: const WidgetStatePropertyAll(5),
    );
  }
}
