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
 * Modified for m3e_ui_kit: a Dart port of ToggleButton.kt from
 * androidx.compose.material3 1.5.0 (ToggleButton, ElevatedToggleButton,
 * FilledTonalToggleButton, OutlinedToggleButton, ToggleButtonSize,
 * ToggleButtonDefaults and the variants' defaults, ToggleButtonColors,
 * ToggleButtonShapes and ToggleButtonElevation), with the parts it uses of
 * Button.kt (ButtonDefaults' size buckets), Surface.kt (the toggleable
 * Surface), internal/AnimatedShape.kt (the shape morph) and
 * internal/Elevation.kt (the elevation animation). The values of the tokens
 * files it reads (ButtonXSmallTokens to ButtonXLargeTokens,
 * FilledButtonTokens, ElevatedButtonTokens, TonalButtonTokens,
 * FilledTonalButtonTokens, OutlinedButtonTokens, ShapeTokens and
 * ElevationTokens) and the springs of MotionScheme.expressive() are
 * inlined, and the button jumps to its end state when the platform asks for
 * reduced motion.
 */

import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../primitives/m3e_touch_target.dart';
import '../theme/m3e_motion.dart';
import 'm3e_content_row.dart';
import 'm3e_corner_shape.dart';

// ButtonXSmallTokens ... ButtonXLargeTokens.ContainerHeight, as
// ButtonDefaults names them (ButtonDefaults.MinHeight is the small height
// without a precision pointer).
const double _extraSmallHeight = 32;
const double _smallHeight = 40;
const double _mediumHeight = 56;
const double _largeHeight = 96;
const double _extraLargeHeight = 136;

// ShapeTokens, as MaterialTheme.shapes gives them by default (Shapes()).
const M3ECornerSize _cornerSmall = M3ECornerSize.dp(8);
const M3ECornerSize _cornerMedium = M3ECornerSize.dp(12);
const M3ECornerSize _cornerLarge = M3ECornerSize.dp(16);
const M3ECornerSize _cornerExtraLarge = M3ECornerSize.dp(28);

// The *ButtonTokens' disabled opacities.
const double _disabledContainerOpacity = 0.1;
const double _disabledLabelTextOpacity = 0.38;

// RippleDefaults.RippleAlpha (StateTokens).
const double _pressedStateLayerOpacity = 0.1;
const double _focusStateLayerOpacity = 0.1;
const double _hoverStateLayerOpacity = 0.08;

// MotionSchemeKeyTokens resolved by MotionScheme.expressive().
const SpringDescription _fastSpatialSpring = Springs.expressiveFastSpatial;
const SpringDescription _defaultEffectsSpring =
    Springs.expressiveDefaultEffects;

/// Compose's `Spring.DefaultDisplacementThreshold`, where Float springs end.
const double _defaultVisibilityThreshold = 0.01;

/// Compose's `Dp.VisibilityThreshold`, where `animateDpAsState` ends.
const double _dpVisibilityThreshold = 0.1;

// internal/Elevation.kt: the tweens elevation animates with.
const Duration _incomingElevationDuration = Duration(milliseconds: 120);
const Duration _outgoingElevationDuration = Duration(milliseconds: 150);
const Duration _hoveredOutgoingElevationDuration = Duration(milliseconds: 120);
const Curve _outgoingElevationCurve = Cubic(0.40, 0.00, 0.60, 1.00);

/// Springs [controller] to [target] from [from] (by default its value) with
/// [velocity] (by default its own), as a retargeted Compose `Animatable`
/// does, ending within [visibilityThreshold] of the target.
void _animateSpring(
  AnimationController controller,
  double target,
  SpringDescription spring, {
  double visibilityThreshold = _defaultVisibilityThreshold,
  double? from,
  double? velocity,
}) {
  final omega = math.sqrt(spring.stiffness / spring.mass);
  controller.animateWith(
    SpringSimulation(
      spring,
      from ?? controller.value,
      target,
      velocity ?? controller.velocity,
      tolerance: Tolerance(
        distance: visibilityThreshold,
        velocity: visibilityThreshold * omega,
      ),
      snapToEnd: true,
    ),
  );
}

// ButtonDefaults.iconSizeFor, iconSpacingFor and textStyleFor.
double _iconSizeFor(double buttonHeight) {
  if (buttonHeight < _smallHeight) return 20; // ExtraSmallIconSize
  if (buttonHeight < _mediumHeight) return 20; // SmallIconSize
  if (buttonHeight < _largeHeight) return 24; // MediumIconSize
  if (buttonHeight < _extraLargeHeight) return 32; // LargeIconSize
  return 40; // ExtraLargeIconSize
}

double _iconSpacingFor(double buttonHeight) {
  if (buttonHeight < _smallHeight) return 4; // ExtraSmallIconSpacing
  if (buttonHeight < _mediumHeight) return 8; // IconSpacing
  if (buttonHeight < _largeHeight) return 8; // MediumIconSpacing
  if (buttonHeight < _extraLargeHeight) return 12; // LargeIconSpacing
  return 16; // ExtraLargeIconSpacing
}

TextStyle _textStyleFor(TextTheme textTheme, double buttonHeight) {
  final TextStyle? style;
  if (buttonHeight < _mediumHeight) {
    style = textTheme.labelLarge;
  } else if (buttonHeight < _largeHeight) {
    style = textTheme.titleMedium;
  } else if (buttonHeight < _extraLargeHeight) {
    style = textTheme.headlineSmall;
  } else {
    style = textTheme.headlineLarge;
  }
  return style ?? const TextStyle();
}

/// The size of an [M3EToggleButton] and its variants: Compose's
/// `ToggleButtonSize`.
///
/// It sets the button's minimum [height] and, by default, its shapes,
/// content padding, icon size, icon spacing and text style.
enum M3EToggleButtonSize {
  /// 32dp high, with a 20dp icon and a `labelLarge` label.
  extraSmall(_extraSmallHeight),

