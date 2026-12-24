import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await M3EDynamicColor.load();
  runApp(const ExampleApp());
}

class ExampleApp extends StatefulWidget {
  const ExampleApp({super.key});

  @override
  State<ExampleApp> createState() => _ExampleAppState();
}

class _ExampleAppState extends State<ExampleApp> {
  bool _useDynamicColor = true;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'm3e_ui_kit',
      theme: M3ETheme.light(useDynamicColor: _useDynamicColor),
      darkTheme: M3ETheme.dark(useDynamicColor: _useDynamicColor),
      home: ColorsPage(
        useDynamicColor: _useDynamicColor,
        onUseDynamicColorChanged: (value) =>
            setState(() => _useDynamicColor = value),
      ),
    );
  }
}

class ColorsPage extends StatelessWidget {
  const ColorsPage({
    super.key,
    required this.useDynamicColor,
    required this.onUseDynamicColorChanged,
  });

  final bool useDynamicColor;
  final ValueChanged<bool> onUseDynamicColorChanged;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final available = M3EDynamicColor.of(cs.brightness) != null;
    final roles = <(String, Color, Color)>[
      ('primary', cs.primary, cs.onPrimary),
      ('primaryContainer', cs.primaryContainer, cs.onPrimaryContainer),
      ('primaryFixed', cs.primaryFixed, cs.onPrimaryFixed),
      ('secondary', cs.secondary, cs.onSecondary),
      ('secondaryContainer', cs.secondaryContainer, cs.onSecondaryContainer),
      ('tertiary', cs.tertiary, cs.onTertiary),
      ('tertiaryContainer', cs.tertiaryContainer, cs.onTertiaryContainer),
      ('error', cs.error, cs.onError),
      ('surface', cs.surface, cs.onSurface),
      ('surfaceContainer', cs.surfaceContainer, cs.onSurface),
      ('surfaceContainerHighest', cs.surfaceContainerHighest, cs.onSurface),
      ('inverseSurface', cs.inverseSurface, cs.onInverseSurface),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('m3e_ui_kit')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            title: const Text('Dynamic colour'),
            subtitle: Text(
              available
                  ? 'From the wallpaper, as Compose reads it'
                  : 'Not available here: using the seed colour',
            ),
            value: useDynamicColor && available,
            onChanged: available ? onUseDynamicColorChanged : null,
          ),
          const SizedBox(height: 8),
          for (final (name, background, foreground) in roles)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                '$name  #${background.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase()}',
                style: TextStyle(color: foreground),
              ),
            ),
        ],
      ),
    );
  }
}
