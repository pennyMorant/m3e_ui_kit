// Copyright 2024 The Android Open Source Project
// Copyright 2026 pennyMorant
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.
//
// Ported to Dart, and modified, from androidx material3 1.5.0's carousel:
// Arrangement.kt, Keylines.kt, KeylineList.kt, Strategy.kt and
// KeylineSnapPosition.kt.

import 'dart:math' as math;

/// `CarouselDefaults.AnchorSize`.
const double _anchorSize = 10;

/// A place in a carousel, with the size an item has there. Items are laid
/// out end to end at their full size; as they scroll, each is masked to the
/// size, and moved to the place, between the two keylines it is at.
class CarouselKeyline {
  const CarouselKeyline._({
    required this.size,
    required this.offset,
    required this.unadjusted,
    required this.focal,
    required this.anchor,
    required this.pivot,
    required this.cutoff,
  });

  /// How much of an item shows there.
  final double size;

  /// Where the middle of an item is seen.
  final double offset;

  /// Where it would be with all items at their full size.
  final double unadjusted;

  /// Whether it is one of the largest.
  final bool focal;

  /// Out of sight, for the items on their way in and out.
  final bool anchor;

  /// Whether the others are set out from it.
  final bool pivot;

  /// How much of it is beyond the carousel's edge.
  final double cutoff;

  static CarouselKeyline _lerp(
    CarouselKeyline a,
    CarouselKeyline b,
    double t,
  ) => CarouselKeyline._(
    size: _mix(a.size, b.size, t),
    offset: _mix(a.offset, b.offset, t),
    unadjusted: _mix(a.unadjusted, b.unadjusted, t),
    cutoff: _mix(a.cutoff, b.cutoff, t),
    focal: (t < 0.5 ? a : b).focal,
    anchor: (t < 0.5 ? a : b).anchor,
    pivot: (t < 0.5 ? a : b).pivot,
  );
}

typedef _Lines = List<CarouselKeyline>;
typedef _Sized = ({double size, bool anchor});
typedef _Arrangement = ({
  double small,
  int smalls,
  double medium,
  int mediums,
  double large,
  int larges,
});

double _mix(double a, double b, double t) => a + (b - a) * t;

double _clamp(double value, double low, double high) =>
    math.max(low, math.min(high, value));

/// `Arrangement.findLowestCostArrangement`: of the counts allowed, those that
/// change the large items' size the least.
_Arrangement _bestArrangement({
  required double space,
  required double spacing,
  required double minSmall,
  required double maxSmall,
  required double small,
  required double medium,
  required double large,
  required List<int> smallCounts,
  required List<int> mediumCounts,
  required List<int> largeCounts,
}) {
  _Arrangement? best;
  var lowest = double.infinity;
  var priority = 1;
  for (final larges in largeCounts) {
    for (final mediums in mediumCounts) {
      for (final smalls in smallCounts) {
        final room = space - (larges + mediums + smalls - 1) * spacing;
        final taken = large * larges + medium * mediums + small * smalls;
        final smallSize = smalls > 0
            ? _clamp(small + (room - taken) / smalls, minSmall, maxSmall)
            : 0.0;
        var largeSize =
            (room - (smalls + mediums / 2) * smallSize) /
            (larges + mediums / 2);
        var mediumSize = (largeSize + smallSize) / 2;
        if (mediums > 0 && largeSize != large) {
          // The medium item gives, or takes, a tenth of its size.
          final wanted = (large - largeSize) * larges;
          final given =
              math.min(wanted.abs(), mediumSize * 0.1 * mediums) * wanted.sign;
          mediumSize -= given / mediums;
          largeSize += given / larges;
        }
        final valid = smalls > 0 && mediums > 0
            ? largeSize > mediumSize && mediumSize > smallSize
            : smalls == 0 || largeSize > smallSize;
        final cost = valid
            ? (large - largeSize).abs() * priority
            : double.maxFinite;
        if (cost < lowest) {
          lowest = cost;
          best = (
            small: smallSize,
            smalls: smalls,
            medium: mediumSize,
            mediums: mediums,
            large: largeSize,
            larges: larges,
          );
        }
        if (cost == 0) return best!;
        priority++;
      }
    }
  }
  return best!;
}

bool _cutLeft(double size, double offset) =>
    offset - size / 2 < 0 && offset + size / 2 > 0;

bool _cutRight(double size, double offset, double space) =>
    offset - size / 2 < space && offset + size / 2 > space;