  /// 40dp high, with a 20dp icon and a `labelLarge` label. The default.
  small(_smallHeight),

  /// 56dp high, with a 24dp icon and a `titleMedium` label.
  medium(_mediumHeight),

  /// 96dp high, with a 32dp icon and a `headlineSmall` label.
  large(_largeHeight),

  /// 136dp high, with a 40dp icon and a `headlineLarge` label.
  extraLarge(_extraLargeHeight);

  const M3EToggleButtonSize(this.height);

  /// The button's minimum height in logical pixels.
  final double height;
}

/// The container and content colors of a toggle button in its states:
/// Compose's `ToggleButtonColors`.
@immutable
class M3EToggleButtonColors {
  /// Creates a set of colors; [M3EToggleButtonDefaults.colors] and the
  /// variants' `colors` give the defaults.
  const M3EToggleButtonColors({
    required this.containerColor,
    required this.contentColor,
    required this.disabledContainerColor,
    required this.disabledContentColor,
    required this.checkedContainerColor,
    required this.checkedContentColor,
  });

  /// The container color when enabled and not checked.
  final Color containerColor;

  /// The content color when enabled and not checked.
  final Color contentColor;

  /// The container color when disabled, checked or not.
  final Color disabledContainerColor;

  /// The content color when disabled, checked or not.
  final Color disabledContentColor;

  /// The container color when enabled and checked.
  final Color checkedContainerColor;

  /// The content color when enabled and checked.
  final Color checkedContentColor;

  /// The container color for the given state.
  Color containerColorFor({required bool enabled, required bool checked}) {
    if (!enabled) return disabledContainerColor;
    return checked ? checkedContainerColor : containerColor;
  }

  /// The content color for the given state.
  Color contentColorFor({required bool enabled, required bool checked}) {
    if (!enabled) return disabledContentColor;
    return checked ? checkedContentColor : contentColor;
  }

  /// A copy of these colors with the given ones replaced.
  M3EToggleButtonColors copyWith({
    Color? containerColor,
    Color? contentColor,
    Color? disabledContainerColor,
    Color? disabledContentColor,
    Color? checkedContainerColor,
    Color? checkedContentColor,
  }) => M3EToggleButtonColors(
    containerColor: containerColor ?? this.containerColor,
    contentColor: contentColor ?? this.contentColor,
    disabledContainerColor:
        disabledContainerColor ?? this.disabledContainerColor,
    disabledContentColor: disabledContentColor ?? this.disabledContentColor,
    checkedContainerColor: checkedContainerColor ?? this.checkedContainerColor,
    checkedContentColor: checkedContentColor ?? this.checkedContentColor,
  );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is M3EToggleButtonColors &&
        other.containerColor == containerColor &&
        other.contentColor == contentColor &&
        other.disabledContainerColor == disabledContainerColor &&
        other.disabledContentColor == disabledContentColor &&
        other.checkedContainerColor == checkedContainerColor &&
        other.checkedContentColor == checkedContentColor;
  }

  @override
  int get hashCode => Object.hash(
    containerColor,
    contentColor,
    disabledContainerColor,
    disabledContentColor,
    checkedContainerColor,
    checkedContentColor,
  );
}

/// The three shapes a toggle button morphs between: Compose's
/// `ToggleButtonShapes`.
///
/// The button takes [pressedShape] while pressed, otherwise [checkedShape]
/// when checked and [shape] when not. When all three are
/// [M3ERoundedCornerShape]s, [StadiumBorder]s or [RoundedRectangleBorder]s
/// (Compose's corner-based shapes), it morphs between them corner by corner
/// on the expressive fast spatial spring; otherwise it switches between
/// them, as Compose does for other shapes.
@immutable
class M3EToggleButtonShapes {
  /// Creates the shapes of a toggle button.
  const M3EToggleButtonShapes({
    required this.shape,
    required this.pressedShape,
    required this.checkedShape,
  });

  /// The shape when not checked.
  final OutlinedBorder shape;

  /// The shape while pressed.
  final OutlinedBorder pressedShape;

  /// The shape when checked.
  final OutlinedBorder checkedShape;

  /// A copy of these shapes with the given ones replaced.
  M3EToggleButtonShapes copyWith({
    OutlinedBorder? shape,
    OutlinedBorder? pressedShape,
    OutlinedBorder? checkedShape,
  }) => M3EToggleButtonShapes(
    shape: shape ?? this.shape,
    pressedShape: pressedShape ?? this.pressedShape,
    checkedShape: checkedShape ?? this.checkedShape,
  );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is M3EToggleButtonShapes &&
        other.shape == shape &&
        other.pressedShape == pressedShape &&
        other.checkedShape == checkedShape;
  }

  @override
  int get hashCode => Object.hash(shape, pressedShape, checkedShape);
}

/// The shadow elevation of a toggle button in its states, in logical
/// pixels: Compose's `ToggleButtonElevation`.
///
/// The elevation follows the latest of the hover, focus and press
/// interactions under way, with Compose's tweens: 120ms
/// `fastOutSlowIn` into a state, 150ms (120ms from hover) back out of it. A
/// change to or while disabled jumps.
@immutable
class M3EToggleButtonElevation {
  /// Creates the elevations of a toggle button.
  const M3EToggleButtonElevation({
    required this.defaultElevation,
    required this.pressedElevation,
    required this.focusedElevation,
    required this.hoveredElevation,
    required this.disabledElevation,
  });

  /// No shadow in any state: Compose's `elevation = null`.
  static const M3EToggleButtonElevation none = M3EToggleButtonElevation(
    defaultElevation: 0,
    pressedElevation: 0,
    focusedElevation: 0,
    hoveredElevation: 0,
    disabledElevation: 0,
  );

  /// The elevation when enabled with no interaction under way.
  final double defaultElevation;

  /// The elevation while pressed.
  final double pressedElevation;

  /// The elevation while focused.
  final double focusedElevation;

  /// The elevation while hovered.
  final double hoveredElevation;

