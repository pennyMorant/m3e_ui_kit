import 'package:material_ui/material_ui.dart';

import 'm3e_tokens.g.dart';

/// Shared border-radius tokens for Material 3 Expressive surfaces.
abstract final class M3ERadius {
  static const double dialog = M3ETokens.radiusDpDialog;
  static const double card = M3ETokens.radiusDpCard;
  static const double tile = M3ETokens.radiusDpTile;
  static const double subCard = M3ETokens.radiusDpSubCard;
  static const double control = M3ETokens.radiusDpControl;
  static const double pill = M3ETokens.radiusDpPill;

  static BorderRadius get dialogBorder => BorderRadius.circular(dialog);
  static BorderRadius get cardBorder => BorderRadius.circular(card);
  static BorderRadius get tileBorder => BorderRadius.circular(tile);
  static BorderRadius get subCardBorder => BorderRadius.circular(subCard);
  static BorderRadius get controlBorder => BorderRadius.circular(control);
  static BorderRadius get pillBorder => BorderRadius.circular(pill);
}
