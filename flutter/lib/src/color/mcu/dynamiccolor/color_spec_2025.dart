/*
 * Copyright 2025 Google LLC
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
 * Modified for m3e_ui_kit: translated to Dart from the kit's vendored Kotlin
 * copy (kmp/m3e-uikit/src/commonMain/kotlin/com/m3e/uikit/color/mcu/dynamiccolor/ColorSpec2025.kt),
 * itself from material-color-utilities e7dd2e6b54aa (kotlin/).
 */

// Getters refer to themselves only inside closures that DynamicColor calls later,
// as the Kotlin getters do; there is no recursion at access time.
// ignore_for_file: recursive_getters

import 'dart:math' as math;

import '../contrast/contrast.dart';
import '../hct/hct.dart';
import '../palettes/tonal_palette.dart';
import 'color_spec.dart';
import 'color_spec_2021.dart';
import 'contrast_curve.dart';
import 'dynamic_color.dart';
import 'dynamic_scheme.dart';
import 'tone_delta_pair.dart';
import 'variant.dart';

/// [ColorSpec] implementation for the 2025 spec.
class ColorSpec2025 extends ColorSpec2021 {
  ColorSpec2025();

  // ////////////////////////////////////////////////////////////////
  // Surfaces [S] //
  // ////////////////////////////////////////////////////////////////
  @override
  DynamicColor get background {
    // Remapped to surface for 2025 spec.
    final color2025 = surface.copyWith(name: 'background');
    return super.background.extendSpecVersion(SpecVersion.SPEC_2025, color2025);
  }

  @override
  DynamicColor get onBackground {
    // Remapped to onSurface for 2025 spec.
    final color2025 = onSurface.copyWith(
      name: 'on_background',
      tone: (scheme) {
        return scheme.platform == Platform.WATCH
            ? 100.0
            : onSurface.getTone(scheme);
      },
    );
    return super.onBackground.extendSpecVersion(
      SpecVersion.SPEC_2025,
      color2025,
    );
  }

