import 'package:material_ui/material_ui.dart';

import 'm3e_tokens.g.dart';

/// Shared border-radius tokens for Material 3 Expressive surfaces.
///
/// The kit's six corner radii, in logical pixels, from dialog down to pill,
/// as the KMP kit's `M3ERadius`. They are the radii of the kit's own
/// components; Material's components keep Material's own shapes.
abstract final class M3ERadius {
  /// The corner radius of dialogs (`M3EConfirmDialog`): 28.
  static const double dialog = M3ETokens.radiusDpDialog;

  /// The corner radius of the kit's cards (`M3EFormCard`, the state cards):
  /// 24.
  static const double card = M3ETokens.radiusDpCard;

  /// The corner radius of tiles and the kit's text fields
  /// (`M3EInputDecoration`): 18.
  static const double tile = M3ETokens.radiusDpTile;

  /// The corner radius of sub-cards, nested inside a card: 16.
  static const double subCard = M3ETokens.radiusDpSubCard;

  /// The corner radius of small controls: 12.
  static const double control = M3ETokens.radiusDpControl;

  /// The corner radius of pills: 999, more than half of any control's
  /// height, so the ends are fully round.
  static const double pill = M3ETokens.radiusDpPill;

  /// [dialog] on all four corners.
  static BorderRadius get dialogBorder => BorderRadius.circular(dialog);

  /// [card] on all four corners.
  static BorderRadius get cardBorder => BorderRadius.circular(card);

  /// [tile] on all four corners.
  static BorderRadius get tileBorder => BorderRadius.circular(tile);

  /// [subCard] on all four corners.
  static BorderRadius get subCardBorder => BorderRadius.circular(subCard);

  /// [control] on all four corners.
  static BorderRadius get controlBorder => BorderRadius.circular(control);

  /// [pill] on all four corners.
  static BorderRadius get pillBorder => BorderRadius.circular(pill);
}
