// Parity of M3ETopAppBar, M3EMediumFlexibleTopAppBar and
// M3ELargeFlexibleTopAppBar with Compose's TopAppBar (with a subtitle),
// MediumFlexibleTopAppBar and LargeFlexibleTopAppBar (material3 1.5.0,
// AppBar.kt): the AppBar*Tokens sizes and type, TopAppBarLayout's placement,
// TopAppBarColors, the two-row bar's collapse, fades and semantics, and
// settleAppBar's snap on the default effects spring.

import 'dart:math' as math;

import 'package:flutter/gestures.dart' show PointerScrollEvent, kTouchSlop;
import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

final ThemeData _theme = M3ETheme.light(useDynamicColor: false);
ColorScheme get _scheme => _theme.colorScheme;
// The text theme the bar reads: Theme.of localizes the type geometry.
final TextTheme _text = ThemeData.localize(
  _theme,
  _theme.typography.geometryThemeFor(ScriptCategory.englishLike),
).textTheme;

// AppBar.kt's TopTitleAlphaEasing and Compose's FastOutLinearInEasing.
const Curve _topTitleAlphaEasing = Cubic(0.8, 0, 0.8, 0.15);
const Curve _fastOutLinearIn = Cubic(0.4, 0, 1, 1);

/// An app around [home], under a system [inset].
Widget _app(
  Widget home, {
  EdgeInsets inset = EdgeInsets.zero,
  TextDirection textDirection = TextDirection.ltr,
  bool reduceMotion = false,
  double textScale = 1,
}) {
  return MaterialApp(
    theme: _theme,
    home: Directionality(
      textDirection: textDirection,
      child: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            padding: inset,
            viewPadding: inset,
            disableAnimations: reduceMotion,
            textScaler: TextScaler.linear(textScale),
          ),
          child: home,
        ),
      ),
    ),
  );
}

/// [bar] first in a scroll view of 40 rows 56dp tall, in a page that takes
/// taps when [tappable].
Widget _scrolling(
  Widget bar, {
  ScrollController? controller,
  bool tappable = false,
}) {
  Widget body = CustomScrollView(
    controller: controller,
    slivers: [
      bar,
      SliverList.list(
        children: [
          for (var i = 0; i < 40; i++)
            SizedBox(height: 56, child: Text('Item $i')),
        ],
      ),
    ],
  );
  if (tappable) body = GestureDetector(onTap: () {}, child: body);
  return Scaffold(body: body);
}

final Finder _layout = find.byWidgetPredicate(
  (widget) => widget.runtimeType.toString() == '_TopAppBarLayout',
);

/// The bar's painted box: the layout under the insets' padding.
Rect _barRect(WidgetTester tester) => tester.getRect(_layout);

