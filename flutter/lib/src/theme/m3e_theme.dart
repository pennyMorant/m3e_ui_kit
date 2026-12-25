import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../color/m3e_seed_scheme.dart';
import 'm3e_colors.dart';
import 'm3e_dynamic_color.dart';
import 'm3e_tokens.g.dart';
import 'm3e_typography.dart';

/// Material 3 Expressive [ThemeData] builder.
abstract final class M3ETheme {
  static const Color defaultSeedColor = M3ETokens.brandSeedColor;

  /// Builds a complete M3 Expressive light or dark [ThemeData].
  ///
  /// Colours come from, in order: [dynamicColorScheme] when given; the
  /// system's dynamic colours (Android 12+, Material You) when
  /// [useDynamicColor] is true and [M3EDynamicColor.load] has read them; else
  /// [seedColorScheme] from [seedColor] with [schemeVariant]. This mirrors the
  /// KMP kit's `M3ETheme(useDynamicColor = true, seedColor = ...)`.
  static ThemeData build({
    Color seedColor = defaultSeedColor,
    ColorScheme? dynamicColorScheme,
    bool useDynamicColor = true,
    Brightness brightness = Brightness.light,
    DynamicSchemeVariant schemeVariant = DynamicSchemeVariant.expressive,
    String? fontFamily,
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
    final baseTextTheme = M3ETextTheme.build();
    final textTheme = baseTextTheme.apply(
      fontFamily: fontFamily,
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    );
    final typography = M3ETypography.from(
      fontFamily == null
          ? baseTextTheme
          : baseTextTheme.apply(fontFamily: fontFamily),
    );
    final buttonStyle = ButtonStyle(
      textStyle: WidgetStatePropertyAll(typography.actionLabel),
      shape: const WidgetStatePropertyAll(StadiumBorder()),
    );

    final appBarBackground = scheme.scaffoldBg;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      textTheme: textTheme,
      // The Material 3 Expressive typography, whose typeface also covers the
      // emphasized styles (material2021 has none). The kit's text theme
      // sets every style's geometry.
      typography: Typography.material2025(
        platform: defaultTargetPlatform,
        colorScheme: scheme,
      ),
      extensions: <ThemeExtension<dynamic>>[typography],
      // Compose's ripple(), not the InkSparkle Flutter picks on Android.
      splashFactory: InkRipple.splashFactory,
      // Progress indicators in their 2024 (Expressive) look, which is what
      // Compose draws. The flag is deprecated only because that look will
      // become the default.
      // ignore: deprecated_member_use
      progressIndicatorTheme: const ProgressIndicatorThemeData(year2023: false),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
        },
      ),
      scaffoldBackgroundColor: scheme.scaffoldBg,
      appBarTheme: AppBarTheme(
        backgroundColor: appBarBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        // Compose's TopAppBar height (AppBarSmallTokens.ContainerHeight), as
        // M3EShellAppBar.height; Flutter's own default, kToolbarHeight, is 56.
        toolbarHeight: 64,
        titleSpacing: 24,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: appBarBackground,
          statusBarIconBrightness: isLight ? Brightness.dark : Brightness.light,
          statusBarBrightness: isLight ? Brightness.light : Brightness.dark,
          systemNavigationBarColor: scheme.navigationBg,
          systemNavigationBarIconBrightness: isLight
              ? Brightness.dark
              : Brightness.light,
          systemNavigationBarDividerColor: Colors.transparent,
        ),
        titleTextStyle: typography.pageTitle.copyWith(color: scheme.onSurface),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.insetSurfaceColor,
        floatingLabelBehavior: FloatingLabelBehavior.never,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: scheme.error, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: scheme.error, width: 1.5),
        ),
        labelStyle: typography.body,
        floatingLabelStyle: typography.supportingLabel,
        hintStyle: typography.body,
        helperStyle: typography.supporting,
        errorStyle: typography.supporting,
      ),
      sliderTheme: SliderThemeData(
        // The 2024 (Expressive) slider, which is Compose's. The flag is
        // deprecated only because that look will become the default.
        // ignore: deprecated_member_use
        year2023: false,
        trackHeight: 6,
        activeTrackColor: scheme.primary,
        inactiveTrackColor: scheme.surfaceContainerHighest,
        thumbColor: scheme.primary,
        overlayColor: scheme.primary.withValues(alpha: 0.14),
      ),
      switchTheme: SwitchThemeData(
        thumbIcon: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const Icon(Icons.check_rounded);
          }
          return null;
        }),
      ),
      listTileTheme: ListTileThemeData(
        textColor: scheme.onSurface,
        iconColor: scheme.onSurfaceVariant,
        titleTextStyle: typography.listTitle,
        subtitleTextStyle: typography.supporting,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.tintedCardColor,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        titleTextStyle: typography.secondaryPageTitle.copyWith(
          color: scheme.onSurface,
        ),
        contentTextStyle: typography.body.copyWith(color: scheme.onSurface),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.tintedCardColor,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: scheme.onSurfaceVariant.withValues(alpha: 0.36),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: scheme.tintedCardColor,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: scheme.tintedCardColor,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: scheme.heroSurface,
        headerForegroundColor: scheme.onHeroSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: scheme.tintedCardColor,
        dialBackgroundColor: scheme.insetSurfaceColor,
        hourMinuteColor: scheme.insetSurfaceColor,
        hourMinuteTextColor: scheme.onSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      filledButtonTheme: FilledButtonThemeData(style: buttonStyle),
      elevatedButtonTheme: ElevatedButtonThemeData(style: buttonStyle),
      outlinedButtonTheme: OutlinedButtonThemeData(style: buttonStyle),
      textButtonTheme: TextButtonThemeData(style: buttonStyle),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          textStyle: WidgetStatePropertyAll(typography.segmentLabel),
        ),
      ),
      chipTheme: ChipThemeData(
        side: BorderSide.none,
        backgroundColor: scheme.surfaceContainerHigh,
        selectedColor: scheme.secondaryContainer,
        disabledColor: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
        shape: const StadiumBorder(),
        labelStyle: typography.chipLabel,
        checkmarkColor: scheme.onSecondaryContainer,
      ),
      tabBarTheme: TabBarThemeData(
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        splashBorderRadius: BorderRadius.circular(999),
        labelColor: scheme.onSecondaryContainer,
        unselectedLabelColor: scheme.onSurfaceVariant,
        labelStyle: typography.segmentLabel,
        unselectedLabelStyle: typography.segmentLabel,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        backgroundColor: scheme.inverseSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        contentTextStyle: typography.body.copyWith(
          color: scheme.onInverseSurface,
        ),
      ),
      // The official bar keeps Compose's NavigationBar defaults: 24dp icons,
      // labelMedium labels, and the spec's state layers.
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.navigationBg,
        indicatorColor: scheme.secondaryContainer,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: scheme.onSecondaryContainer, size: 24);
          }
          return IconThemeData(color: scheme.onSurfaceVariant, size: 24);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return textTheme.labelMedium?.copyWith(
            color: isSelected ? scheme.onSurface : scheme.onSurfaceVariant,
          );
        }),
        elevation: 0,
        height: 80,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.tintedCardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        margin: EdgeInsets.zero,
      ),
    );
  }

  /// Convenience light theme builder.
  static ThemeData light({
    Color seedColor = defaultSeedColor,
    ColorScheme? dynamicColorScheme,
    bool useDynamicColor = true,
    DynamicSchemeVariant schemeVariant = DynamicSchemeVariant.expressive,
    String? fontFamily,
  }) => build(
    seedColor: seedColor,
    dynamicColorScheme: dynamicColorScheme,
    useDynamicColor: useDynamicColor,
    brightness: Brightness.light,
    schemeVariant: schemeVariant,
    fontFamily: fontFamily,
  );

  /// Convenience dark theme builder.
  static ThemeData dark({
    Color seedColor = defaultSeedColor,
    ColorScheme? dynamicColorScheme,
    bool useDynamicColor = true,
    DynamicSchemeVariant schemeVariant = DynamicSchemeVariant.expressive,
    String? fontFamily,
  }) => build(
    seedColor: seedColor,
    dynamicColorScheme: dynamicColorScheme,
    useDynamicColor: useDynamicColor,
    brightness: Brightness.dark,
    schemeVariant: schemeVariant,
    fontFamily: fontFamily,
  );
}