  /// The elevation when disabled.
  final double disabledElevation;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is M3EToggleButtonElevation &&
        other.defaultElevation == defaultElevation &&
        other.pressedElevation == pressedElevation &&
        other.focusedElevation == focusedElevation &&
        other.hoveredElevation == hoveredElevation &&
        other.disabledElevation == disabledElevation;
  }

  @override
  int get hashCode => Object.hash(
    defaultElevation,
    pressedElevation,
    focusedElevation,
    hoveredElevation,
    disabledElevation,
  );
}

/// Default values of [M3EToggleButton]: Compose's `ToggleButtonDefaults`.
///
/// The variants share its size, padding and shape defaults (Compose's
/// `ElevatedToggleButtonDefaults` and the others delegate those to it);
/// their own defaults hold their colors, elevation and border.
abstract final class M3EToggleButtonDefaults {
  /// The default size: [M3EToggleButtonSize.small].
  static const M3EToggleButtonSize size = M3EToggleButtonSize.small;

  /// The default minimum height: 40 (`ButtonSmallTokens.ContainerHeight`).
  static const double minHeight = _smallHeight;

  /// The space between the icon and the label of a small toggle button: 8
  /// (`ButtonSmallTokens.IconLabelSpace`).
  static const double iconSpacing = 8;

  /// The icon size of a small toggle button: 20
  /// (`ButtonSmallTokens.IconSize`).
  static const double iconSize = 20;

  /// The unchecked shape: fully round (`ButtonSmallTokens.ContainerShapeRound`).
  static const OutlinedBorder shape = M3ERoundedCornerShape.full;

  /// The pressed shape of a small toggle button: 8dp corners
  /// (`ButtonSmallTokens.PressedContainerShape`).
  static const OutlinedBorder pressedShape = M3ERoundedCornerShape.all(
    _cornerSmall,
  );

  /// The checked shape of a small toggle button: 12dp corners
  /// (`ButtonSmallTokens.SelectedContainerShapeSquare`).
  static const OutlinedBorder checkedShape = M3ERoundedCornerShape.all(
    _cornerMedium,
  );

  /// The recommended content padding for [buttonSize].
  ///
  /// [hasStartIcon] and [hasEndIcon] change it only where Compose sizes for
  /// a precision pointer, which this port does not; they are kept for parity
  /// with `ToggleButtonDefaults.contentPaddingFor`.
  static EdgeInsetsDirectional contentPaddingFor(
    M3EToggleButtonSize buttonSize, {
    bool hasStartIcon = false,
    bool hasEndIcon = false,
  }) => contentPaddingForHeight(
    buttonSize.height,
    hasStartIcon: hasStartIcon,
    hasEndIcon: hasEndIcon,
  );

  /// The recommended content padding for a toggle button [buttonHeight]
  /// high, from the standard size whose height bucket it falls in (not
  /// interpolated): 12 by 6 below 40, 16 by 10 below 56, 24 by 16 below 96,
  /// 48 by 32 below 136, and 64 by 48 from there.
  static EdgeInsetsDirectional contentPaddingForHeight(
    double buttonHeight, {
    bool hasStartIcon = false,
    bool hasEndIcon = false,
  }) {
    if (buttonHeight < _smallHeight) {
      return const EdgeInsetsDirectional.fromSTEB(12, 6, 12, 6);
    }
    if (buttonHeight < _mediumHeight) {
      // ButtonSmallTokens.LeadingSpace and TrailingSpace, 10dp vertically
      // (8dp, and 12dp beside an icon, only under a precision pointer).
      return const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 10);
    }
    if (buttonHeight < _largeHeight) {
      return const EdgeInsetsDirectional.fromSTEB(24, 16, 24, 16);
    }
    if (buttonHeight < _extraLargeHeight) {
      return const EdgeInsetsDirectional.fromSTEB(48, 32, 48, 32);
    }
    return const EdgeInsetsDirectional.fromSTEB(64, 48, 64, 48);
  }

  /// The recommended shapes for [buttonSize]: fully round, a smaller
  /// radius while pressed, a squarer one when checked.
  static M3EToggleButtonShapes shapesFor(M3EToggleButtonSize buttonSize) =>
      shapesForHeight(buttonSize.height);

  /// The recommended shapes for a toggle button [buttonHeight] high, from
  /// the standard size nearest to it: round when unchecked; pressed and
  /// checked 8 and 12 for extra small and small, 12 and 16 for medium, 16
  /// and 28 for large and extra large.
  static M3EToggleButtonShapes shapesForHeight(double buttonHeight) {
    final OutlinedBorder pressed;
    final OutlinedBorder checked;
    if (buttonHeight <= (_extraSmallHeight + _smallHeight) / 2) {
      // ButtonXSmallTokens.PressedContainerShape and ContainerShapeSquare.
      pressed = const M3ERoundedCornerShape.all(_cornerSmall);
      checked = const M3ERoundedCornerShape.all(_cornerMedium);
    } else if (buttonHeight <= (_smallHeight + _mediumHeight) / 2) {
      pressed = pressedShape;
      checked = checkedShape;
    } else if (buttonHeight <= (_mediumHeight + _largeHeight) / 2) {
      pressed = const M3ERoundedCornerShape.all(_cornerMedium);
      checked = const M3ERoundedCornerShape.all(_cornerLarge);
    } else if (buttonHeight <= (_largeHeight + _extraLargeHeight) / 2) {
      pressed = const M3ERoundedCornerShape.all(_cornerLarge);
      checked = const M3ERoundedCornerShape.all(_cornerExtraLarge);
    } else {
      pressed = const M3ERoundedCornerShape.all(_cornerLarge);
      checked = const M3ERoundedCornerShape.all(_cornerExtraLarge);
    }
    return M3EToggleButtonShapes(
      shape: shape,
      pressedShape: pressed,
      checkedShape: checked,
    );
  }

  /// The colors of [M3EToggleButton] (`FilledButtonTokens`): a
  /// surfaceContainer container with onSurfaceVariant content, primary and
  /// onPrimary when checked, and onSurface at 10% with onSurfaceVariant at
  /// 38% when disabled. The given colors replace the defaults.
  static M3EToggleButtonColors colors(
    BuildContext context, {
    Color? containerColor,
    Color? contentColor,
    Color? disabledContainerColor,
    Color? disabledContentColor,
    Color? checkedContainerColor,
    Color? checkedContentColor,
  }) {
    final cs = Theme.of(context).colorScheme;
    return M3EToggleButtonColors(
      containerColor: containerColor ?? cs.surfaceContainer,
      contentColor: contentColor ?? cs.onSurfaceVariant,
      disabledContainerColor:
          disabledContainerColor ??
          cs.onSurface.withValues(alpha: _disabledContainerOpacity),
      disabledContentColor:
          disabledContentColor ??
          cs.onSurfaceVariant.withValues(alpha: _disabledLabelTextOpacity),
      checkedContainerColor: checkedContainerColor ?? cs.primary,
      checkedContentColor: checkedContentColor ?? cs.onPrimary,
    );
  }

  /// The elevation of [M3EToggleButton] (`FilledButtonTokens`): none,
  /// except 1 while hovered.
  static M3EToggleButtonElevation elevation({
    double defaultElevation = 0,
    double pressedElevation = 0,
    double focusedElevation = 0,
    double hoveredElevation = 1,
    double disabledElevation = 0,
  }) => M3EToggleButtonElevation(
    defaultElevation: defaultElevation,
    pressedElevation: pressedElevation,
    focusedElevation: focusedElevation,
    hoveredElevation: hoveredElevation,
    disabledElevation: disabledElevation,
  );
}

