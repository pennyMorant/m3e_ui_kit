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
 * Modified for m3e_ui_kit: a Dart port of SplitButton.kt from
 * androidx.compose.material3 1.5.0 (SplitButtonLayout, SplitButtonDefaults
 * and SplitButtonShapes), with what it uses of Button.kt (ButtonColors,
 * ButtonElevation, and the ButtonDefaults colors, elevations, border, icon
 * sizes, icon spacings and text styles its variants and sizes take),
 * HorizontalCenterOptically.kt, internal/AnimatedShape.kt and
 * internal/Elevation.kt, and foundation's RoundedCornerShape as a private
 * border. The values of the SplitButton*Tokens.kt, Button*Tokens.kt,
 * FilledButtonTokens.kt, FilledTonalButtonTokens.kt, ElevatedButtonTokens.kt,
 * OutlinedButtonTokens.kt and StateTokens.kt tokens are inlined, with the
 * springs of MotionScheme.expressive(). The trailing icon's rotation is the
 * one SplitButtonSamples.kt draws. The widgets jump to their end state when
 * the platform asks for reduced motion.
 */

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../primitives/m3e_touch_target.dart';
import '../theme/m3e_motion.dart';
import 'm3e_corner_shape.dart';

// ---------------------------------------------------------------------------
// Tokens
// ---------------------------------------------------------------------------

// SplitButtonDefaults' private LeadingButtonMinWidth and TrailingButtonMinWidth.
const double _leadingButtonMinWidth = 48;
const double _trailingButtonMinWidth = _leadingButtonMinWidth;

// ButtonDefaults.ExtraSmallContainerHeight, MinHeight, MediumContainerHeight,
// LargeContainerHeight and ExtraLargeContainerHeight (Button*Tokens), which
// the ...For(buttonHeight) functions compare with. MinHeight is 36dp under
// Compose's precision-pointer sizing, which is off on Android and not ported.
const double _buttonExtraSmallHeight = 32;
const double _buttonSmallHeight = 40;
const double _buttonMediumHeight = 56;
const double _buttonLargeHeight = 96;
const double _buttonExtraLargeHeight = 136;

// ShapeTokens.CornerValue* as SplitButton*Tokens.Inner(Pressed)CornerCornerSize
// use them.
const double _cornerExtraSmall = 4;
const double _cornerSmall = 8;
const double _cornerMedium = 12;
const double _cornerLargeIncreased = 20;

// Filled, FilledTonal, Elevated and Outlined ButtonTokens.
const double _disabledContainerOpacity = 0.1;
const double _tonalDisabledContainerOpacity = 0.12;
const double _disabledLabelTextOpacity = 0.38;
// ButtonSmallTokens.OutlinedOutlineWidth.
const double _outlinedOutlineWidth = 1;

// ElevationTokens.Level0 to Level2.
const double _elevationLevel0 = 0;
const double _elevationLevel1 = 1;
const double _elevationLevel2 = 3;

// RippleDefaults.RippleAlpha (StateTokens), the state layers of Compose's
// ripple().
const double _pressedStateLayerOpacity = 0.1;
const double _focusStateLayerOpacity = 0.1;
const double _hoverStateLayerOpacity = 0.08;

/// SplitButtonDefaults' `TrailingButtonStateLayerAlpha`
/// (StateTokens.PressedStateLayerOpacity): the content color's share of the
/// layer a checked trailing button draws over itself.
const double _trailingButtonStateLayerAlpha = 0.1;

/// HorizontalCenterOptically.kt's `CenterOpticallyCoefficient`.
const double _centerOpticallyCoefficient = 0.11;

// MotionSchemeKeyTokens.DefaultEffects resolved by MotionScheme.expressive():
// the spring the buttons' corners morph on.
const SpringDescription _defaultEffectsSpring =
    Springs.expressiveDefaultEffects;

/// Compose's `spring()` as `animateFloatAsState` defaults to it
/// (`Spring.DampingRatioNoBouncy`, `Spring.StiffnessMedium`): the spring of
/// the samples' trailing icon rotation.
const SpringDescription _defaultFloatSpring = SpringDescription(
  mass: 1,
  stiffness: 1500,
  damping: 77.45966692414834, // 2 * sqrt(1500): a damping ratio of 1.
);

/// Compose's `Spring.DefaultDisplacementThreshold`, where Float springs end.
const double _defaultVisibilityThreshold = 0.01;

// internal/Elevation.kt: the tweens ButtonElevation animates on.
const Duration _elevationIncomingDuration = Duration(milliseconds: 120);
const Duration _elevationOutgoingDuration = Duration(milliseconds: 150);
const Duration _elevationHoveredOutgoingDuration = Duration(milliseconds: 120);
// FastOutSlowInEasing.
const Curve _elevationIncomingEasing = Cubic(0.4, 0.0, 0.2, 1.0);
const Curve _elevationOutgoingEasing = Cubic(0.40, 0.00, 0.60, 1.00);

