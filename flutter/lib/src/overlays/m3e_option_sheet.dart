import 'package:material_ui/material_ui.dart';

import '../controls/m3e_list_item.dart';
import '../platform/m3e_haptics.dart';
import 'm3e_bottom_sheet.dart';

/// Shows the kit's bottom sheet with a list to choose one of [items] from,
/// and completes with the choice, or with null when the sheet is dismissed:
/// the KMP kit's `M3EOptionSheet`.
///
/// Each item is an [M3ESegmentedListItem]: its [labelBuilder] text, an
/// optional [supportingBuilder] line under it and [iconBuilder] icon before
/// it. The one equal to [selectedValue] is in the selected colours and shape
/// with a check mark after it. A list too long for the screen scrolls, and
/// opens at the selected item.
///
/// Tapping an item plays a selection haptic and closes the sheet, also when
/// it is the selected one, which it then completes with.
///
/// ```dart
/// final year = await showM3EOptionSheet<int>(
///   context,
///   title: 'Year',
///   items: years,
///   selectedValue: selectedYear,
///   labelBuilder: (year) => '$year',
/// );
/// if (year != null) setState(() => selectedYear = year);
/// ```
Future<T?> showM3EOptionSheet<T extends Object>(
  BuildContext context, {
  required String title,
  String? subtitle,
  required List<T> items,
  required T? selectedValue,
  required String Function(T item) labelBuilder,
  String? Function(T item)? supportingBuilder,
  IconData? Function(T item)? iconBuilder,
  bool useRootNavigator = true,
}) => m3eShowSheet<T>(
  context,
  title: title,
  subtitle: subtitle,
  useRootNavigator: useRootNavigator,
  flexible: true,
  builder: (context) => _OptionList<T>(
    items: items,
    selectedValue: selectedValue,
    labelBuilder: labelBuilder,
    supportingBuilder: supportingBuilder,
    iconBuilder: iconBuilder,
  ),
);

class _OptionList<T extends Object> extends StatefulWidget {
  const _OptionList({
    required this.items,
    required this.selectedValue,
    required this.labelBuilder,
    required this.supportingBuilder,
    required this.iconBuilder,
  });

  final List<T> items;
  final T? selectedValue;
  final String Function(T item) labelBuilder;
  final String? Function(T item)? supportingBuilder;
  final IconData? Function(T item)? iconBuilder;

  @override
  State<_OptionList<T>> createState() => _OptionListState<T>();
}

class _OptionListState<T extends Object> extends State<_OptionList<T>> {
  final GlobalKey _selectedKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final selected = _selectedKey.currentContext;
      // A list that fits has nowhere to scroll, and stays.
      if (selected != null) Scrollable.ensureVisible(selected);
    });
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: M3EListItemDefaults.segmentedGap,
        children: [
          for (final (index, item) in items.indexed)
            _option(context, item, index, items.length),
        ],
      ),
    );
  }

  Widget _option(BuildContext context, T item, int index, int count) {
    final selected = item == widget.selectedValue;
    final icon = widget.iconBuilder?.call(item);
    final supporting = widget.supportingBuilder?.call(item);
    return M3ESegmentedListItem.selectable(
      key: selected ? _selectedKey : null,
      shapes: M3EListItemDefaults.segmentedShapes(index, count),
      selected: selected,
      onPressed: () {
        M3EHaptics.selectionClick();
        Navigator.of(context).pop(item);
      },
      leading: icon == null ? null : Icon(icon),
      supporting: supporting == null || supporting.trim().isEmpty
          ? null
          : Text(supporting),
      trailing: selected ? const Icon(Icons.check_rounded) : null,
      content: Text(widget.labelBuilder(item)),
    );
  }
}
