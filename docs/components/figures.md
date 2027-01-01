# Figures and charts

## Currency text

Draws an amount the app has formatted. A two-digit fraction at the very end
(`.56`, `,00`) is dimmed, digits are tabular, and an amount too wide for its
space shrinks to fit rather than losing digits. Pass `dimCents = false`
(SwiftUI `dimsCents: false`) where the dimmed digits would be too faint.

<!-- picture: currency_text -->
<table><tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/currency_text-material-dark.webp"><img src="../images/currency_text-material-light.webp" width="360" alt="Currency text, Flutter and Compose"></picture><br><sub>Flutter and Compose</sub></td><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/currency_text-ios-dark.webp"><img src="../images/currency_text-ios-light.webp" width="360" alt="Currency text, SwiftUI"></picture><br><sub>SwiftUI</sub></td></tr></table>

<!-- snippet: kmp/currency_text -->
```kotlin
M3ECurrencyText(
    formatted = "$1,234.56", // the app formats; the kit draws it
    style = M3EThemeTokens.typography.heroMetric,
    color = MaterialTheme.colorScheme.onSurface,
)
```

<!-- snippet: flutter/currency_text -->
```dart
return M3ECurrencyText(
  formatted: r'$1,234.56', // the app formats; the kit draws it
  style: context.m3eTypography.heroMetric,
  color: Theme.of(context).colorScheme.onSurface,
);
```

In SwiftUI it can also format the amount itself, from a currency code, in
the environment's locale. It takes its font and colour from the
environment, as `Text` does, and its digits roll when it changes.

<!-- snippet: swift/currency_text -->
```swift
@Environment(\.m3eTypography) private var type

var body: some View {
    VStack(alignment: .leading) {
        M3ECurrencyText(formatted: "$1,234.56") // the app formats; the kit draws it
        M3ECurrencyText(1234.56, currencyCode: "USD") // or the kit formats it
    }
    .font(type.heroMetric)
}
```

## Progress

`M3EGappedLinearProgress` is Compose's Expressive linear indicator: a gap
between the filled part and the track, round ends and a stop dot. Changes
animate with Material's spring. `M3EAnimatedRingProgress` is a large ring
with content in the middle (Compose `centerContent`, Flutter `child`,
SwiftUI `center`), drawn as Compose's circular indicator, with a gap
between the filled arc and the track. Both spring to each new value, at
once under reduced motion, and screen readers hear them as progress bars.

<!-- picture: progress -->
<table><tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/progress-material-dark.webp"><img src="../images/progress-material-light.webp" width="360" alt="Progress, Flutter and Compose"></picture><br><sub>Flutter and Compose</sub></td><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/progress-ios-dark.webp"><img src="../images/progress-ios-light.webp" width="360" alt="Progress, SwiftUI"></picture><br><sub>SwiftUI</sub></td></tr></table>

<!-- snippet: kmp/progress -->
```kotlin
M3EGappedLinearProgress(progress = 0.62f, modifier = Modifier.fillMaxWidth())
M3EAnimatedRingProgress(progress = 0.62f) {
    Text("62%", style = M3EThemeTokens.typography.featuredMetric)
}
```

<!-- snippet: flutter/progress -->
```dart
return const M3EGappedLinearProgress(value: 0.62);
```

<!-- snippet: flutter/ring_progress -->
```dart
return M3EAnimatedRingProgress(
  value: 0.62,
  child: Text('62%', style: context.m3eTypography.featuredMetric),
);
```

In SwiftUI they are drawn as iOS draws a progress bar and ring: in the
tint, over a track of the tint at 20%, without the gap or the stop dot.
Change their colour with `.tint(_:)`, and name the bar for VoiceOver with
`.accessibilityLabel(_:)`.

<!-- snippet: swift/progress -->
```swift
@Environment(\.m3eTypography) private var type

var body: some View {
    VStack(spacing: 24) {
        M3EGappedLinearProgress(value: 0.62)
        M3EAnimatedRingProgress(value: 0.62) {
            Text(0.62, format: .percent).font(type.featuredMetric)
        }
    }
}
```

## Wavy progress

Material's Expressive progress indicators. The linear one is a line that
waves while the work is under way (flat up to 10% and from 95%), with a gap
to the track and a stop dot at its end; the circular one is a 48 ring
whose arc morphs into a wavy star. Without a value, two wavy lines chase
along the track, or a wavy arc spins, growing and shrinking. Like
Compose's, they do not animate a new value themselves: ease it as the
examples do. Under reduced motion the wave stops and the indeterminate
ones hold still. Screen readers hear a progress bar.

