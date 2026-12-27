import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../color/m3e_seed_scheme.dart';
import 'm3e_dynamic_color.dart';
import 'm3e_motion.dart';
import 'm3e_tokens.g.dart';
import 'm3e_typography.dart';

/// Material 3 Expressive [ThemeData] builder.
///
/// Material's own widgets keep the look that Compose Material 3 (1.5) gives
/// the matching composables by default, under `MaterialExpressiveTheme` with
/// Material's standard `Shapes()`, as in the KMP kit. The theme sets a value
/// only where Flutter's own default differs from Compose's; each one names
/// the Compose source it follows.
abstract final class M3ETheme {
  /// The kit's brand seed, `0xFF0B6C7E`: the default `seedColor` of [build],
  /// [light] and [dark].
  static const Color defaultSeedColor = M3ETokens.brandSeedColor;

  /// Builds a complete M3 Expressive light or dark [ThemeData].
  ///
  /// Colours come from, in order: [dynamicColorScheme] when given; the
  /// system's dynamic colours (Android 12+, Material You) when
  /// [useDynamicColor] is true and [M3EDynamicColor.load] has read them; else
  /// [seedColorScheme] from [seedColor] with [schemeVariant]. This mirrors the
  /// KMP kit's `M3ETheme(useDynamicColor = true, seedColor = ...)`.
  ///
  /// Text fields are Compose's default, the filled `TextField`: the theme's
  /// [InputDecorationThemeData.filled] is true. For Compose's
  /// `OutlinedTextField`, give the decoration an [OutlineInputBorder] and
  /// `filled: false`; otherwise the field is drawn filled inside its outline.
  /// The date picker's text input is outlined, as Compose's `DateInput`; the
  /// date range picker's fields stay filled, as Flutter builds them from the
  /// ambient [InputDecorationThemeData] alone.
  ///
  /// Material's widgets take their text from [textTheme] when given, such as
  /// the kit's own scale, [M3ETextTheme.build] (0 letter spacing for mixed
  /// CJK and Latin text, heavier titles); otherwise from Flutter's Material 3
  /// Expressive type scale, which is Compose's `Typography()`. The kit's own
  /// widgets take theirs from its type roles ([M3ETypography]), built from
  /// [M3ETextTheme.build] either way. [fontFamily], when set, is the font of
  /// every style, Material's and the kit's; otherwise the kit's roles are in
  /// the platform's Material font, as the KMP kit's are in Compose's
  /// `FontFamily.SansSerif`, whatever [textTheme] says, its buttons' labels
  /// too.
  ///
  /// The kit's widgets animate with the springs of [motionScheme], which the
  /// theme carries as an extension ([M3EMotionScheme.of] reads it):
  /// Material's expressive scheme by default, as Compose's
  /// `MaterialExpressiveTheme` and the KMP kit's `M3ETheme`.
  static ThemeData build({
    Color seedColor = defaultSeedColor,
    ColorScheme? dynamicColorScheme,
    bool useDynamicColor = true,
    Brightness brightness = Brightness.light,
    DynamicSchemeVariant schemeVariant = DynamicSchemeVariant.expressive,
    TextTheme? textTheme,
    String? fontFamily,
    M3EMotionScheme motionScheme = M3EMotionScheme.expressive,
  }) {
    final bool isLight = brightness == Brightness.light;
    final scheme =
        dynamicColorScheme ??
        (useDynamicColor ? M3EDynamicColor.of(brightness) : null) ??
        seedColorScheme(
          seedColor: seedColor,
          brightness: brightness,
          variant: schemeVariant,
        );
    // Material's widgets: Flutter's M3 Expressive type scale (Compose's
    // Typography()), unless the caller gives one. ThemeData builds the
    // default itself, adapting it to the locale's script.
    final materialTypography = Typography.material2025(
      platform: defaultTargetPlatform,
      colorScheme: scheme,
    );
    final callerTextTheme = textTheme?.apply(
      fontFamily: fontFamily,
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    );
    // The styles the component themes below start from, as ThemeData
    // builds its own: the geometry with the colours and font over it (the
    // other way round, the geometry's `inherit: false` would drop them).
    final materialTextTheme =
        callerTextTheme ??
        materialTypography.englishLike
            .merge(
              isLight ? materialTypography.black : materialTypography.white,
            )
            .apply(fontFamily: fontFamily);
    // The kit's widgets: its roles, from its own scale, in the platform's
    // Material font, as the KMP kit's are in Compose's FontFamily.SansSerif,
    // whatever text theme Material's widgets take. Text would inherit a
    // font, but a button's label style and the text a painter draws have
    // nothing to inherit it from.
    final platformFont =
        (isLight ? materialTypography.black : materialTypography.white)
            .bodyLarge;
    final typography = M3ETypography.from(
      M3ETextTheme.build().apply(
        fontFamily: fontFamily ?? platformFont?.fontFamily,
        fontFamilyFallback: fontFamily == null
            ? platformFont?.fontFamilyFallback
            : null,
      ),
    );

    // Compose's ButtonDefaults.MinWidth x MinHeight, which every button
    // takes (Flutter's own minimum is 64 wide).
    const buttonMinimumSize = Size(58, 40);
    // The disabled label of Button, ElevatedButton, OutlinedButton and
    // TextButton (their *Tokens.DisabledLabelTextColor/Opacity).
    final disabledButtonLabel = scheme.onSurfaceVariant.withValues(alpha: 0.38);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      textTheme: callerTextTheme,
      fontFamily: fontFamily,
      // The Material 3 Expressive typography, whose typeface also covers the
      // emphasized styles (material2021 has none).
      typography: materialTypography,
      extensions: <ThemeExtension<dynamic>>[typography, motionScheme],
      // Compose's ripple(), not the InkSparkle Flutter picks on Android.
      splashFactory: InkRipple.splashFactory,
      // Compose sizes components the same on every platform, with a 48dp
      // minimum touch target (LocalMinimumInteractiveComponentSize); Flutter
      // would shrink both on desktop.
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      // Progress indicators in their 2024 (Expressive) look, which is what
      // Compose draws. The flag is deprecated only because that look will
      // become the default.
      progressIndicatorTheme: ProgressIndicatorThemeData(
        // ignore: deprecated_member_use
        year2023: false,
        // PullToRefreshDefaults.indicatorContainerColor; Flutter's is the
        // page's own `surface`. (Its arrow stays primary: Compose's
        // onSurfaceVariant is RefreshIndicator's `color`, which no theme
        // sets.)
        refreshBackgroundColor: scheme.surfaceContainerHigh,
      ),
      // Page transitions are Flutter's defaults: predictive back on Android,
      // as Compose apps have it, and Cupertino's on iOS and macOS, where the
      // KMP kit follows Apple's own style. (A map naming Android alone sent
      // iOS to the zoom transition.)
      appBarTheme: AppBarThemeData(
        // A TopAppBar without a scrollBehavior keeps its `surface` when
        // content scrolls under it. Flutter's AppBar would turn
        // surfaceContainer, unless the theme names a background, and tint.
        backgroundColor: scheme.surface,
        scrolledUnderElevation: 0,
        // TopAppBar's title is never centred; Flutter centres it on iOS.
        centerTitle: false,
        // Compose's TopAppBar height (AppBarSmallTokens.ContainerHeight), as
        // M3EShellAppBar.height; Flutter's own default, kToolbarHeight, is 56.
        toolbarHeight: 64,
        // TopAppBar ends its actions 4dp in (TopAppBarHorizontalPadding).
        actionsPadding: const EdgeInsetsDirectional.only(end: 4),
        // The system bars as a Compose app has them after
        // `enableEdgeToEdge()`, with the KMP kit's M3ESystemBarsAppearance:
        // transparent (the navigation bar keeps the system's contrast scrim
        // on 3-button navigation), icons for the theme. Android 15 draws
        // every app edge to edge; below it, an app goes edge to edge with
        // `SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge)`.
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: isLight ? Brightness.dark : Brightness.light,
          statusBarBrightness: isLight ? Brightness.light : Brightness.dark,
          systemStatusBarContrastEnforced: false,
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarDividerColor: Colors.transparent,
          systemNavigationBarIconBrightness: isLight
              ? Brightness.dark
              : Brightness.light,
          systemNavigationBarContrastEnforced: true,
        ),
      ),
      // Compose's default text field is the filled TextField
      // (FilledTextFieldTokens), and Flutter's filled decoration draws it:
      // surfaceContainerHighest, 4dp top corners, a 1dp onSurfaceVariant
      // indicator that turns 2dp primary on focus, a floating bodyLarge
      // label. Unfilled, Flutter would draw a bare underline, which Material
      // 3 has no composable for. A field with an OutlineInputBorder needs
      // filled: false, as Compose's OutlinedTextField has no container
      // colour (OutlinedTextFieldDefaults.colors()).
      inputDecorationTheme: const InputDecorationThemeData(filled: true),
      // DatePicker's text input is an OutlinedTextField (DateInput.kt:192).
      // Flutter's date input takes the theme's filled: true, and a date
      // picker theme cannot turn it off (InputDecorationThemeData.merge keeps
      // the ambient filled). So its fill and hover are transparent, which
      // paints nothing, and its outline is OutlinedTextField's in each state
      // (OutlinedTextFieldTokens, 1dp or 2dp focused): filled, Flutter would
      // draw the filled field's indicator colours around it. As in Compose,
      // hovering does not change it.
      datePickerTheme: DatePickerThemeData(
        // DatePickerDefaults' navigationContentColor, for the month's name
        // and the arrows; Flutter's is onSurface at 60%.
        subHeaderForegroundColor: scheme.onSurfaceVariant,
        inputDecorationTheme: InputDecorationThemeData(
          fillColor: Colors.transparent,
          hoverColor: Colors.transparent,
          border: const OutlineInputBorder(),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: scheme.outline),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: scheme.primary, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderSide: BorderSide(color: scheme.error),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderSide: BorderSide(color: scheme.error, width: 2),
          ),
          disabledBorder: OutlineInputBorder(
            borderSide: BorderSide(
              color: scheme.onSurface.withValues(alpha: 0.12),
            ),
          ),
        ),
      ),
      // TimePicker's AM and PM (TimePickerDefaults.colors() with Compose's
      // updated toggle): filled, with no outline. Compose draws two pills;
      // Flutter's are one shape, halved.
      timePickerTheme: TimePickerThemeData(
        dayPeriodColor: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.primaryContainer
              : scheme.surfaceContainerLowest,
        ),
        dayPeriodTextColor: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.onPrimaryContainer
              : scheme.onSurfaceVariant,
        ),
        dayPeriodBorderSide: BorderSide.none,
      ),
      sliderTheme: SliderThemeData(
        // The 2024 (Expressive) slider, which is Compose's. The flag is
        // deprecated only because that look will become the default.
        // ignore: deprecated_member_use
        year2023: false,
        // Compose's thumb has no press halo, only the handle's narrowing.
        overlayColor: Colors.transparent,
        // Compose's geometry: the track from edge to edge, in a 48dp slider
        // (the 44dp handle, 2dp above and below). Flutter leaves room at
        // each end for the halo it would draw.
        padding: EdgeInsets.symmetric(vertical: 2),
        // SliderDefaults.colors(): ticks take the other track's colour, and
        // the disabled thumb is opaque.
        activeTickMarkColor: scheme.secondaryContainer,
        inactiveTickMarkColor: scheme.primary,
        disabledActiveTickMarkColor: scheme.onSurface.withValues(alpha: 0.12),
        disabledInactiveTickMarkColor: scheme.onSurface.withValues(alpha: 0.38),
        disabledThumbColor: Color.alphaBlend(
          scheme.onSurface.withValues(alpha: 0.38),
          scheme.surface,
        ),
      ),
      // SwitchDefaults.colors(): a disabled switch's colours are opaque, its
      // translucent tokens laid over `surface`, so on a tinted card it is
      // as grey as on the page. Flutter's are translucent and take the
      // card's tint. The icon is drawn on the opaque thumb, as Compose's.
      switchTheme: SwitchThemeData(
        thumbColor: _disabledOverSurface(
          scheme,
          selected: scheme.surface,
          unselected: scheme.onSurface.withValues(alpha: 0.38),
        ),
        trackColor: _disabledOverSurface(
          scheme,
          selected: scheme.onSurface.withValues(alpha: 0.12),
          unselected: scheme.surfaceContainerHighest.withValues(alpha: 0.12),
        ),
        // A selected switch has no outline (Flutter's default too).
        trackOutlineColor: _disabledOverSurface(
          scheme,
          selected: null,
          unselected: scheme.onSurface.withValues(alpha: 0.12),
        ),
      ),
      // ListItem pads 16dp on both sides (ListItemStartPadding/EndPadding);
      // Flutter's tile pads 24 at the end.
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: 16),
      ),
      dialogTheme: DialogThemeData(
        // AlertDialog's text is onSurfaceVariant
        // (DialogTokens.SupportingTextColor); Flutter's is the text theme's
        // onSurface.
        contentTextStyle: materialTextTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        // AlertDialog is 280 to 560dp wide (DialogMinWidth, DialogMaxWidth).
        constraints: const BoxConstraints(minWidth: 280, maxWidth: 560),
        // A Compose Surface clips its content to its shape.
        clipBehavior: Clip.antiAlias,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        // ModalBottomSheet shows BottomSheetDefaults.DragHandle() by default.
        showDragHandle: true,
        clipBehavior: Clip.antiAlias,
      ),
      filledButtonTheme: const FilledButtonThemeData(
        style: ButtonStyle(
          minimumSize: WidgetStatePropertyAll<Size>(buttonMinimumSize),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: buttonMinimumSize,
          disabledBackgroundColor: scheme.onSurface.withValues(alpha: 0.1),
          disabledForegroundColor: disabledButtonLabel,
          disabledIconColor: disabledButtonLabel,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style:
            OutlinedButton.styleFrom(
              minimumSize: buttonMinimumSize,
              // OutlinedButtonTokens: an onSurfaceVariant label in an
              // outlineVariant border, which focus doesn't change.
              foregroundColor: scheme.onSurfaceVariant,
              iconColor: scheme.onSurfaceVariant,
              disabledForegroundColor: disabledButtonLabel,
              disabledIconColor: disabledButtonLabel,
            ).copyWith(
              side: WidgetStateProperty.resolveWith(
                (states) => BorderSide(
                  color: states.contains(WidgetState.disabled)
                      ? scheme.outlineVariant.withValues(alpha: 0.1)
                      : scheme.outlineVariant,
                ),
              ),
            ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: buttonMinimumSize,
          disabledForegroundColor: disabledButtonLabel,
          disabledIconColor: disabledButtonLabel,
        ),
      ),
      // A floating snackbar, as Compose's always is: 12dp from the edges.
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        insetPadding: EdgeInsets.all(12),
      ),
      // NavigationBar's selected label is secondary
      // (NavigationBarTokens.ItemActiveLabelTextColor); Flutter's is
      // onSurface.
      navigationBarTheme: NavigationBarThemeData(
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final Color color;
          if (states.contains(WidgetState.disabled)) {
            color = scheme.onSurfaceVariant.withValues(alpha: 0.38);
          } else if (states.contains(WidgetState.selected)) {
            color = scheme.secondary;
          } else {
            color = scheme.onSurfaceVariant;
          }
          return materialTextTheme.labelMedium?.copyWith(color: color);
        }),
      ),
      // Compose's Card (a Surface) clips its content and has no margin.
      cardTheme: const CardThemeData(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
      ),
      // PlainTooltip: inverseSurface, 4dp corners, bodySmall, 8x4 padding,
      // 40x24 to 200 wide, above its anchor when there is room.
      tooltipTheme: TooltipThemeData(
        constraints: const BoxConstraints(
          minWidth: 40,
          minHeight: 24,
          maxWidth: 200,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        preferBelow: false,
        decoration: BoxDecoration(
          color: scheme.inverseSurface,
          borderRadius: const BorderRadius.all(Radius.circular(4)),
        ),
        textStyle: materialTextTheme.bodySmall?.copyWith(
          color: scheme.onInverseSurface,
        ),
      ),
    );
  }

  /// Convenience light theme builder.
  static ThemeData light({
    Color seedColor = defaultSeedColor,
    ColorScheme? dynamicColorScheme,
    bool useDynamicColor = true,
    DynamicSchemeVariant schemeVariant = DynamicSchemeVariant.expressive,
    TextTheme? textTheme,
    String? fontFamily,
    M3EMotionScheme motionScheme = M3EMotionScheme.expressive,
  }) => build(
    seedColor: seedColor,
    dynamicColorScheme: dynamicColorScheme,
    useDynamicColor: useDynamicColor,
    brightness: Brightness.light,
    schemeVariant: schemeVariant,
    textTheme: textTheme,
    fontFamily: fontFamily,
    motionScheme: motionScheme,
  );

  /// Convenience dark theme builder.
  static ThemeData dark({
    Color seedColor = defaultSeedColor,
    ColorScheme? dynamicColorScheme,
    bool useDynamicColor = true,
    DynamicSchemeVariant schemeVariant = DynamicSchemeVariant.expressive,
    TextTheme? textTheme,
    String? fontFamily,
    M3EMotionScheme motionScheme = M3EMotionScheme.expressive,
  }) => build(
    seedColor: seedColor,
    dynamicColorScheme: dynamicColorScheme,
    useDynamicColor: useDynamicColor,
    brightness: Brightness.dark,
    schemeVariant: schemeVariant,
    textTheme: textTheme,
    fontFamily: fontFamily,
    motionScheme: motionScheme,
  );

  /// A switch's colour when disabled: [selected] or [unselected] laid over
  /// `surface`, as SwitchDefaults.colors() composes its disabled colours;
  /// null otherwise (and for a null colour), to keep Flutter's own.
  static WidgetStateProperty<Color?> _disabledOverSurface(
    ColorScheme scheme, {
    required Color? selected,
    required Color unselected,
  }) => WidgetStateProperty.resolveWith((states) {
    if (!states.contains(WidgetState.disabled)) return null;
    final color = states.contains(WidgetState.selected) ? selected : unselected;
    return color == null ? null : Color.alphaBlend(color, scheme.surface);
  });
}
