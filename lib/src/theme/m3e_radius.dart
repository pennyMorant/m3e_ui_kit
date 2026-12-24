import 'package:material_ui/material_ui.dart';

/// Shared border-radius tokens for Material 3 Expressive surfaces.
abstract final class M3ERadius {
  static const double card = 24;
  static const double tile = 18;
  static const double subCard = 16;
  static const double control = 12;
  static const double pill = 999;

  static BorderRadius get cardBorder => BorderRadius.circular(card);
  static BorderRadius get tileBorder => BorderRadius.circular(tile);
  static BorderRadius get subCardBorder => BorderRadius.circular(subCard);
  static BorderRadius get controlBorder => BorderRadius.circular(control);
  static BorderRadius get pillBorder => BorderRadius.circular(pill);
}