/// Default colors and elevation of [M3EElevatedToggleButton]: Compose's
/// `ElevatedToggleButtonDefaults`. Its size, padding and shapes are
/// [M3EToggleButtonDefaults]'.
abstract final class M3EElevatedToggleButtonDefaults {
  /// The colors of [M3EElevatedToggleButton] (`ElevatedButtonTokens`): a
  /// surfaceContainerLow container with primary content, primary and
  /// onPrimary when checked, and onSurface at 10% with onSurfaceVariant at
  /// 38% when disabled.
  static M3EToggleButtonColors colors(
    BuildContext context, {
    Color? containerColor,
    Color? contentColor,
    Color? disabledContainerColor,
    Color? disabledContentColor,
    Color? checkedContainerColor,
    Color? checkedContentColor,
  }) {
    final cs = Theme.of(context).colorScheme;
    return M3EToggleButtonColors(
      containerColor: containerColor ?? cs.surfaceContainerLow,
      contentColor: contentColor ?? cs.primary,
      disabledContainerColor:
          disabledContainerColor ??
          cs.onSurface.withValues(alpha: _disabledContainerOpacity),
      disabledContentColor:
          disabledContentColor ??
          cs.onSurfaceVariant.withValues(alpha: _disabledLabelTextOpacity),
      checkedContainerColor: checkedContainerColor ?? cs.primary,
      checkedContentColor: checkedContentColor ?? cs.onPrimary,
    );
  }

  /// The elevation of [M3EElevatedToggleButton] (`ElevatedButtonTokens`):
  /// 1, 3 while hovered, none when disabled.
  static M3EToggleButtonElevation elevation({
    double defaultElevation = 1,
    double pressedElevation = 1,
    double focusedElevation = 1,
    double hoveredElevation = 3,
    double disabledElevation = 0,
  }) => M3EToggleButtonElevation(
    defaultElevation: defaultElevation,
    pressedElevation: pressedElevation,
    focusedElevation: focusedElevation,
    hoveredElevation: hoveredElevation,
    disabledElevation: disabledElevation,
  );
}

/// Default colors and elevation of [M3EFilledTonalToggleButton]: Compose's
/// `FilledTonalToggleButtonDefaults`. Its size, padding and shapes are
/// [M3EToggleButtonDefaults]'.
abstract final class M3EFilledTonalToggleButtonDefaults {
  /// The colors of [M3EFilledTonalToggleButton] (`TonalButtonTokens`): a
  /// secondaryContainer container with onSecondaryContainer content,
  /// secondary and onSecondary when checked, and onSurface at 10% with
  /// onSurfaceVariant at 38% when disabled.
  static M3EToggleButtonColors colors(
    BuildContext context, {
    Color? containerColor,
    Color? contentColor,
    Color? disabledContainerColor,
    Color? disabledContentColor,
    Color? checkedContainerColor,
    Color? checkedContentColor,
  }) {
    final cs = Theme.of(context).colorScheme;
    return M3EToggleButtonColors(
      containerColor: containerColor ?? cs.secondaryContainer,
      contentColor: contentColor ?? cs.onSecondaryContainer,
      disabledContainerColor:
          disabledContainerColor ??
          cs.onSurface.withValues(alpha: _disabledContainerOpacity),
      disabledContentColor:
          disabledContentColor ??
          cs.onSurfaceVariant.withValues(alpha: _disabledLabelTextOpacity),
      checkedContainerColor: checkedContainerColor ?? cs.secondary,
      checkedContentColor: checkedContentColor ?? cs.onSecondary,
    );
  }

  /// The elevation of [M3EFilledTonalToggleButton]
  /// (`FilledTonalButtonTokens`): none, except 1 while hovered.
  static M3EToggleButtonElevation elevation({
    double defaultElevation = 0,
    double pressedElevation = 0,
    double focusedElevation = 0,
    double hoveredElevation = 1,
    double disabledElevation = 0,
  }) => M3EToggleButtonElevation(
    defaultElevation: defaultElevation,
    pressedElevation: pressedElevation,
    focusedElevation: focusedElevation,
    hoveredElevation: hoveredElevation,
    disabledElevation: disabledElevation,
  );
}