/// The first and the last of the largest items.
(int, int) _focalRange(List<_Sized> sizes) {
  var first = -1;
  var size = 0.0;
  for (final (index, item) in sizes.indexed) {
    if (!item.anchor && item.size > size) {
      first = index;
      size = item.size;
    }
  }
  var last = first;
  while (last < sizes.length - 1 && sizes[last + 1].size == size) {
    last++;
  }
  return (first, last);
}

/// `createKeylinesWithPivot`: the keylines of [sizes], set out from the one
/// at [pivotAt], whose middle is at [pivotOffset].
_Lines _setOut(
  double space,
  double spacing,
  int pivotAt,
  double pivotOffset,
  List<_Sized> sizes,
) {
  final (first, last) = _focalRange(sizes);
  final full = sizes[first].size;
  CarouselKeyline line(
    int index,
    double offset,
    double unadjusted,
    double cutoff,
  ) => CarouselKeyline._(
    size: sizes[index].size,
    anchor: sizes[index].anchor,
    offset: offset,
    unadjusted: unadjusted,
    focal: index >= first && index <= last,
    pivot: index == pivotAt,
    cutoff: cutoff,
  );

  final pivot = sizes[pivotAt].size;
  final before = <CarouselKeyline>[];
  var edge = pivotOffset - full / 2 - spacing;
  var unadjusted = edge;
  for (var index = pivotAt - 1; index >= 0; index--) {
    final size = sizes[index].size;
    final offset = edge - size / 2;
    before.add(
      line(
        index,
        offset,
        unadjusted - full / 2,
        _cutLeft(size, offset) ? (offset - size / 2).abs() : 0,
      ),
    );
    edge -= size + spacing;
    unadjusted -= full + spacing;
  }
  final lines = [
    ...before.reversed,
    line(
      pivotAt,
      pivotOffset,
      pivotOffset,
      _cutLeft(pivot, pivotOffset)
          ? pivotOffset - pivot / 2
          : _cutRight(pivot, pivotOffset, space)
          ? pivotOffset + pivot / 2 - space
          : 0,
    ),
  ];
  edge = unadjusted = pivotOffset + full / 2 + spacing;
  for (var index = pivotAt + 1; index < sizes.length; index++) {
    final size = sizes[index].size;
    final offset = edge + size / 2;
    lines.add(
      line(
        index,
        offset,
        unadjusted + full / 2,
        _cutRight(size, offset, space) ? offset + size / 2 - space : 0,
      ),
    );
    edge += size + spacing;
    unadjusted += full + spacing;
  }
  return lines;
}

const _Sized _anchor = (size: _anchorSize, anchor: true);

List<_Sized> _several(int count, double size) =>
    List.filled(count, (size: size, anchor: false));

/// `createLeftAlignedKeylineList`.
_Lines _fromStart(
  double space,
  double spacing,
  double before,
  _Arrangement of,
) {
  final sizes = [
    (size: before, anchor: true),
    ..._several(of.larges, of.large),
    ..._several(of.mediums, of.medium),
    ..._several(of.smalls, of.small),
    _anchor,
  ];
  final (first, _) = _focalRange(sizes);
  return _setOut(space, spacing, first, sizes[first].size / 2, sizes);
}

/// `createCenterAlignedKeylineList`.
_Lines _fromMiddle(double space, double spacing, _Arrangement of) {
  final sizes = [
    _anchor,
    ..._several(of.smalls ~/ 2, of.small),
    ..._several(of.larges, of.large),
    ..._several(of.smalls ~/ 2, of.small),
    _anchor,
  ];
  final (first, last) = _focalRange(sizes);
  final after = last - first;
  final split = after.isEven ? 0.0 : spacing / 2;
  final middle =
      space / 2 - sizes[first].size / 2 * after - split - after ~/ 2 * spacing;
  return _setOut(space, spacing, first, middle, sizes);
}

List<int> _countdown(int from, int to) => [
  for (var count = from; count >= to; count--) count,
];