/// The color the bar paints its container in.
Color _background(WidgetTester tester) {
  late Color color;
  expect(
    tester.renderObject(_layout),
    paints..something((method, arguments) {
      if (method != #drawRect) return false;
      color = (arguments[1] as Paint).color;
      return true;
    }),
  );
  return color;
}

/// The paragraph of [text] in the given type role.
RenderParagraph _paragraph(
  WidgetTester tester,
  String text,
  TextStyle? style,
) => tester
    .renderObjectList<RenderParagraph>(find.text(text))
    .singleWhere((p) => p.text.style?.fontSize == style?.fontSize);

Rect _rectOf(RenderBox box) => box.localToGlobal(Offset.zero) & box.size;

/// A paragraph's alphabetic baseline from its top.
double _baseline(RenderParagraph paragraph) {
  final painter = TextPainter(
    text: paragraph.text,
    textDirection: paragraph.textDirection,
    textScaler: paragraph.textScaler,
  )..layout(maxWidth: paragraph.size.width);
  final baseline = painter.computeDistanceToActualBaseline(
    TextBaseline.alphabetic,
  );
  painter.dispose();
  return baseline;
}

/// The clip in force at each paragraph the bar paints, in its coordinates
/// (null for none).
List<Rect?> _paragraphClips(WidgetTester tester) {
  final clips = <Rect?>[];
  final stack = <Rect?>[null];
  expect(
    tester.renderObject(_layout),
    paints..everything((method, arguments) {
      switch (method) {
        case #save || #saveLayer:
          stack.add(stack.last);
        case #restore:
          stack.removeLast();
        case #clipRect || #clipRRect || #clipPath:
          final rect = switch (arguments[0]) {
            final Rect rect => rect,
            final RRect rrect => rrect.outerRect,
            final Path path => path.getBounds(),
            _ => throw 'Unexpected clip ${arguments[0]}',
          };
          stack.last = stack.last?.intersect(rect) ?? rect;
        case #drawParagraph:
          clips.add(stack.last);
      }
      return true;
    }),
  );
  return clips;
}

/// Compose's TopAppBarMeasurePolicy for the title row's `Arrangement.Bottom`:
/// the title's top in a row of [rowHeight], [padding] from the row's
/// bottom to the title's last baseline, made smaller when it does not fit.
double _composeTitleTop({
  required double rowHeight,
  required double titleHeight,
  required double lastBaseline,
  required double padding,
}) {
  final paddingFromBottom = padding - (titleHeight - lastBaseline);
  final heightWithPadding = paddingFromBottom + titleHeight;
  final adjusted = heightWithPadding > rowHeight
      ? paddingFromBottom - (heightWithPadding - rowHeight)
      : paddingFromBottom;
  return rowHeight - titleHeight - math.max(0, adjusted);
}

/// The rects, in logical pixels, of the semantics nodes in the tree that
/// are labelled [label].
List<Rect> _semanticsRects(WidgetTester tester, String label) {
  final rects = <Rect>[];
  void visit(SemanticsNode node, Matrix4 parent) {
    final transform = node.transform == null
        ? parent
        : parent.multiplied(node.transform!);
    if (node.label == label) {
      rects.add(MatrixUtils.transformRect(transform, node.rect));
    }
    node.visitChildren((child) {
      visit(child, transform);
      return true;
    });
  }

  final ratio = tester.view.devicePixelRatio;
  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
    Matrix4.diagonal3Values(1 / ratio, 1 / ratio, 1),
  );
  return rects;
}

Finder _button(IconData icon) => find.widgetWithIcon(IconButton, icon);

Widget _back() => IconButton(
  onPressed: () {},
  tooltip: 'Back',
  icon: const Icon(Icons.arrow_back),
);

Widget _edit({VoidCallback? onPressed}) => IconButton(
  onPressed: onPressed,
  tooltip: 'Edit',
  icon: const Icon(Icons.edit),
);

/// Drags the content by [dy], past the touch slop and back when [dy] is
/// within it, and lets go at rest.
Future<void> _dragAndRelease(WidgetTester tester, double dy) async {
  final gesture = await tester.startGesture(
    tester.getCenter(find.text('Item 6')),
  );
  final slop = dy.sign * (kTouchSlop + 1);
  await gesture.moveBy(Offset(0, slop));
  await tester.pump();
  await gesture.moveBy(Offset(0, dy - slop));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 200));
  await gesture.up();
}