/// Default colors and border of [M3EOutlinedToggleButton]: Compose's
/// `OutlinedToggleButtonDefaults`. Its size, padding and shapes are
/// [M3EToggleButtonDefaults]'; it has no elevation.
abstract final class M3EOutlinedToggleButtonDefaults {
  /// The colors of [M3EOutlinedToggleButton] (`OutlinedButtonTokens`): no
  /// container and onSurfaceVariant content, inverseSurface and
  /// onInverseSurface when checked, and outlineVariant at 10% with
  /// onSurfaceVariant at 38% when disabled.
  static M3EToggleButtonColors colors(
    BuildContext context, {
    Color? containerColor,
    Color? contentColor,
    Color? disabledContainerColor,
    Color? disabledContentColor,
    Color? checkedContainerColor,
    Color? checkedContentColor,
  }) {
    final cs = Theme.of(context).colorScheme;
    return M3EToggleButtonColors(
      containerColor: containerColor ?? Colors.transparent,
      contentColor: contentColor ?? cs.onSurfaceVariant,
      disabledContainerColor:
          disabledContainerColor ??
          cs.outlineVariant.withValues(alpha: _disabledContainerOpacity),
      disabledContentColor:
          disabledContentColor ??
          cs.onSurfaceVariant.withValues(alpha: _disabledLabelTextOpacity),
      checkedContainerColor: checkedContainerColor ?? cs.inverseSurface,
      checkedContentColor: checkedContentColor ?? cs.onInverseSurface,
    );
  }

  /// The border of [M3EOutlinedToggleButton]: none when [checked];
  /// otherwise 1dp of outlineVariant, at 10% when not [enabled]
  /// (`ButtonDefaults.outlinedButtonBorder`).
  static BorderSide? border(
    BuildContext context, {
    required bool enabled,
    required bool checked,
  }) {
    if (checked) return null;
    final outline = Theme.of(context).colorScheme.outlineVariant;
    return BorderSide(
      color: enabled
          ? outline
          : outline.withValues(alpha: _disabledContainerOpacity),
    );
  }
}

enum _ToggleButtonVariant { filled, elevated, filledTonal, outlined }

/// Material 3 Expressive toggle button: a button that switches between a
/// tonal look and a primary one with its [value], and morphs its shape as it
/// is pressed and checked. Port of Compose's `ToggleButton`.
///
/// It is a filled toggle button: a surfaceContainer pill that turns into a
/// primary rounded rectangle when checked, and squeezes its corners while
/// pressed, morphing between its [shapes] on the expressive fast spatial
/// spring. [M3EElevatedToggleButton], [M3EFilledTonalToggleButton] and
/// [M3EOutlinedToggleButton] are its other looks.
///
/// [size] sets its height and, by default, its padding, shapes, icon size,
/// icon spacing and text style. [icon] goes before [child], the label.
///
/// It reserves the theme's minimum touch target (48 by 48 on Android and
/// iOS) around its container, as Compose's `Surface` does, and is a
/// checkbox to accessibility services, as Compose's `Role.Checkbox`; set
/// [inMutuallyExclusiveGroup] for a radio button, as in a single-select
/// connected button group.
class M3EToggleButton extends StatefulWidget {
  /// Creates a filled toggle button.
  const M3EToggleButton({
    super.key,
    required this.value,
    required this.onChanged,
    this.size = M3EToggleButtonDefaults.size,
    this.icon,
    this.shapes,
    this.colors,
    this.elevation,
    this.border,
    this.contentPadding,
    this.inMutuallyExclusiveGroup = false,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    required this.child,
  }) : _variant = _ToggleButtonVariant.filled;

  const M3EToggleButton._variant(
    this._variant, {
    super.key,
    required this.value,
    required this.onChanged,
    this.size = M3EToggleButtonDefaults.size,
    this.icon,
    this.shapes,
    this.colors,
    this.elevation,
    this.border,
    this.contentPadding,
    this.inMutuallyExclusiveGroup = false,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    required this.child,
  });

  final _ToggleButtonVariant _variant;

  /// Whether the button is checked (Compose's `checked`).
  final bool value;

  /// Called with the new value, `!value`, when the button is tapped
  /// (Compose's `onCheckedChange`). When null the button is disabled: it
  /// ignores input, takes its disabled colors and is reported as disabled
  /// to accessibility services.
  final ValueChanged<bool>? onChanged;

  /// The button's size, which sets its minimum height and the defaults of
  /// its padding, shapes, icon size, icon spacing and text style (Compose's
  /// `buttonSize`).
  final M3EToggleButtonSize size;

  /// An optional icon before [child], typically an [Icon]. It is sized for
  /// [size] (20 for a small button) and takes the content color.
  final Widget? icon;

  /// The shapes the button morphs between. Defaults to
  /// [M3EToggleButtonDefaults.shapesFor] for [size].
  final M3EToggleButtonShapes? shapes;

  /// The button's colors. Defaults to the variant's `colors`, such as
  /// [M3EToggleButtonDefaults.colors].
  final M3EToggleButtonColors? colors;

  /// The shadow elevation in each state. Defaults to the variant's
  /// `elevation` ([M3EToggleButtonElevation.none] for the outlined one);
  /// pass [M3EToggleButtonElevation.none] for no shadow (Compose's
  /// `elevation = null`).
  final M3EToggleButtonElevation? elevation;

  /// The border drawn inside the container. Changes of its width spring on
  /// the expressive fast spatial spring and of its color on the default
  /// effects spring. None by default, except for
  /// [M3EOutlinedToggleButton], whose default is
  /// [M3EOutlinedToggleButtonDefaults.border]; pass [BorderSide.none] for
  /// no border there.
  final BorderSide? border;

  /// The space between the container and the content. Defaults to
  /// [M3EToggleButtonDefaults.contentPaddingFor] for [size].
  final EdgeInsetsGeometry? contentPadding;

  /// Whether the button is one of a group of which only one is checked, as
  /// in a single-select connected button group: accessibility services then
  /// report it as a radio button rather than a checkbox. Compose's sample
  /// sets `Role.RadioButton` with a semantics modifier for this.
  final bool inMutuallyExclusiveGroup;