/// `multiBrowseKeylineList`.
List<CarouselKeyline> multiBrowseKeylines({
  required double space,
  required double spacing,
  required double preferred,
  required int count,
  required double minSmall,
  required double maxSmall,
}) {
  if (space <= 0 || preferred <= 0) return const [];
  final large = math.min(preferred, space);
  final small = _clamp(large / 3, minSmall, maxSmall);
  final medium = (large + small) / 2;
  final smalls = space < minSmall * 2 ? 0 : 1;
  final least = math.max(
    1,
    ((space - medium - maxSmall * smalls) / large).floor(),
  );
  final larges = _countdown((space / large).ceil(), least);
  _Arrangement find(List<int> smallCounts, List<int> mediumCounts) =>
      _bestArrangement(
        space: space,
        spacing: spacing,
        minSmall: minSmall,
        maxSmall: maxSmall,
        small: small,
        medium: medium,
        large: large,
        smallCounts: smallCounts,
        mediumCounts: mediumCounts,
        largeCounts: larges,
      );
  var found = find([smalls], const [1, 0]);
  final surplus = found.larges + found.mediums + found.smalls - count;
  if (surplus > 0) {
    // Too few items for it: without the small one.
    found = find([math.max(0, found.smalls - surplus)], [found.mediums]);
  }
  return _fromStart(space, spacing, _anchorSize, found);
}

/// `heroKeylineList`, centred.
List<CarouselKeyline> centeredHeroKeylines({
  required double space,
  required double spacing,
  required double? preferred,
  required int count,
  required double minSmall,
  required double maxSmall,
}) {
  if (space <= 0) return const [];
  final centered = count >= 3;
  final large = math.min(preferred ?? space, space);
  if (large <= 0) return const [];
  var smalls = count <= 1
      ? 0
      : centered
      ? 2
      : 1;
  if (space < minSmall * smalls + minSmall * 1.25) smalls = 0;
  final least = math.max(1, ((space - minSmall * smalls) / large).floor());
  final found = _bestArrangement(
    space: space,
    spacing: spacing,
    minSmall: minSmall,
    maxSmall: maxSmall,
    small: _clamp(large / 3, minSmall, maxSmall),
    medium: 0,
    large: large,
    smallCounts: [smalls],
    mediumCounts: const [0],
    largeCounts: _countdown((space / large).ceil(), least),
  );
  return centered && count >= found.larges + found.smalls
      ? _fromMiddle(space, spacing, found)
      : _fromStart(space, spacing, _anchorSize, found);
}

/// `uncontainedKeylineList`.
List<CarouselKeyline> uncontainedKeylines({
  required double space,
  required double spacing,
  required double size,
}) {
  if (space <= 0 || size <= 0) return const [];
  final large = math.min(size + spacing, space);
  final larges = math.max(1, (space / large).floor());
  final left = space - larges * large;
  // A third of it cut off, unless that makes it too like the large ones.
  var medium = math.max(left * 1.5, _anchorSize);
  if (medium > large * 0.85) {
    medium = math.min(math.max(large * 0.85, left * 1.2), large);
  }
  return _fromStart(
    space,
    spacing,
    math.max(math.min(_anchorSize, size), medium / 2),
    (
      small: 0,
      smalls: 0,
      medium: medium,
      mediums: left > 0 ? 1 : 0,
      large: large,
      larges: larges,
    ),
  );
}

int _firstFocal(_Lines lines) => lines.indexWhere((line) => line.focal);
int _lastFocal(_Lines lines) => lines.lastIndexWhere((line) => line.focal);

/// `createShiftedKeylineListForContentPadding`: room at the start for
/// [padding] above 0, or at the end below it, which the items' sizes give.
_Lines _padded(
  _Lines from,
  double space,
  double spacing,
  double padding,
  int pivotAt,
) {
  final less = padding / from.where((line) => !line.anchor).length;
  final sizes = [
    for (final line in from)
      (size: line.size - less.abs(), anchor: line.anchor),
  ];
  final offset = from[pivotAt].offset - less / 2 + padding;
  return [
    for (final (index, line) in _setOut(
      space,
      spacing,
      pivotAt,
      offset,
      sizes,
    ).indexed)
      CarouselKeyline._(
        size: line.size,
        offset: line.offset,
        unadjusted: from[index].unadjusted,
        focal: line.focal,
        anchor: line.anchor,
        pivot: line.pivot,
        cutoff: line.cutoff,
      ),
  ];
}

/// `moveKeylineAndCreateShiftedKeylineList`.
_Lines _shifted(
  _Lines from,
  double space,
  double spacing,
  int source,
  int target,
) {
  final way = source > target ? 1 : -1;
  final pivotAt = from.indexWhere((line) => line.pivot);
  final sizes = [
    for (final line in from) (size: line.size, anchor: line.anchor),
  ];
  sizes.insert(target, sizes.removeAt(source));
  final by = (from[source].size - from[source].cutoff + spacing) * way;
  return _setOut(
    space,
    spacing,
    pivotAt + way,
    from[pivotAt].offset + by,
    sizes,
  );
}