<!-- picture: wavy_progress -->
<table><tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/wavy_progress-material-dark.webp"><img src="../images/wavy_progress-material-light.webp" width="360" alt="Wavy progress, Flutter and Compose"></picture><br><sub>Flutter and Compose</sub></td></tr></table>

<!-- snippet: kmp/wavy_progress_linear -->
```kotlin
// downloaded: null until the size is known, then 0 to 1.
val label = Modifier.semantics { contentDescription = "Downloading" }
if (downloaded == null) {
    LinearWavyProgressIndicator(modifier = label)
} else {
    // The indicator jumps between values; ease each step.
    val progress by animateFloatAsState(
        targetValue = downloaded,
        animationSpec = WavyProgressIndicatorDefaults.ProgressAnimationSpec,
    )
    LinearWavyProgressIndicator(progress = { progress }, modifier = label)
}
```

<!-- snippet: flutter/wavy_progress_linear -->
```dart
// downloaded: null until the size is known, then 0 to 1.
if (downloaded == null) {
  return const M3ELinearWavyProgressIndicator.indeterminate(
    semanticLabel: 'Downloading',
  );
}
// Ease each step, as Compose's ProgressAnimationSpec does.
return TweenAnimationBuilder<double>(
  tween: Tween(end: downloaded),
  duration: m3eReducedMotionOf(context)
      ? Duration.zero
      : M3EWavyProgressIndicatorDefaults.progressAnimationDuration,
  builder: (context, value, _) => M3ELinearWavyProgressIndicator(
    value: value,
    semanticLabel: 'Downloading',
  ),
);
```

<!-- snippet: kmp/wavy_progress_circular -->
```kotlin
// synced: null while the count is unknown, then 0 to 1.
val label = Modifier.semantics { contentDescription = "Syncing" }
if (synced == null) {
    CircularWavyProgressIndicator(modifier = label)
} else {
    CircularWavyProgressIndicator(progress = { synced }, modifier = label)
}
```

<!-- snippet: flutter/wavy_progress_circular -->
```dart
// synced: null while the count is unknown, then 0 to 1.
return synced == null
    ? const M3ECircularWavyProgressIndicator.indeterminate(
        semanticLabel: 'Syncing',
      )
    : M3ECircularWavyProgressIndicator(
        value: synced,
        semanticLabel: 'Syncing',
      );
```

## Stat card

A tile for one figure: a label, the value, an icon badge in the colour of
its `tone` (`Primary`, `Positive` in `tertiary`, `Secondary`, or `Neutral`
in `onSurfaceVariant`, with no accent), and an optional trend pill, red
with `isNegativeTrend`. Given `onClick` (Flutter: `onPressed`, SwiftUI:
`action`) it presses like the pressable card; without it, it is a plain
card that screen readers read as one group. Either way they read the
label, the value, then the trend, though the trend is drawn above them. A
trend too long for its place beside the badge, as with large text, goes
under it. Right to left, the sign of a figure or a trend stays before its
digits.

<!-- picture: stat_bento -->
<table><tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/stat_bento-material-dark.webp"><img src="../images/stat_bento-material-light.webp" width="360" alt="Stat card, Flutter and Compose"></picture><br><sub>Flutter and Compose</sub></td><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/stat_bento-ios-dark.webp"><img src="../images/stat_bento-ios-light.webp" width="360" alt="Stat card, SwiftUI"></picture><br><sub>SwiftUI</sub></td></tr></table>

<!-- snippet: kmp/stat_bento -->
```kotlin
Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
    M3EStatBentoCard(
        label = "Spent",
        value = "$820",
        icon = Icons.Rounded.ShoppingCart,
        modifier = Modifier.weight(1f),
        trendLabel = "+12%",
        isNegativeTrend = true,
        onClick = openSpending,
    )
    M3EStatBentoCard(
        label = "Saved",
        value = "$310",
        icon = Icons.Rounded.Savings,
        modifier = Modifier.weight(1f),
        tone = M3EMetricTone.Positive,
    )
}
```

<!-- snippet: flutter/stat_bento -->
```dart
return Row(
  children: [
    Expanded(
      child: M3EStatBentoCard(
        label: 'Spent',
        value: r'$820',
        icon: Icons.shopping_cart_rounded,
        trendLabel: '+12%',
        isNegativeTrend: true,
        onPressed: openSpending,
      ),
    ),
    const SizedBox(width: 12),
    const Expanded(
      child: M3EStatBentoCard(
        label: 'Saved',
        value: r'$310',
        icon: Icons.savings_rounded,
        tone: M3EMetricTone.positive,
      ),
    ),
  ],
);
```

