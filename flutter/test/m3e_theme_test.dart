import 'package:flutter/foundation.dart';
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

  Material materialAround(WidgetTester tester, String text) =>
      tester.widget<Material>(
        find
            .ancestor(of: find.text(text), matching: find.byType(Material))
            .first,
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

  test('ripples as Compose does, not with InkSparkle', () {
    expect(theme.splashFactory, InkRipple.splashFactory);
  });

  test('draws the 2024 slider, as Compose 1.5 does', () {
    // ignore: deprecated_member_use
    expect(theme.sliderTheme.year2023, isFalse);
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

    testWidgets('Material\'s widgets get Compose\'s Typography() by default', (
      tester,
    ) async {
      final t = (await inTree(tester, theme)).textTheme;
      // TypeScaleTokens: sizes, weights and letter spacing.
      expect(t.headlineMedium!.fontSize, 28);
      expect(t.titleLarge!.fontWeight, FontWeight.w400);
      expect(t.titleMedium!.fontWeight, FontWeight.w500);
      expect(t.titleMedium!.letterSpacing, 0.15);
      expect(t.bodyLarge!.letterSpacing, 0.5);
      expect(t.bodyMedium!.letterSpacing, 0.25);
      expect(t.labelLarge!.letterSpacing, 0.1);
    });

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

  testWidgets('app bars are Compose\'s 64dp TopAppBar height', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Scaffold(
          appBar: const M3EShellAppBar(title: 'Ledger'),
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const Scaffold(
                    appBar: M3ESecondaryAppBar(title: 'Detail'),
                  ),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(AppBar)).height, 64);

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(AppBar).last).height, 64);

    // A new app, not the old one's navigator with Detail still on top.
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        theme: theme,
        home: Scaffold(appBar: AppBar(title: const Text('Plain'))),
      ),
    );
    expect(find.text('Plain'), findsOneWidget);
    expect(tester.getSize(find.byType(AppBar)).height, 64);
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

  testWidgets('the shell app bar\'s title starts 16dp in, as TopAppBar\'s', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: const Scaffold(appBar: M3EShellAppBar(title: 'Ledger')),
      ),
    );
    expect(tester.getTopLeft(find.text('Ledger')).dx, 16);
  });

  testWidgets('cards are Compose\'s elevated, filled and outlined cards', (
    tester,
  ) async {
    const elevated = Key('elevated');
    const filled = Key('filled');
    const outlined = Key('outlined');
    const box = SizedBox(width: 100, height: 50);
    await tester.pumpWidget(
      app(
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Card(key: elevated, child: box),
            Card.filled(key: filled, child: box),
            Card.outlined(key: outlined, child: box),
          ],
        ),
      ),
    );
    final e = materialIn(tester, find.byKey(elevated));
    final f = materialIn(tester, find.byKey(filled));
    final o = materialIn(tester, find.byKey(outlined));
    // ElevatedCardTokens, FilledCardTokens, OutlinedCardTokens: medium (12dp)
    // corners.
    expect(e.color, isSameColorAs(cs.surfaceContainerLow));
    expect(e.elevation, 1);
    expect(f.color, isSameColorAs(cs.surfaceContainerHighest));
    expect(f.elevation, 0);
    expect(o.color, isSameColorAs(cs.surface));
    expect(
      (o.shape! as RoundedRectangleBorder).side.color,
      isSameColorAs(cs.outlineVariant),
    );
    for (final m in [e, f, o]) {
      expect(radiusOf(m.shape), 12);
      // A Compose Surface clips its content.
      expect(m.clipBehavior, Clip.antiAlias);
    }
    // No margin.
    expect(tester.getSize(find.byKey(elevated)), const Size(100, 50));
  });

  testWidgets('chips are Compose\'s flat chips', (tester) async {
    await tester.pumpWidget(
      app(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ActionChip(label: const Text('Assist'), onPressed: () {}),
            FilterChip(
              label: const Text('Filter'),
              selected: true,
              onSelected: (_) {},
            ),
          ],
        ),
      ),
    );
    final assist = materialIn(tester, find.byType(ActionChip));
    final shape = assist.shape! as RoundedRectangleBorder;
    // AssistChipTokens: small (8dp) corners, a 1dp outlineVariant outline,
    // labelLarge.
    expect(radiusOf(shape), 8);
    expect(shape.side.color, isSameColorAs(cs.outlineVariant));
    expect(shape.side.width, 1);
    expect(styleOf(tester, 'Assist').fontSize, 14);
    // FilterChipTokens.FlatSelectedContainerColor.
    final ink = tester.widget<Ink>(
      find.descendant(of: find.byType(FilterChip), matching: find.byType(Ink)),
    );
    expect(
      (ink.decoration! as ShapeDecoration).color,
      isSameColorAs(cs.secondaryContainer),
    );
  });

  testWidgets('a snackbar floats 12dp in, as Compose\'s Snackbar', (
    tester,
  ) async {
    await openFrom(
      tester,
      (context) =>
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text('Saved'))),
    );
    final finder = find
        .descendant(of: find.byType(SnackBar), matching: find.byType(Material))
        .first;
    final material = tester.widget<Material>(finder);
    // SnackbarTokens: extraSmall (4dp) corners, inverseSurface, Level3.
    expect(radiusOf(material.shape), 4);
    expect(material.color, isSameColorAs(cs.inverseSurface));
    expect(material.elevation, 6);
    // Snackbar.kt: Modifier.padding(12.dp) around it.
    final rect = tester.getRect(finder);
    expect(rect.left, 12);
    expect(rect.right, 800 - 12);
    expect(styleOf(tester, 'Saved').fontSize, 14);
  });

  testWidgets('a popup menu is Compose\'s DropdownMenu', (tester) async {
    await tester.pumpWidget(
      app(
        PopupMenuButton<int>(
          itemBuilder: (_) => const [
            PopupMenuItem(value: 1, child: Text('One')),
          ],
        ),
      ),
    );
    await tester.tap(find.byType(PopupMenuButton<int>));
    await tester.pumpAndSettle();
    final menu = materialAround(tester, 'One');
    // MenuTokens: extraSmall (4dp) corners, surfaceContainer.
    expect(radiusOf(menu.shape), 4);
    expect(menu.color, isSameColorAs(cs.surfaceContainer));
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

  testWidgets('a modal bottom sheet is Compose\'s ModalBottomSheet', (
    tester,
  ) async {
    await openFrom(
      tester,
      (context) => showModalBottomSheet<void>(
        context: context,
        builder: (_) => const SizedBox(height: 120, child: Text('Sheet')),
      ),
    );
    final finder = find
        .ancestor(of: find.text('Sheet'), matching: find.byType(Material))
        .first;
    final sheet = tester.widget<Material>(finder);
    // SheetBottomTokens: surfaceContainerLow, extraLarge top corners.
    expect(sheet.color, isSameColorAs(cs.surfaceContainerLow));
    expect(radiusOf(sheet.shape), 28);
    expect(sheet.clipBehavior, Clip.antiAlias);
    // The default drag handle takes the top 48dp (22dp + 4dp + 22dp).
    expect(
      tester.getTopLeft(find.text('Sheet')).dy - tester.getTopLeft(finder).dy,
      48,
    );
  });

  testWidgets('a list tile is laid out and styled as ListItem', (tester) async {
    const tile = Key('tile');
    await tester.pumpWidget(
      app(
        const SizedBox(
          width: 400,
          child: ListTile(
            key: tile,
            leading: Icon(Icons.home),
            title: Text('Title'),
            subtitle: Text('Sub'),
            trailing: Icon(Icons.chevron_right),
          ),
        ),
      ),
    );
    final rect = tester.getRect(find.byKey(tile));
    // ListItem.kt: ListItemStartPadding and ListItemEndPadding, 16dp each.
    expect(tester.getTopLeft(find.byIcon(Icons.home)).dx - rect.left, 16);
    expect(
      rect.right - tester.getTopRight(find.byIcon(Icons.chevron_right)).dx,
      16,
    );
    // ListTokens: bodyLarge onSurface headline, bodyMedium onSurfaceVariant
    // supporting text.
    expect(styleOf(tester, 'Title').fontSize, 16);
    expect(styleOf(tester, 'Title').color, isSameColorAs(cs.onSurface));
    expect(styleOf(tester, 'Sub').fontSize, 14);
    expect(styleOf(tester, 'Sub').color, isSameColorAs(cs.onSurfaceVariant));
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

  testWidgets('a slider is drawn with Compose\'s track and colours', (
    tester,
  ) async {
    await tester.pumpWidget(
      // In a column, which leaves the slider its own height.
      app(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(width: 300, child: Slider(value: 0.5, onChanged: (_) {})),
          ],
        ),
      ),
    );
    bool track(Color color) {
      var found = false;
      void check(Symbol method, List<dynamic> args) {
        if (method == #drawRRect &&
            (args[0] as RRect).height == 16 &&
            (args[1] as Paint).color.toARGB32() == color.toARGB32()) {
          found = true;
        }
      }

      expect(
        tester.renderObject(find.byType(Slider)),
        paints..everything((method, args) {
          check(method, args);
          return true;
        }),
      );
      return found;
    }

    // SliderTokens: 16dp tracks, primary active, secondaryContainer
    // inactive.
    expect(track(cs.primary), isTrue);
    expect(track(cs.secondaryContainer), isTrue);

    // Compose's geometry: a 48dp slider whose track runs from edge to edge.
    expect(tester.getSize(find.byType(Slider)), const Size(300, 48));
    var left = double.infinity;
    var right = double.negativeInfinity;
    expect(
      tester.renderObject(find.byType(Slider)),
      paints..everything((method, args) {
        if (method == #drawRRect && (args[0] as RRect).height == 16) {
          final r = args[0] as RRect;
          if (r.left < left) left = r.left;
          if (r.right > right) right = r.right;
        }
        return true;
      }),
    );
    // In the slider's own coordinates.
    expect(left, 0);
    expect(right, 300);

    final s = theme.sliderTheme;
    expect(s.overlayColor, Colors.transparent);
    expect(s.activeTickMarkColor, isSameColorAs(cs.secondaryContainer));
    expect(s.inactiveTickMarkColor, isSameColorAs(cs.primary));
    expect(
      s.disabledActiveTickMarkColor,
      isSameColorAs(cs.onSurface.withValues(alpha: 0.12)),
    );
    expect(
      s.disabledInactiveTickMarkColor,
      isSameColorAs(cs.onSurface.withValues(alpha: 0.38)),
    );
    expect(
      s.disabledThumbColor,
      isSameColorAs(
        Color.alphaBlend(cs.onSurface.withValues(alpha: 0.38), cs.surface),
      ),
    );
  });

  test('a switch has no thumb icon, as Compose\'s', () {
    expect(theme.switchTheme.thumbIcon, isNull);
  });

  group('a disabled switch, as SwitchDefaults.colors()', () {
    // Compose's disabled colours: its tokens laid over `surface`.
    Color over(Color c) => Color.alphaBlend(c, cs.surface);
    const on = {WidgetState.disabled, WidgetState.selected};
    const off = {WidgetState.disabled};
    final sw = theme.switchTheme;

    test('is opaque, its tokens over surface', () {
      expect(sw.thumbColor!.resolve(on), isSameColorAs(cs.surface));
      expect(
        sw.thumbColor!.resolve(off),
        isSameColorAs(over(cs.onSurface.withValues(alpha: 0.38))),
      );
      expect(
        sw.trackColor!.resolve(on),
        isSameColorAs(over(cs.onSurface.withValues(alpha: 0.12))),
      );
      expect(
        sw.trackColor!.resolve(off),
        isSameColorAs(over(cs.surfaceContainerHighest.withValues(alpha: 0.12))),
      );
      expect(
        sw.trackOutlineColor!.resolve(off),
        isSameColorAs(over(cs.onSurface.withValues(alpha: 0.12))),
      );
    });

    test('keeps Flutter\'s colours when enabled, and no selected outline', () {
      for (final states in [
        <WidgetState>{},
        {WidgetState.selected},
        {WidgetState.hovered, WidgetState.selected},
      ]) {
        expect(sw.thumbColor!.resolve(states), isNull);
        expect(sw.trackColor!.resolve(states), isNull);
        expect(sw.trackOutlineColor!.resolve(states), isNull);
      }
      expect(sw.trackOutlineColor!.resolve(on), isNull);
    });

    testWidgets('is drawn in them on a tinted card', (tester) async {
      await tester.pumpWidget(
        app(
          Material(
            color: cs.tertiaryContainer,
            child: const Center(child: Switch(value: true, onChanged: null)),
          ),
        ),
      );
      expect(
        find.byType(Switch),
        paints..rrect(color: over(cs.onSurface.withValues(alpha: 0.12))),
      );
    });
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

  testWidgets('a segmented button labels in labelLarge, as Compose\'s', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        SegmentedButton<int>(
          segments: const [
            ButtonSegment(value: 1, label: Text('Day')),
            ButtonSegment(value: 2, label: Text('Week')),
          ],
          selected: const {1},
          onSelectionChanged: (_) {},
        ),
      ),
    );
    expect(styleOf(tester, 'Day').fontSize, 14);
    expect(styleOf(tester, 'Week').fontSize, 14);
  });

  testWidgets('a navigation bar is Compose\'s NavigationBar', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Scaffold(
          bottomNavigationBar: NavigationBar(
            selectedIndex: 0,
            destinations: const [
              NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
              NavigationDestination(icon: Icon(Icons.list), label: 'Feed'),
            ],
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(NavigationBar)).height, 80);
    expect(
      materialIn(tester, find.byType(NavigationBar)).color,
      isSameColorAs(cs.surfaceContainer),
    );
    // NavigationBarTokens: labelMedium, a secondary selected label.
    expect(styleOf(tester, 'Home').color, isSameColorAs(cs.secondary));
    expect(styleOf(tester, 'Home').fontSize, 12);
    expect(styleOf(tester, 'Feed').color, isSameColorAs(cs.onSurfaceVariant));
  });

  testWidgets('a tab bar labels in titleSmall, as PrimaryTabRow', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        const DefaultTabController(
          length: 2,
          child: TabBar(
            tabs: [
              Tab(text: 'One'),
              Tab(text: 'Two'),
            ],
          ),
        ),
      ),
    );
    expect(styleOf(tester, 'One').fontSize, 14);
    expect(styleOf(tester, 'One').color, isSameColorAs(cs.primary));
    expect(styleOf(tester, 'Two').fontSize, 14);
  });

  testWidgets('pickers are Compose\'s DatePicker and TimePicker dialogs', (
    tester,
  ) async {
    await openFrom(
      tester,
      (context) => showDatePicker(
        context: context,
        initialDate: DateTime(2026, 12, 24),
        firstDate: DateTime(2026),
        lastDate: DateTime(2027),
      ),
    );
    final date = materialIn(tester, find.byType(Dialog));
    // DatePickerModalTokens: surfaceContainerHigh, extraLarge (28dp).
    expect(date.color, isSameColorAs(cs.surfaceContainerHigh));
    expect(radiusOf(date.shape), 28);
    expect(theme.datePickerTheme.headerBackgroundColor, isNull);
    // The month's name: DatePickerDefaults' navigationContentColor.
    expect(
      tester.widget<Text>(find.text('December 2026')).style!.color,
      isSameColorAs(cs.onSurfaceVariant),
    );

    // Closes the date picker, so the button is not under its barrier.
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);

    await openFrom(
      tester,
      (context) => showTimePicker(
        context: context,
        initialTime: const TimeOfDay(hour: 9, minute: 30),
      ),
    );
    expect(find.byType(DatePickerDialog), findsNothing);
    final time = find.byType(TimePickerDialog);
    expect(time, findsOneWidget);
    // TimePickerTokens: surfaceContainerHigh, extraLarge (28dp), and
    // Flutter's own dial.
    final timeDialog = materialIn(tester, time);
    expect(timeDialog.color, isSameColorAs(cs.surfaceContainerHigh));
    expect(radiusOf(timeDialog.shape), 28);
    expect(theme.timePickerTheme.dialBackgroundColor, isNull);
    // AM is selected: Compose's updated toggle.
    expect(
      tester.widget<Text>(find.text('AM')).style!.color,
      isSameColorAs(cs.onPrimaryContainer),
    );
    expect(
      tester.widget<Text>(find.text('PM')).style!.color,
      isSameColorAs(cs.onSurfaceVariant),
    );
  });

  testWidgets('a refresh indicator is on Compose\'s container', (tester) async {
    await tester.pumpWidget(app(const RefreshProgressIndicator()));
    expect(
      materialIn(tester, find.byType(RefreshProgressIndicator)).color,
      isSameColorAs(cs.surfaceContainerHigh),
    );
  });

  testWidgets('a tooltip is Compose\'s PlainTooltip', (tester) async {
    await tester.pumpWidget(
      app(
        const Tooltip(message: 'Hint', child: SizedBox(width: 48, height: 48)),
      ),
    );
    await tester.longPress(find.byType(Tooltip));
    await tester.pump(const Duration(milliseconds: 200));
    final box = find
        .ancestor(of: find.text('Hint'), matching: find.byType(Container))
        .first;
    // PlainTooltipTokens: inverseSurface, extraSmall corners, bodySmall.
    final decoration =
        tester.widget<Container>(box).decoration! as BoxDecoration;
    expect(decoration.color, isSameColorAs(cs.inverseSurface));
    expect(decoration.borderRadius, BorderRadius.circular(4));
    expect(styleOf(tester, 'Hint').fontSize, 12);
    expect(styleOf(tester, 'Hint').color, isSameColorAs(cs.onInverseSurface));
    // TooltipMinHeight, and above its anchor.
    final rect = tester.getRect(box);
    expect(rect.height, 24);
    expect(
      rect.bottom,
      lessThanOrEqualTo(tester.getTopLeft(find.byType(SizedBox).last).dy),
    );
  });

  test('sizes do not shrink on desktop, as in Compose', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final desktop = M3ETheme.build(useDynamicColor: false);
    expect(desktop.visualDensity, VisualDensity.standard);
    expect(desktop.materialTapTargetSize, MaterialTapTargetSize.padded);
  });

  testWidgets('the expandable pill tile keeps the kit\'s row type', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        Material(
          child: M3EExpandablePillTile<String>(
            icon: Icons.language,
            title: 'Language',
            subtitle: 'English',
            items: const ['en', 'fr'],
            selectedValue: 'en',
            valueBuilder: (item) => item,
            labelBuilder: (_, item) => item,
            selectedBadgeLabel: 'EN',
            onChanged: (_) {},
          ),
        ),
      ),
    );
    final typography = theme.extension<M3ETypography>()!;
    expect(styleOf(tester, 'Language').fontSize, typography.listTitle.fontSize);
    expect(
      styleOf(tester, 'Language').fontWeight,
      typography.listTitle.fontWeight,
    );
    expect(styleOf(tester, 'English').fontSize, typography.supporting.fontSize);
  });
}