void main() {
  group('M3ETopAppBar', () {
    testWidgets('is 64dp, with the icon 4dp in and the title 4dp after it', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          Scaffold(
            appBar: M3ETopAppBar(
              title: const Text('Title'),
              navigationIcon: _back(),
              actions: [_edit(onPressed: () {})],
            ),
          ),
        ),
      );
      expect(_barRect(tester), const Rect.fromLTWH(0, 0, 800, 64));
      expect(
        tester.getRect(_button(Icons.arrow_back)),
        const Rect.fromLTWH(4, 8, 48, 48),
      );
      expect(
        tester.getRect(_button(Icons.edit)),
        const Rect.fromLTWH(800 - 4 - 48, 8, 48, 48),
      );
      final title = _paragraph(tester, 'Title', _text.titleLarge);
      // TopAppBarTitleInset is 12dp, under the 52dp icon box; the title box
      // pads 4dp; it is centred on the 64dp row.
      expect(_rectOf(title).left, 52 + 4);
      expect(_rectOf(title).top, (64 - title.size.height) / 2);
    });

    testWidgets('centered, the title is centred on the whole bar', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          Scaffold(
            appBar: M3ETopAppBar(
              title: const Text('Title'),
              subtitle: const Text('A longer subtitle'),
              titleHorizontalAlignment: CrossAxisAlignment.center,
              navigationIcon: _back(),
              actions: [
                _edit(onPressed: () {}),
                _edit(onPressed: () {}),
              ],
            ),
          ),
        ),
      );
      final title = _rectOf(_paragraph(tester, 'Title', _text.titleLarge));
      final subtitle = _rectOf(
        _paragraph(tester, 'A longer subtitle', _text.labelMedium),
      );
      // On the bar's width, not between the icon and the actions.
      expect(title.center.dx, moreOrLessEquals(400));
      expect(subtitle.center.dx, moreOrLessEquals(400));
    });

    testWidgets('mirrors right to left', (tester) async {
      await tester.pumpWidget(
        _app(
          Scaffold(
            appBar: M3ETopAppBar(
              title: const Text('Title'),
              subtitle: const Text('Subtitle'),
              navigationIcon: _back(),
              actions: [_edit(onPressed: () {})],
            ),
          ),
          textDirection: TextDirection.rtl,
        ),
      );
      expect(
        tester.getRect(_button(Icons.arrow_back)),
        const Rect.fromLTWH(800 - 4 - 48, 8, 48, 48),
      );
      expect(
        tester.getRect(_button(Icons.edit)),
        const Rect.fromLTWH(4, 8, 48, 48),
      );
      final title = _rectOf(_paragraph(tester, 'Title', _text.titleLarge));
      final subtitle = _rectOf(
        _paragraph(tester, 'Subtitle', _text.labelMedium),
      );
      expect(title.right, 800 - 52 - 4);
      // The column aligns its lines to its start: the right.
      expect(subtitle.right, title.right);
    });

    testWidgets('pads its content by the system bars', (tester) async {
      await tester.pumpWidget(
        _app(
          Scaffold(
            appBar: M3ETopAppBar(
              title: const Text('Title'),
              navigationIcon: _back(),
            ),
          ),
          inset: const EdgeInsets.only(top: 24, left: 10),
        ),
      );
      // The container fills the inset; the content sits under it.
      expect(_barRect(tester), const Rect.fromLTWH(0, 0, 800, 88));
      expect(
        tester.getRect(_button(Icons.arrow_back)),
        const Rect.fromLTWH(10 + 4, 24 + 8, 48, 48),
      );
      expect(_background(tester), isSameColorAs(_scheme.surface));
    });

    testWidgets('keeps its container color under scrolled content without a '
        'predicate', (tester) async {
      await tester.pumpWidget(
        _app(
          Scaffold(
            appBar: M3ETopAppBar(title: const Text('Title')),
            body: ListView(
              children: [
                for (var i = 0; i < 40; i++)
                  SizedBox(height: 56, child: Text('Item $i')),
              ],
            ),
          ),
        ),
      );
      await tester.drag(find.text('Item 3'), const Offset(0, -200));
      await tester.pumpAndSettle();
      expect(_background(tester), isSameColorAs(_scheme.surface));
    });

    testWidgets('in a Scaffold, which caps it at its expandedHeight, a taller '
        'title is clipped at the bar\'s bottom', (tester) async {
      await tester.pumpWidget(
        _app(
          Scaffold(
            appBar: M3ETopAppBar(
              title: const Text('Title'),
              subtitle: const Text('Subtitle'),
              navigationIcon: _back(),
            ),
            body: const Align(
              alignment: Alignment.topLeft,
              child: Text('Body'),
            ),
          ),
          textScale: 2,
        ),
      );
      final title = _paragraph(tester, 'Title', _text.titleLarge);
      final subtitle = _paragraph(tester, 'Subtitle', _text.labelMedium);
      expect(title.size.height + subtitle.size.height, greaterThan(64));
      expect(_barRect(tester), const Rect.fromLTWH(0, 0, 800, 64));
      expect(tester.getRect(find.text('Body')).top, 64);
      // Nothing it paints reaches below its bottom.
      final clips = _paragraphClips(tester);
      expect(clips, hasLength(greaterThanOrEqualTo(3)));
      for (final clip in clips) {
        expect(clip, isNotNull);
        expect(clip!.bottom, lessThanOrEqualTo(64));
      }
      // The title's first line shows from the row's top; the icon stays
      // centred on the bar.
      expect(_rectOf(title).top, 0);
      expect(
        tester.getRect(_button(Icons.arrow_back)),
        const Rect.fromLTWH(4, 8, 48, 48),
      );
    });

    testWidgets('reads its icon, title, subtitle and actions in order', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          Scaffold(
            appBar: M3ETopAppBar(
              title: const Text('Title'),
              subtitle: const Text('Subtitle'),
              navigationIcon: _back(),
              actions: [_edit(onPressed: () {})],
            ),
          ),
        ),
      );
      expect(find.bySemanticsLabel('Title'), findsOneWidget);
      expect(find.bySemanticsLabel('Subtitle'), findsOneWidget);
      final labels = <String>[];
      void collect(SemanticsNode node) {
        final label = node.label.isNotEmpty ? node.label : node.tooltip;
        if (label.isNotEmpty) labels.add(label);
        node.visitChildren((child) {
          collect(child);
          return true;
        });
      }

      collect(
        tester
            .binding
            .renderViews
            .first
            .owner!
            .semanticsOwner!
            .rootSemanticsNode!,
      );
      expect(
        labels.where((l) => ['Back', 'Title', 'Subtitle', 'Edit'].contains(l)),
        ['Back', 'Title', 'Subtitle', 'Edit'],
      );
      semantics.dispose();
    });

    testWidgets('takes focus in reading order: the icon, then the actions', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          Scaffold(
            appBar: M3ETopAppBar(
              title: const Text('Title'),
              navigationIcon: _back(),
              actions: [
                _edit(onPressed: () {}),
                IconButton(
                  onPressed: () {},
                  tooltip: 'Share',
                  icon: const Icon(Icons.share),
                ),
              ],
            ),
          ),
        ),
      );
      Widget? focused() => FocusManager.instance.primaryFocus?.context
          ?.findAncestorWidgetOfExactType<IconButton>();
      final order = <Widget?>[];
      for (var i = 0; i < 3; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        order.add(focused());
      }
      expect(order, [
        tester.widget(_button(Icons.arrow_back)),
        tester.widget(_button(Icons.edit)),
        tester.widget(_button(Icons.share)),
      ]);
    });

    testWidgets('a tap on the bar does not reach what is under it', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        _app(
          Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => taps++,
                ),
              ),
              Align(
                alignment: Alignment.topCenter,
                child: M3ETopAppBar(title: const Text('Title')),
              ),
            ],
          ),
        ),
      );
      await tester.tapAt(const Offset(400, 32));
      await tester.tapAt(const Offset(400, 200));
      expect(taps, 1);
    });

    testWidgets('meets the tap target, label and contrast guidelines', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          Scaffold(
            appBar: M3ETopAppBar(
              title: const Text('Title'),
              subtitle: const Text('Subtitle'),
              navigationIcon: _back(),
              actions: [_edit(onPressed: () {})],
            ),
          ),
        ),
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      semantics.dispose();
    });
  });

  group('M3EMediumFlexibleTopAppBar', () {
    testWidgets('is 112dp expanded with the title row under a 64dp top row', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          _scrolling(
            M3EMediumFlexibleTopAppBar(
              title: const Text('Title'),
              navigationIcon: _back(),
              actions: [_edit(onPressed: () {})],
            ),
          ),
        ),
      );
      expect(_barRect(tester), const Rect.fromLTWH(0, 0, 800, 112));
      expect(tester.getRect(find.text('Item 0')).top, 112);
      expect(
        tester.getRect(_button(Icons.arrow_back)),
        const Rect.fromLTWH(4, 8, 48, 48),
      );
      expect(
        tester.getRect(_button(Icons.edit)),
        const Rect.fromLTWH(748, 8, 48, 48),
      );
      final large = _paragraph(tester, 'Title', _text.headlineMedium);
      // AppBarMediumFlexibleTokens.TitleFont, 16dp in, the 24dp baseline
      // padding of MediumTitleBottomPadding cut to fit the 48dp row.
      expect(large.text.style!.color, _scheme.onSurface);
      expect(_rectOf(large).left, 16);
      expect(
        _rectOf(large).top,
        moreOrLessEquals(
          64 +
              _composeTitleTop(
                rowHeight: 112 - 64,
                titleHeight: large.size.height,
                lastBaseline: _baseline(large),
                padding: 24,
              ),
        ),
      );
      // The top row's small title, in titleLarge, centred in 64dp.
      final small = _paragraph(tester, 'Title', _text.titleLarge);
      expect(_rectOf(small).left, 56);
      expect(_rectOf(small).top, (64 - small.size.height) / 2);
      expect(_background(tester), isSameColorAs(_scheme.surface));
    });

    testWidgets('collapses with the scroll: the title row shrinks and clips, '
        'the titles cross-fade and the color turns', (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _app(
          _scrolling(
            M3EMediumFlexibleTopAppBar(
              title: const Text('Title'),
              navigationIcon: _back(),
            ),
            controller: controller,
          ),
        ),
      );
      final expandedTop = _rectOf(
        _paragraph(tester, 'Title', _text.headlineMedium),
      ).top;

      controller.jumpTo(20);
      await tester.pump();
      const fraction = 20 / 48;
      expect(_barRect(tester).height, 92);
      expect(tester.getRect(find.text('Item 0')).top, 92);
      // The title moves up with the row's bottom.
      expect(
        _rectOf(_paragraph(tester, 'Title', _text.headlineMedium)).top,
        expandedTop - 20,
      );
      expect(
        _background(tester),
        isSameColorAs(
          M3EColorTween.lerpOklab(
            _scheme.surface,
            _scheme.surfaceContainer,
            _fastOutLinearIn.transform(fraction),
          ),
        ),
      );
      final alphas = tester.layers.whereType<OpacityLayer>().map(
        (layer) => layer.alpha,
      );
      expect(
        alphas,
        containsAll([
          (_topTitleAlphaEasing.transform(fraction) * 255).round(),
          ((1 - fraction) * 255).round(),
        ]),
      );
      // The title row clips the title: Compose's clipToBounds.
      expect(
        tester.layers.whereType<ClipRectLayer>().map((l) => l.clipRect),
        contains(const Rect.fromLTWH(0, 64, 800, 28)),
      );

      controller.jumpTo(300);
      await tester.pump();
      expect(_barRect(tester).height, 64);
      expect(_background(tester), isSameColorAs(_scheme.surfaceContainer));
      // Pinned: the content scrolls under the 64dp bar.
      expect(tester.getRect(find.text('Item 5')).top, 112 + 5 * 56 - 300);
    });

    testWidgets('reads only the title that shows', (tester) async {
      final semantics = tester.ensureSemantics();
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _app(
          _scrolling(
            const M3EMediumFlexibleTopAppBar(
              title: Text('Title'),
              subtitle: Text('Subtitle'),
            ),
            controller: controller,
          ),
        ),
      );
      Rect labelled(String label) => _semanticsRects(tester, label).single;

      // Expanded: the title row's title and subtitle.
      expect(
        labelled('Title'),
        _rectOf(_paragraph(tester, 'Title', _text.headlineMedium)),
      );
      expect(
        labelled('Subtitle'),
        _rectOf(_paragraph(tester, 'Subtitle', _text.labelLarge)),
      );

      // Less than half collapsed (of 136 - 64): still those, where they
      // moved to, clipped by the shrinking row.
      controller.jumpTo(35);
      await tester.pump();
      final title = _rectOf(_paragraph(tester, 'Title', _text.headlineMedium));
      expect(title.top, lessThan(64));
      expect(
        labelled('Title'),
        title.intersect(const Rect.fromLTRB(0, 64, 800, 101)),
      );
      expect(
        labelled('Subtitle'),
        _rectOf(_paragraph(tester, 'Subtitle', _text.labelLarge)),
      );

      // Half collapsed: the top row's.
      controller.jumpTo(36);
      await tester.pump();
      expect(
        labelled('Title'),
        _rectOf(_paragraph(tester, 'Title', _text.titleLarge)),
      );
      expect(
        labelled('Subtitle'),
        _rectOf(_paragraph(tester, 'Subtitle', _text.labelMedium)),
      );

      // And back.
      controller.jumpTo(0);
      await tester.pump();
      expect(
        labelled('Title'),
        _rectOf(_paragraph(tester, 'Title', _text.headlineMedium)),
      );
      semantics.dispose();
    });

    testWidgets('snaps open when less than half collapsed', (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _app(
          _scrolling(
            const M3EMediumFlexibleTopAppBar(title: Text('Title')),
            controller: controller,
          ),
        ),
      );
      await _dragAndRelease(tester, -10);
      final released = controller.offset;
      expect(released, inExclusiveRange(0.48, 24));
      await tester.pump();
      await tester.pump();
      // On the DefaultEffects spring, from rest.
      await tester.pump(const Duration(milliseconds: 30));
      final spring = SpringSimulation(
        Springs.expressiveDefaultEffects,
        released,
        0,
        0,
      );
      expect(controller.offset, moreOrLessEquals(spring.x(0.030), epsilon: 1));
      await tester.pumpAndSettle();
      expect(controller.offset, 0);
      expect(_barRect(tester).height, 112);
    });

    testWidgets('snaps closed when half collapsed or more', (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _app(
          _scrolling(
            const M3EMediumFlexibleTopAppBar(title: Text('Title')),
            controller: controller,
          ),
        ),
      );
      await _dragAndRelease(tester, -30);
      expect(controller.offset, inInclusiveRange(24, 47));
      await tester.pumpAndSettle();
      expect(controller.offset, 48);
      expect(_barRect(tester).height, 64);
    });

    testWidgets('under reduced motion the snap jumps', (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _app(
          _scrolling(
            const M3EMediumFlexibleTopAppBar(title: Text('Title')),
            controller: controller,
          ),
          reduceMotion: true,
        ),
      );
      await _dragAndRelease(tester, -30);
      await tester.pump();
      expect(controller.offset, 48);
    });

    testWidgets('without snap it stays part way', (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _app(
          _scrolling(
            const M3EMediumFlexibleTopAppBar(title: Text('Title'), snap: false),
            controller: controller,
          ),
        ),
      );
      await _dragAndRelease(tester, -10);
      final released = controller.offset;
      await tester.pumpAndSettle();
      expect(controller.offset, released);
    });

    testWidgets('content that scrolls less than the bar collapses leaves it '
        'where the content ends: a release starts no snap', (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: CustomScrollView(
              controller: controller,
              slivers: const [
                M3EMediumFlexibleTopAppBar(title: Text('Title')),
                // 40dp of scrolling, of the bar's 48.
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 600 - 112 + 40,
                    child: Text('Item 6'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      expect(controller.position.maxScrollExtent, 40);
      await _dragAndRelease(tester, -30);
      final released = controller.offset;
      // More than half collapsed, short of the end.
      expect(released, inExclusiveRange(24, 40));
      final height = _barRect(tester).height;
      expect(height, 112 - released);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      expect(controller.position.isScrollingNotifier.value, isFalse);
      expect(controller.offset, released);
      await tester.pumpAndSettle();
      expect(controller.offset, released);
      expect(_barRect(tester).height, height);
    });

    testWidgets('settles only once the user lets go: not under a finger, nor '
        'after a wheel or a programmatic scroll', (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _app(
          _scrolling(
            const M3EMediumFlexibleTopAppBar(title: Text('Title')),
            controller: controller,
            // The page's tap recognizer keeps the scroll view from taking a
            // touch at once: the touch only holds the scroll position.
            tappable: true,
          ),
        ),
      );
      // A finger catches the snap closed part way: the bar stays under it.
      await _dragAndRelease(tester, -50);
      final released = controller.offset;
      expect(released, inExclusiveRange(24, 48));
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      expect(controller.offset, greaterThan(released));
      final gesture = await tester.startGesture(const Offset(400, 400));
      await tester.pump();
      final caught = controller.offset;
      expect(caught, lessThan(48));
      for (var frame = 0; frame < 10; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(controller.offset, caught);
      // It settles once the finger lifts.
      await gesture.up();
      await tester.pumpAndSettle();
      expect(controller.offset, moreOrLessEquals(48));

      // A mouse wheel's tick does not settle it.
      controller.jumpTo(0);
      await tester.pump();
      await tester.sendEventToBinding(
        const PointerScrollEvent(
          position: Offset(400, 400),
          scrollDelta: Offset(0, 30),
        ),
      );
      await tester.pumpAndSettle();
      expect(controller.offset, 30);

      // Nor does a scroll the app animates.
      controller.jumpTo(0);
      await tester.pump();
      controller.animateTo(
        30,
        duration: const Duration(milliseconds: 100),
        curve: Curves.linear,
      );
      await tester.pumpAndSettle();
      expect(controller.offset, 30);
    });

    testWidgets('exitUntilCollapsed expands only at the content start', (
      tester,
    ) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _app(
          _scrolling(
            const M3EMediumFlexibleTopAppBar(title: Text('Title')),
            controller: controller,
          ),
        ),
      );
      controller.jumpTo(500);
      await tester.pump();
      final gesture = await tester.startGesture(const Offset(400, 400));
      await gesture.moveBy(const Offset(0, kTouchSlop + 1));
      await gesture.moveBy(const Offset(0, 20));
      await tester.pump();
      expect(_barRect(tester).height, 64);
      await gesture.up();
    });

    testWidgets('enterAlways expands as soon as the content scrolls back', (
      tester,
    ) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _app(
          _scrolling(
            const M3EMediumFlexibleTopAppBar(
              title: Text('Title'),
              scrollBehavior: M3ETopAppBarScrollBehavior.enterAlways,
              snap: false,
            ),
            controller: controller,
          ),
        ),
      );
      controller.jumpTo(500);
      await tester.pump();
      expect(_barRect(tester).height, 64);
      final gesture = await tester.startGesture(const Offset(400, 400));
      await gesture.moveBy(const Offset(0, kTouchSlop + 1));
      await tester.pump();
      final before = controller.offset;
      final height = _barRect(tester).height;
      expect(height, 64 + (500 - before));
      await gesture.moveBy(const Offset(0, 20));
      await tester.pump();
      expect(_barRect(tester).height, height + 20);
      expect(controller.offset, before - 20);
      expect(controller.offset, greaterThan(400));
      await gesture.up();
    });

    testWidgets('enterAlways snaps the floating bar on the spring', (
      tester,
    ) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _app(
          _scrolling(
            const M3EMediumFlexibleTopAppBar(
              title: Text('Title'),
              scrollBehavior: M3ETopAppBarScrollBehavior.enterAlways,
            ),
            controller: controller,
          ),
        ),
      );
      controller.jumpTo(500);
      await tester.pump();
      final gesture = await tester.startGesture(const Offset(400, 400));
      await gesture.moveBy(const Offset(0, kTouchSlop + 1));
      await tester.pump();
      await gesture.moveBy(const Offset(0, 30));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      final offset = controller.offset;
      await gesture.up();
      await tester.pumpAndSettle();
      // More than half expanded: it springs open, the content stays put.
      expect(_barRect(tester).height, 112);
      expect(controller.offset, offset);
    });

    testWidgets('mirrors right to left', (tester) async {
      await tester.pumpWidget(
        _app(
          _scrolling(
            M3EMediumFlexibleTopAppBar(
              title: const Text('Title'),
              navigationIcon: _back(),
              actions: [_edit(onPressed: () {})],
            ),
          ),
          textDirection: TextDirection.rtl,
        ),
      );
      expect(tester.getRect(_button(Icons.arrow_back)).right, 800 - 4);
      expect(tester.getRect(_button(Icons.edit)).left, 4);
      expect(
        _rectOf(_paragraph(tester, 'Title', _text.headlineMedium)).right,
        800 - 16,
      );
      expect(
        _rectOf(_paragraph(tester, 'Title', _text.titleLarge)).right,
        800 - 56,
      );
    });

    testWidgets('pads its rows by the system bars', (tester) async {
      await tester.pumpWidget(
        _app(
          _scrolling(
            M3EMediumFlexibleTopAppBar(
              title: const Text('Title'),
              navigationIcon: _back(),
            ),
          ),
          inset: const EdgeInsets.only(top: 24),
        ),
      );
      expect(_barRect(tester), const Rect.fromLTWH(0, 0, 800, 24 + 112));
      expect(tester.getRect(_button(Icons.arrow_back)).top, 24 + 8);
      expect(tester.getRect(find.text('Item 0')).top, 24 + 112);
    });

    testWidgets('meets the tap target, label and contrast guidelines', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          _scrolling(
            M3EMediumFlexibleTopAppBar(
              title: const Text('Title'),
              subtitle: const Text('Subtitle'),
              navigationIcon: _back(),
              actions: [_edit(onPressed: () {})],
            ),
          ),
        ),
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      semantics.dispose();
    });
  });
}