In SwiftUI the tones are the tint, iOS's green, indigo and the secondary
label colour, and the badge is a white SF Symbol on a square, as in
Settings. The card also takes an `amount` and a `currencyCode`, and
formats the amount itself.

<!-- snippet: swift/stat_bento -->
```swift
HStack(alignment: .top, spacing: 12) {
    M3EStatBentoCard(
        "Spent",
        value: "$820",
        systemImage: "cart.fill",
        trend: "+12%",
        isNegativeTrend: true,
        action: openSpending
    )
    M3EStatBentoCard("Saved", value: "$310", systemImage: "banknote.fill", tone: .positive)
}
```

## Bar chart

Capsule bars in their tracks, with a readout of the selected bar above
them. The bar of the largest value reaches the top, however small the
values; a value that is not a number draws no bar. A bar grows or shrinks
to a new value on the theme's default spatial spring (at once under
reduced motion). Tapping a bar
selects it and plays a selection haptic; a tap between two bars picks the
nearer. Labels are drawn whole, on one line; when they do not all fit (the
days of a month on a phone), only every few is drawn, and always the
selected bar's. For assistive tech the bars are one choice, like radio
buttons, each named by its label, and the readout is a live region.

<!-- picture: capsule_bar_chart -->
<table><tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/capsule_bar_chart-material-dark.webp"><img src="../images/capsule_bar_chart-material-light.webp" width="360" alt="Bar chart, Flutter and Compose"></picture><br><sub>Flutter and Compose</sub></td><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/capsule_bar_chart-ios-dark.webp"><img src="../images/capsule_bar_chart-ios-light.webp" width="360" alt="Bar chart, SwiftUI"></picture><br><sub>SwiftUI</sub></td></tr></table>

<!-- snippet: kmp/capsule_bar_chart -->
```kotlin
val week = listOf(
    M3EBarDatum(label = "Mon", value = 32f, formattedValue = "$32"),
    M3EBarDatum(label = "Tue", value = 18f, formattedValue = "$18"),
    M3EBarDatum(label = "Wed", value = 45f, formattedValue = "$45"),
)
var day by remember { mutableIntStateOf(week.lastIndex) }
M3ECapsuleBarChart(data = week, selectedIndex = day, onSelectIndex = { day = it })
```

<!-- snippet: flutter/capsule_bar_chart -->
```dart
static const week = [
  M3EBarDatum(label: 'Mon', value: 32, formattedValue: r'$32'),
  M3EBarDatum(label: 'Tue', value: 18, formattedValue: r'$18'),
  M3EBarDatum(label: 'Wed', value: 45, formattedValue: r'$45'),
];
int day = week.length - 1;

@override
Widget build(BuildContext context) {
  return M3ECapsuleBarChart(
    data: week,
    selectedIndex: day,
    onSelected: (index) => setState(() => day = index),
  );
}
```

In SwiftUI the bars are drawn with Swift Charts. VoiceOver reads each bar
as Swift Charts does and offers the chart's audio graph, and the readout is
adjustable: a swipe up or down selects the next or the previous bar.

<!-- snippet: swift/capsule_bar_chart -->
```swift
private let week = [
    M3EBarDatum(label: "Mon", value: 32, formattedValue: "$32"),
    M3EBarDatum(label: "Tue", value: 18, formattedValue: "$18"),
    M3EBarDatum(label: "Wed", value: 45, formattedValue: "$45"),
]
@State private var day = 2 // the last

var body: some View {
    M3ECapsuleBarChart(week, selection: $day)
}
```

## Pressable card

A card that shrinks slightly while pressed and springs back, and plays a
selection haptic when tapped, without a ripple. Screen readers read its
content as one tappable item.

It has no padding unless given one (`contentPadding` in Compose, `padding` in
Flutter and SwiftUI, that of `style` in NSH). `enableHaptics` set to false
leaves out this card's haptic; [one switch](../theming.md#haptics) turns off the whole kit's. For a
picture or a wash behind the content, leave the padding out and put a `Box`,
`Stack` or `ZStack` in the card: the card clips it to its corners.

<!-- picture: pressable_card -->
<table><tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/pressable_card-material-dark.webp"><img src="../images/pressable_card-material-light.webp" width="360" alt="Pressable card, Flutter and Compose"></picture><br><sub>Flutter and Compose</sub></td><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/pressable_card-ios-dark.webp"><img src="../images/pressable_card-ios-light.webp" width="360" alt="Pressable card, SwiftUI"></picture><br><sub>SwiftUI</sub></td></tr></table>

