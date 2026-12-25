import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// The system's dynamic colour schemes (Material You, Android 12+), read the
/// way Jetpack Compose's `dynamicLightColorScheme` and
/// `dynamicDarkColorScheme` read them, so a Flutter app gets the colours a
/// Compose app gets on the same device.
///
/// Call [load] once before `runApp`; [M3ETheme] then uses the schemes by
/// default:
///
/// ```dart
/// Future<void> main() async {
///   WidgetsFlutterBinding.ensureInitialized();
///   await M3EDynamicColor.load();
///   runApp(MaterialApp(theme: M3ETheme.light(), darkTheme: M3ETheme.dark()));
/// }
/// ```
///
/// [light] and [dark] stay null below Android 12, on other platforms, and
/// until [load] completes; [M3ETheme] then falls back to its seed colour.
abstract final class M3EDynamicColor {
  static const MethodChannel _channel = MethodChannel(
    'm3e_ui_kit/dynamic_color',
  );

  static ColorScheme? _light;
  static ColorScheme? _dark;

  /// The light dynamic scheme, or null when there is none.
  static ColorScheme? get light => _light;

  /// The dark dynamic scheme, or null when there is none.
  static ColorScheme? get dark => _dark;

  /// The dynamic scheme for [brightness], or null when there is none.
  static ColorScheme? of(Brightness brightness) =>
      brightness == Brightness.light ? _light : _dark;

  /// Reads the system's dynamic colours. Safe to call on any platform.
  static Future<void> load() async {
    Map<String, Object?>? schemes;
    try {
      schemes = await _channel.invokeMapMethod<String, Object?>(
        'getDynamicColorSchemes',
      );
    } on MissingPluginException {
      // Not Android: the kit has no plugin code on other platforms.
    } on PlatformException catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'm3e_ui_kit',
          context: ErrorDescription('while reading dynamic colours'),
        ),
      );
    }
    try {
      _light = _scheme(schemes?['light'], Brightness.light);
      _dark = _scheme(schemes?['dark'], Brightness.dark);
    } on FormatException catch (error, stack) {
      // A plugin that does not send what this code reads: keep the seed
      // colours rather than fail the app's start.
      _light = null;
      _dark = null;
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'm3e_ui_kit',
          context: ErrorDescription('while reading dynamic colours'),
        ),
      );
    }
  }

  /// Forgets loaded schemes.
  @visibleForTesting
  static void reset() {
    _light = null;
    _dark = null;
  }

  static ColorScheme? _scheme(Object? roles, Brightness brightness) {
    if (roles is! Map) return null;
    Color c(String role) => switch (roles[role]) {
      final int argb => Color(argb),
      final value => throw FormatException(
        'The plugin sent no ARGB int for "$role"',
        value,
      ),
    };
    return ColorScheme(
      brightness: brightness,
      primary: c('primary'),
      onPrimary: c('onPrimary'),
      primaryContainer: c('primaryContainer'),
      onPrimaryContainer: c('onPrimaryContainer'),
      inversePrimary: c('inversePrimary'),
      primaryFixed: c('primaryFixed'),
      primaryFixedDim: c('primaryFixedDim'),
      onPrimaryFixed: c('onPrimaryFixed'),
      onPrimaryFixedVariant: c('onPrimaryFixedVariant'),
      secondary: c('secondary'),
      onSecondary: c('onSecondary'),
      secondaryContainer: c('secondaryContainer'),
      onSecondaryContainer: c('onSecondaryContainer'),
      secondaryFixed: c('secondaryFixed'),
      secondaryFixedDim: c('secondaryFixedDim'),
      onSecondaryFixed: c('onSecondaryFixed'),
      onSecondaryFixedVariant: c('onSecondaryFixedVariant'),
      tertiary: c('tertiary'),
      onTertiary: c('onTertiary'),
      tertiaryContainer: c('tertiaryContainer'),
      onTertiaryContainer: c('onTertiaryContainer'),
      tertiaryFixed: c('tertiaryFixed'),
      tertiaryFixedDim: c('tertiaryFixedDim'),
      onTertiaryFixed: c('onTertiaryFixed'),
      onTertiaryFixedVariant: c('onTertiaryFixedVariant'),
      error: c('error'),
      onError: c('onError'),
      errorContainer: c('errorContainer'),
      onErrorContainer: c('onErrorContainer'),
      surface: c('surface'),
      onSurface: c('onSurface'),
      onSurfaceVariant: c('onSurfaceVariant'),
      surfaceDim: c('surfaceDim'),
      surfaceBright: c('surfaceBright'),
      surfaceContainerLowest: c('surfaceContainerLowest'),
      surfaceContainerLow: c('surfaceContainerLow'),
      surfaceContainer: c('surfaceContainer'),
      surfaceContainerHigh: c('surfaceContainerHigh'),
      surfaceContainerHighest: c('surfaceContainerHighest'),
      surfaceTint: c('surfaceTint'),
      inverseSurface: c('inverseSurface'),
      onInverseSurface: c('onInverseSurface'),
      outline: c('outline'),
      outlineVariant: c('outlineVariant'),
      scrim: c('scrim'),
      // Compose's ColorScheme still has these three; Flutter's deprecated them
      // but ColorScheme.fromSeed sets them too, so set them the same way.
      // ignore: deprecated_member_use
      background: c('background'),
      // ignore: deprecated_member_use
      onBackground: c('onBackground'),
      // ignore: deprecated_member_use
      surfaceVariant: c('surfaceVariant'),
    );
  }
}