/// Springs [controller] to [target] from its value with [velocity] (by
/// default its own), as a retargeted Compose `Animatable` does.
///
/// Compose ends a spring once it is within its visibility threshold of the
/// target and snaps it there. This ends once the displacement and the
/// velocity (scaled by the spring's natural frequency) are both within
/// [visibilityThreshold], and snaps.
void _animateSpring(
  AnimationController controller,
  double target,
  SpringDescription spring, {
  double visibilityThreshold = _defaultVisibilityThreshold,
  double? velocity,
}) {
  final omega = math.sqrt(spring.stiffness / spring.mass);
  controller.animateWith(
    SpringSimulation(
      spring,
      controller.value,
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

/// `ShapeDefaults.CornerFull`: 100% of the shorter side, which the outline
/// scales down to a half-round end.
const M3ECornerSize _cornerFull = M3ECornerSize.percent(100);

/// The corners of Compose's `CircleShape`, `RoundedCornerShape(50)`.
const M3ECornerSize _cornerHalf = M3ECornerSize.full;

/// HorizontalCenterOptically.kt and `rememberAnimatedShape`'s `offset`: how
/// far to move a trailing button's content towards its start so it looks
/// centered in [shape], before the padding clamps it. Shapes Compose could
/// not morph get none.
double _opticalOffset(
  OutlinedBorder shape,
  Size size,
  TextDirection textDirection,
) {
  final corners = cornerShapeOf(shape, textDirection);
  if (corners == null) return 0;
  double px(M3ECornerSize corner) =>
      clampDouble(corner.toPx(size), 0, size.height / 2);
  final start = (px(corners.topStart) + px(corners.bottomStart)) / 2;
  final end = (px(corners.topEnd) + px(corners.bottomEnd)) / 2;
  return _centerOpticallyCoefficient * (start - end);
}

// ---------------------------------------------------------------------------
// Colors, elevation and shapes
// ---------------------------------------------------------------------------

/// The container and content colors of a split button's button, enabled and
/// disabled: Compose's `ButtonColors`.
///
/// [M3ESplitButtonDefaults.buttonColors] and its siblings give each
/// variant's defaults; change some with [copyWith].
@immutable
class M3EButtonColors {
  /// Creates a set of button colors.
  const M3EButtonColors({
    required this.containerColor,
    required this.contentColor,
    required this.disabledContainerColor,
    required this.disabledContentColor,
  });

  /// The container color when enabled.
  final Color containerColor;

  /// The content (label and icon) color when enabled.
  final Color contentColor;

  /// The container color when disabled.
  final Color disabledContainerColor;

  /// The content color when disabled.
  final Color disabledContentColor;

  /// The container color for the [enabled] state.
  Color containerColorFor({required bool enabled}) =>
      enabled ? containerColor : disabledContainerColor;

  /// The content color for the [enabled] state.
  Color contentColorFor({required bool enabled}) =>
      enabled ? contentColor : disabledContentColor;

  /// A copy of these colors with the given ones replaced.
  M3EButtonColors copyWith({
    Color? containerColor,
    Color? contentColor,
    Color? disabledContainerColor,
    Color? disabledContentColor,
  }) => M3EButtonColors(
    containerColor: containerColor ?? this.containerColor,
    contentColor: contentColor ?? this.contentColor,
    disabledContainerColor:
        disabledContainerColor ?? this.disabledContainerColor,
    disabledContentColor: disabledContentColor ?? this.disabledContentColor,
  );

  @override
  bool operator ==(Object other) =>
      other is M3EButtonColors &&
      other.containerColor == containerColor &&
      other.contentColor == contentColor &&
      other.disabledContainerColor == disabledContainerColor &&
      other.disabledContentColor == disabledContentColor;

  @override
  int get hashCode => Object.hash(
    containerColor,
    contentColor,
    disabledContainerColor,
    disabledContentColor,
  );
}

/// The shadow elevations of a split button's button in its states:
/// Compose's `ButtonElevation`.
///
/// The button animates its shadow to the elevation of its latest
/// interaction (press, hover or focus) on Compose's elevation tweens, and
/// snaps to [disabledElevation].
@immutable
class M3EButtonElevation {
  /// Creates a set of button elevations, in logical pixels.
  const M3EButtonElevation({
    required this.defaultElevation,
    required this.pressedElevation,
    required this.focusedElevation,
    required this.hoveredElevation,
    required this.disabledElevation,
  });

  /// The elevation when enabled, with no other interaction.
  final double defaultElevation;

  /// The elevation when enabled and pressed.
  final double pressedElevation;

  /// The elevation when enabled and focused.
  final double focusedElevation;

  /// The elevation when enabled and hovered.
  final double hoveredElevation;

  /// The elevation when disabled.
  final double disabledElevation;

  @override
  bool operator ==(Object other) =>
      other is M3EButtonElevation &&
      other.defaultElevation == defaultElevation &&
      other.pressedElevation == pressedElevation &&
      other.focusedElevation == focusedElevation &&
      other.hoveredElevation == hoveredElevation &&
      other.disabledElevation == disabledElevation;

  @override
  int get hashCode => Object.hash(
    defaultElevation,
    pressedElevation,
    focusedElevation,
    hoveredElevation,
    disabledElevation,
  );
}

/// The shapes a split button's button morphs between: Compose's
/// `SplitButtonShapes`.
///
/// The button takes [pressedShape] while pressed and, for a checked
/// trailing button, [checkedShape]; either falls back to [shape] when null.
/// It morphs its corners between them on the expressive default-effects
/// spring when every shape given is one Compose could morph (a
/// [StadiumBorder], a [RoundedRectangleBorder] with circular corners, or
/// one of the [M3ESplitButtonDefaults] shapes, whose outer corners are
/// fully round at any height); otherwise it switches at once, as upstream
/// does for shapes that are not corner based.
@immutable
class M3ESplitButtonShapes {
  /// Creates a set of shapes.
  const M3ESplitButtonShapes({
    required this.shape,
    this.pressedShape,
    this.checkedShape,
  });

  /// The shape at rest.
  final OutlinedBorder shape;

  /// The shape while pressed, or null for [shape].
  final OutlinedBorder? pressedShape;

  /// The shape while checked, or null for [shape].
  final OutlinedBorder? checkedShape;

  /// A copy of these shapes with the given ones replaced.
  M3ESplitButtonShapes copyWith({
    OutlinedBorder? shape,
    OutlinedBorder? pressedShape,
    OutlinedBorder? checkedShape,
  }) => M3ESplitButtonShapes(
    shape: shape ?? this.shape,
    pressedShape: pressedShape ?? this.pressedShape,
    checkedShape: checkedShape ?? this.checkedShape,
  );

  /// Compose's `hasRoundedCornerShapes`: whether the button can morph
  /// between these shapes.
  /// Which shapes morph does not depend on the reading direction.
  bool get _morphable =>
      _morphableShape(shape) &&
      (pressedShape == null || _morphableShape(pressedShape)) &&
      (checkedShape == null || _morphableShape(checkedShape));

  static bool _morphableShape(OutlinedBorder? shape) =>
      cornerShapeOf(shape, TextDirection.ltr) != null;

  @override
  bool operator ==(Object other) =>
      other is M3ESplitButtonShapes &&
      other.shape == shape &&
      other.pressedShape == pressedShape &&
      other.checkedShape == checkedShape;

  @override
  int get hashCode => Object.hash(shape, pressedShape, checkedShape);
}

// SplitButtonDefaults' leadingButtonShapesInternal and
// trailingButtonShapesInternal for each size.
M3ESplitButtonShapes _leadingShapes(double inner, double innerPressed) {
  M3ERoundedCornerShape shape(double end) => M3ERoundedCornerShape(
    topStart: _cornerFull,
    topEnd: M3ECornerSize.dp(end),
    bottomEnd: M3ECornerSize.dp(end),
    bottomStart: _cornerFull,
  );
  return M3ESplitButtonShapes(
    shape: shape(inner),
    pressedShape: shape(innerPressed),
  );
}

M3ESplitButtonShapes _trailingShapes(double inner, double innerPressed) {
  M3ERoundedCornerShape shape(double start) => M3ERoundedCornerShape(
    topStart: M3ECornerSize.dp(start),
    topEnd: _cornerFull,
    bottomEnd: _cornerFull,
    bottomStart: M3ECornerSize.dp(start),
  );
  return M3ESplitButtonShapes(
    shape: shape(inner),
    pressedShape: shape(innerPressed),
    checkedShape: const M3ERoundedCornerShape.all(_cornerHalf),
  );
}

final M3ESplitButtonShapes _leadingShapesExtraSmall = _leadingShapes(
  M3ESplitButtonDefaults.extraSmallInnerCornerSize,
  M3ESplitButtonDefaults.extraSmallInnerCornerSizePressed,
);
final M3ESplitButtonShapes _leadingShapesSmall = _leadingShapes(
  M3ESplitButtonDefaults.smallInnerCornerSize,
  M3ESplitButtonDefaults.smallInnerCornerSizePressed,
);
final M3ESplitButtonShapes _leadingShapesMedium = _leadingShapes(
  M3ESplitButtonDefaults.mediumInnerCornerSize,
  M3ESplitButtonDefaults.mediumInnerCornerSizePressed,
);
final M3ESplitButtonShapes _leadingShapesLarge = _leadingShapes(
  M3ESplitButtonDefaults.largeInnerCornerSize,
  M3ESplitButtonDefaults.largeInnerCornerSizePressed,
);
final M3ESplitButtonShapes _leadingShapesExtraLarge = _leadingShapes(
  M3ESplitButtonDefaults.extraLargeInnerCornerSize,
  M3ESplitButtonDefaults.extraLargeInnerCornerSizePressed,
);
final M3ESplitButtonShapes _trailingShapesExtraSmall = _trailingShapes(
  M3ESplitButtonDefaults.extraSmallInnerCornerSize,
  M3ESplitButtonDefaults.extraSmallInnerCornerSizePressed,
);
final M3ESplitButtonShapes _trailingShapesSmall = _trailingShapes(
  M3ESplitButtonDefaults.smallInnerCornerSize,
  M3ESplitButtonDefaults.smallInnerCornerSizePressed,
);
final M3ESplitButtonShapes _trailingShapesMedium = _trailingShapes(
  M3ESplitButtonDefaults.mediumInnerCornerSize,
  M3ESplitButtonDefaults.mediumInnerCornerSizePressed,
);
final M3ESplitButtonShapes _trailingShapesLarge = _trailingShapes(
  M3ESplitButtonDefaults.largeInnerCornerSize,
  M3ESplitButtonDefaults.largeInnerCornerSizePressed,
);
final M3ESplitButtonShapes _trailingShapesExtraLarge = _trailingShapes(
  M3ESplitButtonDefaults.extraLargeInnerCornerSize,
  M3ESplitButtonDefaults.extraLargeInnerCornerSizePressed,
);

// ---------------------------------------------------------------------------
// SplitButtonDefaults
// ---------------------------------------------------------------------------

/// The default values of [M3ESplitButtonLayout] and its buttons: Compose's
/// `SplitButtonDefaults`, with the `ButtonDefaults` colors, elevations,
/// border, icon spacings and text styles its variants and sizes use.
///
/// The buttons take the small (40dp) size's [M3ESplitButtonShapes] and
/// content padding by default, as upstream's do. For another size, give
/// both buttons that height with a [SizedBox] (Compose's `Modifier.height`)
/// and the shapes, padding, icon size and text style the `...For`
/// functions give for it.
abstract final class M3ESplitButtonDefaults {
  /// `LeadingIconSize` (`ButtonSmallTokens.IconSize`): 20dp.
  static const double leadingIconSize = 20;

  /// `TrailingIconSize` (`SplitButtonSmallTokens.TrailingIconSize`): 22dp.
  static const double trailingIconSize = 22;

  /// `Spacing` (`SplitButtonSmallTokens.BetweenSpace`): 2dp between the
  /// leading and trailing buttons.
  static const double spacing = 2;

  /// `ExtraSmallInnerCornerSize`: the 4dp inner corners (the leading
  /// button's end and the trailing button's start) of the extra small size.
  static const double extraSmallInnerCornerSize = _cornerExtraSmall;

  /// `SmallInnerCornerSize`: 4dp.
  static const double smallInnerCornerSize = _cornerExtraSmall;

  /// `MediumInnerCornerSize`: 4dp.
  static const double mediumInnerCornerSize = _cornerExtraSmall;

  /// `LargeInnerCornerSize`: 8dp.
  static const double largeInnerCornerSize = _cornerSmall;

  /// `ExtraLargeInnerCornerSize`: 12dp.
  static const double extraLargeInnerCornerSize = _cornerMedium;

  /// `ExtraSmallInnerCornerSizePressed`: the extra small size's inner
  /// corners while pressed, 8dp.
  static const double extraSmallInnerCornerSizePressed = _cornerSmall;

  /// `SmallInnerCornerSizePressed`: 12dp.
  static const double smallInnerCornerSizePressed = _cornerMedium;

  /// `MediumInnerCornerSizePressed`: 12dp.
  static const double mediumInnerCornerSizePressed = _cornerMedium;

  /// `LargeInnerCornerSizePressed`: 20dp.
  static const double largeInnerCornerSizePressed = _cornerLargeIncreased;

  /// `ExtraLargeInnerCornerSizePressed`: 20dp.
  static const double extraLargeInnerCornerSizePressed = _cornerLargeIncreased;

  /// `OuterCornerSize` (`ShapeDefaults.CornerFull`), as a percentage of the
  /// button's shorter side: the outer corners (the leading button's start
  /// and the trailing button's end) are fully round.
  static const double outerCornerSizePercent = 100;

  /// `ExtraSmallLeadingButtonContentPadding`: 12dp at the start, 10dp at the
  /// end.
  static const EdgeInsetsDirectional extraSmallLeadingButtonContentPadding =
      EdgeInsetsDirectional.only(start: 12, end: 10);

  /// `SmallLeadingButtonContentPadding`: 16dp at the start, 12dp at the end.
  static const EdgeInsetsDirectional smallLeadingButtonContentPadding =
      EdgeInsetsDirectional.only(start: 16, end: 12);

  /// `MediumLeadingButtonContentPadding`: 24dp at each side.
  static const EdgeInsetsDirectional mediumLeadingButtonContentPadding =
      EdgeInsetsDirectional.only(start: 24, end: 24);

  /// `LargeLeadingButtonContentPadding`: 48dp at each side.
  static const EdgeInsetsDirectional largeLeadingButtonContentPadding =
      EdgeInsetsDirectional.only(start: 48, end: 48);

  /// `ExtraLargeLeadingButtonContentPadding`: 64dp at each side.
  static const EdgeInsetsDirectional extraLargeLeadingButtonContentPadding =
      EdgeInsetsDirectional.only(start: 64, end: 64);

  /// `ExtraSmallTrailingButtonContentPadding`: 13dp at each side.
  static const EdgeInsetsDirectional extraSmallTrailingButtonContentPadding =
      EdgeInsetsDirectional.only(start: 13, end: 13);

  /// `SmallTrailingButtonContentPadding`: 13dp at each side.
  static const EdgeInsetsDirectional smallTrailingButtonContentPadding =
      EdgeInsetsDirectional.only(start: 13, end: 13);

  /// `MediumTrailingButtonContentPadding`: 15dp at each side.
  static const EdgeInsetsDirectional mediumTrailingButtonContentPadding =
      EdgeInsetsDirectional.only(start: 15, end: 15);

  /// `LargeTrailingButtonContentPadding`: 29dp at each side.
  static const EdgeInsetsDirectional largeTrailingButtonContentPadding =
      EdgeInsetsDirectional.only(start: 29, end: 29);

  /// `ExtraLargeTrailingButtonContentPadding`: 43dp at each side.
  static const EdgeInsetsDirectional extraLargeTrailingButtonContentPadding =
      EdgeInsetsDirectional.only(start: 43, end: 43);

  /// `ExtraSmallTrailingButtonIconSize`: 22dp.
  static const double extraSmallTrailingButtonIconSize = 22;

  /// `SmallTrailingButtonIconSize`: 22dp.
  static const double smallTrailingButtonIconSize = 22;

  /// `MediumTrailingButtonIconSize`: 26dp.
  static const double mediumTrailingButtonIconSize = 26;

  /// `LargeTrailingButtonIconSize`: 38dp.
  static const double largeTrailingButtonIconSize = 38;

  /// `ExtraLargeTrailingButtonIconSize`: 50dp.
  static const double extraLargeTrailingButtonIconSize = 50;

  /// `ExtraSmallContainerHeight`: 32dp.
  static const double extraSmallContainerHeight = 32;

  /// `SmallContainerHeight`: 40dp, the buttons' minimum height.
  static const double smallContainerHeight = 40;

  /// `MediumContainerHeight`: 56dp.
  static const double mediumContainerHeight = 56;

  /// `LargeContainerHeight`: 96dp.
  static const double largeContainerHeight = 96;

  /// `ExtraLargeContainerHeight`: 136dp.
  static const double extraLargeContainerHeight = 136;

  /// `leadingButtonShapesFor`: the leading button's shapes for a button of
  /// [buttonHeight], the size whose height is nearest. Its start corners
  /// are fully round; its end corners are the size's inner corner size, and
  /// its inner pressed corner size while pressed.
  static M3ESplitButtonShapes leadingButtonShapesFor(double buttonHeight) {
    if (buttonHeight <= (_buttonExtraSmallHeight + _buttonSmallHeight) / 2) {
      return _leadingShapesExtraSmall;
    }
    if (buttonHeight <= (_buttonSmallHeight + _buttonMediumHeight) / 2) {
      return _leadingShapesSmall;
    }
    if (buttonHeight <= (_buttonMediumHeight + _buttonLargeHeight) / 2) {
      return _leadingShapesMedium;
    }
    if (buttonHeight <= (_buttonLargeHeight + _buttonExtraLargeHeight) / 2) {
      return _leadingShapesLarge;
    }
    return _leadingShapesExtraLarge;
  }

  /// `trailingButtonShapesFor`: the trailing button's shapes for a button
  /// of [buttonHeight], as [leadingButtonShapesFor] picks them, mirrored;
  /// checked, it is round (Compose's `CircleShape`).
  static M3ESplitButtonShapes trailingButtonShapesFor(double buttonHeight) {
    if (buttonHeight <= (_buttonExtraSmallHeight + _buttonSmallHeight) / 2) {
      return _trailingShapesExtraSmall;
    }
    if (buttonHeight <= (_buttonSmallHeight + _buttonMediumHeight) / 2) {
      return _trailingShapesSmall;
    }
    if (buttonHeight <= (_buttonMediumHeight + _buttonLargeHeight) / 2) {
      return _trailingShapesMedium;
    }
    if (buttonHeight <= (_buttonLargeHeight + _buttonExtraLargeHeight) / 2) {
      return _trailingShapesLarge;
    }
    return _trailingShapesExtraLarge;
  }

  /// `leadingButtonContentPaddingFor`: the leading button's content padding
  /// for a button of [buttonHeight], the largest size it reaches.
  static EdgeInsetsDirectional leadingButtonContentPaddingFor(
    double buttonHeight,
  ) {
    if (buttonHeight < smallContainerHeight) {
      return extraSmallLeadingButtonContentPadding;
    }
    if (buttonHeight < mediumContainerHeight) {
      return smallLeadingButtonContentPadding;
    }
    if (buttonHeight < largeContainerHeight) {
      return mediumLeadingButtonContentPadding;
    }
    if (buttonHeight < extraLargeContainerHeight) {
      return largeLeadingButtonContentPadding;
    }
    return extraLargeLeadingButtonContentPadding;
  }

  /// `trailingButtonContentPaddingFor`: the trailing button's content
  /// padding for a button of [buttonHeight], the largest size it reaches.
  static EdgeInsetsDirectional trailingButtonContentPaddingFor(
    double buttonHeight,
  ) {
    if (buttonHeight < smallContainerHeight) {
      return extraSmallTrailingButtonContentPadding;
    }
    if (buttonHeight < mediumContainerHeight) {
      return smallTrailingButtonContentPadding;
    }
    if (buttonHeight < largeContainerHeight) {
      return mediumTrailingButtonContentPadding;
    }
    if (buttonHeight < extraLargeContainerHeight) {
      return largeTrailingButtonContentPadding;
    }
    return extraLargeTrailingButtonContentPadding;
  }

  /// `leadingButtonIconSizeFor` (`ButtonDefaults.iconSizeFor`): the leading
  /// button's icon size for a button of [buttonHeight]: 20dp up to the
  /// small size, then 24dp, 32dp and 40dp.
  static double leadingButtonIconSizeFor(double buttonHeight) {
    if (buttonHeight < _buttonSmallHeight) return 20; // ButtonXSmallTokens
    if (buttonHeight < _buttonMediumHeight) return 20; // ButtonSmallTokens
    if (buttonHeight < _buttonLargeHeight) return 24; // ButtonMediumTokens
    if (buttonHeight < _buttonExtraLargeHeight) return 32; // ButtonLargeTokens
    return 40; // ButtonXLargeTokens.IconSize
  }

  /// `trailingButtonIconSizeFor`: the trailing button's icon size for a
  /// button of [buttonHeight]: 22dp up to the small size, then 26dp, 38dp
  /// and 50dp.
  static double trailingButtonIconSizeFor(double buttonHeight) {
    if (buttonHeight < _buttonSmallHeight) {
      return extraSmallTrailingButtonIconSize;
    }
    if (buttonHeight < _buttonMediumHeight) return smallTrailingButtonIconSize;
    if (buttonHeight < _buttonLargeHeight) return mediumTrailingButtonIconSize;
    if (buttonHeight < _buttonExtraLargeHeight) {
      return largeTrailingButtonIconSize;
    }
    return extraLargeTrailingButtonIconSize;
  }

  /// `ButtonDefaults.iconSpacingFor`, which upstream's sized samples put
  /// between the leading button's icon and label: 4dp below the small
  /// size, then 8dp, 8dp, 12dp and 16dp.
  static double iconSpacingFor(double buttonHeight) {
    if (buttonHeight < _buttonSmallHeight) return 4;
    if (buttonHeight < _buttonMediumHeight) return 8; // IconLabelSpace
    if (buttonHeight < _buttonLargeHeight) return 8;
    if (buttonHeight < _buttonExtraLargeHeight) return 12;
    return 16;
  }

  /// `ButtonDefaults.textStyleFor`: the label style for a button of
  /// [buttonHeight], from [textTheme]: `labelLarge` below the medium size,
  /// then `titleMedium`, `headlineSmall` and `headlineLarge`.
  ///
  /// Pass it as the buttons' `textStyle`, which keeps the content color.
  static TextStyle? textStyleFor(TextTheme textTheme, double buttonHeight) {
    if (buttonHeight < _buttonMediumHeight) return textTheme.labelLarge;
    if (buttonHeight < _buttonLargeHeight) return textTheme.titleMedium;
    if (buttonHeight < _buttonExtraLargeHeight) return textTheme.headlineSmall;
    return textTheme.headlineLarge;
  }

  /// `ButtonDefaults.buttonColors` (`FilledButtonTokens`), the filled
  /// buttons' colors: onPrimary on primary; disabled, onSurfaceVariant at
  /// 38% on onSurface at 10%.
  static M3EButtonColors buttonColors(ColorScheme scheme) => M3EButtonColors(
    containerColor: scheme.primary,
    contentColor: scheme.onPrimary,
    disabledContainerColor: scheme.onSurface.withValues(
      alpha: _disabledContainerOpacity,
    ),
    disabledContentColor: scheme.onSurfaceVariant.withValues(
      alpha: _disabledLabelTextOpacity,
    ),
  );

  /// `ButtonDefaults.filledTonalButtonColors` (`FilledTonalButtonTokens`),
  /// the tonal buttons' colors: onSecondaryContainer on secondaryContainer;
  /// disabled, onSurface at 38% on onSurface at 12%.
  static M3EButtonColors filledTonalButtonColors(ColorScheme scheme) =>
      M3EButtonColors(
        containerColor: scheme.secondaryContainer,
        contentColor: scheme.onSecondaryContainer,
        disabledContainerColor: scheme.onSurface.withValues(
          alpha: _tonalDisabledContainerOpacity,
        ),
        disabledContentColor: scheme.onSurface.withValues(
          alpha: _disabledLabelTextOpacity,
        ),
      );

  /// `ButtonDefaults.elevatedButtonColors` (`ElevatedButtonTokens`), the
  /// elevated buttons' colors: primary on surfaceContainerLow; disabled,
  /// onSurfaceVariant at 38% on onSurface at 10%.
  static M3EButtonColors elevatedButtonColors(ColorScheme scheme) =>
      M3EButtonColors(
        containerColor: scheme.surfaceContainerLow,
        contentColor: scheme.primary,
        disabledContainerColor: scheme.onSurface.withValues(
          alpha: _disabledContainerOpacity,
        ),
        disabledContentColor: scheme.onSurfaceVariant.withValues(
          alpha: _disabledLabelTextOpacity,
        ),
      );

  /// `ButtonDefaults.outlinedButtonColors` (`OutlinedButtonTokens`), the
  /// outlined buttons' colors: onSurfaceVariant on no container; disabled,
  /// onSurfaceVariant at 38%.
  static M3EButtonColors outlinedButtonColors(ColorScheme scheme) =>
      M3EButtonColors(
        containerColor: const Color(0x00000000),
        contentColor: scheme.onSurfaceVariant,
        disabledContainerColor: const Color(0x00000000),
        disabledContentColor: scheme.onSurfaceVariant.withValues(
          alpha: _disabledLabelTextOpacity,
        ),
      );

  /// `ButtonDefaults.buttonElevation` (`FilledButtonTokens`): no shadow,
  /// but 1dp while hovered.
  static M3EButtonElevation buttonElevation({
    double defaultElevation = _elevationLevel0,
    double pressedElevation = _elevationLevel0,
    double focusedElevation = _elevationLevel0,
    double hoveredElevation = _elevationLevel1,
    double disabledElevation = _elevationLevel0,
  }) => M3EButtonElevation(
    defaultElevation: defaultElevation,
    pressedElevation: pressedElevation,
    focusedElevation: focusedElevation,
    hoveredElevation: hoveredElevation,
    disabledElevation: disabledElevation,
  );

  /// `ButtonDefaults.filledTonalButtonElevation`
  /// (`FilledTonalButtonTokens`): no shadow, but 1dp while hovered.
  static M3EButtonElevation filledTonalButtonElevation({
    double defaultElevation = _elevationLevel0,
    double pressedElevation = _elevationLevel0,
    double focusedElevation = _elevationLevel0,
    double hoveredElevation = _elevationLevel1,
    double disabledElevation = 0,
  }) => M3EButtonElevation(
    defaultElevation: defaultElevation,
    pressedElevation: pressedElevation,
    focusedElevation: focusedElevation,
    hoveredElevation: hoveredElevation,
    disabledElevation: disabledElevation,
  );

  /// `ButtonDefaults.elevatedButtonElevation` (`ElevatedButtonTokens`): 1dp,
  /// 3dp while hovered, none when disabled.
  static M3EButtonElevation elevatedButtonElevation({
    double defaultElevation = _elevationLevel1,
    double pressedElevation = _elevationLevel1,
    double focusedElevation = _elevationLevel1,
    double hoveredElevation = _elevationLevel2,
    double disabledElevation = _elevationLevel0,
  }) => M3EButtonElevation(
    defaultElevation: defaultElevation,
    pressedElevation: pressedElevation,
    focusedElevation: focusedElevation,
    hoveredElevation: hoveredElevation,
    disabledElevation: disabledElevation,
  );

  /// `ButtonDefaults.outlinedButtonBorder`: 1dp of outlineVariant, at 10%
  /// when not [enabled].
  static BorderSide outlinedButtonBorder(
    ColorScheme scheme, {
    bool enabled = true,
  }) => BorderSide(
    width: _outlinedOutlineWidth,
    color: enabled
        ? scheme.outlineVariant
        : scheme.outlineVariant.withValues(alpha: _disabledContainerOpacity),
  );
}

// ---------------------------------------------------------------------------
// SplitButtonLayout
// ---------------------------------------------------------------------------

/// A Material 3 Expressive split button: a [leadingButton] for the primary
/// action and a [trailingButton] for a related one (often a menu), [spacing]
/// apart.
///
/// Port of Compose's `SplitButtonLayout`. Build the buttons from
/// [M3ESplitButtonLeadingButton] and [M3ESplitButtonTrailingButton] in the
/// same variant: filled (the default constructors) for the highest
/// emphasis, `.tonal` for medium, `.elevated` (tonal with a shadow) and
/// `.outlined` for alternatives to a filled one.
///
/// The trailing button is measured first and keeps its width; the leading
/// button takes what is left. Both take the taller one's height (the small
/// size, 40dp, unless one is made taller), and the layout reserves the
/// 48dp minimum touch target around them, as upstream's
/// `minimumInteractiveComponentSize` does; a touch in that margin goes to
/// the button above or below it. Right to left, the leading button is on
/// the right.
class M3ESplitButtonLayout extends StatelessWidget {
  /// Creates a split button of [leadingButton] and [trailingButton].
  const M3ESplitButtonLayout({
    super.key,
    required this.leadingButton,
    required this.trailingButton,
    this.spacing = M3ESplitButtonDefaults.spacing,
  });

  /// The primary action's button, typically an
  /// [M3ESplitButtonLeadingButton].
  final Widget leadingButton;

  /// The secondary action's button, typically an
  /// [M3ESplitButtonTrailingButton].
  final Widget trailingButton;

  /// The space between the buttons: [M3ESplitButtonDefaults.spacing] by
  /// default.
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final minSize = M3ETouchTarget.minSizeOf(context);
    return M3ETouchTarget(
      minSize: minSize,
      // Upstream turns the buttons' own minimum touch target off and
      // enforces it on the layout instead.
      child: _SplitButtonLayoutScope(
        minTouchTargetSize: minSize,
        child: _SplitButtonLayoutBody(
          spacing: spacing,
          textDirection: Directionality.of(context),
          children: [leadingButton, trailingButton],
        ),
      ),
    );
  }
}

/// Tells the buttons of an [M3ESplitButtonLayout] that the layout reserves
/// their touch target: Compose's `LocalMinimumInteractiveComponentSize`
/// provided as 0dp.
class _SplitButtonLayoutScope extends InheritedWidget {
  const _SplitButtonLayoutScope({
    required this.minTouchTargetSize,
    required super.child,
  });

  final Size minTouchTargetSize;

  static _SplitButtonLayoutScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SplitButtonLayoutScope>();

  @override
  bool updateShouldNotify(_SplitButtonLayoutScope oldWidget) =>
      minTouchTargetSize != oldWidget.minTouchTargetSize;
}

class _SplitButtonLayoutBody extends MultiChildRenderObjectWidget {
  const _SplitButtonLayoutBody({
    required this.spacing,
    required this.textDirection,
    required super.children,
  });

  final double spacing;
  final TextDirection textDirection;

  @override
  _RenderSplitButtonLayout createRenderObject(BuildContext context) =>
      _RenderSplitButtonLayout(spacing: spacing, textDirection: textDirection);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderSplitButtonLayout renderObject,
  ) {
    renderObject
      ..spacing = spacing
      ..textDirection = textDirection;
  }
}

class _SplitButtonParentData extends ContainerBoxParentData<RenderBox> {}

/// `SplitButtonLayout`'s measure policy.
class _RenderSplitButtonLayout extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _SplitButtonParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _SplitButtonParentData> {
  _RenderSplitButtonLayout({
    required this._spacing,
    required this._textDirection,
  });

  double get spacing => _spacing;
  double _spacing;
  set spacing(double value) {
    if (value == _spacing) return;
    _spacing = value;
    markNeedsLayout();
  }

  TextDirection get textDirection => _textDirection;
  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  RenderBox get _leading => firstChild!;
  RenderBox get _trailing => childAfter(firstChild!)!;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _SplitButtonParentData) {
      child.parentData = _SplitButtonParentData();
    }
  }

  /// `Int.subtractConstraintSafely`: an unbounded width stays unbounded,
  /// and the rest is never negative.
  static double _subtract(double max, double other) =>
      max.isInfinite ? max : math.max(0.0, max - other);

  ({Size leading, Size trailing, Size size}) _measure(
    BoxConstraints constraints,
    ChildLayouter layoutChild,
  ) {
    final leading = _leading;
    final trailing = _trailing;
    // 1. How wide the trailing button wants to be, to estimate the space
    // left for the leading one.
    final trailingIntrinsicWidth = trailing.getMaxIntrinsicWidth(
      constraints.maxHeight,
    );
    final availableLeadingWidth = _subtract(
      constraints.maxWidth,
      trailingIntrinsicWidth + spacing,
    );
    // 2. The height both buttons want at those widths.
    final leadingHeight = leading.getMaxIntrinsicHeight(availableLeadingWidth);
    final trailingHeight = trailing.getMaxIntrinsicHeight(
      trailingIntrinsicWidth,
    );
    final maxHeight = constraints.constrainHeight(
      math.max(leadingHeight, trailingHeight),
    );
    // 3. The trailing button first, which has priority for width, at that
    // height.
    final trailingSize = layoutChild(
      trailing,
      BoxConstraints(
        maxWidth: constraints.maxWidth,
        minHeight: maxHeight,
        maxHeight: maxHeight,
      ),
    );
    // 4. The leading button in the width left.
    final leadingSize = layoutChild(
      leading,
      BoxConstraints(
        maxWidth: _subtract(constraints.maxWidth, trailingSize.width + spacing),
        minHeight: maxHeight,
        maxHeight: maxHeight,
      ),
    );
    return (
      leading: leadingSize,
      trailing: trailingSize,
      size: Size(
        constraints.constrainWidth(
          leadingSize.width + trailingSize.width + spacing,
        ),
        constraints.constrainHeight(
          math.max(leadingSize.height, trailingSize.height),
        ),
      ),
    );
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _leading.getMinIntrinsicWidth(height) +
      spacing +
      _trailing.getMinIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _leading.getMaxIntrinsicWidth(height) +
      spacing +
      _trailing.getMaxIntrinsicWidth(height);

  ({double leading, double trailing}) _intrinsicWidths(double width) {
    final trailing = _trailing.getMaxIntrinsicWidth(double.infinity);
    return (leading: _subtract(width, trailing + spacing), trailing: trailing);
  }

  @override
  double computeMinIntrinsicHeight(double width) {
    final widths = _intrinsicWidths(width);
    return math.max(
      _leading.getMinIntrinsicHeight(widths.leading),
      _trailing.getMinIntrinsicHeight(widths.trailing),
    );
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    final widths = _intrinsicWidths(width);
    return math.max(
      _leading.getMaxIntrinsicHeight(widths.leading),
      _trailing.getMaxIntrinsicHeight(widths.trailing),
    );
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      _measure(constraints, ChildLayoutHelper.dryLayoutChild).size;

  @override
  void performLayout() {
    final measured = _measure(constraints, ChildLayoutHelper.layoutChild);
    size = measured.size;
    // placeRelative: mirrored right to left.
    void place(RenderBox child, double x) {
      final childSize = child.size;
      (child.parentData! as _SplitButtonParentData).offset = Offset(
        textDirection == TextDirection.rtl
            ? size.width - x - childSize.width
            : x,
        (size.height - childSize.height) / 2,
      );
    }

    place(_leading, 0);
    place(_trailing, measured.leading.width + spacing);
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

// ---------------------------------------------------------------------------
// LeadingButton and TrailingButton
// ---------------------------------------------------------------------------

/// The four looks of upstream's `LeadingButton`/`TrailingButton` functions.
enum _SplitButtonVariant { filled, tonal, elevated, outlined }

/// The leading button of an [M3ESplitButtonLayout], for the primary action:
/// Compose's `SplitButtonDefaults.LeadingButton` and its `Tonal`,
/// `Elevated` and `Outlined` variants.
///
/// Its start corners are fully round and its end corners small, growing
/// while pressed on the expressive default-effects spring ([shapes]). Its
/// content ([child], typically an icon and a label in a [Row]) is
/// centered, in [contentPadding], at least 48dp wide and 40dp high, with
/// the variant's content color and the `labelLarge` text style (or
/// [textStyle]). It ripples, shows a hover and focus state layer, and
/// animates its shadow ([elevation]) as upstream's does.
///
/// Out of an [M3ESplitButtonLayout], it reserves the 48dp minimum touch
/// target around itself, as Compose's `Surface` does.
class M3ESplitButtonLeadingButton extends StatelessWidget {
  /// Creates a filled leading button (`LeadingButton`): onPrimary on
  /// primary, with no shadow but 1dp while hovered.
  const M3ESplitButtonLeadingButton({
    super.key,
    required this.onPressed,
    this.enabled = true,
    this.shapes,
    this.colors,
    this.elevation,
    this.border,
    this.contentPadding,
    this.textStyle,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    required this.child,
  }) : _variant = _SplitButtonVariant.filled;

  /// Creates a tonal leading button (`TonalLeadingButton`):
  /// onSecondaryContainer on secondaryContainer, with no shadow but 1dp
  /// while hovered.
  const M3ESplitButtonLeadingButton.tonal({
    super.key,
    required this.onPressed,
    this.enabled = true,
    this.shapes,
    this.colors,
    this.elevation,
    this.border,
    this.contentPadding,
    this.textStyle,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    required this.child,
  }) : _variant = _SplitButtonVariant.tonal;

  /// Creates an elevated leading button (`ElevatedLeadingButton`): primary
  /// on surfaceContainerLow, with a 1dp shadow, 3dp while hovered.
  const M3ESplitButtonLeadingButton.elevated({
    super.key,
    required this.onPressed,
    this.enabled = true,
    this.shapes,
    this.colors,
    this.elevation,
    this.border,
    this.contentPadding,
    this.textStyle,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    required this.child,
  }) : _variant = _SplitButtonVariant.elevated;

  /// Creates an outlined leading button (`OutlinedLeadingButton`):
  /// onSurfaceVariant in a 1dp outlineVariant outline, with no container or
  /// shadow.
  const M3ESplitButtonLeadingButton.outlined({
    super.key,
    required this.onPressed,
    this.enabled = true,
    this.shapes,
    this.colors,
    this.elevation,
    this.border,
    this.contentPadding,
    this.textStyle,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    required this.child,
  }) : _variant = _SplitButtonVariant.outlined;

  final _SplitButtonVariant _variant;

  /// Called when the button is pressed. When null, the button is disabled.
  final VoidCallback? onPressed;

  /// Whether the button takes input; when false it looks disabled and
  /// assistive tech hears that it is.
  final bool enabled;

  /// The shapes the button morphs between. Defaults to
  /// [M3ESplitButtonDefaults.leadingButtonShapesFor] the small size.
  final M3ESplitButtonShapes? shapes;

  /// The button's colors. Defaults to the variant's, from
  /// [M3ESplitButtonDefaults.buttonColors] and its siblings.
  final M3EButtonColors? colors;

  /// The button's shadow elevations. Defaults to the variant's, from
  /// [M3ESplitButtonDefaults.buttonElevation] and its siblings; the
  /// outlined variant has none.
  final M3EButtonElevation? elevation;

  /// The outline drawn inside the button's shape. Defaults to
  /// [M3ESplitButtonDefaults.outlinedButtonBorder] for the outlined variant
  /// and, for the others, to the side of the [shapes] (none for the default
  /// shapes).
  final BorderSide? border;

  /// The padding around [child]. Defaults to
  /// [M3ESplitButtonDefaults.smallLeadingButtonContentPadding].
  final EdgeInsetsGeometry? contentPadding;

  /// The text style of [child]'s text, `labelLarge` by default (see
  /// [M3ESplitButtonDefaults.textStyleFor]). Its color is always the
  /// content color.
  final TextStyle? textStyle;

  /// The button's focus node.
  final FocusNode? focusNode;

  /// Whether the button takes focus when first shown.
  final bool autofocus;

  /// What assistive tech calls the button, besides [child]'s text: for an
  /// icon-only button, its name.
  final String? semanticLabel;

  /// The button's content, typically a [Row] of an [Icon] and a [Text].
  final Widget child;

  @override
  Widget build(BuildContext context) => _SplitButtonSegment(
    trailing: false,
    variant: _variant,
    onPressed: onPressed,
    enabled: enabled && onPressed != null,
    shapes:
        shapes ??
        M3ESplitButtonDefaults.leadingButtonShapesFor(
          M3ESplitButtonDefaults.smallContainerHeight,
        ),
    colors: colors,
    elevation: elevation,
    border: border,
    contentPadding:
        contentPadding ??
        M3ESplitButtonDefaults.leadingButtonContentPaddingFor(
          M3ESplitButtonDefaults.smallContainerHeight,
        ),
    textStyle: textStyle,
    focusNode: focusNode,
    autofocus: autofocus,
    semanticLabel: semanticLabel,
    child: child,
  );
}

/// The trailing button of an [M3ESplitButtonLayout], for an action related
/// to the leading one, often opening a menu: Compose's
/// `SplitButtonDefaults.TrailingButton` and its `Tonal`, `Elevated` and
/// `Outlined` variants.
///
/// The default, `.tonal`, `.elevated` and `.outlined` constructors make a
/// checkable button (upstream's `TrailingButton(checked, onCheckedChange)`):
/// checked ([value]), it turns round, morphing its corners on the
/// expressive default-effects spring, and draws its content color at 10%
/// over itself; [M3ESplitButtonTrailingIcon] turns its arrow over with it.
/// `.uncheckable` makes a plain one (`TrailingButton(onClick)`).
///
/// Its end corners are fully round and its start corners small, growing
/// while pressed ([shapes]). Its content ([child], typically an
/// [M3ESplitButtonTrailingIcon]) is centered in [contentPadding] and moved
/// a little towards the start to look centered in the asymmetric shape, at
/// least 48dp wide and 40dp high, with the variant's content color. It
/// ripples, shows a hover and focus state layer, and animates its shadow
/// ([elevation]) as upstream's does.
///
/// Out of an [M3ESplitButtonLayout], it reserves the 48dp minimum touch
/// target around itself, as Compose's `Surface` does.
class M3ESplitButtonTrailingButton extends StatelessWidget {
  /// Creates a filled checkable trailing button (`TrailingButton`):
  /// onPrimary on primary, with no shadow but 1dp while hovered.
  const M3ESplitButtonTrailingButton({
    super.key,
    required bool this.value,
    required this.onChanged,
    this.enabled = true,
    this.shapes,
    this.colors,
    this.elevation,
    this.border,
    this.contentPadding,
    this.textStyle,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    required this.child,
  }) : onPressed = null,
       _variant = _SplitButtonVariant.filled;

  /// Creates a tonal checkable trailing button (`TonalTrailingButton`):
  /// onSecondaryContainer on secondaryContainer, with no shadow but 1dp
  /// while hovered.
  const M3ESplitButtonTrailingButton.tonal({
    super.key,
    required bool this.value,
    required this.onChanged,
    this.enabled = true,
    this.shapes,
    this.colors,
    this.elevation,
    this.border,
    this.contentPadding,
    this.textStyle,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    required this.child,
  }) : onPressed = null,
       _variant = _SplitButtonVariant.tonal;

  /// Creates an elevated checkable trailing button
  /// (`ElevatedTrailingButton`): primary on surfaceContainerLow, with a 1dp
  /// shadow, 3dp while hovered.
  const M3ESplitButtonTrailingButton.elevated({
    super.key,
    required bool this.value,
    required this.onChanged,
    this.enabled = true,
    this.shapes,
    this.colors,
    this.elevation,
    this.border,
    this.contentPadding,
    this.textStyle,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    required this.child,
  }) : onPressed = null,
       _variant = _SplitButtonVariant.elevated;

  /// Creates an outlined checkable trailing button
  /// (`OutlinedTrailingButton`): onSurfaceVariant in a 1dp outlineVariant
  /// outline, with no container or shadow.
  const M3ESplitButtonTrailingButton.outlined({
    super.key,
    required bool this.value,
    required this.onChanged,
    this.enabled = true,
    this.shapes,
    this.colors,
    this.elevation,
    this.border,
    this.contentPadding,
    this.textStyle,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    required this.child,
  }) : onPressed = null,
       _variant = _SplitButtonVariant.outlined;

  /// Creates a filled trailing button that is not checkable
  /// (`TrailingButton(onClick)`): it calls [onPressed] and never turns
  /// round. For another look, pass the variant's [colors], [elevation] and
  /// [border] from [M3ESplitButtonDefaults].
  const M3ESplitButtonTrailingButton.uncheckable({
    super.key,
    required this.onPressed,
    this.enabled = true,
    this.shapes,
    this.colors,
    this.elevation,
    this.border,
    this.contentPadding,
    this.textStyle,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    required this.child,
  }) : value = null,
       onChanged = null,
       _variant = _SplitButtonVariant.filled;

  final _SplitButtonVariant _variant;

  /// Whether the button is checked (Compose's `checked`); null for an
  /// [M3ESplitButtonTrailingButton.uncheckable] button.
  final bool? value;

  /// Called with the opposite of [value] when a checkable button is
  /// pressed (Compose's `onCheckedChange`). When null, the button is
  /// disabled.
  final ValueChanged<bool>? onChanged;

  /// Called when an [M3ESplitButtonTrailingButton.uncheckable] button is
  /// pressed. When null, the button is disabled.
  final VoidCallback? onPressed;

  /// Whether the button takes input; when false it looks disabled and
  /// assistive tech hears that it is.
  final bool enabled;

  /// The shapes the button morphs between. Defaults to
  /// [M3ESplitButtonDefaults.trailingButtonShapesFor] the small size.
  final M3ESplitButtonShapes? shapes;

  /// The button's colors. Defaults to the variant's, from
  /// [M3ESplitButtonDefaults.buttonColors] and its siblings.
  final M3EButtonColors? colors;

  /// The button's shadow elevations. Defaults to the variant's, from
  /// [M3ESplitButtonDefaults.buttonElevation] and its siblings; the
  /// outlined variant has none.
  final M3EButtonElevation? elevation;

  /// The outline drawn inside the button's shape. Defaults to
  /// [M3ESplitButtonDefaults.outlinedButtonBorder] for the outlined variant
  /// and, for the others, to the side of the [shapes] (none for the default
  /// shapes).
  final BorderSide? border;

  /// The padding around [child]. Defaults to
  /// [M3ESplitButtonDefaults.smallTrailingButtonContentPadding].
  final EdgeInsetsGeometry? contentPadding;

  /// The text style of [child]'s text, `labelLarge` by default. Its color
  /// is always the content color.
  final TextStyle? textStyle;

  /// The button's focus node.
  final FocusNode? focusNode;

  /// Whether the button takes focus when first shown.
  final bool autofocus;

  /// What assistive tech calls the button: an icon-only trailing button
  /// needs one.
  final String? semanticLabel;

  /// The button's content, typically an [M3ESplitButtonTrailingIcon].
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final value = this.value;
    final onChanged = this.onChanged;
    final onPressed = this.onPressed;
    return _SplitButtonSegment(
      trailing: true,
      variant: _variant,
      checked: value,
      onPressed: value == null
          ? onPressed
          : onChanged == null
          ? null
          : () => onChanged(!value),
      enabled: enabled && (value == null ? onPressed : onChanged) != null,
      shapes:
          shapes ??
          M3ESplitButtonDefaults.trailingButtonShapesFor(
            M3ESplitButtonDefaults.smallContainerHeight,
          ),
      colors: colors,
      elevation: elevation,
      border: border,
      contentPadding:
          contentPadding ??
          M3ESplitButtonDefaults.trailingButtonContentPaddingFor(
            M3ESplitButtonDefaults.smallContainerHeight,
          ),
      textStyle: textStyle,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      child: child,
    );
  }
}

/// What both buttons are: upstream's `Surface(onClick)` (or
/// `Surface(checked, onCheckedChange)`) with `shapeByInteraction`, the
/// button elevation and the content row.
class _SplitButtonSegment extends StatefulWidget {
  const _SplitButtonSegment({
    required this.trailing,
    required this.variant,
    this.checked,
    required this.onPressed,
    required this.enabled,
    required this.shapes,
    required this.colors,
    required this.elevation,
    required this.border,
    required this.contentPadding,
    required this.textStyle,
    required this.focusNode,
    required this.autofocus,
    required this.semanticLabel,
    required this.child,
  });

  final bool trailing;
  final _SplitButtonVariant variant;
  final bool? checked;
  final VoidCallback? onPressed;
  final bool enabled;
  final M3ESplitButtonShapes shapes;
  final M3EButtonColors? colors;
  final M3EButtonElevation? elevation;
  final BorderSide? border;
  final EdgeInsetsGeometry contentPadding;
  final TextStyle? textStyle;
  final FocusNode? focusNode;
  final bool autofocus;
  final String? semanticLabel;
  final Widget child;

  @override
  State<_SplitButtonSegment> createState() => _SplitButtonSegmentState();
}

class _SplitButtonSegmentState extends State<_SplitButtonSegment>
    with TickerProviderStateMixin {
  /// The ink well's pressed, hovered and focused states: Compose's
  /// interaction source.
  final WidgetStatesController _states = WidgetStatesController();

  /// The ongoing interactions, oldest first, as `ButtonElevation` keeps
  /// them.
  final List<WidgetState> _interactions = [];

  /// `AnimatedShapeState`: the morph runs from [_startShape] to
  /// [_targetShape] as this goes from 0 to 1.
  late final AnimationController _shapeProgress;
  M3ERoundedCornerShape? _startShape;
  M3ERoundedCornerShape? _targetShape;

  /// The shape shown when the shapes are not all morphable.
  late OutlinedBorder _staticShape;

  /// `ButtonElevation`'s animatable and its target.
  late final AnimationController _elevation;
  late double _elevationTarget;

  bool _reducedMotion = false;

  /// The reading direction the morph's shapes were read in.
  TextDirection _textDirection = TextDirection.ltr;

  M3EButtonElevation? get _resolvedElevation =>
      widget.elevation ??
      switch (widget.variant) {
        _SplitButtonVariant.filled => M3ESplitButtonDefaults.buttonElevation(),
        _SplitButtonVariant.tonal =>
          M3ESplitButtonDefaults.filledTonalButtonElevation(),
        _SplitButtonVariant.elevated =>
          M3ESplitButtonDefaults.elevatedButtonElevation(),
        _SplitButtonVariant.outlined => null,
      };

  @override
  void initState() {
    super.initState();
    // Set before the ink well does, so it changes nothing while building.
    _states.update(WidgetState.disabled, !widget.enabled);
    _states.addListener(_onStatesChanged);
    _shapeProgress = AnimationController.unbounded(vsync: this, value: 1);
    _syncShape();
    _elevationTarget = _elevationTargetNow();
    _elevation = AnimationController.unbounded(
      vsync: this,
      value: _elevationTarget,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reducedMotion = m3eReducedMotionOf(context);
    final textDirection = Directionality.maybeOf(context) ?? TextDirection.ltr;
    if (textDirection != _textDirection) {
      // Shapes given by left and right read differently now: show the new
      // reading at once.
      _textDirection = textDirection;
      _startShape = _targetShape = null;
      _syncShape();
    }
  }

  @override
  void didUpdateWidget(covariant _SplitButtonSegment oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.enabled != oldWidget.enabled) {
      // As the ink well will once it builds; a disabled button is not
      // pressed.
      _states.update(WidgetState.disabled, !widget.enabled);
      if (!widget.enabled) _states.update(WidgetState.pressed, false);
    }
    _syncInteractions();
  }

  @override
  void dispose() {
    _states.dispose();
    _shapeProgress.dispose();
    _elevation.dispose();
    super.dispose();
  }

  void _onStatesChanged() {
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      // A state set while the tree builds: catch up once it is built.
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(_syncInteractions);
      });
      return;
    }
    setState(_syncInteractions);
  }

  void _syncInteractions() {
    final states = _states.value;
    _interactions.removeWhere((state) => !states.contains(state));
    for (final state in const [
      WidgetState.focused,
      WidgetState.hovered,
      WidgetState.pressed,
    ]) {
      if (states.contains(state) && !_interactions.contains(state)) {
        _interactions.add(state);
      }
    }
    _syncShape();
    _syncElevation();
  }

  // ---- shapeByInteraction ----

  void _syncShape() {
    final shapes = widget.shapes;
    final pressed = _states.value.contains(WidgetState.pressed);
    final target = pressed
        ? shapes.pressedShape ?? shapes.shape
        : widget.checked ?? false
        ? shapes.checkedShape ?? shapes.shape
        : shapes.shape;
    _staticShape = target;
    if (!shapes._morphable) {
      _startShape = _targetShape = null;
      _shapeProgress.value = 1;
      return;
    }
    _animateToShape(cornerShapeOf(target, _textDirection)!);
  }

  /// `AnimatedShapeState.animateToShape`.
  void _animateToShape(M3ERoundedCornerShape newTarget) {
    final start = _startShape;
    final target = _targetShape;
    if (start == null || target == null || _reducedMotion) {
      _startShape = _targetShape = newTarget;
      _shapeProgress.value = 1;
      return;
    }
    if (target == newTarget) return;
    final progress = _shapeProgress.value;
    if (newTarget == start) {
      // The action was reversed before the morph finished: run it back
      // from where it is, with its momentum reversed.
      final velocity = _shapeProgress.velocity;
      _startShape = target;
      _targetShape = newTarget;
      _shapeProgress.value = 1 - progress;
      _animateSpring(
        _shapeProgress,
        1,
        _defaultEffectsSpring,
        velocity: -velocity,
      );
    } else {
      // A new target: morph from the shape shown now.
      _startShape = progress == 1
          ? target
          : progress == 0
          ? start
          : M3ERoundedCornerShape.lerpShapes(start, target, progress);
      _targetShape = newTarget;
      _shapeProgress.value = 0;
      _animateSpring(_shapeProgress, 1, _defaultEffectsSpring, velocity: 0);
    }
  }

  /// The shape shown now, without its outline.
  OutlinedBorder get _shape {
    final start = _startShape;
    final target = _targetShape;
    if (start == null || target == null) return _staticShape;
    return M3ERoundedCornerShape.lerpShapes(
      start,
      target,
      _shapeProgress.value,
    );
  }

  // ---- ButtonElevation.animateElevation ----

  double _elevationTargetNow() {
    final elevation = _resolvedElevation;
    if (elevation == null) return 0;
    if (!widget.enabled) return elevation.disabledElevation;
    return switch (_interactions.lastOrNull) {
      WidgetState.pressed => elevation.pressedElevation,
      WidgetState.hovered => elevation.hoveredElevation,
      WidgetState.focused => elevation.focusedElevation,
      _ => elevation.defaultElevation,
    };
  }

  void _syncElevation() {
    final target = _elevationTargetNow();
    if (target == _elevationTarget) return;
    final previous = _elevationTarget;
    _elevationTarget = target;
    final elevation = _resolvedElevation;
    if (!widget.enabled || elevation == null || _reducedMotion) {
      // No transition into the disabled state.
      _elevation.value = target;
      return;
    }
    // The interaction the previous target belonged to, by its value.
    final WidgetState? from = previous == elevation.pressedElevation
        ? WidgetState.pressed
        : previous == elevation.hoveredElevation
        ? WidgetState.hovered
        : previous == elevation.focusedElevation
        ? WidgetState.focused
        : null;
    final to = _interactions.lastOrNull;
    final (Duration, Curve)? spec = to != null
        ? (_elevationIncomingDuration, _elevationIncomingEasing)
        : from == WidgetState.hovered
        ? (_elevationHoveredOutgoingDuration, _elevationOutgoingEasing)
        : from != null
        ? (_elevationOutgoingDuration, _elevationOutgoingEasing)
        : null;
    if (spec == null) {
      _elevation.value = target;
    } else {
      _elevation.animateTo(target, duration: spec.$1, curve: spec.$2);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final enabled = widget.enabled;
    final colors =
        widget.colors ??
        switch (widget.variant) {
          _SplitButtonVariant.filled => M3ESplitButtonDefaults.buttonColors(
            scheme,
          ),
          _SplitButtonVariant.tonal =>
            M3ESplitButtonDefaults.filledTonalButtonColors(scheme),
          _SplitButtonVariant.elevated =>
            M3ESplitButtonDefaults.elevatedButtonColors(scheme),
          _SplitButtonVariant.outlined =>
            M3ESplitButtonDefaults.outlinedButtonColors(scheme),
        };
    // Compose's border is the Surface's own; with none given, a shape that
    // brings an outline keeps it.
    final side =
        widget.border ??
        (widget.variant == _SplitButtonVariant.outlined
            ? M3ESplitButtonDefaults.outlinedButtonBorder(
                scheme,
                enabled: enabled,
              )
            : null);
    final containerColor = colors.containerColorFor(enabled: enabled);
    final contentColor = colors.contentColorFor(enabled: enabled);
    final checked = widget.checked ?? false;
    final textDirection = Directionality.of(context);
    final padding = widget.contentPadding.resolve(textDirection);
    final scope = _SplitButtonLayoutScope.maybeOf(context);
    final minTouchTargetSize =
        scope?.minTouchTargetSize ?? M3ETouchTarget.minSizeOf(context);

    // Upstream's Row: the content centered, at least 48x40dp.
    final content = Padding(
      padding: widget.contentPadding,
      child: Center(widthFactor: 1, heightFactor: 1, child: widget.child),
    );

    Widget button = AnimatedBuilder(
      animation: Listenable.merge([_shapeProgress, _elevation]),
      child: content,
      builder: (context, content) {
        final shape = _shape;
        return DecoratedBox(
          // Checked, upstream draws the shape over the button in the
          // content color at the pressed state layer's alpha.
          position: DecorationPosition.foreground,
          decoration: checked
              ? ShapeDecoration(
                  color: contentColor.withValues(
                    alpha: contentColor.a * _trailingButtonStateLayerAlpha,
                  ),
                  shape: shape.copyWith(side: BorderSide.none),
                )
              : const BoxDecoration(),
          child: Material(
            color: containerColor,
            shape: side == null ? shape : shape.copyWith(side: side),
            elevation: math.max(0.0, _elevation.value),
            shadowColor: const Color(0xFF000000),
            clipBehavior: Clip.antiAlias,
            animationDuration: Duration.zero,
            textStyle:
                (widget.textStyle ??
                        theme.textTheme.labelLarge ??
                        const TextStyle())
                    .copyWith(color: contentColor),
            child: InkWell(
              onTap: enabled ? widget.onPressed : null,
              focusNode: widget.focusNode,
              autofocus: widget.autofocus,
              statesController: _states,
              // No border of its own: the Material clips the ripple and the
              // state layers to the shape it has now, as the Surface's clip
              // bounds upstream's ripple.
              splashFactory: InkRipple.splashFactory,
              splashColor: contentColor.withValues(
                alpha: _pressedStateLayerOpacity,
              ),
              highlightColor: const Color(0x00000000),
              hoverColor: contentColor.withValues(
                alpha: _hoverStateLayerOpacity,
              ),
              focusColor: contentColor.withValues(
                alpha: _focusStateLayerOpacity,
              ),
              child: IconTheme.merge(
                data: IconThemeData(color: contentColor),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: widget.trailing
                        ? _trailingButtonMinWidth
                        : _leadingButtonMinWidth,
                    minHeight: M3ESplitButtonDefaults.smallContainerHeight,
                  ),
                  child: widget.trailing
                      ? _HorizontalCenterOptically(
                          shape: shape,
                          maxStartOffset: textDirection == TextDirection.rtl
                              ? padding.right
                              : padding.left,
                          maxEndOffset: textDirection == TextDirection.rtl
                              ? padding.left
                              : padding.right,
                          textDirection: textDirection,
                          child: content,
                        )
                      : content,
                ),
              ),
            ),
          ),
        );
      },
    );

    // Compose's Surface: role Button, plus the toggleable state of a
    // checkable one. Flutter has no checked state for a button, so on
    // Android TalkBack calls a checkable trailing button a checkbox.
    button = Semantics(
      button: true,
      enabled: enabled,
      checked: widget.checked,
      label: widget.semanticLabel,
      child: button,
    );
    button = _TouchTargetSemantics(minSize: minTouchTargetSize, child: button);
    if (scope == null) {
      button = M3ETouchTarget(minSize: minTouchTargetSize, child: button);
    }
    return button;
  }
}