  @override
  DynamicColor get surface {
    final color2025 = DynamicColor(
      'surface',
      (scheme) => scheme.neutralPalette,
      tone: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          if (scheme.isDark) {
            return 4.0;
          } else {
            if (Hct.isYellow(scheme.neutralPalette.hue)) {
              return 99.0;
            } else if (scheme.variant == Variant.VIBRANT) {
              return 97.0;
            } else {
              return 98.0;
            }
          }
        } else {
          return 0.0;
        }
      },
      isBackground: true,
    );
    return super.surface.extendSpecVersion(SpecVersion.SPEC_2025, color2025);
  }

  @override
  DynamicColor get surfaceDim {
    final color2025 = DynamicColor(
      'surface_dim',
      (scheme) => scheme.neutralPalette,
      tone: (scheme) {
        if (scheme.isDark || scheme.platform == Platform.WATCH) {
          return 4.0;
        } else {
          if (Hct.isYellow(scheme.neutralPalette.hue)) {
            return 90.0;
          } else if (scheme.variant == Variant.VIBRANT) {
            return 85.0;
          } else {
            return 87.0;
          }
        }
      },
      isBackground: true,
      chromaMultiplier: (scheme) {
        if (!scheme.isDark && scheme.platform == Platform.PHONE) {
          return switch (scheme.variant) {
            Variant.NEUTRAL => 2.5,
            Variant.TONAL_SPOT => 1.7,
            Variant.EXPRESSIVE =>
              Hct.isYellow(scheme.neutralPalette.hue) ? 2.7 : 1.75,
            Variant.VIBRANT => 1.36,
            _ => 1.0,
          };
        } else {
          return 1.0;
        }
      },
    );
    return super.surfaceDim.extendSpecVersion(SpecVersion.SPEC_2025, color2025);
  }

  @override
  DynamicColor get surfaceBright {
    final color2025 = DynamicColor(
      'surface_bright',
      (scheme) => scheme.neutralPalette,
      tone: (scheme) {
        if (scheme.isDark || scheme.platform == Platform.WATCH) {
          return 18.0;
        } else {
          if (Hct.isYellow(scheme.neutralPalette.hue)) {
            return 99.0;
          } else if (scheme.variant == Variant.VIBRANT) {
            return 97.0;
          } else {
            return 98.0;
          }
        }
      },
      isBackground: true,
      chromaMultiplier: (scheme) {
        if (scheme.isDark || scheme.platform == Platform.WATCH) {
          return switch (scheme.variant) {
            Variant.NEUTRAL => 2.5,
            Variant.TONAL_SPOT => 1.7,
            Variant.EXPRESSIVE =>
              Hct.isYellow(scheme.neutralPalette.hue) ? 2.7 : 1.75,
            Variant.VIBRANT => 1.36,
            _ => 1.0,
          };
        } else {
          return 1.0;
        }
      },
    );
    return super.surfaceBright.extendSpecVersion(
      SpecVersion.SPEC_2025,
      color2025,
    );
  }

  @override
  DynamicColor get surfaceContainerLowest {
    final color2025 = DynamicColor(
      'surface_container_lowest',
      (scheme) => scheme.neutralPalette,
      tone: (scheme) {
        return scheme.isDark || scheme.platform == Platform.WATCH ? 0.0 : 100.0;
      },
      isBackground: true,
    );
    return super.surfaceContainerLowest.extendSpecVersion(
      SpecVersion.SPEC_2025,
      color2025,
    );
  }

  @override
  DynamicColor get surfaceContainerLow {
    final color2025 = DynamicColor(
      'surface_container_low',
      (scheme) => scheme.neutralPalette,
      tone: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          if (scheme.isDark) {
            return 6.0;
          } else {
            if (Hct.isYellow(scheme.neutralPalette.hue)) {
              return 98.0;
            } else if (scheme.variant == Variant.VIBRANT) {
              return 95.0;
            } else {
              return 96.0;
            }
          }
        } else {
          return 15.0;
        }
      },
      isBackground: true,
      chromaMultiplier: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          return switch (scheme.variant) {
            Variant.NEUTRAL => 1.3,
            Variant.TONAL_SPOT => 1.25,
            Variant.EXPRESSIVE =>
              Hct.isYellow(scheme.neutralPalette.hue) ? 1.3 : 1.15,
            Variant.VIBRANT => 1.08,
            _ => 1.0,
          };
        } else {
          return 1.0;
        }
      },
    );
    return super.surfaceContainerLow.extendSpecVersion(
      SpecVersion.SPEC_2025,
      color2025,
    );
  }

  @override
  DynamicColor get surfaceContainer {
    final color2025 = DynamicColor(
      'surface_container',
      (scheme) => scheme.neutralPalette,
      tone: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          if (scheme.isDark) {
            return 9.0;
          } else {
            if (Hct.isYellow(scheme.neutralPalette.hue)) {
              return 96.0;
            } else if (scheme.variant == Variant.VIBRANT) {
              return 92.0;
            } else {
              return 94.0;
            }
          }
        } else {
          return 20.0;
        }
      },
      isBackground: true,
      chromaMultiplier: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          return switch (scheme.variant) {
            Variant.NEUTRAL => 1.6,
            Variant.TONAL_SPOT => 1.4,
            Variant.EXPRESSIVE =>
              Hct.isYellow(scheme.neutralPalette.hue) ? 1.6 : 1.3,
            Variant.VIBRANT => 1.15,
            _ => 1.0,
          };
        } else {
          return 1.0;
        }
      },
    );
    return super.surfaceContainer.extendSpecVersion(
      SpecVersion.SPEC_2025,
      color2025,
    );
  }

  @override
  DynamicColor get surfaceContainerHigh {
    final color2025 = DynamicColor(
      'surface_container_high',
      (scheme) => scheme.neutralPalette,
      tone: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          if (scheme.isDark) {
            return 12.0;
          } else {
            if (Hct.isYellow(scheme.neutralPalette.hue)) {
              return 94.0;
            } else if (scheme.variant == Variant.VIBRANT) {
              return 90.0;
            } else {
              return 92.0;
            }
          }
        } else {
          return 25.0;
        }
      },
      isBackground: true,
      chromaMultiplier: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          return switch (scheme.variant) {
            Variant.NEUTRAL => 1.9,
            Variant.TONAL_SPOT => 1.5,
            Variant.EXPRESSIVE =>
              Hct.isYellow(scheme.neutralPalette.hue) ? 1.95 : 1.45,
            Variant.VIBRANT => 1.22,
            _ => 1.0,
          };
        } else {
          return 1.0;
        }
      },
    );
    return super.surfaceContainerHigh.extendSpecVersion(
      SpecVersion.SPEC_2025,
      color2025,
    );
  }

  @override
  DynamicColor get surfaceContainerHighest {
    final color2025 = DynamicColor(
      'surface_container_highest',
      (scheme) => scheme.neutralPalette,
      tone: (scheme) {
        if (scheme.isDark || scheme.platform == Platform.WATCH) {
          return 15.0;
        } else {
          if (Hct.isYellow(scheme.neutralPalette.hue)) {
            return 92.0;
          } else if (scheme.variant == Variant.VIBRANT) {
            return 88.0;
          } else {
            return 90.0;
          }
        }
      },
      isBackground: true,
      chromaMultiplier: (scheme) {
        return switch (scheme.variant) {
          Variant.NEUTRAL => 2.2,
          Variant.TONAL_SPOT => 1.7,
          Variant.EXPRESSIVE =>
            Hct.isYellow(scheme.neutralPalette.hue) ? 2.3 : 1.6,
          Variant.VIBRANT => 1.29,
          _ => 1.0,
        };
      },
    );
    return super.surfaceContainerHighest.extendSpecVersion(
      SpecVersion.SPEC_2025,
      color2025,
    );
  }

  @override
  DynamicColor get onSurface {
    final color2025 = DynamicColor(
      'on_surface',
      (scheme) => scheme.neutralPalette,
      tone: (scheme) {
        if (scheme.platform == Platform.PHONE &&
            scheme.variant == Variant.VIBRANT) {
          return _tMaxC(
            scheme.neutralPalette,
            lowerBound: 0.0,
            upperBound: 100.0,
            chromaMultiplier: 1.1,
          );
        } else {
          return DynamicColor.getInitialToneFromBackground((
            DynamicScheme scheme,
          ) {
            if (scheme.platform == Platform.PHONE) {
              return scheme.isDark ? surfaceBright : surfaceDim;
            } else {
              return surfaceContainerHigh;
            }
          })(scheme);
        }
      },
      chromaMultiplier: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          return switch (scheme.variant) {
            Variant.NEUTRAL => 2.2,
            Variant.TONAL_SPOT => 1.7,
            Variant.EXPRESSIVE =>
              Hct.isYellow(scheme.neutralPalette.hue)
                  ? (scheme.isDark ? 3.0 : 2.3)
                  : 1.6,
            _ => 1.0,
          };
        } else {
          return 1.0;
        }
      },
      background: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          return scheme.isDark ? surfaceBright : surfaceDim;
        } else {
          return surfaceContainerHigh;
        }
      },
      contrastCurve: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          return scheme.isDark
              ? _getContrastCurve(11.0)
              : _getContrastCurve(9.0);
        } else {
          return ContrastCurve(4.5, 9.0, 11.0, 21.0);
        }
      },
    );
    return super.onSurface.extendSpecVersion(SpecVersion.SPEC_2025, color2025);
  }

  @override
  DynamicColor get surfaceVariant {
    // Remapped to surfaceContainerHighest for 2025 spec.
    final color2025 = surfaceContainerHighest.copyWith(name: 'surface_variant');
    return super.surfaceVariant.extendSpecVersion(
      SpecVersion.SPEC_2025,
      color2025,
    );
  }

  @override
  DynamicColor get onSurfaceVariant {
    final color2025 = DynamicColor(
      'on_surface_variant',
      (scheme) {
        if (scheme.platform == Platform.WATCH) {
          return scheme.neutralVariantPalette;
        } else {
          return scheme.neutralPalette;
        }
      },
      chromaMultiplier: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          return switch (scheme.variant) {
            Variant.NEUTRAL => 2.2,
            Variant.TONAL_SPOT => 1.7,
            Variant.EXPRESSIVE =>
              Hct.isYellow(scheme.neutralPalette.hue)
                  ? (scheme.isDark ? 3.0 : 2.3)
                  : 1.6,
            _ => 1.0,
          };
        } else {
          return 1.0;
        }
      },
      background: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          return scheme.isDark ? surfaceBright : surfaceDim;
        } else {
          return surfaceContainerHigh;
        }
      },
      contrastCurve: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          return (scheme.isDark
              ? _getContrastCurve(6.0)
              : _getContrastCurve(4.5));
        } else {
          return ContrastCurve(3.0, 7.0, 7.0, 11.0);
        }
      },
    );
    return super.onSurfaceVariant.extendSpecVersion(
      SpecVersion.SPEC_2025,
      color2025,
    );
  }

  @override
  DynamicColor get inverseSurface {
    final color2025 = DynamicColor(
      'inverse_surface',
      (scheme) => scheme.neutralPalette,
      tone: (scheme) {
        return scheme.isDark || scheme.platform == Platform.WATCH ? 98.0 : 4.0;
      },
      isBackground: true,
    );
    return super.inverseSurface.extendSpecVersion(
      SpecVersion.SPEC_2025,
      color2025,
    );
  }

  @override
  DynamicColor get inverseOnSurface {
    final color2025 = DynamicColor(
      'inverse_on_surface',
      (scheme) => scheme.neutralPalette,
      background: (_) => inverseSurface,
      contrastCurve: (_) => _getContrastCurve(7.0),
    );
    return super.inverseOnSurface.extendSpecVersion(
      SpecVersion.SPEC_2025,
      color2025,
    );
  }

  @override
  DynamicColor get outline {
    final color2025 = DynamicColor(
      'outline',
      (scheme) {
        if (scheme.platform == Platform.WATCH) {
          return scheme.neutralVariantPalette;
        } else {
          return scheme.neutralPalette;
        }
      },
      chromaMultiplier: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          return switch (scheme.variant) {
            Variant.NEUTRAL => 2.2,
            Variant.TONAL_SPOT => 1.7,
            Variant.EXPRESSIVE =>
              Hct.isYellow(scheme.neutralPalette.hue)
                  ? (scheme.isDark ? 3.0 : 2.3)
                  : 1.6,
            _ => 1.0,
          };
        } else {
          return 1.0;
        }
      },
      background: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          return scheme.isDark ? surfaceBright : surfaceDim;
        } else {
          return surfaceContainerHigh;
        }
      },
      contrastCurve: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          return _getContrastCurve(3.0);
        } else {
          return ContrastCurve(1.5, 4.5, 4.5, 7.0);
        }
      },
    );
    return super.outline.extendSpecVersion(SpecVersion.SPEC_2025, color2025);
  }

  @override
  DynamicColor get outlineVariant {
    final color2025 = DynamicColor(
      'outline_variant',
      (scheme) {
        if (scheme.platform == Platform.WATCH) {
          return scheme.neutralVariantPalette;
        } else {
          return scheme.neutralPalette;
        }
      },
      chromaMultiplier: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          return switch (scheme.variant) {
            Variant.NEUTRAL => 2.2,
            Variant.TONAL_SPOT => 1.7,
            Variant.EXPRESSIVE =>
              Hct.isYellow(scheme.neutralPalette.hue)
                  ? (scheme.isDark ? 3.0 : 2.3)
                  : 1.6,
            _ => 1.0,
          };
        } else {
          return 1.0;
        }
      },
      background: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          return scheme.isDark ? surfaceBright : surfaceDim;
        } else {
          return surfaceContainerHigh;
        }
      },
      contrastCurve: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          return _getContrastCurve(1.5);
        } else {
          return ContrastCurve(1.0, 3.0, 3.0, 4.5);
        }
      },
    );
    return super.outlineVariant.extendSpecVersion(
      SpecVersion.SPEC_2025,
      color2025,
    );
  }

  @override
  DynamicColor get surfaceTint {
    // Remapped to primary for 2025 spec.
    final color2025 = primary.copyWith(name: 'surface_tint');
    return super.surfaceTint.extendSpecVersion(
      SpecVersion.SPEC_2025,
      color2025,
    );
  }

  // ////////////////////////////////////////////////////////////////
  // Primaries [P] //
  // ////////////////////////////////////////////////////////////////
  @override
  DynamicColor get primary {
    final color2025 = DynamicColor(
      'primary',
      (scheme) => scheme.primaryPalette,
      tone: (scheme) {
        if (scheme.platform == Platform.WATCH) {
          if (scheme.variant == Variant.NEUTRAL) {
            return 90.0;
          } else {
            return _mainTone(
              scheme.primaryPalette,
              scheme.variant == Variant.TONAL_SPOT ? 90.0 : 100.0,
            );
          }
        } else if (scheme.variant == Variant.NEUTRAL) {
          return scheme.isDark ? 80.0 : 40.0;
        } else if (scheme.variant == Variant.TONAL_SPOT) {
          return scheme.isDark ? 80.0 : _tMaxC(scheme.primaryPalette);
        } else if (scheme.variant == Variant.EXPRESSIVE) {
          return _tMaxC(
            scheme.primaryPalette,
            lowerBound: 0.0,
            upperBound: scheme.isDark
                ? (Hct.isCyan(scheme.primaryPalette.hue) ? 88.0 : 98.0)
                : (Hct.isYellow(scheme.primaryPalette.hue) ? 25.0 : 98.0),
          );
        } else {
          // VIBRANT
          return _tMaxC(
            scheme.primaryPalette,
            lowerBound: 0.0,
            upperBound: Hct.isCyan(scheme.primaryPalette.hue) ? 88.0 : 98.0,
          );
        }
      },
      isBackground: true,
      background: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          return scheme.isDark ? surfaceBright : surfaceDim;
        } else {
          return surfaceContainerHigh;
        }
      },
      contrastCurve: (scheme) {
        return scheme.platform == Platform.PHONE
            ? _getContrastCurve(4.5)
            : _getContrastCurve(7.0);
      },
      toneDeltaPair: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          return ToneDeltaPair(
            primaryContainer,
            primary,
            5.0,
            TonePolarity.RELATIVE_LIGHTER,
            constraint: DeltaConstraint.FARTHER,
          );
        } else {
          return null;
        }
      },
    );
    return super.primary.extendSpecVersion(SpecVersion.SPEC_2025, color2025);
  }

  @override
  DynamicColor get primaryDim {
    return DynamicColor(
      'primary_dim',
      (scheme) => scheme.primaryPalette,
      tone: (scheme) {
        if (scheme.platform == Platform.WATCH) {
          if (scheme.variant == Variant.NEUTRAL) {
            return 85.0;
          } else {
            return _dimTone(
              scheme.primaryPalette,
              scheme.variant == Variant.TONAL_SPOT ? 90.0 : 100.0,
            );
          }
        } else if (scheme.variant == Variant.NEUTRAL) {
          return 85.0;
        } else if (scheme.variant == Variant.TONAL_SPOT) {
          return _tMaxC(
            scheme.primaryPalette,
            lowerBound: 0.0,
            upperBound: 90.0,
          );
        } else {
          return _tMaxC(scheme.primaryPalette);
        }
      },
      isBackground: true,
      background: (_) => surfaceContainerHigh,
      contrastCurve: (scheme) {
        if (scheme.platform == Platform.WATCH) {
          return ContrastCurve(4.5, 4.5, 4.5, 4.5);
        } else {
          return _getContrastCurve(4.5);
        }
      },
      toneDeltaPair: (scheme) {
        if (scheme.platform == Platform.WATCH) {
          return null;
        } else {
          return ToneDeltaPair(
            primaryDim,
            primary,
            5.0,
            TonePolarity.DARKER,
            constraint: DeltaConstraint.FARTHER,
          );
        }
      },
    );
  }

  @override
  DynamicColor get onPrimary {
    final color2025 = DynamicColor(
      'on_primary',
      (scheme) => scheme.primaryPalette,
      background: (scheme) =>
          scheme.platform == Platform.PHONE ? primary : primaryDim,
      contrastCurve: (scheme) {
        return scheme.platform == Platform.PHONE
            ? _getContrastCurve(6.0)
            : _getContrastCurve(7.0);
      },
    );
    return super.onPrimary.extendSpecVersion(SpecVersion.SPEC_2025, color2025);
  }

  @override
  DynamicColor get primaryContainer {
    final color2025 = DynamicColor(
      'primary_container',
      (scheme) => scheme.primaryPalette,
      tone: (scheme) {
        if (scheme.platform == Platform.WATCH) {
          return 30.0;
        } else if (scheme.variant == Variant.NEUTRAL) {
          return scheme.isDark ? 30.0 : 90.0;
        } else if (scheme.variant == Variant.TONAL_SPOT) {
          if (scheme.isDark) {
            return _tMinC(
              scheme.primaryPalette,
              lowerBound: 35.0,
              upperBound: 93.0,
            );
          } else {
            return _tMaxC(
              scheme.primaryPalette,
              lowerBound: 0.0,
              upperBound: 90.0,
            );
          }
        } else if (scheme.variant == Variant.EXPRESSIVE) {
          if (scheme.isDark) {
            return _tMinC(
              scheme.primaryPalette,
              lowerBound: 30.0,
              upperBound: 93.0,
            );
          } else {
            return _tMaxC(
              scheme.primaryPalette,
              lowerBound: 78.0,
              upperBound: Hct.isCyan(scheme.primaryPalette.hue) ? 88.0 : 90.0,
            );
          }
        } else {
          // VIBRANT
          if (scheme.isDark) {
            return _tMinC(
              scheme.primaryPalette,
              lowerBound: 66.0,
              upperBound: 93.0,
            );
          } else {
            return _tMaxC(
              scheme.primaryPalette,
              lowerBound: 66.0,
              upperBound: Hct.isCyan(scheme.primaryPalette.hue) ? 88.0 : 93.0,
            );
          }
        }
      },
      isBackground: true,
      background: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          return scheme.isDark ? surfaceBright : surfaceDim;
        } else {
          return surfaceContainerHigh;
        }
      },
      toneDeltaPair: (scheme) {
        if (scheme.platform == Platform.WATCH) {
          return ToneDeltaPair(
            primaryContainer,
            primaryDim,
            10.0,
            TonePolarity.DARKER,
            constraint: DeltaConstraint.FARTHER,
          );
        } else {
          return null;
        }
      },
      contrastCurve: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          return scheme.contrastLevel > 0 ? _getContrastCurve(1.5) : null;
        } else {
          return ContrastCurve(1.0, 1.0, 3.0, 4.5);
        }
      },
    );
    return super.primaryContainer.extendSpecVersion(
      SpecVersion.SPEC_2025,
      color2025,
    );
  }

  @override
  DynamicColor get onPrimaryContainer {
    final color2025 = DynamicColor(
      'on_primary_container',
      (scheme) => scheme.primaryPalette,
      background: (_) => primaryContainer,
      contrastCurve: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          return _getContrastCurve(6.0);
        } else {
          return ContrastCurve(3.0, 7.0, 7.0, 11.0);
        }
      },
    );
    return super.onPrimaryContainer.extendSpecVersion(
      SpecVersion.SPEC_2025,
      color2025,
    );
  }

  @override
  DynamicColor get inversePrimary {
    final color2025 = DynamicColor(
      'inverse_primary',
      (scheme) => scheme.primaryPalette,
      tone: (scheme) => _tMaxC(scheme.primaryPalette),
      background: (_) => inverseSurface,
      contrastCurve: (scheme) {
        return scheme.platform == Platform.PHONE
            ? _getContrastCurve(6.0)
            : _getContrastCurve(7.0);
      },
    );
    return super.inversePrimary.extendSpecVersion(
      SpecVersion.SPEC_2025,
      color2025,
    );
  }

  // ////////////////////////////////////////////////////////////////
  // Secondaries [Q] //
  // ////////////////////////////////////////////////////////////////
  @override
  DynamicColor get secondary {
    final color2025 = DynamicColor(
      'secondary',
      (scheme) => scheme.secondaryPalette,
      tone: (scheme) {
        if (scheme.platform == Platform.WATCH) {
          if (scheme.variant == Variant.NEUTRAL) {
            return 90.0;
          } else {
            return _mainTone(scheme.secondaryPalette, 90.0);
          }
        } else if (scheme.variant == Variant.NEUTRAL) {
          if (scheme.isDark) {
            return _tMinC(
              scheme.secondaryPalette,
              lowerBound: 0.0,
              upperBound: 98.0,
            );
          } else {
            return _tMaxC(scheme.secondaryPalette);
          }
        } else if (scheme.variant == Variant.VIBRANT) {
          return _tMaxC(
            scheme.secondaryPalette,
            lowerBound: 0.0,
            upperBound: scheme.isDark ? 90.0 : 98.0,
          );
        } else {
          // EXPRESSIVE and TONAL_SPOT
          return scheme.isDark ? 80.0 : _tMaxC(scheme.secondaryPalette);
        }
      },
      isBackground: true,
      background: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          return scheme.isDark ? surfaceBright : surfaceDim;
        } else {
          return surfaceContainerHigh;
        }
      },
      contrastCurve: (scheme) {
        return scheme.platform == Platform.PHONE
            ? _getContrastCurve(4.5)
            : _getContrastCurve(7.0);
      },
      toneDeltaPair: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          return ToneDeltaPair(
            secondaryContainer,
            secondary,
            5.0,
            TonePolarity.RELATIVE_LIGHTER,
            constraint: DeltaConstraint.FARTHER,
          );
        } else {
          return null;
        }
      },
    );
    return super.secondary.extendSpecVersion(SpecVersion.SPEC_2025, color2025);
  }

  @override
  DynamicColor get secondaryDim {
    return DynamicColor(
      'secondary_dim',
      (scheme) => scheme.secondaryPalette,
      tone: (scheme) {
        if (scheme.variant == Variant.NEUTRAL) {
          return 85.0;
        } else if (scheme.platform == Platform.WATCH) {
          return _dimTone(scheme.secondaryPalette, 90.0);
        } else {
          return _tMaxC(
            scheme.secondaryPalette,
            lowerBound: 0.0,
            upperBound: 90.0,
          );
        }
      },
      isBackground: true,
      background: (_) => surfaceContainerHigh,
      contrastCurve: (scheme) {
        if (scheme.platform == Platform.WATCH) {
          return ContrastCurve(4.5, 4.5, 4.5, 4.5);
        } else {
          return _getContrastCurve(4.5);
        }
      },
      toneDeltaPair: (scheme) {
        if (scheme.platform == Platform.WATCH) {
          return null;
        } else {
          return ToneDeltaPair(
            secondaryDim,
            secondary,
            5.0,
            TonePolarity.DARKER,
            constraint: DeltaConstraint.FARTHER,
          );
        }
      },
    );
  }

  @override
  DynamicColor get onSecondary {
    final color2025 = DynamicColor(
      'on_secondary',
      (scheme) => scheme.secondaryPalette,
      background: (scheme) {
        return scheme.platform == Platform.PHONE ? secondary : secondaryDim;
      },
      contrastCurve: (scheme) {
        return scheme.platform == Platform.PHONE
            ? _getContrastCurve(6.0)
            : _getContrastCurve(7.0);
      },
    );
    return super.onSecondary.extendSpecVersion(
      SpecVersion.SPEC_2025,
      color2025,
    );
  }

  @override
  DynamicColor get secondaryContainer {
    final color2025 = DynamicColor(
      'secondary_container',
      (scheme) => scheme.secondaryPalette,
      tone: (scheme) {
        if (scheme.platform == Platform.WATCH) {
          return 30.0;
        } else if (scheme.variant == Variant.VIBRANT) {
          if (scheme.isDark) {
            return _tMinC(
              scheme.secondaryPalette,
              lowerBound: 30.0,
              upperBound: 40.0,
            );
          } else {
            return _tMaxC(
              scheme.secondaryPalette,
              lowerBound: 84.0,
              upperBound: 90.0,
            );
          }
        } else if (scheme.variant == Variant.EXPRESSIVE) {
          return scheme.isDark
              ? 15.0
              : _tMaxC(
                  scheme.secondaryPalette,
                  lowerBound: 90.0,
                  upperBound: 95.0,
                );
        } else {
          return scheme.isDark ? 25.0 : 90.0;
        }
      },
      isBackground: true,
      background: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          return scheme.isDark ? surfaceBright : surfaceDim;
        } else {
          return surfaceContainerHigh;
        }
      },
      toneDeltaPair: (scheme) {
        if (scheme.platform == Platform.WATCH) {
          return ToneDeltaPair(
            secondaryContainer,
            // Kotlin: secondaryDim!! (non-null here already).
            secondaryDim,
            10.0,
            TonePolarity.DARKER,
            constraint: DeltaConstraint.FARTHER,
          );
        } else {
          return null;
        }
      },
      contrastCurve: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          return scheme.contrastLevel > 0 ? _getContrastCurve(1.5) : null;
        } else {
          return ContrastCurve(1.0, 1.0, 3.0, 4.5);
        }
      },
    );
    return super.secondaryContainer.extendSpecVersion(
      SpecVersion.SPEC_2025,
      color2025,
    );
  }

  @override
  DynamicColor get onSecondaryContainer {
    final color2025 = DynamicColor(
      'on_secondary_container',
      (scheme) => scheme.secondaryPalette,
      background: (_) => secondaryContainer,
      contrastCurve: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          return _getContrastCurve(6.0);
        } else {
          return ContrastCurve(3.0, 7.0, 7.0, 11.0);
        }
      },
    );
    return super.onSecondaryContainer.extendSpecVersion(
      SpecVersion.SPEC_2025,
      color2025,
    );
  }

  // ////////////////////////////////////////////////////////////////
  // Tertiaries [T] //
  // ////////////////////////////////////////////////////////////////
  @override
  DynamicColor get tertiary {
    final color2025 = DynamicColor(
      'tertiary',
      (scheme) => scheme.tertiaryPalette,
      tone: (scheme) {
        if (scheme.platform == Platform.WATCH) {
          return _mainTone(
            scheme.tertiaryPalette,
            scheme.variant == Variant.TONAL_SPOT ? 90.0 : 100.0,
          );
        } else if (scheme.variant == Variant.EXPRESSIVE ||
            scheme.variant == Variant.VIBRANT) {
          return _tMaxC(
            scheme.tertiaryPalette,
            lowerBound: 0.0,
            upperBound: Hct.isCyan(scheme.tertiaryPalette.hue)
                ? 88.0
                : scheme.isDark
                ? 98.0
                : 100.0,
          );
        } else {
          // NEUTRAL and TONAL_SPOT
          if (scheme.isDark) {
            return _tMaxC(
              scheme.tertiaryPalette,
              lowerBound: 0.0,
              upperBound: 98.0,
            );
          } else {
            return _tMaxC(scheme.tertiaryPalette);
          }
        }
      },
      isBackground: true,
      background: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          return scheme.isDark ? surfaceBright : surfaceDim;
        } else {
          return surfaceContainerHigh;
        }
      },
      contrastCurve: (scheme) {
        return scheme.platform == Platform.PHONE
            ? _getContrastCurve(4.5)
            : _getContrastCurve(7.0);
      },
      toneDeltaPair: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          return ToneDeltaPair(
            tertiaryContainer,
            tertiary,
            5.0,
            TonePolarity.RELATIVE_LIGHTER,
            constraint: DeltaConstraint.FARTHER,
          );
        } else {
          return null;
        }
      },
    );
    return super.tertiary.extendSpecVersion(SpecVersion.SPEC_2025, color2025);
  }

  @override
  DynamicColor get tertiaryDim {
    return DynamicColor(
      'tertiary_dim',
      (scheme) => scheme.tertiaryPalette,
      tone: (scheme) {
        if (scheme.platform == Platform.WATCH) {
          return _dimTone(
            scheme.tertiaryPalette,
            scheme.variant == Variant.TONAL_SPOT ? 90.0 : 100.0,
          );
        } else if (scheme.variant == Variant.TONAL_SPOT) {
          return _tMaxC(
            scheme.tertiaryPalette,
            lowerBound: 0.0,
            upperBound: 90.0,
          );
        } else {
          return _tMaxC(scheme.tertiaryPalette);
        }
      },
      isBackground: true,
      background: (_) => surfaceContainerHigh,
      contrastCurve: (scheme) {
        if (scheme.platform == Platform.WATCH) {
          return ContrastCurve(4.5, 4.5, 4.5, 4.5);
        } else {
          return _getContrastCurve(4.5);
        }
      },
      toneDeltaPair: (scheme) {
        if (scheme.platform == Platform.WATCH) {
          return null;
        } else {
          return ToneDeltaPair(
            tertiaryDim,
            tertiary,
            5.0,
            TonePolarity.DARKER,
            constraint: DeltaConstraint.FARTHER,
          );
        }
      },
    );
  }

  @override
  DynamicColor get onTertiary {
    final color2025 = DynamicColor(
      'on_tertiary',
      (scheme) => scheme.tertiaryPalette,
      background: (scheme) {
        return scheme.platform == Platform.PHONE ? tertiary : tertiaryDim;
      },
      contrastCurve: (scheme) {
        return scheme.platform == Platform.PHONE
            ? _getContrastCurve(6.0)
            : _getContrastCurve(7.0);
      },
    );
    return super.onTertiary.extendSpecVersion(SpecVersion.SPEC_2025, color2025);
  }

  @override
  DynamicColor get tertiaryContainer {
    final color2025 = DynamicColor(
      'tertiary_container',
      (scheme) => scheme.tertiaryPalette,
      tone: (scheme) {
        if (scheme.platform == Platform.WATCH) {
          return _containerTone(
            scheme.tertiaryPalette,
            scheme.variant == Variant.TONAL_SPOT ? 90.0 : 100.0,
          );
        } else if (scheme.variant == Variant.NEUTRAL) {
          if (scheme.isDark) {
            return _tMaxC(
              scheme.tertiaryPalette,
              lowerBound: 0.0,
              upperBound: 93.0,
            );
          } else {
            return _tMaxC(
              scheme.tertiaryPalette,
              lowerBound: 0.0,
              upperBound: 96.0,
            );
          }
        } else if (scheme.variant == Variant.TONAL_SPOT) {
          return _tMaxC(
            scheme.tertiaryPalette,
            lowerBound: 0.0,
            upperBound: scheme.isDark ? 93.0 : 100.0,
          );
        } else if (scheme.variant == Variant.EXPRESSIVE) {
          return _tMaxC(
            scheme.tertiaryPalette,
            lowerBound: 75.0,
            upperBound: Hct.isCyan(scheme.tertiaryPalette.hue)
                ? 88.0
                : scheme.isDark
                ? 93.0
                : 100.0,
          );
        } else {
          // VIBRANT
          if (scheme.isDark) {
            return _tMaxC(
              scheme.tertiaryPalette,
              lowerBound: 0.0,
              upperBound: 93.0,
            );
          } else {
            return _tMaxC(
              scheme.tertiaryPalette,
              lowerBound: 72.0,
              upperBound: 100.0,
            );
          }
        }
      },
      isBackground: true,
      background: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          return scheme.isDark ? surfaceBright : surfaceDim;
        } else {
          return surfaceContainerHigh;
        }
      },
      contrastCurve: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          return scheme.contrastLevel > 0 ? _getContrastCurve(1.5) : null;
        } else {
          return ContrastCurve(1.0, 1.0, 3.0, 4.5);
        }
      },
    );
    return super.tertiaryContainer.extendSpecVersion(
      SpecVersion.SPEC_2025,
      color2025,
    );
  }

  @override
  DynamicColor get onTertiaryContainer {
    final color2025 = DynamicColor(
      'on_tertiary_container',
      (scheme) => scheme.tertiaryPalette,
      background: (_) => tertiaryContainer,
      contrastCurve: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          return _getContrastCurve(6.0);
        } else {
          return ContrastCurve(3.0, 7.0, 7.0, 11.0);
        }
      },
    );
    return super.onTertiaryContainer.extendSpecVersion(
      SpecVersion.SPEC_2025,
      color2025,
    );
  }

  // ////////////////////////////////////////////////////////////////
  // Errors [E] //
  // ////////////////////////////////////////////////////////////////
  @override
  DynamicColor get error {
    final color2025 = DynamicColor(
      'error',
      (scheme) => scheme.errorPalette,
      tone: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          if (scheme.isDark) {
            return _tMinC(
              scheme.errorPalette,
              lowerBound: 0.0,
              upperBound: 98.0,
            );
          } else {
            return _tMaxC(scheme.errorPalette);
          }
        } else {
          final startingTone = DynamicColor.foregroundTone(25.0, 7.0);
          return _findDesiredChromaByTone(
            scheme.errorPalette.hue,
            scheme.errorPalette.chroma,
            startingTone,
            100.0,
          );
        }
      },
      isBackground: true,
      background: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          return scheme.isDark ? surfaceBright : surfaceDim;
        } else {
          return surfaceContainerHigh;
        }
      },
      contrastCurve: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          return _getContrastCurve(4.5);
        } else {
          return ContrastCurve(3.0, 7.0, 7.0, 7.0);
        }
      },
      toneDeltaPair: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          return ToneDeltaPair(
            errorContainer,
            error,
            5.0,
            TonePolarity.RELATIVE_LIGHTER,
            constraint: DeltaConstraint.FARTHER,
          );
        } else {
          return null;
        }
      },
    );
    return super.error.extendSpecVersion(SpecVersion.SPEC_2025, color2025);
  }

  @override
  DynamicColor get errorDim {
    return DynamicColor(
      'error_dim',
      (scheme) => scheme.errorPalette,
      tone: (scheme) => _tMinC(scheme.errorPalette),
      isBackground: true,
      background: (_) => surfaceContainerHigh,
      contrastCurve: (_) => _getContrastCurve(4.5),
      toneDeltaPair: (_) {
        return ToneDeltaPair(
          errorDim,
          error,
          5.0,
          TonePolarity.DARKER,
          constraint: DeltaConstraint.FARTHER,
        );
      },
    );
  }

  @override
  DynamicColor get onError {
    final color2025 = DynamicColor(
      'on_error',
      (scheme) => scheme.errorPalette,
      background: (scheme) =>
          scheme.platform == Platform.PHONE ? error : errorDim,
      contrastCurve: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          return _getContrastCurve(6.0);
        } else {
          return ContrastCurve(4.5, 7.0, 11.0, 21.0);
        }
      },
    );
    return super.onError.extendSpecVersion(SpecVersion.SPEC_2025, color2025);
  }

  @override
  DynamicColor get errorContainer {
    final color2025 = DynamicColor(
      'error_container',
      (scheme) => scheme.errorPalette,
      tone: (scheme) {
        if (scheme.platform == Platform.WATCH) {
          return 30.0;
        } else {
          if (scheme.isDark) {
            return _tMinC(
              scheme.errorPalette,
              lowerBound: 30.0,
              upperBound: 93.0,
            );
          } else {
            return _tMaxC(
              scheme.errorPalette,
              lowerBound: 0.0,
              upperBound: 90.0,
            );
          }
        }
      },
      isBackground: true,
      background: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          return scheme.isDark ? surfaceBright : surfaceDim;
        } else {
          return surfaceContainerHigh;
        }
      },
      toneDeltaPair: (scheme) {
        if (scheme.platform == Platform.WATCH) {
          return ToneDeltaPair(
            errorContainer,
            // Kotlin: errorDim!! (non-null here already).
            errorDim,
            10.0,
            TonePolarity.DARKER,
            constraint: DeltaConstraint.FARTHER,
          );
        } else {
          return null;
        }
      },
      contrastCurve: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          return scheme.contrastLevel > 0 ? _getContrastCurve(1.5) : null;
        } else {
          return ContrastCurve(1.0, 1.0, 3.0, 4.5);
        }
      },
    );
    return super.errorContainer.extendSpecVersion(
      SpecVersion.SPEC_2025,
      color2025,
    );
  }

  @override
  DynamicColor get onErrorContainer {
    final color2025 = DynamicColor(
      'on_error_container',
      (scheme) => scheme.errorPalette,
      background: (_) => errorContainer,
      contrastCurve: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          return _getContrastCurve(4.5);
        } else {
          return ContrastCurve(3.0, 7.0, 7.0, 11.0);
        }
      },
    );
    return super.onErrorContainer.extendSpecVersion(
      SpecVersion.SPEC_2025,
      color2025,
    );
  }

  // ////////////////////////////////////////////////////////////////
  // Primary Fixed Colors [PF] //
  // ////////////////////////////////////////////////////////////////
  @override
  DynamicColor get primaryFixed {
    final color2025 = DynamicColor(
      'primary_fixed',
      (scheme) => scheme.primaryPalette,
      tone: (scheme) {
        if (scheme.platform == Platform.WATCH) {
          if (scheme.variant == Variant.NEUTRAL) {
            return 90.0;
          } else {
            return _mainTone(
              scheme.primaryPalette,
              scheme.variant == Variant.TONAL_SPOT ? 90.0 : 100.0,
            );
          }
        } else {
          final tempS = DynamicScheme.from(scheme, false, 0.0);
          return primaryContainer.getTone(tempS);
        }
      },
      isBackground: true,
      background: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          return scheme.isDark ? surfaceBright : surfaceDim;
        } else {
          return surfaceContainerHigh;
        }
      },
      contrastCurve: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          return scheme.contrastLevel > 0 ? _getContrastCurve(1.5) : null;
        } else {
          return ContrastCurve(7.0, 7.0, 7.0, 7.0);
        }
      },
    );
    return super.primaryFixed.extendSpecVersion(
      SpecVersion.SPEC_2025,
      color2025,
    );
  }

  @override
  DynamicColor get primaryFixedDim {
    final color2025 = DynamicColor(
      'primary_fixed_dim',
      (scheme) => scheme.primaryPalette,
      tone: (scheme) {
        if (scheme.platform == Platform.WATCH) {
          if (scheme.variant == Variant.NEUTRAL) {
            return 85.0;
          } else {
            return _dimTone(
              scheme.primaryPalette,
              scheme.variant == Variant.TONAL_SPOT ? 90.0 : 100.0,
            );
          }
        } else {
          return primaryFixed.getTone(scheme);
        }
      },
      isBackground: true,
      background: (scheme) {
        return scheme.platform == Platform.WATCH ? surfaceContainerHigh : null;
      },
      contrastCurve: (scheme) {
        return scheme.platform == Platform.WATCH
            ? ContrastCurve(4.5, 4.5, 4.5, 4.5)
            : null;
      },
      toneDeltaPair: (scheme) {
        if (scheme.platform == Platform.WATCH) {
          return null;
        } else {
          return ToneDeltaPair(
            primaryFixedDim,
            primaryFixed,
            5.0,
            TonePolarity.DARKER,
            constraint: DeltaConstraint.EXACT,
          );
        }
      },
    );
    return super.primaryFixedDim.extendSpecVersion(
      SpecVersion.SPEC_2025,
      color2025,
    );
  }

  @override
  DynamicColor get onPrimaryFixed {
    final color2025 = DynamicColor(
      'on_primary_fixed',
      (scheme) => scheme.primaryPalette,
      background: (_) => primaryFixedDim,
      secondBackground: (scheme) {
        return scheme.platform == Platform.WATCH ? primaryFixed : null;
      },
      contrastCurve: (scheme) {
        if (scheme.platform == Platform.WATCH) {
          return ContrastCurve(4.5, 7.0, 11.0, 21.0);
        } else {
          return _getContrastCurve(7.0);
        }
      },
    );
    return super.onPrimaryFixed.extendSpecVersion(
      SpecVersion.SPEC_2025,
      color2025,
    );
  }

  @override
  DynamicColor get onPrimaryFixedVariant {
    final color2025 = DynamicColor(
      'on_primary_fixed_variant',
      (scheme) => scheme.primaryPalette,
      tone: (scheme) {
        if (scheme.platform == Platform.WATCH) {
          return 30.0;
        } else {
          return DynamicColor.getInitialToneFromBackground(
            (_) => primaryFixedDim,
          )(scheme);
        }
      },
      background: (_) => primaryFixedDim,
      secondBackground: (scheme) {
        return scheme.platform == Platform.WATCH ? primaryFixed : null;
      },
      contrastCurve: (scheme) {
        if (scheme.platform == Platform.WATCH) {
          return ContrastCurve(3.0, 4.5, 7.0, 11.0);
        } else {
          return _getContrastCurve(4.5);
        }
      },
    );
    return super.onPrimaryFixedVariant.extendSpecVersion(
      SpecVersion.SPEC_2025,
      color2025,
    );
  }

  // ////////////////////////////////////////////////////////////////
  // Secondary Fixed Colors [QF] //
  // ////////////////////////////////////////////////////////////////
  @override
  DynamicColor get secondaryFixed {
    final color2025 = DynamicColor(
      'secondary_fixed',
      (scheme) => scheme.secondaryPalette,
      tone: (scheme) {
        if (scheme.platform == Platform.WATCH) {
          if (scheme.variant == Variant.NEUTRAL) {
            return 90.0;
          } else {
            return _mainTone(scheme.secondaryPalette, 90.0);
          }
        } else {
          final tempS = DynamicScheme.from(scheme, false, 0.0);
          return secondaryContainer.getTone(tempS);
        }
      },
      isBackground: true,
      background: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          return scheme.isDark ? surfaceBright : surfaceDim;
        } else {
          return surfaceContainerHigh;
        }
      },
      contrastCurve: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          return scheme.contrastLevel > 0 ? _getContrastCurve(1.5) : null;
        } else {
          return ContrastCurve(7.0, 7.0, 7.0, 7.0);
        }
      },
    );
    return super.secondaryFixed.extendSpecVersion(
      SpecVersion.SPEC_2025,
      color2025,
    );
  }

  @override
  DynamicColor get secondaryFixedDim {
    final color2025 = DynamicColor(
      'secondary_fixed_dim',
      (scheme) => scheme.secondaryPalette,
      tone: (scheme) {
        if (scheme.platform == Platform.WATCH) {
          if (scheme.variant == Variant.NEUTRAL) {
            return 85.0;
          } else {
            return _dimTone(scheme.secondaryPalette, 90.0);
          }
        } else {
          return secondaryFixed.getTone(scheme);
        }
      },
      isBackground: true,
      background: (scheme) {
        return scheme.platform == Platform.WATCH ? surfaceContainerHigh : null;
      },
      contrastCurve: (scheme) {
        return scheme.platform == Platform.WATCH
            ? ContrastCurve(4.5, 4.5, 4.5, 4.5)
            : null;
      },
      toneDeltaPair: (scheme) {
        if (scheme.platform == Platform.WATCH) {
          return null;
        } else {
          return ToneDeltaPair(
            secondaryFixedDim,
            secondaryFixed,
            5.0,
            TonePolarity.DARKER,
            constraint: DeltaConstraint.EXACT,
          );
        }
      },
    );
    return super.secondaryFixedDim.extendSpecVersion(
      SpecVersion.SPEC_2025,
      color2025,
    );
  }

  @override
  DynamicColor get onSecondaryFixed {
    final color2025 = DynamicColor(
      'on_secondary_fixed',
      (scheme) => scheme.secondaryPalette,
      background: (_) => secondaryFixedDim,
      secondBackground: (scheme) {
        return scheme.platform == Platform.WATCH ? secondaryFixed : null;
      },
      contrastCurve: (scheme) {
        if (scheme.platform == Platform.WATCH) {
          return ContrastCurve(4.5, 7.0, 11.0, 21.0);
        } else {
          return _getContrastCurve(7.0);
        }
      },
    );
    return super.onSecondaryFixed.extendSpecVersion(
      SpecVersion.SPEC_2025,
      color2025,
    );
  }

  @override
  DynamicColor get onSecondaryFixedVariant {
    final color2025 = DynamicColor(
      'on_secondary_fixed_variant',
      (scheme) => scheme.secondaryPalette,
      tone: (scheme) {
        if (scheme.platform == Platform.WATCH) {
          return 30.0;
        } else {
          return DynamicColor.getInitialToneFromBackground(
            (_) => secondaryFixedDim,
          )(scheme);
        }
      },
      background: (_) => secondaryFixedDim,
      secondBackground: (scheme) {
        return scheme.platform == Platform.WATCH ? secondaryFixed : null;
      },
      contrastCurve: (scheme) {
        if (scheme.platform == Platform.WATCH) {
          return ContrastCurve(3.0, 4.5, 7.0, 11.0);
        } else {
          return _getContrastCurve(4.5);
        }
      },
    );
    return super.onSecondaryFixedVariant.extendSpecVersion(
      SpecVersion.SPEC_2025,
      color2025,
    );
  }

  // ////////////////////////////////////////////////////////////////
  // Tertiary Fixed Colors [TF] //
  // ////////////////////////////////////////////////////////////////
  @override
  DynamicColor get tertiaryFixed {
    final color2025 = DynamicColor(
      'tertiary_fixed',
      (scheme) => scheme.tertiaryPalette,
      tone: (scheme) {
        if (scheme.platform == Platform.WATCH) {
          return _mainTone(
            scheme.tertiaryPalette,
            scheme.variant == Variant.TONAL_SPOT ? 90.0 : 100.0,
          );
        } else {
          final tempS = DynamicScheme.from(scheme, false, 0.0);
          return tertiaryContainer.getTone(tempS);
        }
      },
      isBackground: true,
      background: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          return scheme.isDark ? surfaceBright : surfaceDim;
        } else {
          return surfaceContainerHigh;
        }
      },
      contrastCurve: (scheme) {
        if (scheme.platform == Platform.PHONE) {
          return scheme.contrastLevel > 0 ? _getContrastCurve(1.5) : null;
        } else {
          return ContrastCurve(7.0, 7.0, 7.0, 7.0);
        }
      },
    );
    return super.tertiaryFixed.extendSpecVersion(
      SpecVersion.SPEC_2025,
      color2025,
    );
  }

  @override
  DynamicColor get tertiaryFixedDim {
    final color2025 = DynamicColor(
      'tertiary_fixed_dim',
      (scheme) => scheme.tertiaryPalette,
      tone: (scheme) {
        if (scheme.platform == Platform.WATCH) {
          return _dimTone(
            scheme.tertiaryPalette,
            scheme.variant == Variant.TONAL_SPOT ? 90.0 : 100.0,
          );
        } else {
          return tertiaryFixed.getTone(scheme);
        }
      },
      isBackground: true,
      background: (scheme) {
        return scheme.platform == Platform.WATCH ? surfaceContainerHigh : null;
      },
      contrastCurve: (scheme) {
        return scheme.platform == Platform.WATCH
            ? ContrastCurve(4.5, 4.5, 4.5, 4.5)
            : null;
      },
      toneDeltaPair: (scheme) {
        if (scheme.platform == Platform.WATCH) {
          return null;
        } else {
          return ToneDeltaPair(
            tertiaryFixedDim,
            tertiaryFixed,
            5.0,
            TonePolarity.DARKER,
            constraint: DeltaConstraint.EXACT,
          );
        }
      },
    );
    return super.tertiaryFixedDim.extendSpecVersion(
      SpecVersion.SPEC_2025,
      color2025,
    );
  }

  @override
  DynamicColor get onTertiaryFixed {
    final color2025 = DynamicColor(
      'on_tertiary_fixed',
      (scheme) => scheme.tertiaryPalette,
      background: (_) => tertiaryFixedDim,
      secondBackground: (scheme) {
        return scheme.platform == Platform.WATCH ? tertiaryFixed : null;
      },
      contrastCurve: (scheme) {
        if (scheme.platform == Platform.WATCH) {
          return ContrastCurve(4.5, 7.0, 11.0, 21.0);
        } else {
          return _getContrastCurve(7.0);
        }
      },
    );
    return super.onTertiaryFixed.extendSpecVersion(
      SpecVersion.SPEC_2025,
      color2025,
    );
  }

  @override
  DynamicColor get onTertiaryFixedVariant {
    final color2025 = DynamicColor(
      'on_tertiary_fixed_variant',
      (scheme) => scheme.tertiaryPalette,
      tone: (scheme) {
        if (scheme.platform == Platform.WATCH) {
          return 30.0;
        } else {
          return DynamicColor.getInitialToneFromBackground(
            (_) => tertiaryFixedDim,
          )(scheme);
        }
      },
      background: (_) => tertiaryFixedDim,
      secondBackground: (scheme) {
        return scheme.platform == Platform.WATCH ? tertiaryFixed : null;
      },
      contrastCurve: (scheme) {
        if (scheme.platform == Platform.WATCH) {
          return ContrastCurve(3.0, 4.5, 7.0, 11.0);
        } else {
          return _getContrastCurve(4.5);
        }
      },
    );
    return super.onTertiaryFixedVariant.extendSpecVersion(
      SpecVersion.SPEC_2025,
      color2025,
    );
  }

  // /////////////////////////////////////////////////////////////////
  // Color value calculations //
  // /////////////////////////////////////////////////////////////////
  @override
  Hct getHct(DynamicScheme scheme, DynamicColor color) {
    // This is crucial for aesthetics: we aren't simply taking the standard color
    // and changing its tone for contrast. Rather, we find the tone for contrast, then
    // use the specified chroma from the palette to construct a new color.
    //
    // For example, this enables colors with standard tone of T90, which has limited chroma, to
    // "recover" intended chroma as contrast increases.
    final palette = color.palette(scheme);
    final tone = getTone(scheme, color);
    final chromaMultiplier = color.chromaMultiplier?.call(scheme) ?? 1.0;
    if (chromaMultiplier == 1.0) {
      return palette.getHct(tone);
    }

    final chroma = palette.chroma * chromaMultiplier;
    if (tone == 99.0 && Hct.isYellow(palette.hue)) {
      return TonalPalette.fromHueAndChroma(palette.hue, chroma).getHct(tone);
    }
    return Hct.from(palette.hue, chroma, tone);
  }

  @override
  double getTone(DynamicScheme scheme, DynamicColor color) {
    final toneDeltaPair = color.toneDeltaPair?.call(scheme);

    // Case 0: tone delta pair.
    if (toneDeltaPair != null) {
      final roleA = toneDeltaPair.roleA;
      final roleB = toneDeltaPair.roleB;
      final polarity = toneDeltaPair.polarity;
      final constraint = toneDeltaPair.constraint;
      final absoluteDelta =
          (polarity == TonePolarity.DARKER ||
              (polarity == TonePolarity.RELATIVE_LIGHTER && scheme.isDark) ||
              (polarity == TonePolarity.RELATIVE_DARKER && !scheme.isDark))
          ? -toneDeltaPair.delta
          : toneDeltaPair.delta;
      final amRoleA = color.name == roleA.name;
      final selfRole = amRoleA ? roleA : roleB;
      final referenceRole = amRoleA ? roleB : roleA;
      var selfTone = selfRole.tone(scheme);
      final referenceTone = referenceRole.getTone(scheme);
      final relativeDelta = absoluteDelta * (amRoleA ? 1 : -1);
      switch (constraint) {
        case DeltaConstraint.EXACT:
          selfTone = (referenceTone + relativeDelta)
              .clamp(0.0, 100.0)
              .toDouble();
        case DeltaConstraint.NEARER:
          if (relativeDelta > 0) {
            selfTone = selfTone
                .clamp(referenceTone, referenceTone + relativeDelta)
                .clamp(0.0, 100.0)
                .toDouble();
          } else {
            selfTone = selfTone
                .clamp(referenceTone + relativeDelta, referenceTone)
                .clamp(0.0, 100.0)
                .toDouble();
          }
        case DeltaConstraint.FARTHER:
          if (relativeDelta > 0) {
            selfTone = selfTone
                .clamp(referenceTone + relativeDelta, 100.0)
                .toDouble();
          } else {
            selfTone = selfTone
                .clamp(0.0, referenceTone + relativeDelta)
                .toDouble();
          }
      }
      final background = color.background?.call(scheme);
      final contrastCurve = color.contrastCurve?.call(scheme);
      if (background != null && contrastCurve != null) {
        final bgTone = background.getTone(scheme);
        final selfContrast = contrastCurve.get(scheme.contrastLevel);
        selfTone =
            (Contrast.ratioOfTones(bgTone, selfTone) >= selfContrast &&
                scheme.contrastLevel >= 0)
            ? selfTone
            : DynamicColor.foregroundTone(bgTone, selfContrast);
      }

      // This can avoid the awkward tones for background colors including the access fixed colors.
      // Accent fixed dim colors should not be adjusted.
      if (scheme.platform == Platform.PHONE &&
          color.isBackground &&
          !color.name.endsWith('_fixed_dim')) {
        selfTone = (selfTone >= 57)
            ? selfTone.clamp(65.0, 100.0).toDouble()
            : selfTone.clamp(0.0, 49.0).toDouble();
      }
      return selfTone;
    } else {
      // Case 1: No tone delta pair; just solve for itself.
      var answer = color.tone(scheme);
      final background = color.background?.call(scheme);
      final contrastCurve = color.contrastCurve?.call(scheme);
      if (background == null || contrastCurve == null) {
        return answer; // No adjustment for colors with no background.
      }
      final bgTone = background.getTone(scheme);
      final desiredRatio = contrastCurve.get(scheme.contrastLevel);

      // Recalculate the tone from desired contrast ratio if the current
      // contrast ratio is not enough or desired contrast level is decreasing
      // (<0).
      answer =
          (Contrast.ratioOfTones(bgTone, answer) >= desiredRatio &&
              scheme.contrastLevel >= 0)
          ? answer
          : DynamicColor.foregroundTone(bgTone, desiredRatio);

      // This can avoid the awkward tones for background colors including the access fixed colors.
      // Accent fixed dim colors should not be adjusted.
      if (scheme.platform == Platform.PHONE &&
          color.isBackground &&
          !color.name.endsWith('_fixed_dim')) {
        answer = (answer >= 57)
            ? answer.clamp(65.0, 100.0).toDouble()
            : answer.clamp(0.0, 49.0).toDouble();
      } else if (scheme.platform == Platform.WATCH &&
          color.isBackground &&
          50 <= answer &&
          answer < 60) {
        answer = Contrast.ratioOfTones(49.0, bgTone) >= desiredRatio
            ? 49.0
            : 60.0;
      }
      final secondBackground = color.secondBackground?.call(scheme);
      if (secondBackground == null) {
        return answer;
      }

      // Case 2: Adjust for dual backgrounds.
      final bgTone1 = background.getTone(scheme);
      final bgTone2 = secondBackground.getTone(scheme);
      final upper = math.max(bgTone1, bgTone2);
      final lower = math.min(bgTone1, bgTone2);
      if (Contrast.ratioOfTones(upper, answer) >= desiredRatio &&
          Contrast.ratioOfTones(lower, answer) >= desiredRatio) {
        return answer;
      }

      // The darkest light tone that satisfies the desired ratio,
      // or -1 if such ratio cannot be reached.
      final lightOption = Contrast.lighter(upper, desiredRatio);

      // The lightest dark tone that satisfies the desired ratio,
      // or -1 if such ratio cannot be reached.
      final darkOption = Contrast.darker(lower, desiredRatio);

      // Tones suitable for the foreground.
      final availables = <double>[];
      if (lightOption != null) {
        availables.add(lightOption);
      }
      if (darkOption != null) {
        availables.add(darkOption);
      }
      final prefersLight =
          DynamicColor.tonePrefersLightForeground(bgTone1) ||
          DynamicColor.tonePrefersLightForeground(bgTone2);
      if (prefersLight) {
        return lightOption ?? 100.0;
      }
      if (availables.length == 1) {
        return availables[0];
      } else if (darkOption == null) {
        return 0.0;
      } else {
        return darkOption;
      }
    }
  }

  // ////////////////////////////////////////////////////////////////
  // Scheme Palettes //
  // ////////////////////////////////////////////////////////////////
  @override
  TonalPalette getPrimaryPalette(
    Variant variant,
    Hct sourceColorHct,
    bool isDark,
    Platform platform,
    double contrastLevel,
  ) {
    return switch (variant) {
      Variant.NEUTRAL => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        platform == Platform.PHONE
            ? (Hct.isBlue(sourceColorHct.hue) ? 12.0 : 8.0)
            : _isWatchBlueHue(sourceColorHct)
            ? 16.0
            : 12.0,
      ),
      Variant.TONAL_SPOT => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        platform == Platform.PHONE && isDark ? 26.0 : 32.0,
      ),
      Variant.EXPRESSIVE => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        platform == Platform.PHONE ? (isDark ? 36.0 : 48.0) : 40.0,
      ),
      Variant.VIBRANT => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        platform == Platform.PHONE ? 74.0 : 48.0,
      ),
      Variant.CONTENT =>
        platform == Platform.WATCH
            ? TonalPalette.fromHueAndChroma(
                sourceColorHct.hue,
                sourceColorHct.chroma,
              )
            : super.getPrimaryPalette(
                variant,
                sourceColorHct,
                isDark,
                platform,
                contrastLevel,
              ),
      _ => super.getPrimaryPalette(
        variant,
        sourceColorHct,
        isDark,
        platform,
        contrastLevel,
      ),
    };
  }

  @override
  TonalPalette getSecondaryPalette(
    Variant variant,
    Hct sourceColorHct,
    bool isDark,
    Platform platform,
    double contrastLevel,
  ) {
    return switch (variant) {
      Variant.NEUTRAL => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        platform == Platform.PHONE
            ? (Hct.isBlue(sourceColorHct.hue) ? 6.0 : 4.0)
            : _isWatchBlueHue(sourceColorHct)
            ? 10.0
            : 6.0,
      ),
      Variant.TONAL_SPOT => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        16.0,
      ),
      Variant.EXPRESSIVE => TonalPalette.fromHueAndChroma(
        platform == Platform.WATCH
            ? DynamicScheme.getRotatedHue(
                sourceColorHct,
                [0.0, 21.0, 51.0, 121.0, 151.0, 191.0, 271.0, 321.0, 360.0],
                [204.0, 175.0, 155.0, 150.0, 204.0, 260.0, 204.0, 204.0, 204.0],
              )
            : DynamicScheme.getRotatedHue(
                sourceColorHct,
                [0.0, 105.0, 140.0, 204.0, 253.0, 278.0, 300.0, 333.0, 360.0],
                [-160.0, 155.0, -100.0, 96.0, -96.0, -156.0, -165.0, -160.0],
              ),
        platform == Platform.PHONE ? (isDark ? 16.0 : 24.0) : 24.0,
      ),
      Variant.VIBRANT => TonalPalette.fromHueAndChroma(
        platform == Platform.WATCH
            ? DynamicScheme.getRotatedHue(
                sourceColorHct,
                [0.0, 41.0, 61.0, 101.0, 131.0, 181.0, 251.0, 301.0, 360.0],
                [-14.0, 0.0, 355.0, 357.0, 0.0, 3.0, 10.0, 331.0, 331.0],
              )
            : DynamicScheme.getRotatedHue(
                sourceColorHct,
                [0.0, 38.0, 105.0, 140.0, 333.0, 360.0],
                [-14.0, 10.0, -14.0, 10.0, -14.0],
              ),
        platform == Platform.PHONE ? 56.0 : 36.0,
      ),
      Variant.CONTENT =>
        platform == Platform.WATCH
            ? TonalPalette.fromHueAndChroma(
                sourceColorHct.hue,
                (sourceColorHct.chroma * 0.5).clamp(16.0, 36.0).toDouble(),
              )
            : super.getSecondaryPalette(
                variant,
                sourceColorHct,
                isDark,
                platform,
                contrastLevel,
              ),
      _ => super.getSecondaryPalette(
        variant,
        sourceColorHct,
        isDark,
        platform,
        contrastLevel,
      ),
    };
  }

  @override
  TonalPalette getTertiaryPalette(
    Variant variant,
    Hct sourceColorHct,
    bool isDark,
    Platform platform,
    double contrastLevel,
  ) {
    return switch (variant) {
      Variant.NEUTRAL => TonalPalette.fromHueAndChroma(
        platform == Platform.WATCH
            ? DynamicScheme.getRotatedHue(
                sourceColorHct,
                [0.0, 41.0, 61.0, 101.0, 131.0, 181.0, 250.0, 270.0, 360.0],
                [25.0, 25.0, 26.0, 25.0, -39.0, 25.0, 28.0, 25.0, 25.0],
              )
            : DynamicScheme.getRotatedHue(
                sourceColorHct,
                [0.0, 38.0, 105.0, 161.0, 204.0, 278.0, 333.0, 360.0],
                [-32.0, 26.0, 10.0, -39.0, 24.0, -15.0, -32.0],
              ),
        platform == Platform.PHONE ? 20.0 : 36.0,
      ),
      Variant.TONAL_SPOT => TonalPalette.fromHueAndChroma(
        platform == Platform.WATCH
            ? DynamicScheme.getRotatedHue(
                sourceColorHct,
                [0.0, 40.0, 101.0, 210.0, 301.0, 360.0],
                [-32.0, 32.0, -32.0, 32.0, -32.0, -32.0],
              )
            : DynamicScheme.getRotatedHue(
                sourceColorHct,
                [0.0, 20.0, 71.0, 161.0, 333.0, 360.0],
                [-40.0, 48.0, -32.0, 40.0, -32.0],
              ),
        platform == Platform.PHONE ? 28.0 : 32.0,
      ),
      Variant.EXPRESSIVE => TonalPalette.fromHueAndChroma(
        platform == Platform.WATCH
            ? DynamicScheme.getRotatedHue(
                sourceColorHct,
                [0.0, 21.0, 51.0, 121.0, 151.0, 191.0, 271.0, 321.0, 360.0],
                [200.0, 200.0, 160.0, 169.0, 200.0, 220.0, 200.0, 200.0, 200.0],
              )
            : DynamicScheme.getRotatedHue(
                sourceColorHct,
                [0.0, 105.0, 140.0, 204.0, 253.0, 278.0, 300.0, 333.0, 360.0],
                [-165.0, 160.0, -105.0, 101.0, -101.0, -160.0, -170.0, -165.0],
              ),
        48.0,
      ),
      Variant.VIBRANT => TonalPalette.fromHueAndChroma(
        platform == Platform.WATCH
            ? DynamicScheme.getRotatedHue(
                sourceColorHct,
                [0.0, 41.0, 61.0, 101.0, 131.0, 181.0, 251.0, 301.0, 360.0],
                [-72.0, 55.0, 45.0, 50.0, 55.0, 50.0, 62.0, 303.0, 303.0],
              )
            : DynamicScheme.getRotatedHue(
                sourceColorHct,
                [0.0, 38.0, 71.0, 105.0, 140.0, 161.0, 253.0, 333.0, 360.0],
                [-72.0, 35.0, 24.0, -24.0, 62.0, 50.0, 62.0, -72.0],
              ),
        platform == Platform.PHONE ? 56.0 : 48.0,
      ),
      Variant.CONTENT =>
        platform == Platform.WATCH
            ? TonalPalette.fromHueAndChroma(
                DynamicScheme.getRotatedHue(
                  sourceColorHct,
                  [0.0, 40.0, 101.0, 210.0, 301.0, 360.0],
                  [-32.0, 32.0, -32.0, 32.0, -32.0, -32.0],
                ),
                sourceColorHct.chroma,
              )
            : super.getTertiaryPalette(
                variant,
                sourceColorHct,
                isDark,
                platform,
                contrastLevel,
              ),
      _ => super.getTertiaryPalette(
        variant,
        sourceColorHct,
        isDark,
        platform,
        contrastLevel,
      ),
    };
  }

  @override
  TonalPalette getNeutralPalette(
    Variant variant,
    Hct sourceColorHct,
    bool isDark,
    Platform platform,
    double contrastLevel,
  ) {
    return switch (variant) {
      Variant.NEUTRAL => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        platform == Platform.PHONE ? 1.4 : 6.0,
      ),
      Variant.TONAL_SPOT => TonalPalette.fromHueAndChroma(
        sourceColorHct.hue,
        platform == Platform.PHONE ? 5.0 : 10.0,
      ),
      Variant.EXPRESSIVE => TonalPalette.fromHueAndChroma(
        _getExpressiveNeutralHue(sourceColorHct, platform),
        _getExpressiveNeutralChroma(sourceColorHct, isDark, platform),
      ),
      Variant.VIBRANT => TonalPalette.fromHueAndChroma(
        _getVibrantNeutralHue(sourceColorHct, platform),
        _getVibrantNeutralChroma(sourceColorHct, platform),
      ),
      Variant.CONTENT =>
        platform == Platform.WATCH
            ? TonalPalette.fromHueAndChroma(
                sourceColorHct.hue,
                (sourceColorHct.chroma * 0.333).clamp(6.0, 20.0).toDouble(),
              )
            : super.getNeutralPalette(
                variant,
                sourceColorHct,
                isDark,
                platform,
                contrastLevel,
              ),
      _ => super.getNeutralPalette(
        variant,
        sourceColorHct,
        isDark,
        platform,
        contrastLevel,
      ),
    };
  }

  @override
  TonalPalette getNeutralVariantPalette(
    Variant variant,
    Hct sourceColorHct,
    bool isDark,
    Platform platform,
    double contrastLevel,
  ) {
    if (platform == Platform.WATCH) {
      return switch (variant) {
        Variant.NEUTRAL ||
        Variant.TONAL_SPOT ||
        Variant.EXPRESSIVE ||
        Variant.VIBRANT ||
        Variant.CONTENT => getNeutralPalette(
          variant,
          sourceColorHct,
          isDark,
          platform,
          contrastLevel,
        ),
        _ => super.getNeutralVariantPalette(
          variant,
          sourceColorHct,
          isDark,
          platform,
          contrastLevel,
        ),
      };
    }
    switch (variant) {
      case Variant.NEUTRAL:
        return TonalPalette.fromHueAndChroma(
          sourceColorHct.hue,
          (platform == Platform.PHONE ? 1.4 : 6.0) * 2.2,
        );
      case Variant.TONAL_SPOT:
        return TonalPalette.fromHueAndChroma(
          sourceColorHct.hue,
          (platform == Platform.PHONE ? 5.0 : 10.0) * 1.7,
        );
      case Variant.EXPRESSIVE:
        final expressiveNeutralHue = _getExpressiveNeutralHue(
          sourceColorHct,
          platform,
        );
        final expressiveNeutralChroma = _getExpressiveNeutralChroma(
          sourceColorHct,
          isDark,
          platform,
        );
        return TonalPalette.fromHueAndChroma(
          expressiveNeutralHue,
          expressiveNeutralChroma *
              ((expressiveNeutralHue >= 105 && expressiveNeutralHue < 125)
                  ? 1.6
                  : 2.3),
        );
      case Variant.VIBRANT:
        final vibrantNeutralHue = _getVibrantNeutralHue(
          sourceColorHct,
          platform,
        );
        final vibrantNeutralChroma = _getVibrantNeutralChroma(
          sourceColorHct,
          platform,
        );
        return TonalPalette.fromHueAndChroma(
          vibrantNeutralHue,
          vibrantNeutralChroma * 1.29,
        );
      default:
        return super.getNeutralVariantPalette(
          variant,
          sourceColorHct,
          isDark,
          platform,
          contrastLevel,
        );
    }
  }

  @override
  TonalPalette getErrorPalette(
    Variant variant,
    Hct sourceColorHct,
    bool isDark,
    Platform platform,
    double contrastLevel,
  ) {
    final errorHue = DynamicScheme.getPiecewiseValue(
      sourceColorHct,
      [0.0, 3.0, 13.0, 23.0, 33.0, 43.0, 153.0, 273.0, 360.0],
      [12.0, 22.0, 32.0, 12.0, 22.0, 32.0, 22.0, 12.0],
    );
    return switch (variant) {
      Variant.NEUTRAL => TonalPalette.fromHueAndChroma(
        errorHue,
        platform == Platform.PHONE ? 50.0 : 40.0,
      ),
      Variant.TONAL_SPOT => TonalPalette.fromHueAndChroma(
        errorHue,
        platform == Platform.PHONE ? 60.0 : 48.0,
      ),
      Variant.EXPRESSIVE => TonalPalette.fromHueAndChroma(
        errorHue,
        platform == Platform.PHONE ? 64.0 : 48.0,
      ),
      Variant.VIBRANT => TonalPalette.fromHueAndChroma(
        errorHue,
        platform == Platform.PHONE ? 80.0 : 48.0,
      ),
      Variant.CONTENT =>
        platform == Platform.WATCH
            ? TonalPalette.fromHueAndChroma(
                errorHue,
                math.max(40.0, sourceColorHct.chroma),
              )
            : super.getErrorPalette(
                variant,
                sourceColorHct,
                isDark,
                platform,
                contrastLevel,
              ),
      _ => super.getErrorPalette(
        variant,
        sourceColorHct,
        isDark,
        platform,
        contrastLevel,
      ),
    };
  }

  bool _isWatchBlueHue(Hct sourceColorHct) {
    return 250.0 <= sourceColorHct.hue && sourceColorHct.hue <= 270.0;
  }

  double _getExpressiveNeutralHue(Hct sourceColorHct, Platform platform) {
    if (platform == Platform.WATCH) {
      return DynamicScheme.getRotatedHue(
        sourceColorHct,
        [0.0, 21.0, 51.0, 121.0, 151.0, 191.0, 271.0, 321.0, 360.0],
        [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 10.0, 0.0, 0.0],
      );
    }
    return DynamicScheme.getRotatedHue(
      sourceColorHct,
      [0.0, 71.0, 124.0, 253.0, 278.0, 300.0, 360.0],
      [10.0, 0.0, 10.0, 0.0, 10.0, 0.0],
    );
  }

  double _getExpressiveNeutralChroma(
    Hct sourceColorHct,
    bool isDark,
    Platform platform,
  ) {
    final neutralHue = _getExpressiveNeutralHue(sourceColorHct, platform);
    if (platform == Platform.PHONE) {
      if (isDark) {
        return Hct.isYellow(neutralHue) ? 6.0 : 14.0;
      } else {
        return 18.0;
      }
    } else {
      return 12.0;
    }
  }

  double _getVibrantNeutralHue(Hct sourceColorHct, Platform platform) {
    if (platform == Platform.WATCH) {
      return DynamicScheme.getRotatedHue(
        sourceColorHct,
        [0.0, 41.0, 61.0, 101.0, 131.0, 181.0, 251.0, 301.0, 360.0],
        [-14.0, 0.0, 355.0, 357.0, 0.0, 3.0, 10.0, 331.0, 331.0],
      );
    }
    return DynamicScheme.getRotatedHue(
      sourceColorHct,
      [0.0, 38.0, 105.0, 140.0, 333.0, 360.0],
      [-14.0, 10.0, -14.0, 10.0, -14.0],
    );
  }

  double _getVibrantNeutralChroma(Hct sourceColorHct, Platform platform) {
    if (platform == Platform.PHONE) {
      return 28.0;
    } else if (_isWatchBlueHue(sourceColorHct)) {
      return 28.0;
    } else {
      return 20.0;
    }
  }

  bool _isCloseToChroma(Hct hct, double chroma) {
    return (hct.chroma - chroma).abs() < 0.4;
  }

  double _findDesiredChromaByTone(
    double hue,
    double chroma,
    double startingTone,
    double endingTone,
  ) {
    if (endingTone == startingTone) {
      return startingTone;
    }

    var answer = startingTone;
    var potentialAnswer = answer;

    var closestToChroma = Hct.from(hue, chroma, startingTone);
    if (closestToChroma.chroma < chroma &&
        !_isCloseToChroma(closestToChroma, chroma)) {
      while (closestToChroma.chroma < chroma) {
        final increment = endingTone < startingTone ? -1.0 : 1.0;
        potentialAnswer += increment;
        if (potentialAnswer < endingTone && endingTone < startingTone) {
          return answer;
        } else if (potentialAnswer > endingTone && endingTone > startingTone) {
          return answer;
        }
        final potentialSolution = Hct.from(hue, chroma, potentialAnswer);
        if (_isCloseToChroma(potentialSolution, chroma)) {
          return potentialAnswer;
        }

        final potentialDelta = (potentialSolution.chroma - chroma).abs();
        final currentDelta = (closestToChroma.chroma - chroma).abs();
        if (potentialDelta < currentDelta) {
          closestToChroma = potentialSolution;
          answer = potentialAnswer;
        }
      }
    }

    return answer;
  }

  double _mainTone(TonalPalette tonalPalette, double maxTone) {
    final initialTone = maxTone;
    final endingTone = DynamicColor.foregroundTone(25.0, 7.0);
    return _findDesiredChromaByTone(
      tonalPalette.hue,
      tonalPalette.chroma,
      initialTone,
      endingTone,
    );
  }

  double _dimTone(TonalPalette tonalPalette, double maxTone) {
    final initialTone = math.min(
      _mainTone(tonalPalette, maxTone) - 5.0,
      maxTone,
    );
    final endingTone = DynamicColor.foregroundTone(25.0, 4.5);
    return _findDesiredChromaByTone(
      tonalPalette.hue,
      tonalPalette.chroma,
      initialTone,
      endingTone,
    );
  }

  double _containerTone(TonalPalette tonalPalette, double maxTone) {
    final initialTone = math.min(
      _dimTone(tonalPalette, maxTone) - 5.0,
      maxTone,
    );
    final endingTone = DynamicColor.foregroundTone(0.0, 7.0);
    return _findDesiredChromaByTone(
      tonalPalette.hue,
      tonalPalette.chroma,
      initialTone,
      endingTone,
    );
  }

  double _tMaxC(
    TonalPalette palette, {
    double lowerBound = 0.0,
    double upperBound = 100.0,
    double chromaMultiplier = 1.0,
  }) {
    final answer = _findBestToneForChroma(
      palette.hue,
      palette.chroma * chromaMultiplier,
      100.0,
      true,
    );
    return answer.clamp(lowerBound, upperBound).toDouble();
  }

  double _tMinC(
    TonalPalette palette, {
    double lowerBound = 0.0,
    double upperBound = 100.0,
  }) {
    final answer = _findBestToneForChroma(
      palette.hue,
      palette.chroma,
      0.0,
      false,
    );
    return answer.clamp(lowerBound, upperBound).toDouble();
  }

  double _findBestToneForChroma(
    double hue,
    double chroma,
    double tone,
    bool byDecreasingTone,
  ) {
    // Kotlin shadows the parameter with `var tone = tone`; Dart reassigns it.
    var answer = tone;
    var bestCandidate = Hct.from(hue, chroma, answer);
    while (bestCandidate.chroma < chroma) {
      if (tone < 0 || tone > 100) {
        break;
      }
      tone += byDecreasingTone ? -1.0 : 1.0;
      final newCandidate = Hct.from(hue, chroma, tone);
      if (bestCandidate.chroma < newCandidate.chroma) {
        bestCandidate = newCandidate;
        answer = tone;
      }
    }
    return answer;
  }

  ContrastCurve _getContrastCurve(double defaultContrast) {
    return switch (defaultContrast) {
      1.5 => ContrastCurve(1.5, 1.5, 3.0, 5.5),
      3.0 => ContrastCurve(3.0, 3.0, 4.5, 7.0),
      4.5 => ContrastCurve(4.5, 4.5, 7.0, 11.0),
      6.0 => ContrastCurve(6.0, 6.0, 7.0, 11.0),
      7.0 => ContrastCurve(7.0, 7.0, 11.0, 21.0),
      9.0 => ContrastCurve(9.0, 9.0, 11.0, 21.0),
      11.0 => ContrastCurve(11.0, 11.0, 21.0, 21.0),
      21.0 => ContrastCurve(21.0, 21.0, 21.0, 21.0),
      _ => ContrastCurve(defaultContrast, defaultContrast, 7.0, 21.0),
    };
  }
}
