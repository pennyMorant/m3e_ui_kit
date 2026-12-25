// Renders each example of doc_snippets_wavy_progress.dart and works it once,
// so the guide shows code that compiles and does what the text says.
//
// The indeterminate indicators never settle, so the examples are pumped for
// fixed times rather than settled.

import 'package:flutter/rendering.dart' show SemanticsData, SemanticsRole;
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

import 'doc_snippets_wavy_progress.dart' as snippets;

Future<void> _show(
  WidgetTester tester,
  Widget Function(BuildContext context) build,
) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: M3ETheme.light(useDynamicColor: false),
      home: Scaffold(
        body: Center(child: Builder(builder: build)),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 100));
}

SemanticsData _semanticsOf(WidgetTester tester, Type indicator) =>
    tester.getSemantics(find.byType(indicator)).getSemanticsData();

void main() {
  testWidgets('wavy linear progress', (tester) async {
    final handle = tester.ensureSemantics();
    await _show(
      tester,
      (context) => snippets.linearWavyProgressSnippet(context, null),
    );
    var data = _semanticsOf(tester, M3ELinearWavyProgressIndicator);
    expect(data.role, SemanticsRole.loadingSpinner);
    expect(data.label, 'Downloading');

    await _show(
      tester,
      (context) => snippets.linearWavyProgressSnippet(context, 0.2),
    );
    expect(_semanticsOf(tester, M3ELinearWavyProgressIndicator).value, '20%');
    // A step eases over Compose's 500ms, linearly.
    await _show(
      tester,
      (context) => snippets.linearWavyProgressSnippet(context, 0.6),
    );
    await tester.pump(const Duration(milliseconds: 150));
    data = _semanticsOf(tester, M3ELinearWavyProgressIndicator);
    expect(data.role, SemanticsRole.progressBar);
    expect(data.value, '40%');
    await tester.pump(const Duration(milliseconds: 250));
    expect(_semanticsOf(tester, M3ELinearWavyProgressIndicator).value, '60%');
    handle.dispose();
  });

  testWidgets('wavy circular progress', (tester) async {
    final handle = tester.ensureSemantics();
    await _show(tester, (_) => snippets.circularWavyProgressSnippet(null));
    var data = _semanticsOf(tester, M3ECircularWavyProgressIndicator);
    expect(data.role, SemanticsRole.loadingSpinner);
    expect(data.label, 'Syncing');
    expect(
      tester.getSize(find.byType(M3ECircularWavyProgressIndicator)),
      const Size(48, 48),
    );

    await _show(tester, (_) => snippets.circularWavyProgressSnippet(0.75));
    data = _semanticsOf(tester, M3ECircularWavyProgressIndicator);
    expect(data.role, SemanticsRole.progressBar);
    expect(data.value, '75%');
    expect(data.label, 'Syncing');
    handle.dispose();
  });
}