/// The semantics node of a button: its bounds take in the touch target
/// around it (the layout's, or the button's own out of one), as the bounds
/// of Flutter's buttons take in their padded tap target.
class _TouchTargetSemantics extends SingleChildRenderObjectWidget {
  const _TouchTargetSemantics({required this.minSize, super.child});

  final Size minSize;

  @override
  _RenderTouchTargetSemantics createRenderObject(BuildContext context) =>
      _RenderTouchTargetSemantics(minSize);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderTouchTargetSemantics renderObject,
  ) {
    renderObject.minSize = minSize;
  }
}

class _RenderTouchTargetSemantics extends RenderProxyBox {
  _RenderTouchTargetSemantics(this._minSize);

  Size get minSize => _minSize;
  Size _minSize;
  set minSize(Size value) {
    if (value == _minSize) return;
    _minSize = value;
    markNeedsSemanticsUpdate();
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config.isSemanticBoundary = true;
  }

  @override
  Rect get semanticBounds {
    final bounds = Offset.zero & size;
    return Rect.fromCenter(
      center: bounds.center,
      width: math.max(bounds.width, minSize.width),
      height: math.max(bounds.height, minSize.height),
    );
  }
}

/// `Modifier.horizontalCenterOptically`: moves the trailing button's
/// content by [_opticalOffset] of its [shape], within [maxStartOffset]
/// towards the start and [maxEndOffset] towards the end.
class _HorizontalCenterOptically extends SingleChildRenderObjectWidget {
  const _HorizontalCenterOptically({
    required this.shape,
    required this.maxStartOffset,
    required this.maxEndOffset,
    required this.textDirection,
    super.child,
  });

