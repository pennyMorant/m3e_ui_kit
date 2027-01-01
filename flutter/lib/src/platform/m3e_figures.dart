import 'package:material_ui/material_ui.dart';

/// [figure] as it is drawn: right to left, set apart from the direction
/// around it by Unicode's isolates, which do not show. A figure has no letter
/// that says its direction, so its sign would go to its other end ("12.4%+").
String m3eIsolatedFigure(BuildContext context, String figure) =>
    Directionality.of(context) == TextDirection.rtl
    ? '\u2068$figure\u2069'
    : figure;
