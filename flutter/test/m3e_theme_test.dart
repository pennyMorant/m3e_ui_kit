import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final theme = M3ETheme.build(useDynamicColor: false);
  final cs = theme.colorScheme;

  Widget app(Widget child, {ThemeData? withTheme}) => MaterialApp(
    theme: withTheme ?? theme,
    home: Scaffold(body: Center(child: child)),
  );

  // The style a piece of text is drawn with.
  TextStyle styleOf(WidgetTester tester, String text) => tester
      .widget<RichText>(
        find
            .byWidgetPredicate(
              (w) => w is RichText && w.text.toPlainText() == text,
            )
            .first,
      )
      .text
      .style!;

  Material materialIn(WidgetTester tester, Finder of) =>
      tester.widget<Material>(
        find.descendant(of: of, matching: find.byType(Material)).first,
      );

  double radiusOf(ShapeBorder? shape) =>
      ((shape! as RoundedRectangleBorder).borderRadius as BorderRadius)
          .topLeft
          .x;

  // Opens what [open] shows from a button, and settles.
  Future<void> openFrom(
    WidgetTester tester,
    void Function(BuildContext context) open, {
    Size? screen,
  }) async {
    if (screen != null) {
      tester.view.physicalSize = screen;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }
    await tester.pumpWidget(
      app(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => open(context),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  test('pages move as each platform\'s own: predictive back, Cupertino', () {
    final builders = theme.pageTransitionsTheme.builders;
    // Flutter's defaults, which name every platform.
    expect(builders, equals(const PageTransitionsTheme().builders));
    expect(
      builders[TargetPlatform.android],
      isA<PredictiveBackPageTransitionsBuilder>(),
    );
    for (final platform in [TargetPlatform.iOS, TargetPlatform.macOS]) {
      expect(
        builders[platform].runtimeType.toString(),
        'CupertinoPageTransitionsBuilder',
      );
    }
  });

  test('system bars: transparent, as enableEdgeToEdge leaves them', () {
    for (final (built, iconBrightness) in [
      (theme, Brightness.dark),
      (
        M3ETheme.build(brightness: Brightness.dark, useDynamicColor: false),
        Brightness.light,
      ),
    ]) {
      final style = built.appBarTheme.systemOverlayStyle!;
      expect(style.statusBarColor, Colors.transparent);
      expect(style.systemNavigationBarColor, Colors.transparent);
      expect(style.statusBarIconBrightness, iconBrightness);
      expect(style.systemNavigationBarIconBrightness, iconBrightness);
      expect(style.systemStatusBarContrastEnforced, isFalse);
      expect(style.systemNavigationBarContrastEnforced, isTrue);
    }
  });

  group('type scale, as the KMP kit', () {
    Future<ThemeData> inTree(WidgetTester tester, ThemeData theme) async {
      late ThemeData resolved;
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Builder(
            builder: (context) {
              resolved = Theme.of(context);
              return const SizedBox();
            },
          ),
        ),
      );
      return resolved;
    }

    testWidgets('the kit\'s scale when given as textTheme', (tester) async {
      final t = (await inTree(
        tester,
        M3ETheme.light(useDynamicColor: false, textTheme: M3ETextTheme.build()),
      )).textTheme;
      expect(t.bodyLarge!.letterSpacing, 0);
      expect(t.titleMedium!.fontWeight, FontWeight.w600);
      // Each emphasized style is its baseline, as in M3EBaseTypography.
      expect(t.titleMediumEmphasized, t.titleMedium);
      expect(t.labelSmallEmphasized, t.labelSmall);
    });

    test('the kit\'s roles come from its own scale either way', () {
      final byDefault = theme.extension<M3ETypography>()!;
      final given = M3ETheme.light(
        useDynamicColor: false,
        textTheme: M3ETextTheme.build(),
      ).extension<M3ETypography>()!;
      for (final (a, b) in [
        (byDefault.cardTitle, given.cardTitle),
        (byDefault.body, given.body),
        (byDefault.actionLabel, given.actionLabel),
      ]) {
        expect(a, b);
        expect(a.letterSpacing, 0);
      }
      expect(byDefault.cardTitle.fontWeight, FontWeight.w600);
    });
  });

  testWidgets('the app bar is laid out and coloured as TopAppBar', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        // TopAppBar never centres, also where Flutter would (iOS).
        theme: theme.copyWith(platform: TargetPlatform.iOS),
        home: Scaffold(
          appBar: AppBar(
            title: const Text('Plain'),
            actions: [
              IconButton(icon: const Icon(Icons.search), onPressed: () {}),
            ],
          ),
          body: ListView(
            children: [
              for (var i = 0; i < 40; i++)
                SizedBox(height: 64, child: Text('row $i')),
            ],
          ),
        ),
      ),
    );
    final bar = tester.getRect(find.byType(AppBar));
    // AppBar.kt: the title box at TopAppBarTitleInset (12dp) pads 4dp more.
    expect(tester.getTopLeft(find.text('Plain')).dx - bar.left, 16);
    // The actions end TopAppBarHorizontalPadding (4dp) in.
    expect(bar.right - tester.getTopRight(find.byType(IconButton)).dx, 4);
    // AppBarSmallTokens.TitleFont: titleLarge.
    expect(styleOf(tester, 'Plain').fontSize, 22);

    // Without a scrollBehavior, TopAppBar keeps its surface under content.
    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    final material = materialIn(tester, find.byType(AppBar));
    expect(material.color, isSameColorAs(cs.surface));
    expect(material.elevation, 0);
  });

  testWidgets('an alert dialog is Compose\'s AlertDialog', (tester) async {
    await openFrom(
      tester,
      (context) => showDialog<void>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Title'),
          content: Text('Body ' * 80),
          actions: [TextButton(onPressed: () {}, child: const Text('OK'))],
        ),
      ),
      screen: const Size(1200, 900),
    );
    final finder = find
        .descendant(of: find.byType(Dialog), matching: find.byType(Material))
        .first;
    final material = tester.widget<Material>(finder);
    // DialogTokens: surfaceContainerHigh, extraLarge (28dp) corners,
    // headlineSmall, bodyMedium onSurfaceVariant text.
    expect(material.color, isSameColorAs(cs.surfaceContainerHigh));
    expect(radiusOf(material.shape), 28);
    expect(material.clipBehavior, Clip.antiAlias);
    expect(styleOf(tester, 'Title').fontSize, 24);
    final body = styleOf(tester, 'Body ' * 80);
    expect(body.fontSize, 14);
    expect(body.color, isSameColorAs(cs.onSurfaceVariant));
    // AlertDialog.kt: DialogMaxWidth.
    expect(tester.getSize(finder).width, 560);
  });

  testWidgets('a text field is Compose\'s filled TextField', (tester) async {
    await tester.pumpWidget(
      app(
        const SizedBox(
          width: 300,
          child: TextField(decoration: InputDecoration(labelText: 'Amount')),
        ),
      ),
    );
    final decoration = tester
        .widget<InputDecorator>(find.byType(InputDecorator))
        .decoration;
    // Filled, with Flutter's Material 3 filled border, fill and indicator.
    expect(decoration.filled, isTrue);
    expect(decoration.border, isNull);
    expect(decoration.focusedBorder, isNull);
    expect(decoration.fillColor, isNull);
    // TextFieldDefaults.MinHeight.
    expect(tester.getSize(find.byType(TextField)).height, 56);
    // The label floats up on focus.
    final resting = tester.getTopLeft(find.text('Amount')).dy;
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('Amount')).dy, lessThan(resting));
  });

  testWidgets('buttons are Compose\'s buttons', (tester) async {
    await tester.pumpWidget(
      app(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FilledButton(onPressed: () {}, child: const SizedBox()),
            FilledButton.tonal(onPressed: () {}, child: const SizedBox()),
            ElevatedButton(onPressed: () {}, child: const SizedBox()),
            OutlinedButton(onPressed: () {}, child: const Text('Out')),
            TextButton(onPressed: () {}, child: const SizedBox()),
            const ElevatedButton(onPressed: null, child: Text('Off')),
            const TextButton(onPressed: null, child: Text('Gone')),
          ],
        ),
      ),
    );
    // ButtonDefaults.MinWidth x MinHeight, full corners, labelLarge.
    for (final type in [FilledButton, ElevatedButton, TextButton]) {
      final finder = find
          .descendant(of: find.byType(type), matching: find.byType(Material))
          .first;
      expect(tester.getSize(finder), const Size(58, 40));
      expect(tester.widget<Material>(finder).shape, isA<StadiumBorder>());
    }
    expect(
      tester
          .getSize(
            find
                .descendant(
                  of: find.byType(FilledButton).at(1),
                  matching: find.byType(Material),
                )
                .first,
          )
          .width,
      58,
    );
    // OutlinedButtonTokens: onSurfaceVariant label, outlineVariant outline.
    final outlined = materialIn(tester, find.byType(OutlinedButton));
    expect(outlined.textStyle!.color, isSameColorAs(cs.onSurfaceVariant));
    expect(outlined.textStyle!.fontSize, 14);
    expect(
      (outlined.shape! as StadiumBorder).side.color,
      isSameColorAs(cs.outlineVariant),
    );
    // Disabled: an onSurface 10% container, an onSurfaceVariant 38% label.
    final off = materialIn(tester, find.byType(ElevatedButton).last);
    expect(off.color, isSameColorAs(cs.onSurface.withValues(alpha: 0.1)));
    expect(
      off.textStyle!.color,
      isSameColorAs(cs.onSurfaceVariant.withValues(alpha: 0.38)),
    );
    expect(
      materialIn(tester, find.byType(TextButton).last).textStyle!.color,
      isSameColorAs(cs.onSurfaceVariant.withValues(alpha: 0.38)),
    );
  });
}