  final OutlinedBorder shape;
  final double maxStartOffset;
  final double maxEndOffset;
  final TextDirection textDirection;

  @override
  _RenderHorizontalCenterOptically createRenderObject(BuildContext context) =>
      _RenderHorizontalCenterOptically(
        shape: shape,
        maxStartOffset: maxStartOffset,
        maxEndOffset: maxEndOffset,
        textDirection: textDirection,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderHorizontalCenterOptically renderObject,
  ) {
    renderObject
      ..shape = shape
      ..maxStartOffset = maxStartOffset
      ..maxEndOffset = maxEndOffset
      ..textDirection = textDirection;
  }
}

class _RenderHorizontalCenterOptically extends RenderShiftedBox {
  _RenderHorizontalCenterOptically({
    required this._shape,
    required this._maxStartOffset,
    required this._maxEndOffset,
    required this._textDirection,
  }) : super(null);

  OutlinedBorder get shape => _shape;
  OutlinedBorder _shape;
  set shape(OutlinedBorder value) {
    if (value == _shape) return;
    _shape = value;
    markNeedsLayout();
  }

  double get maxStartOffset => _maxStartOffset;
  double _maxStartOffset;
  set maxStartOffset(double value) {
    if (value == _maxStartOffset) return;
    _maxStartOffset = value;
    markNeedsLayout();
  }