  /// An optional focus node for the button.
  final FocusNode? focusNode;

  /// Whether the button takes focus when first built.
  final bool autofocus;

  /// An optional controller of the button's [WidgetState]s, which the
  /// button updates with pressed, hovered and focused: the counterpart of
  /// Compose's `interactionSource`. A button group listens to it to grow
  /// the pressed button.
  final WidgetStatesController? statesController;

  /// The button's label, typically a [Text]. A label that does not fit is
  /// drawn past its space rather than wrapped, as Compose draws a single
  /// line that overflows.
  final Widget child;

  @override
  State<M3EToggleButton> createState() => _M3EToggleButtonState();
}

/// Material 3 Expressive elevated toggle button: an [M3EToggleButton] with a
/// shadow, a surfaceContainerLow container and primary content. Port of
/// Compose's `ElevatedToggleButton`.
///
/// Elevated toggle buttons are high-emphasis toggle buttons. Use them only
/// when the button needs visual separation from a patterned container.
class M3EElevatedToggleButton extends M3EToggleButton {
  /// Creates an elevated toggle button. Its colors and elevation default to
  /// [M3EElevatedToggleButtonDefaults].
  const M3EElevatedToggleButton({
    super.key,
    required super.value,
    required super.onChanged,
    super.size,
    super.icon,
    super.shapes,
    super.colors,
    super.elevation,
    super.border,
    super.contentPadding,
    super.inMutuallyExclusiveGroup,
    super.focusNode,
    super.autofocus,
    super.statesController,
    required super.child,
  }) : super._variant(_ToggleButtonVariant.elevated);
}

/// Material 3 Expressive filled tonal toggle button: an [M3EToggleButton] in
/// the secondary colors. Port of Compose's `FilledTonalToggleButton`.
///
/// Tonal toggle buttons are medium-emphasis buttons, between the filled
/// [M3EToggleButton] and [M3EOutlinedToggleButton].
class M3EFilledTonalToggleButton extends M3EToggleButton {
  /// Creates a filled tonal toggle button. Its colors and elevation default
  /// to [M3EFilledTonalToggleButtonDefaults].
  const M3EFilledTonalToggleButton({
    super.key,
    required super.value,
    required super.onChanged,
    super.size,
    super.icon,
    super.shapes,
    super.colors,
    super.elevation,
    super.border,
    super.contentPadding,
    super.inMutuallyExclusiveGroup,
    super.focusNode,
    super.autofocus,
    super.statesController,
    required super.child,
  }) : super._variant(_ToggleButtonVariant.filledTonal);
}

/// Material 3 Expressive outlined toggle button: an [M3EToggleButton] with
/// an outline and no container, which turns inverseSurface when checked.
/// Port of Compose's `OutlinedToggleButton`.
///
/// Outlined toggle buttons are medium-emphasis buttons for important but
/// not primary actions.
class M3EOutlinedToggleButton extends M3EToggleButton {
  /// Creates an outlined toggle button. Its colors and border default to
  /// [M3EOutlinedToggleButtonDefaults]; it has no elevation by default.
  const M3EOutlinedToggleButton({
    super.key,
    required super.value,
    required super.onChanged,
    super.size,
    super.icon,
    super.shapes,
    super.colors,
    super.elevation,
    super.border,
    super.contentPadding,
    super.inMutuallyExclusiveGroup,
    super.focusNode,
    super.autofocus,
    super.statesController,
    required super.child,
  }) : super._variant(_ToggleButtonVariant.outlined);
}

/// Compose's `AnimatedShapeState`: morphs from [start] to [target] as
/// [progress] goes from 0 to 1.
class _ShapeMorph {
  _ShapeMorph(TickerProvider vsync, M3ERoundedCornerShape initial)
    : start = initial,
      target = initial,
      progress = AnimationController.unbounded(vsync: vsync, value: 1);

  M3ERoundedCornerShape start;
  M3ERoundedCornerShape target;
  final AnimationController progress;

  M3ERoundedCornerShape get value =>
      M3ERoundedCornerShape.lerpShapes(start, target, progress.value);

  void snapTo(M3ERoundedCornerShape shape) {
    progress.stop();
    start = shape;
    target = shape;
    progress.value = 1;
  }

  void animateTo(M3ERoundedCornerShape newTarget) {
    if (newTarget == target) return;
    final p = progress.value;
    final v = progress.velocity;
    if (newTarget == start) {
      // The interaction reversed before the morph finished: run back from
      // where it is with the velocity reversed, as upstream does.
      start = target;
      target = newTarget;
      _animateSpring(
        progress,
        1,
        _fastSpatialSpring,
        from: 1 - p,
        velocity: -v,
      );
    } else {
      // A new target: freeze the shape on screen and morph from it.
      if (p == 1) {
        start = target;
      } else if (p != 0) {
        start = M3ERoundedCornerShape.lerpShapes(start, target, p);
      }
      target = newTarget;
      _animateSpring(progress, 1, _fastSpatialSpring, from: 0, velocity: 0);
    }
  }

  void dispose() => progress.dispose();
}

