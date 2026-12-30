import 'package:material_ui/material_ui.dart';

/// The state of a field whose text the app owns, as a Compose field's
/// `value` and `onValueChange`: [controller] shows [fieldValue]; each edit
/// goes to [onFieldEdit], and once the app has rebuilt, the field shows the
/// value it then has, so an app may reject or trim an edit. If the app does
/// not rebuild the field with a new value, the field takes the value back
/// after the next frame, as a Compose field does after the recomposition the
/// edit causes. A value that changes from outside is shown with the cursor
/// at its end.
///
/// Not exported: the kit's search bar and text fields share it.
mixin M3EHoistedTextState<T extends StatefulWidget> on State<T> {
  /// The text the app has for the field now.
  String get fieldValue;

  /// Offers the app an edit: the field's new text.
  void onFieldEdit(String text);

  /// The field's controller; its text follows [fieldValue].
  late final TextEditingController controller = TextEditingController(
    text: fieldValue,
  );

  /// The text the field had when [_handleEdit] last looked, so a change of
  /// the selection alone is not an edit.
  late String _lastText = fieldValue;

  @override
  void initState() {
    super.initState();
    controller.addListener(_handleEdit);
  }

  @override
  void didUpdateWidget(covariant T oldWidget) {
    super.didUpdateWidget(oldWidget);
    showFieldValue();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  /// Has the field show [fieldValue]: called as the widget is updated, and
  /// after each edit. A field in another part of the tree than its state's
  /// needs it after the build.
  @protected
  void showFieldValue() {
    final value = fieldValue;
    if (controller.text == value) return;
    controller.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
  }

  void _handleEdit() {
    final text = controller.text;
    if (text == _lastText) return;
    _lastText = text;
    if (text == fieldValue) return;
    onFieldEdit(text);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) showFieldValue();
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }
}
