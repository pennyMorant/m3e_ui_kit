import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit_example/main.dart';

void main() {
  testWidgets('shows the colour roles, falling back to the seed scheme', (
    tester,
  ) async {
    await tester.pumpWidget(const ExampleApp());
    expect(find.text('Dynamic colour'), findsOneWidget);
    expect(find.textContaining('primary  #'), findsOneWidget);
    expect(
      find.text('Not available here: using the seed colour'),
      findsOneWidget,
    );
  });
}
