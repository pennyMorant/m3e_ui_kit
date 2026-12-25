import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

import 'shared.dart';

/// The seed colours the Theme page offers, as the KMP sample's
/// `SampleSeeds`.
const List<(String, Color)> sampleSeeds = [
  ('Teal', M3ETheme.defaultSeedColor),
  ('Indigo', Color(0xFF3F51B5)),
  ('Terracotta', Color(0xFFB3472A)),
  ('Sage', Color(0xFF3E6B48)),
];

/// The Theme tab, as the KMP sample's `ThemeShowcaseTab`: appearance mode,
/// the dynamic colour and haptics switches, seed swatches and the surface
/// ladder. Beyond the KMP tab, it ends with the colour scheme's main roles
/// and their values, to compare the schemes the two kits build.
class ThemePage extends StatelessWidget {
  const ThemePage({super.key, required this.settings});

  final SampleSettings settings;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => SampleTabList(
        spacing: 16,
        children: [
          SampleSection(
            title: 'Appearance Mode',
            gap: 8,
            child: M3EPillSegmentedControl<ThemeMode>(
              value: settings.themeMode,
              items: const [
                M3EPillSegmentItem(value: ThemeMode.system, label: 'System'),
                M3EPillSegmentItem(value: ThemeMode.light, label: 'Light'),
                M3EPillSegmentItem(value: ThemeMode.dark, label: 'Dark'),
              ],
              onChanged: (mode) => settings.themeMode = mode,
            ),
          ),
          M3ESegmentedCardList(
            children: [
              SampleToggleTile(
                title: 'Android 13+ Dynamic Color',
                subtitle: 'Turn off to preview Expressive seed palettes',
                icon: Icons.palette_rounded,
                value: settings.useDynamicColor,
                onChanged: (value) => settings.useDynamicColor = value,
              ),
              SampleToggleTile(
                title: 'Haptic Feedback',
                subtitle: '55ms throttled native micro-ticks',
                icon: Icons.vibration_rounded,
                value: settings.hapticsEnabled,
                onChanged: (value) => settings.hapticsEnabled = value,
              ),
            ],
          ),
          SampleSection(
            title: 'Expressive Seed Swatches',
            gap: 10,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                for (final (name, color) in sampleSeeds)
                  _SeedSwatch(
                    name: name,
                    color: color,
                    checked:
                        color == settings.seedColor &&
                        !settings.useDynamicColor,
                    onTap: () {
                      settings.useDynamicColor = false;
                      settings.seedColor = color;
                    },
                  ),
              ],
            ),
          ),
          const _SurfaceLadder(),
          const _ColorRoles(),
        ],
      ),
    );
  }
}

/// A 48dp seed circle over its name; a white check marks the seed in use.
class _SeedSwatch extends StatelessWidget {
  const _SeedSwatch({
    required this.name,
    required this.color,
    required this.checked,
    required this.onTap,
  });

  final String name;
  final Color color;
  final bool checked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      children: [
        Material(
          color: color,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox.square(
              dimension: 48,
              child: checked
                  ? Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      semanticLabel: name,
                    )
                  : null,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          name,
          style: context.m3eTypography.chipLabel.copyWith(
            color: cs.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// The surface roles from canvas to track, then the kit's hero surface and
/// negative accent, each as a pill swatch.
class _SurfaceLadder extends StatelessWidget {
  const _SurfaceLadder();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final swatches = [
      ('L0 surface', cs.surface),
      ('L1 surfaceContainer', cs.surfaceContainer),
      ('L2 surfaceContainerHigh', cs.surfaceContainerHigh),
      ('L3 surfaceContainerHighest', cs.surfaceContainerHighest),
      ('heroSurface', cs.heroSurface),
      ('negativeAccent', cs.negativeAccent),
    ];
    return SampleSection(
      title: 'Surface & Negative Accent Ladder',
      gap: 8,
      child: M3ESegmentedCardList(
        children: [
          for (final (label, color) in swatches)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: context.m3eTypography.listTitle.copyWith(
                        color: cs.onSurface,
                      ),
                    ),
                  ),
                  Container(
                    width: 56,
                    height: 24,
                    decoration: ShapeDecoration(
                      color: color,
                      shape: const StadiumBorder(),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// The scheme's main roles, each on its own colour with its value, to check
/// a device's dynamic colours against the KMP sample's.
class _ColorRoles extends StatelessWidget {
  const _ColorRoles();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final roles = [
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
    return SampleSection(
      title: 'Colour Roles',
      gap: 8,
      child: M3ESegmentedCardList(
        children: [
          for (final (name, background, foreground) in roles)
            ColoredBox(
              color: background,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Text(
                  '$name  ${_hex(background)}',
                  style: context.m3eTypography.listTitle.copyWith(
                    color: foreground,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  static String _hex(Color color) =>
      '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';
}