  double get maxEndOffset => _maxEndOffset;
  double _maxEndOffset;
  set maxEndOffset(double value) {
    if (value == _maxEndOffset) return;
    _maxEndOffset = value;
    markNeedsLayout();
  }

  TextDirection get textDirection => _textDirection;
  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      child?.getDryLayout(constraints) ?? constraints.smallest;

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(constraints, parentUsesSize: true);
    size = constraints.constrain(child.size);
    // Compose rounds the offset to whole pixels; this keeps it exact.
    final offset = clampDouble(
      _opticalOffset(shape, size, textDirection),
      -maxStartOffset,
      maxEndOffset,
    );
    (child.parentData! as BoxParentData).offset = Offset(
      textDirection == TextDirection.rtl ? -offset : offset,
      0,
    );
  }
}

// ---------------------------------------------------------------------------
// The samples' trailing icon
// ---------------------------------------------------------------------------

/// The trailing button's icon in upstream's split button samples: an arrow
/// ([icon], by default [Icons.keyboard_arrow_down]) that turns over when
/// the button is [checked].
///
/// It is [size] square (by default [M3ESplitButtonDefaults.trailingIconSize];
/// [M3ESplitButtonDefaults.trailingButtonIconSizeFor] gives the other
/// sizes') and rotates 180 degrees on the spring `animateFloatAsState`
/// defaults to (critically damped, stiffness 1500), or at once under
/// reduced motion.
class M3ESplitButtonTrailingIcon extends StatefulWidget {
  /// Creates a trailing icon that turns over when [checked].
  const M3ESplitButtonTrailingIcon({
    super.key,
    required this.checked,
    this.icon,
    this.size = M3ESplitButtonDefaults.trailingIconSize,
  });

