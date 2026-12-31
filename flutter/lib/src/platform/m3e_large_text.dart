import 'package:material_ui/material_ui.dart';

/// Whether the reader's text is so large (half as large again, or more) that
/// what sits beside a text goes under it, as iOS's rows do at its
/// accessibility sizes: side by side, both would break inside their words.
bool m3eStacksForLargeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(16) >= 24;
