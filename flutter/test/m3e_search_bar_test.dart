// M3ESearchBar, as the KMP kit's M3ESearchBar (M3EOverlays.kt) and its
// tests (M3ESearchBarUiTest.kt): the query is the source of truth, the
// placeholder names the field, and the clear button is a 48dp button.

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoLocalizations, DefaultCupertinoLocalizations;
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

final ThemeData _theme = M3ETheme.light(useDynamicColor: false);

/// Material's English strings in any locale, so the kit's own labels are
/// what a Chinese app shows.
class _AnyLocaleMaterial extends LocalizationsDelegate<MaterialLocalizations> {
  const _AnyLocaleMaterial();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      SynchronousFuture(const DefaultMaterialLocalizations());

  @override
  bool shouldReload(_AnyLocaleMaterial old) => false;
}

class _AnyLocaleCupertino
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const _AnyLocaleCupertino();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<CupertinoLocalizations> load(Locale locale) =>
      SynchronousFuture(const DefaultCupertinoLocalizations());

  @override
  bool shouldReload(_AnyLocaleCupertino old) => false;
}

Widget _app(
  Widget child, {
  TextDirection direction = TextDirection.ltr,
  Locale? locale,
}) => MaterialApp(
  theme: _theme,
  locale: locale,
  supportedLocales: [locale ?? const Locale('en', 'US')],
  localizationsDelegates: locale == null
      ? null
      : const [_AnyLocaleMaterial(), _AnyLocaleCupertino()],
  home: Directionality(
    textDirection: direction,
    child: Scaffold(
      body: Padding(padding: const EdgeInsets.all(16), child: child),
    ),
  ),
);

/// A search bar whose app keeps the query in a [StatefulBuilder], making of
/// each edit what [accept] makes of it.
Widget _searchApp({
  String initial = '',
  String Function(String edit)? accept,
  List<String>? asked,
  String? hintText = 'Search',
  String? clearSemanticLabel,
  TextDirection direction = TextDirection.ltr,
}) {
  var query = initial;
  return _app(
    StatefulBuilder(
      builder: (context, setState) => M3ESearchBar(
        query: query,
        onChanged: (edit) {
          asked?.add(edit);
          setState(() => query = (accept ?? (e) => e)(edit));
        },
        hintText: hintText,
        clearSemanticLabel: clearSemanticLabel,
      ),
    ),
    direction: direction,
  );
}

String _shown(WidgetTester tester) =>
    tester.widget<TextField>(find.byType(TextField)).controller!.text;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const pluginChannel = MethodChannel('m3e_ui_kit/haptics');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late List<String> haptics;

  setUp(() {
    haptics = [];
    var now = Duration.zero;
    // Each haptic a second after the last, so the throttle drops none.
    M3EHaptics.clock = () => now += const Duration(seconds: 1);
    M3EHaptics.resetThrottle();
    messenger.setMockMethodCallHandler(pluginChannel, (call) async {
      haptics.add('${call.method} ${call.arguments}');
      return true;
    });
  });

  tearDown(() {
    M3EHaptics.resetClock();
    M3EHaptics.resetThrottle();
    messenger.setMockMethodCallHandler(pluginChannel, null);
  });

  group('the query is the source of truth', () {
    testWidgets('the field shows the query, not a rejected edit', (
      tester,
    ) async {
      final asked = <String>[];
      // The app keeps the query empty: it rejects every edit.
      await tester.pumpWidget(_searchApp(accept: (_) => '', asked: asked));
      await tester.enterText(find.byType(TextField), 'abc');
      await tester.pump();
      await tester.pump();
      expect(asked, ['abc']);
      expect(_shown(tester), '');
      // The placeholder is back too.
      expect(find.text('Search'), findsOneWidget);
    });

    testWidgets('an app that keeps nothing and does not rebuild still gets '
        'the query back', (tester) async {
      final asked = <String>[];
      await tester.pumpWidget(
        _app(M3ESearchBar(query: 'a', onChanged: asked.add)),
      );
      await tester.enterText(find.byType(TextField), 'ab');
      await tester.pump();
      expect(asked, ['ab']);
      expect(_shown(tester), 'a');
    });

    testWidgets('a trimmed edit shows trimmed, with the cursor at its end', (
      tester,
    ) async {
      await tester.pumpWidget(_searchApp(accept: (e) => e.trim()));
      await tester.enterText(find.byType(TextField), 'ab ');
      await tester.pump();
      final controller = tester
          .widget<TextField>(find.byType(TextField))
          .controller!;
      expect(controller.text, 'ab');
      expect(controller.selection, const TextSelection.collapsed(offset: 2));
    });

    testWidgets('an accepted edit shows, and the clear button empties it '
        'after a selection haptic', (tester) async {
      final asked = <String>[];
      await tester.pumpWidget(_searchApp(asked: asked));
      expect(find.byType(InkWell), findsNothing, reason: 'no clear button');
      await tester.enterText(find.byType(TextField), 'abc');
      await tester.pump();
      expect(_shown(tester), 'abc');
      expect(haptics, isEmpty, reason: 'typing plays none');

      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pump();
      expect(asked, ['abc', '']);
      expect(_shown(tester), '');
      expect(haptics, ['perform selection']);
      // Gone with the query.
      expect(find.byIcon(Icons.close_rounded), findsNothing);
    });

    testWidgets('a tap in the clear button\'s touch target, outside its '
        'circle, clears too', (tester) async {
      await tester.pumpWidget(_searchApp(initial: 'abc'));
      final circle = tester.getRect(
        find
            .ancestor(
              of: find.byIcon(Icons.close_rounded),
              matching: find.byType(Material),
            )
            .first,
      );
      await tester.tapAt(circle.bottomCenter + const Offset(0, 8));
      await tester.pump();
      expect(_shown(tester), '');
    });
  });

  group('semantics', () {
    testWidgets('the placeholder names the field, empty or not, and is not '
        'read a second time', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_searchApp());
      SemanticsNode field() => tester.getSemantics(find.byType(TextField));
      expect(field(), isSemantics(label: 'Search', isTextField: true));
      expect(find.bySemanticsLabel('Search'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'abc');
      await tester.pump();
      expect(
        field(),
        isSemantics(label: 'Search', value: 'abc', isTextField: true),
      );
      handle.dispose();
    });

    testWidgets('the clear button is a button with its name and a 48dp touch '
        'target', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _searchApp(initial: 'abc', clearSemanticLabel: 'Leeren'),
      );
      final node = tester.getSemantics(find.bySemanticsLabel('Leeren'));
      expect(
        node,
        isSemantics(label: 'Leeren', isButton: true, hasTapAction: true),
      );
      expect(node.rect.size, const Size(48, 48));
      // The icon says nothing of its own.
      expect(find.bySemanticsLabel('Leeren'), findsOneWidget);
      // The field, like the KMP bar's, is one line high; every tap target
      // is named.
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });
  });
}