  /// Whether the trailing button is checked: the icon is turned over.
  final bool checked;

  /// The icon. Defaults to an [Icon] of [Icons.keyboard_arrow_down].
  final Widget? icon;

  /// The icon's size.
  final double size;

  @override
  State<M3ESplitButtonTrailingIcon> createState() =>
      _M3ESplitButtonTrailingIconState();
}

class _M3ESplitButtonTrailingIconState extends State<M3ESplitButtonTrailingIcon>
    with SingleTickerProviderStateMixin {
  /// The rotation in degrees, as the samples animate it.
  late final AnimationController _rotation = AnimationController.unbounded(
    vsync: this,
    value: widget.checked ? 180 : 0,
  );

  @override
  void didUpdateWidget(covariant M3ESplitButtonTrailingIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.checked == oldWidget.checked) return;
    final target = widget.checked ? 180.0 : 0.0;
    if (m3eReducedMotionOf(context)) {
      _rotation.value = target;
    } else {
      _animateSpring(_rotation, target, _defaultFloatSpring);
    }
  }

  @override
  void dispose() {
    _rotation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: widget.size,
      child: AnimatedBuilder(
        animation: _rotation,
        builder: (context, child) => Transform.rotate(
          angle: _rotation.value * math.pi / 180,
          child: child,
        ),
        child: IconTheme.merge(
          data: IconThemeData(size: widget.size),
          child: widget.icon ?? const Icon(Icons.keyboard_arrow_down),
        ),
      ),
    );
  }
}
