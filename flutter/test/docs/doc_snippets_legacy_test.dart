import 'package:flutter_test/flutter_test.dart';

import 'doc_snippets_legacy.dart';

void main() {
  testWidgets('legacy_bridge renders', (tester) async {
    await tester.pumpWidget(const MyLegacyApp());
    await tester.pumpAndSettle();
    expect(find.text('Budgets'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
