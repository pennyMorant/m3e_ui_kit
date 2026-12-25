import 'package:material_ui/material_ui.dart';

import '../theme/m3e_radius.dart';
import 'm3e_pulse_shimmer.dart';

/// Pulsing tonal placeholder block for card-level skeleton loading states, as
/// the KMP kit's `M3EPulseBox`.
///
/// A `surfaceContainerHigh` block [height] tall whose opacity pulses between
/// 55% and 100%, 1.2 seconds each way. It holds still at 85% under reduced
/// motion, and in a tab of `M3ESpringSlideTabStack` that is not showing
/// (where tickers are off). The pulse repaints only the block.
///
/// It is as wide as its parent makes it and has no width of its own, as
/// KMP's, which takes its width from its modifier: put it where the width is
/// set, such as an [Expanded] or a [Column] that stretches its children, or
/// in a [SizedBox] with a width. For a whole page of placeholders, use
/// `M3EPageSkeleton`.
class M3EPulseBox extends StatelessWidget {
  /// Creates a placeholder block [height] tall.
  const M3EPulseBox({super.key, required this.height, this.shape});

  /// The block's height, in logical pixels.
  final double height;

  /// The block's outline; the kit's tile shape ([M3ERadius.tile], 18, on
  /// every corner) when null, as KMP's `tileShape`.
  final ShapeBorder? shape;

  @override
  Widget build(BuildContext context) {
    return M3EPulseShimmer(
      child: SizedBox(
        height: height,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHigh,
            shape:
                shape ??
                RoundedRectangleBorder(borderRadius: M3ERadius.tileBorder),
          ),
        ),
      ),
    );
  }
}