/// `getStartKeylineSteps`: from the keylines in the middle of the list to
/// those at its start, where the first item is large.
List<_Lines> _startSteps(
  _Lines lines,
  double space,
  double spacing,
  double padding,
) {
  final steps = [lines];
  final focal = _firstFocal(lines);
  final outer = lines.indexWhere((line) => !line.anchor);
  if (lines[focal].offset - lines[focal].size / 2 >= 0 && focal == outer) {
    if (padding != 0) steps.add(_padded(lines, space, spacing, padding, focal));
    return steps;
  }
  if (focal <= outer && lines[focal].cutoff > 0) {
    return steps..add(_shifted(lines, space, spacing, 0, 0));
  }
  for (var index = outer; index < focal; index++) {
    final step = steps.last;
    var target = lines.length - 1;
    if (index > 0) {
      final size = lines[index - 1].size;
      final found = step.indexWhere(
        (line) => line.size == size,
        _lastFocal(step),
      );
      target = (found < 0 ? step.length - 1 : found) - 1;
    }
    steps.add(_shifted(step, space, spacing, outer, target));
  }
  if (padding != 0) {
    final step = steps.removeLast();
    steps.add(_padded(step, space, spacing, padding, _firstFocal(step)));
  }
  return steps;
}

/// `getEndKeylineSteps`: and to those at its end, where the last one is.
List<_Lines> _endSteps(
  _Lines lines,
  double space,
  double spacing,
  double padding,
) {
  final steps = [lines];
  final focal = _lastFocal(lines);
  final outer = lines.lastIndexWhere((line) => !line.anchor);
  if (lines[focal].offset + lines[focal].size / 2 <= space && focal == outer) {
    if (padding != 0) {
      steps.add(_padded(lines, space, spacing, -padding, focal));
    }
    return steps;
  }
  if (outer <= focal && lines[focal].cutoff > 0) {
    return steps..add(_shifted(lines, space, spacing, 0, 0));
  }
  for (var index = outer; index > focal; index--) {
    final step = steps.last;
    var target = 0;
    if (index < lines.length - 1) {
      final size = lines[index + 1].size;
      final found = step.lastIndexWhere(
        (line) => line.size == size,
        _firstFocal(step) - 1,
      );
      target = math.max(0, found) + 1;
    }
    steps.add(_shifted(step, space, spacing, outer, target));
  }
  if (padding != 0) {
    final step = steps.removeLast();
    steps.add(_padded(step, space, spacing, -padding, _lastFocal(step)));
  }
  return steps;
}

/// `getStepInterpolationPoints`: how far along each step is, from 0 to 1.
List<double> _stepPoints(
  List<_Lines> steps,
  double distance, {
  required bool atStart,
}) {
  final points = [0.0];
  if (distance == 0) return points;
  for (var index = 1; index < steps.length; index++) {
    final before = steps[index - 1];
    final now = steps[index];
    final moved = atStart
        ? now.first.unadjusted - before.first.unadjusted
        : before.last.unadjusted - now.last.unadjusted;
    points.add(
      index == steps.length - 1 ? 1 : points[index - 1] + moved / distance,
    );
  }
  return points;
}

/// Compose's `Strategy`: where a carousel's items are, for each place it can
/// be scrolled to.
class CarouselStrategy {
  CarouselStrategy._({
    required _Lines lines,
    required this.space,
    required this.spacing,
    required this.padding,
    required this.count,
  }) : _lines = lines,
       itemSize = lines[_firstFocal(lines)].size,
       _starts = _startSteps(lines, space, spacing, padding),
       _ends = _endSteps(lines, space, spacing, padding) {
    _startShift = math.max(
      _starts.last.first.unadjusted - lines.first.unadjusted,
      padding,
    );
    _endShift = math.max(
      lines.last.unadjusted - _ends.last.last.unadjusted,
      padding,
    );
    _startPoints = _stepPoints(_starts, _startShift, atStart: true);
    _endPoints = _stepPoints(_ends, _endShift, atStart: false);
    final shown = [
      for (final step in [..._starts, ..._ends])
        for (final line in step)
          if (!line.anchor) line.size,
    ];
    minItemSize = shown.reduce(math.min);
    snaps = [for (var index = 0; index < count; index++) _snapOf(index)];
  }

  /// The strategy of [lines]; null without any, or without items.
  static CarouselStrategy? of(
    List<CarouselKeyline> lines, {
    required double space,
    required double spacing,
    required double padding,
    required int count,
  }) => lines.isEmpty || count <= 0
      ? null
      : CarouselStrategy._(
          lines: lines,
          space: space,
          spacing: spacing,
          padding: padding,
          count: count,
        );

