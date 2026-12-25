import 'package:material_ui/material_ui.dart';

import '../primitives/m3e_pulse_shimmer.dart';

/// A branded loading screen for a cold start or any app-wide wait: [icon],
/// the app's own (a shield by default), over Material's [LoadingIndicator].
/// The KMP kit's `M3EAppLoadingScreen`.
///
/// It fills the space it is given with `surface`. In its middle, the icon
/// (32dp, `onPrimaryContainer`) sits in a 68dp `primaryContainer` square
/// with 24dp corners, 16dp above the loading indicator (48dp, in `primary`).
///
/// The square pulses as the kit's page skeleton does: its opacity goes from
/// 55% to 100% and back, 1.2 seconds each way. It holds still at 85% under
/// reduced motion, and where tickers are off, as in a tab of
/// `M3ESpringSlideTabStack` that is not showing (KMP: `LocalM3ETabActive`
/// false); there an empty space of the same size takes the loading
/// indicator's place too. The loading indicator is Material's, as in the KMP
/// kit: it keeps turning under reduced motion.
class M3EAppLoadingScreen extends StatelessWidget {
  /// Creates a loading screen that shows [icon].
  const M3EAppLoadingScreen({super.key, this.icon = Icons.shield_rounded});

  /// The icon in the square; decorative. Defaults to
  /// [Icons.shield_rounded].
  final IconData icon;

  /// The square's width and height, in logical pixels: 68.
  static const double badgeSize = 68;

  /// Material's loading indicator's size (LoadingIndicatorDefaults).
  static const double _indicatorSize = 48;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final badge = Container(
      width: M3EAppLoadingScreen.badgeSize,
      height: M3EAppLoadingScreen.badgeSize,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: cs.primaryContainer,
        borderRadius: const BorderRadius.all(Radius.circular(24)),
      ),
      child: Icon(icon, size: 32, color: cs.onPrimaryContainer),
    );
    return Material(
      color: cs.surface,
      child: SizedBox.expand(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              M3EPulseShimmer(child: badge),
              const SizedBox(height: 16),
              // As KMP's LocalM3ETabActive: tickers are off in a tab of
              // M3ESpringSlideTabStack that is not showing.
              if (TickerMode.valuesOf(context).enabled)
                LoadingIndicator(color: cs.primary)
              else
                // Same size, without the animation, in a hidden tab.
                const SizedBox.square(dimension: _indicatorSize),
            ],
          ),
        ),
      ),
    );
  }
}
