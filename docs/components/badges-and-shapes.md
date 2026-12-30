# Badges and shapes

`M3EIconBadge` is a small tonal square with an icon. `M3EScallopedBadge`
puts an icon in one of Material's `MaterialShapes` (a 12-sided cookie by
default), and pops when its tab becomes current again.

<!-- picture: badges -->
<table><tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/badges-material-dark.webp"><img src="../images/badges-material-light.webp" width="360" alt="Badges and shapes, Flutter and Compose"></picture><br><sub>Flutter and Compose</sub></td><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/badges-ios-dark.webp"><img src="../images/badges-ios-light.webp" width="360" alt="Badges and shapes, SwiftUI"></picture><br><sub>SwiftUI</sub></td></tr></table>

<!-- snippet: kmp/badges -->
```kotlin
@OptIn(ExperimentalMaterial3ExpressiveApi::class) // MaterialShapes is experimental
@Composable
fun CategoryBadges() {
    Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
        M3EIconBadge(icon = Icons.Rounded.Restaurant)
        M3EScallopedBadge(icon = Icons.Rounded.Star)
        M3EScallopedBadge(icon = Icons.Rounded.Add, shape = MaterialShapes.Sunny)
    }
}
```

<!-- snippet: flutter/badges -->
```dart
return Row(
  spacing: 12,
  children: [
    const M3EIconBadge(Icons.restaurant_rounded),
    const M3EScallopedBadge(child: Icon(Icons.star_rounded)),
    M3EScallopedBadge(
      shape: MaterialShapes.sunny,
      child: const Icon(Icons.add_rounded),
    ),
  ],
);
```

In Compose, `MaterialShapes` needs `ExperimentalMaterial3ExpressiveApi`, as
above.

The SwiftUI kit has `M3EIconBadge` only, drawn as iOS's Settings draws
its icons: a white SF Symbol on a square in the tint. The scalloped badge
belongs to Material's look and stays in the other two kits.

<!-- snippet: swift/badges -->
```swift
HStack(spacing: 12) {
    M3EIconBadge(systemImage: "fork.knife")
    M3EIconBadge(systemImage: "star.fill", tint: .orange)
}
```

The Flutter and KMP kits also have decorative shapes from the app the
Flutter kit came from, drawn the same in each: `M3EExpressiveShapes` (a
set of ten: a cookie and a clover from `MaterialShapes`, a soft hexagon, a
scalloped stamp, a ticket, a leaf, an arch, two with cut corners and a
stadium), `M3EExpressiveBadge` (a badge in any shape, with
`M3EScallopedBadge`'s pop, which it also plays when its shape or its
`pulseKey` changes), `M3ESoftPolygonBorder`, `M3EScallopedStampPillBorder`,
`M3ETicketNotchBorder`, `M3EWaveFillClipper` and `M3EBottomWaveFillClipper`
(fills that grow with a wavy edge), and `M3EDashedVerticalLine` (a
ticket's tear line). In Compose each of the shapes and clippers is a
`Shape` (give a clipper to `Modifier.clip`), and `M3EExpressiveShapes`
needs no opt-in; in Flutter they are `ShapeBorder`s and `CustomClipper`s.
`M3EWaveFillClipper`'s fill grows from the right in right-to-left layouts:
in Compose on its own, as a shape is drawn for the layout direction; in
Flutter give it `textDirection: Directionality.of(context)`, as a clipper
cannot read it. Of these, the SwiftUI kit has only `M3EDashedVerticalLine`.

<!-- snippet: kmp/expressive_shapes -->
```kotlin
Row {
    M3EExpressiveBadge(shape = M3EExpressiveShapes.clover, size = 56.dp) {
        Icon(Icons.Rounded.Eco, contentDescription = null) // tinted onPrimaryContainer
    }
    Surface(shape = M3ETicketNotchBorder(), color = MaterialTheme.colorScheme.tertiaryContainer) {
        Text("Ticket", Modifier.padding(horizontal = 20.dp, vertical = 12.dp))
    }
}
```

<!-- snippet: flutter/expressive_shapes -->
```dart
final colors = Theme.of(context).colorScheme;
return Row(
  spacing: 12,
  children: [
    M3EExpressiveBadge(
      size: 56,
      color: colors.primaryContainer,
      shape: M3EExpressiveShapes.clover,
      child: Icon(Icons.eco_rounded, color: colors.onPrimaryContainer),
    ),
    Material(
      shape: const M3ETicketNotchBorder(),
      color: colors.tertiaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Text(
          'Ticket',
          style: TextStyle(color: colors.onTertiaryContainer),
        ),
      ),
    ),
  ],
);
```