class _M3EToggleButtonState extends State<M3EToggleButton>
    with TickerProviderStateMixin {
  WidgetStatesController? _internalStatesController;

  /// The hover, focus and press interactions under way, oldest first, as
  /// Compose's elevation collects them from the interaction source.
  final List<WidgetState> _interactions = <WidgetState>[];
  bool _pressed = false;

  late final _ShapeMorph _morph;

  /// The morph's shapes for (unchecked, pressed, checked), or null when one
  /// of them is not corner-based and the button switches shapes instead.
  (M3ERoundedCornerShape, M3ERoundedCornerShape, M3ERoundedCornerShape)?
  _morphShapes;

  late final AnimationController _elevation;
  double? _elevationTarget;

  late final AnimationController _borderWidth;
  double _borderWidthTarget = 0;
  late final AnimationController _borderColorProgress;
  Color _borderColorFrom = Colors.transparent;
  Color _borderColorTo = Colors.transparent;

  late final Listenable _animations;
  bool _initialized = false;

  WidgetStatesController get _states =>
      widget.statesController ?? _internalStatesController!;

  bool get _enabled => widget.onChanged != null;

  M3EToggleButtonShapes get _shapes =>
      widget.shapes ?? M3EToggleButtonDefaults.shapesFor(widget.size);

  @override
  void initState() {
    super.initState();
    if (widget.statesController == null) {
      _internalStatesController = WidgetStatesController();
    }
    _states.addListener(_handleStatesChanged);
    _morph = _ShapeMorph(this, M3ERoundedCornerShape.full);
    _elevation = AnimationController.unbounded(vsync: this);
    _borderWidth = AnimationController.unbounded(vsync: this);
    _borderColorProgress = AnimationController.unbounded(vsync: this, value: 1);
    _animations = Listenable.merge([
      _morph.progress,
      _elevation,
      _borderWidth,
      _borderColorProgress,
    ]);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync(animate: _initialized);
    _initialized = true;
  }

  @override
  void didUpdateWidget(covariant M3EToggleButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.statesController != oldWidget.statesController) {
      (oldWidget.statesController ?? _internalStatesController)!.removeListener(
        _handleStatesChanged,
      );
      if (widget.statesController == null) {
        _internalStatesController ??= WidgetStatesController();
      } else {
        _internalStatesController?.dispose();
        _internalStatesController = null;
      }
      _states.addListener(_handleStatesChanged);
      _readInteractions();
    }
    _sync(animate: true);
  }

  @override
  void dispose() {
    _states.removeListener(_handleStatesChanged);
    _internalStatesController?.dispose();
    _morph.dispose();
    _elevation.dispose();
    _borderWidth.dispose();
    _borderColorProgress.dispose();
    super.dispose();
  }

  void _handleStatesChanged() {
    // The ink well updates the states while it is built (when the button is
    // disabled mid-press, say); animating then would rebuild an ancestor of
    // the ink well during the build, so that waits for the frame's end.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) _applyStates();
      });
      return;
    }
    _applyStates();
  }

  void _applyStates() {
    final pressedBefore = _pressed;
    _readInteractions();
    if (_pressed != pressedBefore) {
      _syncShape(animate: true);
      // Shapes that do not morph switch with a rebuild.
      if (_morphShapes == null) setState(() {});
    }
    _syncElevation(animate: true);
  }

  void _readInteractions() {
    final states = _states.value;
    for (final state in const [
      WidgetState.hovered,
      WidgetState.focused,
      WidgetState.pressed,
    ]) {
      final active = states.contains(state);
      final tracked = _interactions.contains(state);
      if (active && !tracked) {
        _interactions.add(state);
      } else if (!active && tracked) {
        _interactions.remove(state);
      }
    }
    _pressed = states.contains(WidgetState.pressed);
  }

  void _sync({required bool animate}) {
    _syncShape(animate: animate);
    _syncElevation(animate: animate);
    _syncBorder(animate: animate);
  }

  bool get _reducedMotion => m3eReducedMotionOf(context);

  // ToggleButton.kt's shapeByInteraction.
  void _syncShape({required bool animate}) {
    final shapes = _shapes;
    final textDirection = Directionality.of(context);
    final shape = cornerShapeOf(shapes.shape, textDirection);
    final pressed = cornerShapeOf(shapes.pressedShape, textDirection);
    final checked = cornerShapeOf(shapes.checkedShape, textDirection);
    if (shape == null || pressed == null || checked == null) {
      _morphShapes = null;
      return;
    }
    final target = _pressed
        ? pressed
        : widget.value
        ? checked
        : shape;
    final morphShapes = (shape, pressed, checked);
    if (morphShapes != _morphShapes) {
      // Upstream keys the morph on the shapes: new shapes start over at
      // their current one.
      _morphShapes = morphShapes;
      _morph.snapTo(target);
    } else if (!animate || _reducedMotion) {
      _morph.snapTo(target);
    } else {
      _morph.animateTo(target);
    }
  }

  M3EToggleButtonElevation get _elevationSpec {
    final elevation = widget.elevation;
    if (elevation != null) return elevation;
    return switch (widget._variant) {
      _ToggleButtonVariant.filled => M3EToggleButtonDefaults.elevation(),
      _ToggleButtonVariant.elevated =>
        M3EElevatedToggleButtonDefaults.elevation(),
      _ToggleButtonVariant.filledTonal =>
        M3EFilledTonalToggleButtonDefaults.elevation(),
      _ToggleButtonVariant.outlined => M3EToggleButtonElevation.none,
    };
  }

  // ToggleButtonElevation.animateElevation.
  void _syncElevation({required bool animate}) {
    final spec = _elevationSpec;
    final interaction = _interactions.isEmpty ? null : _interactions.last;
    final double target;
    if (!_enabled) {
      target = spec.disabledElevation;
    } else {
      target = switch (interaction) {
        WidgetState.pressed => spec.pressedElevation,
        WidgetState.hovered => spec.hoveredElevation,
        WidgetState.focused => spec.focusedElevation,
        _ => spec.defaultElevation,
      };
    }
    final previous = _elevationTarget;
    if (previous == target) return;
    _elevationTarget = target;
    if (previous == null || !animate || !_enabled || _reducedMotion) {
      // No transition into the first or a disabled state.
      _elevation.value = target;
      return;
    }
    // Upstream tells which interaction it leaves by the target it had.
    final WidgetState? from = previous == spec.pressedElevation
        ? WidgetState.pressed
        : previous == spec.hoveredElevation
        ? WidgetState.hovered
        : previous == spec.focusedElevation
        ? WidgetState.focused
        : null;
    if (interaction != null) {
      _elevation.animateTo(
        target,
        duration: _incomingElevationDuration,
        curve: Curves.fastOutSlowIn,
      );
    } else if (from != null) {
      _elevation.animateTo(
        target,
        duration: from == WidgetState.hovered
            ? _hoveredOutgoingElevationDuration
            : _outgoingElevationDuration,
        curve: _outgoingElevationCurve,
      );
    } else {
      _elevation.value = target;
    }
  }

  BorderSide? get _border {
    final border = widget.border;
    if (border != null || widget._variant != _ToggleButtonVariant.outlined) {
      return border;
    }
    return M3EOutlinedToggleButtonDefaults.border(
      context,
      enabled: _enabled,
      checked: widget.value,
    );
  }

  // ToggleButton.kt's animateBorderStrokeAsState.
  void _syncBorder({required bool animate}) {
    final border = _border;
    final hasBorder = border != null && border.style != BorderStyle.none;
    final width = hasBorder ? border.width : 0.0;
    final color = hasBorder ? border.color : Colors.transparent;
    if (!animate || _reducedMotion) {
      _borderWidthTarget = width;
      _borderWidth.value = width;
      _borderColorFrom = color;
      _borderColorTo = color;
      _borderColorProgress.value = 1;
      return;
    }
    if (width != _borderWidthTarget) {
      _borderWidthTarget = width;
      _animateSpring(
        _borderWidth,
        width,
        _fastSpatialSpring,
        visibilityThreshold: _dpVisibilityThreshold,
      );
    }
    if (color != _borderColorTo) {
      // Compose springs the color itself; this springs a progress from the
      // color on screen.
      _borderColorFrom = _borderColor;
      _borderColorTo = color;
      _animateSpring(
        _borderColorProgress,
        1,
        _defaultEffectsSpring,
        from: 0,
        velocity: 0,
      );
    }
  }

  Color get _borderColor {
    final t = _borderColorProgress.value;
    if (t >= 1) return _borderColorTo;
    if (t <= 0) return _borderColorFrom;
    return M3EColorTween.lerpOklab(_borderColorFrom, _borderColorTo, t);
  }

  OutlinedBorder get _currentShape {
    if (_morphShapes != null) return _morph.value;
    final shapes = _shapes;
    if (_pressed) return shapes.pressedShape;
    return widget.value ? shapes.checkedShape : shapes.shape;
  }

  M3EToggleButtonColors _colors(BuildContext context) {
    final colors = widget.colors;
    if (colors != null) return colors;
    return switch (widget._variant) {
      _ToggleButtonVariant.filled => M3EToggleButtonDefaults.colors(context),
      _ToggleButtonVariant.elevated => M3EElevatedToggleButtonDefaults.colors(
        context,
      ),
      _ToggleButtonVariant.filledTonal =>
        M3EFilledTonalToggleButtonDefaults.colors(context),
      _ToggleButtonVariant.outlined => M3EOutlinedToggleButtonDefaults.colors(
        context,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final enabled = _enabled;
    final colors = _colors(context);
    final containerColor = colors.containerColorFor(
      enabled: enabled,
      checked: widget.value,
    );
    final contentColor = colors.contentColorFor(
      enabled: enabled,
      checked: widget.value,
    );
    final height = widget.size.height;
    final iconSize = _iconSizeFor(height);
    final icon = widget.icon;
    final padding =
        widget.contentPadding ??
        M3EToggleButtonDefaults.contentPaddingFor(
          widget.size,
          hasStartIcon: icon != null,
        );

    // Compose's Row(Modifier.defaultMinSize(minHeight).padding(padding),
    // Arrangement.Center, Alignment.CenterVertically).
    final content = ConstrainedBox(
      constraints: BoxConstraints(minHeight: height),
      child: Padding(
        padding: padding,
        // Content too wide for the button (squeezed by a button group, say)
        // shrinks from its end and is clipped, as upstream.
        child: M3EContentRow(
          children: [
            if (icon != null) ...[
              SizedBox.square(
                dimension: iconSize,
                child: IconTheme.merge(
                  data: IconThemeData(size: iconSize),
                  child: Center(child: icon),
                ),
              ),
              SizedBox(width: _iconSpacingFor(height)),
            ],
            widget.child,
          ],
        ),
      ),
    );

    final inkWell = InkWell(
      onTap: enabled ? () => widget.onChanged!(!widget.value) : null,
      statesController: _states,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      // Compose's ripple() in the content color, not the theme's splash.
      splashFactory: InkRipple.splashFactory,
      splashColor: contentColor.withValues(alpha: _pressedStateLayerOpacity),
      highlightColor: Colors.transparent,
      focusColor: contentColor.withValues(alpha: _focusStateLayerOpacity),
      hoverColor: contentColor.withValues(alpha: _hoverStateLayerOpacity),
      child: IconTheme.merge(
        data: IconThemeData(color: contentColor),
        child: DefaultTextStyle.merge(
          style: _textStyleFor(
            theme.textTheme,
            height,
          ).copyWith(color: contentColor),
          child: content,
        ),
      ),
    );

    // Compose's Surface(checked, onCheckedChange) with Role.Checkbox, inside
    // minimumInteractiveComponentSize.
    return Semantics(
      container: true,
      checked: widget.value,
      inMutuallyExclusiveGroup: widget.inMutuallyExclusiveGroup ? true : null,
      enabled: enabled,
      child: M3ETouchTarget(
        minSize: M3ETouchTarget.minSizeOf(context),
        child: AnimatedBuilder(
          animation: _animations,
          builder: (context, child) {
            final shape = _currentShape;
            final borderWidth = _borderWidth.value;
            return Material(
              color: containerColor,
              shape: borderWidth > 0
                  ? shape.copyWith(
                      side: BorderSide(color: _borderColor, width: borderWidth),
                    )
                  : shape,
              elevation: math.max(_elevation.value, 0),
              shadowColor: const Color(0xFF000000),
              surfaceTintColor: Colors.transparent,
              clipBehavior: Clip.antiAlias,
              // The button animates its shape and elevation itself.
              animationDuration: Duration.zero,
              child: child,
            );
          },
          child: inkWell,
        ),
      ),
    );
  }
}