  final _Lines _lines;

  /// The carousel's length.
  final double space;

  /// The room between items.
  final double spacing;

  /// The room before the first item and after the last.
  final double padding;

  /// How many items there are.
  final int count;

  /// The full size of an item.
  final double itemSize;

  /// The smallest an item is while the carousel rests.
  late final double minItemSize;

  /// Where the carousel rests with each item in its place.
  late final List<double> snaps;

  final List<_Lines> _starts;
  final List<_Lines> _ends;
  late final double _startShift;
  late final double _endShift;
  late final List<double> _startPoints;
  late final List<double> _endPoints;

  /// From the start of an item to that of the next.
  double get pitch => itemSize + spacing;

  /// The length of all items.
  double get length => pitch * count - spacing;

  /// How far it scrolls.
  double get maxScroll => math.max(0, length - space);

  double? _lastScroll;
  _Lines _lastLines = const [];

  /// `getKeylineListForScrollOffset`.
  _Lines _linesAt(double scroll) {
    if (_lastScroll == scroll) return _lastLines;
    _lastScroll = scroll;
    return _lastLines = _makeLinesAt(scroll);
  }

  _Lines _makeLinesAt(double scroll) {
    final place = math.max(0.0, scroll);
    final endFrom = math.max(0.0, maxScroll - _endShift);
    if (place >= _startShift && place <= endFrom) return _lines;
    var steps = _starts;
    var points = _startPoints;
    var along = _startShift > 0 ? _clamp(1 - place / _startShift, 0, 1) : 0.0;
    if (place > endFrom) {
      steps = _ends;
      points = _endPoints;
      along = maxScroll > endFrom
          ? _clamp((place - endFrom) / (maxScroll - endFrom), 0, 1)
          : 1;
      // Few items: straight from the start's keylines to the end's.
      if (endFrom < 0.01 && _starts.length == 2 && _ends.length == 2) {
        steps = [_starts[1], _ends[1]];
      }
    }
    for (var i = 1; i < steps.length && i < points.length; i++) {
      if (along > points[i]) continue;
      final low = points[i - 1];
      final high = points[i];
      final t = high > low ? _clamp((along - low) / (high - low), 0, 1) : 1.0;
      return [
        for (final (at, line) in steps[i - 1].indexed)
          CarouselKeyline._lerp(line, steps[i][at], t),
      ];
    }
    return steps.first;
  }

  /// `getSnapPositionOffset`, as an offset of the scroll.
  double _snapOf(int index) {
    var line = _lines[_firstFocal(_lines)];
    if (index < _starts.length) {
      final step = _starts[_starts.length - 1 - index];
      line = step[_firstFocal(step)];
    }
    final fromEnd = count - 1 - index;
    if (fromEnd < _ends.length &&
        count > _lastFocal(_lines) - _firstFocal(_lines) + 1) {
      final step = _ends[_ends.length - 1 - fromEnd];
      line = step[_lastFocal(step)];
    }
    return _clamp(
      index * pitch - (line.unadjusted - itemSize / 2),
      0,
      maxScroll,
    );
  }

  /// How much of item [index] shows with the carousel scrolled to [scroll],
  /// and how far its middle is moved from where it is laid out.
  ({double size, double shift}) itemAt(int index, double scroll) {
    final lines = _linesAt(scroll);
    final middle = index * pitch + itemSize / 2 - scroll;
    final before = lines.lastWhere(
      (line) => line.unadjusted < middle,
      orElse: () => lines.first,
    );
    final after = lines.firstWhere(
      (line) => line.unadjusted >= middle,
      orElse: () => lines.last,
    );
    if (identical(before, after)) {
      return (
        size: before.size,
        shift:
            before.offset - middle + (middle - before.unadjusted) / before.size,
      );
    }
    final line = CarouselKeyline._lerp(
      before,
      after,
      (middle - before.unadjusted) / (after.unadjusted - before.unadjusted),
    );
    return (size: line.size, shift: line.offset - middle);
  }

  /// The item whose place the carousel is nearest to; [known] where the last
  /// few share one.
  int itemNearest(double scroll, int known) {
    double off(int index) => (snaps[index] - scroll).abs();
    if (known >= 0 && known < count && off(known) < 1) return known;
    var nearest = 0;
    for (var index = 1; index < count; index++) {
      if (off(index) < off(nearest) - 0.5) nearest = index;
    }
    return nearest;
  }
}