<!-- snippet: kmp/pressable_card -->
```kotlin
M3EPressableCard(onClick = openBudget, contentPadding = PaddingValues(16.dp)) {
    Column {
        Text("Budget", style = M3EThemeTokens.typography.cardTitle)
        Text("$180 left", style = M3EThemeTokens.typography.supporting)
    }
}
```

<!-- snippet: flutter/pressable_card -->
```dart
return M3EPressableCard(
  onPressed: openBudget,
  padding: const EdgeInsets.all(16),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Budget', style: context.m3eTypography.cardTitle),
      Text(r'$180 left', style: context.m3eTypography.supporting),
    ],
  ),
);
```

<!-- snippet: swift/pressable_card -->
```swift
@Environment(\.m3eTypography) private var type

var body: some View {
    M3EPressableCard(
        padding: EdgeInsets(top: 16, leading: 16, bottom: 16, trailing: 16),
        action: openBudget
    ) {
        VStack(alignment: .leading) {
            Text("Budget").font(type.cardTitle)
            Text("$180 left").font(type.supporting)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
```

## Carousel

Items side by side, which grow as they come to their place and narrow as they
leave it. There are three, as Material has them: multi-browse, with large,
medium and small items; hero, a large one between two small; and uncontained,
items of one width that scroll freely. A flick goes to the next item, but in
the last.

In Compose they are Material's own. The Flutter kit's `M3ECarousel` has their
sizes, which Flutter's `CarouselView`, set by weights, has not: a port,
checked against Compose's code. The SwiftUI kit's has the same sizes with
iOS's corners and scrolling.

An item's content is as wide as a large item and shows its middle while the
item is narrow. What the item tells of itself (Compose's
`carouselItemDrawInfo`, Flutter's `info`, SwiftUI's `m3eCarouselItem` in the
environment) keeps a caption in sight. In SwiftUI all items are made at once:
it is for a few.

<!-- picture: carousel -->
<table><tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/carousel-material-dark.webp"><img src="../images/carousel-material-light.webp" width="360" alt="Carousel, Flutter and Compose"></picture><br><sub>Flutter and Compose</sub></td><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/carousel-ios-dark.webp"><img src="../images/carousel-ios-light.webp" width="360" alt="Carousel, SwiftUI"></picture><br><sub>SwiftUI</sub></td></tr></table>

<!-- snippet: kmp/carousel -->
```kotlin
HorizontalMultiBrowseCarousel(
    state = rememberCarouselState { albums.size },
    preferredItemWidth = 186.dp,
    itemSpacing = 8.dp,
    modifier = Modifier.height(200.dp),
) { index ->
    Box(
        Modifier
            .fillMaxSize()
            .maskClip(MaterialTheme.shapes.extraLarge)
            .background(MaterialTheme.colorScheme.secondaryContainer),
    ) {
        Text(albums[index], Modifier.align(Alignment.BottomStart).padding(16.dp))
    }
}
```

<!-- snippet: flutter/carousel -->
```dart
return SizedBox(
  height: 200,
  child: M3ECarousel.multiBrowse(
    preferredItemWidth: 186,
    itemSpacing: 8,
    itemCount: albums.length,
    itemBuilder: (context, index, info) => ColoredBox(
      color: cs.secondaryContainer,
      // The caption stays in sight, and fades as its item narrows; a
      // screen reader still says it.
      child: ListenableBuilder(
        listenable: info,
        builder: (context, caption) => Transform.translate(
          offset: Offset(info.inset, 0),
          child: Opacity(
            opacity: info.shownFraction,
            alwaysIncludeSemantics: true,
            child: caption,
          ),
        ),
        child: Align(
          alignment: AlignmentDirectional.bottomStart,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(albums[index]),
          ),
        ),
      ),
    ),
  ),
);
```

<!-- snippet: swift/carousel -->
```swift
@State private var album = 0

var body: some View {
    M3ECarousel(albums, style: .hero, selection: $album) { album in
        Rectangle()
            .fill(.tint.opacity(0.3))
            .overlay(alignment: .bottomLeading) { AlbumCaption(name: album.name) }
            // Also while the caption has faded.
            .accessibilityElement()
            .accessibilityLabel(album.name)
    }
    .frame(height: 200)
}

/// Stays in sight, and fades as its item narrows.
struct AlbumCaption: View {
    let name: String
    @Environment(\.m3eCarouselItem) private var item

    var body: some View {
        Text(name)
            .padding()
            .opacity(item.shownFraction)
            .padding(.leading, item.inset)
    }
}
```
