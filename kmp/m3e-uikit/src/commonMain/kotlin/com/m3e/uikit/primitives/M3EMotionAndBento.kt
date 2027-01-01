package com.m3e.uikit.primitives

import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.LocalIndication
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.indication
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.PressInteraction
import androidx.compose.foundation.interaction.collectIsPressedAsState
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.wrapContentWidth
import androidx.compose.foundation.selection.selectable
import androidx.compose.foundation.selection.selectableGroup
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.ColorScheme
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.contentColorFor
import androidx.compose.material3.ripple
import androidx.compose.runtime.Composable
import androidx.compose.runtime.Immutable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.drawWithContent
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Shape
import androidx.compose.ui.graphics.compositeOver
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.layout.IntrinsicMeasurable
import androidx.compose.ui.layout.IntrinsicMeasureScope
import androidx.compose.ui.layout.Layout
import androidx.compose.ui.layout.Measurable
import androidx.compose.ui.layout.MeasurePolicy
import androidx.compose.ui.layout.MeasureResult
import androidx.compose.ui.layout.MeasureScope
import androidx.compose.ui.layout.layout
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.traversalIndex
import androidx.compose.ui.text.rememberTextMeasurer
import androidx.compose.ui.unit.Constraints
import androidx.compose.ui.unit.Density
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.offset
import com.m3e.uikit.platform.rememberM3EHaptics
import com.m3e.uikit.platform.rememberReducedMotionEnabled
import com.m3e.uikit.theme.M3EExtendedColors
import com.m3e.uikit.theme.M3EMetricTileStyle
import com.m3e.uikit.theme.M3EMetricTone
import com.m3e.uikit.theme.M3EMotion
import com.m3e.uikit.theme.M3ERadius
import com.m3e.uikit.theme.M3EThemeTokens
import com.m3e.uikit.theme.M3ETokens
import com.m3e.uikit.theme.m3eMotionSpec
import kotlin.math.abs
import kotlin.math.ceil
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch

private val StaggerGlide = 12.dp

/**
 * Tactile M3E pressable card with subtle `0.975f` press compression and spring release.
 *
 * The press scale is its only press feedback: it has no ripple. While a
 * pointer hovers it, or it has keyboard focus, it shows the ripple's state
 * layer in its content colour, as any clickable Surface does. Under reduced
 * motion it does not scale.
 *
 * @param onClick called when the card is clicked, after its selection haptic.
 * @param modifier the [Modifier] for the card.
 * @param shape the card's shape, which also clips its content; the kit's
 *   `cardShape` by default.
 * @param containerColor the card's colour; the extended `tintedCardColor` by
 *   default.
 * @param contentPadding the space between the card's edges and [content];
 *   none by default. It is part of the card, so it takes clicks.
 * @param enableHaptics whether a click plays the card's selection haptic;
 *   [com.m3e.uikit.platform.M3EHapticsConfig.enabled] silences the whole kit
 *   instead.
 * @param content the card's content, inside its surface and [contentPadding].
 */
@Composable
fun M3EPressableCard(
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    shape: Shape = M3ERadius.cardShape,
    containerColor: Color = M3EThemeTokens.extendedColors.tintedCardColor,
    contentPadding: PaddingValues = PaddingValues(0.dp),
    enableHaptics: Boolean = true,
    content: @Composable () -> Unit,
) {
    val reducedMotion = rememberReducedMotionEnabled()
    val haptics = rememberM3EHaptics()
    val interactionSource = remember { MutableInteractionSource() }
    val pressed by interactionSource.collectIsPressedAsState()
    // The ripple's hover and focus state layers, without its press ripple:
    // the press is the scale. The ripple is drawn in the Surface's content
    // colour, as it would be inside the Surface.
    val stateLayerSource = remember { MutableInteractionSource() }
    LaunchedEffect(interactionSource) {
        interactionSource.interactions.collect {
            if (it !is PressInteraction) stateLayerSource.emit(it)
        }
    }

    val scale by animateFloatAsState(
        targetValue = if (pressed && !reducedMotion) M3ETokens.MOTION_PRESS_SCALE else 1f,
        animationSpec = m3eMotionSpec(M3EMotion.FastSpatial, reducedMotion),
        label = "pressableCardScale",
    )

    Surface(
        modifier = modifier
            .graphicsLayer {
                scaleX = scale
                scaleY = scale
            }
            .clip(shape)
            .indication(stateLayerSource, ripple(color = contentColorFor(containerColor)))
            .clickable(
                interactionSource = interactionSource,
                indication = null,
                onClick = {
                    if (enableHaptics) haptics.selectionClick()
                    onClick()
                },
            ),
        shape = shape,
        color = containerColor,
    ) {
        // The minimum size a modifier gives the card reaches the content, as
        // it does without a padding.
        Box(Modifier.padding(contentPadding), propagateMinConstraints = true) { content() }
    }
}

/**
 * Bento metric card template combining [M3EPressableCard], [M3EMetricTone],
 * [M3ECurrencyText], and an optional trend pill.
 *
 * Pressable only when given [onClick]; without it the card is a plain
 * surface that assistive tech does not offer as a button.
 *
 * From top to bottom: an [M3EIconBadge] in the [tone]'s colour with the
 * trend chip at the other end, [label], and [value] in an [M3ECurrencyText].
 *
 * Assistive tech reads [label], then [value], then the trend, though the
 * chip is drawn above them: with [onClick] as one clickable node whose text
 * comes in that order, without it as three nodes in the card's traversal
 * group, the chip last.
 *
 * @param label the caption above [value].
 * @param value the figure, already formatted; it dims its cents and shrinks
 *   to fit, as [M3ECurrencyText] does.
 * @param icon the badge's icon; decorative.
 * @param modifier the [Modifier] for the card.
 * @param tone the badge's colour.
 * @param trendLabel the trend chip's text, such as "+4%", or `null` (or
 *   blank) for no chip.
 * @param isNegativeTrend whether the trend is bad: the chip is then the
 *   extended `negativeAccent` instead of `tertiary`.
 * @param onClick called when the card is clicked, as [M3EPressableCard]'s
 *   `onClick`, or `null` for a card that does not react to clicks.
 */
@Composable
fun M3EStatBentoCard(
    label: String,
    value: String,
    icon: ImageVector,
    modifier: Modifier = Modifier,
    tone: M3EMetricTone = M3EMetricTone.Primary,
    trendLabel: String? = null,
    isNegativeTrend: Boolean = false,
    onClick: (() -> Unit)? = null,
) {
    val cs = MaterialTheme.colorScheme
    val ext = M3EThemeTokens.extendedColors
    val typography = M3EThemeTokens.typography
    val accent = M3EMetricTileStyle.accent(cs, tone)

    val content: @Composable () -> Unit = {
        // Composed in reading order, the label and figure and then the trend,
        // so that a clickable card, which merges its texts in the order they
        // are composed, reads them so; laid out from the last up, so that the
        // badge and trend chip are on top.
        Column(
            modifier = Modifier.padding(16.dp),
            verticalArrangement = LastChildOnTop,
        ) {
            Column {
                Text(
                    text = label,
                    style = typography.supportingLabel,
                    color = cs.onSurfaceVariant,
                )
                Spacer(Modifier.height(4.dp))
                M3ECurrencyText(
                    formatted = value,
                    style = typography.supportingMetric,
                    color = cs.onSurface,
                )
            }
            Spacer(Modifier.height(14.dp))
            // A trend too long for its place beside the badge, as with large
            // text, goes under it whole.
            Layout(content = {
                M3EIconBadge(icon = icon, tint = accent)
                if (!trendLabel.isNullOrBlank()) {
                    val trendColor = if (isNegativeTrend) ext.negativeAccent else cs.tertiary
                    Box(
                        modifier = Modifier
                            .clip(CircleShape)
                            .background(trendChipContainer(trendColor, ext))
                            .padding(horizontal = 8.dp, vertical = 3.dp),
                    ) {
                        Text(
                            text = isolatedFigure(trendLabel),
                            // A plain card's texts are its traversal group's
                            // nodes, which a screen reader visits top to
                            // bottom, then by this index: the trend, on top,
                            // comes after the label and figure.
                            modifier = Modifier.semantics { traversalIndex = 1f },
                            style = typography.chipLabel,
                            color = trendColor,
                        )
                    }
                }
            }, measurePolicy = BadgeAndTrend)
        }
    }
    if (onClick != null) {
        M3EPressableCard(
            onClick = onClick,
            modifier = modifier,
            containerColor = ext.tintedCardColor,
            content = content,
        )
    } else {
        Surface(
            modifier = modifier,
            shape = M3ERadius.cardShape,
            color = ext.tintedCardColor,
            content = content,
        )
    }
}

/**
 * The stat card's badge, and its trend at the end of the same line, 8dp from
 * it or more, or under it. Not a FlowRow, whose least intrinsic height is
 * less than it takes, so that a row of cards as high as each other
 * (`IntrinsicSize.Min`) would cut them off.
 */
private object BadgeAndTrend : MeasurePolicy {
    private val Gap = 8.dp

    private fun Density.onOneLine(children: List<IntrinsicMeasurable>, width: Int): Boolean =
        children.size < 2 ||
            width == Constraints.Infinity ||
            children.sumOf { it.maxIntrinsicWidth(Constraints.Infinity) } + Gap.roundToPx() <= width

    override fun MeasureScope.measure(measurables: List<Measurable>, constraints: Constraints): MeasureResult {
        val oneLine = onOneLine(measurables, constraints.maxWidth)
        val parts = measurables.map { it.measure(constraints.copy(minWidth = 0, minHeight = 0)) }
        val gap = Gap.roundToPx()
        val across = if (oneLine) parts.sumOf { it.width } + gap * (parts.size - 1) else parts.maxOf { it.width }
        val width = if (constraints.hasBoundedWidth) constraints.maxWidth else across
        val height = if (oneLine) parts.maxOf { it.height } else parts.sumOf { it.height } + gap
        return layout(width, height) {
            val badge = parts.first()
            badge.placeRelative(0, if (oneLine) (height - badge.height) / 2 else 0)
            parts.getOrNull(1)?.let { trend ->
                if (oneLine) {
                    trend.placeRelative(width - trend.width, (height - trend.height) / 2)
                } else {
                    trend.placeRelative(0, badge.height + gap)
                }
            }
        }
    }

    private fun IntrinsicMeasureScope.height(children: List<IntrinsicMeasurable>, width: Int): Int {
        val heights = children.map { it.maxIntrinsicHeight(width) }
        return if (onOneLine(children, width)) heights.max() else heights.sum() + Gap.roundToPx()
    }

    override fun IntrinsicMeasureScope.minIntrinsicHeight(measurables: List<IntrinsicMeasurable>, width: Int) =
        height(measurables, width)

    override fun IntrinsicMeasureScope.maxIntrinsicHeight(measurables: List<IntrinsicMeasurable>, width: Int) =
        height(measurables, width)

    override fun IntrinsicMeasureScope.minIntrinsicWidth(measurables: List<IntrinsicMeasurable>, height: Int) =
        measurables.maxOf { it.minIntrinsicWidth(height) }

    override fun IntrinsicMeasureScope.maxIntrinsicWidth(measurables: List<IntrinsicMeasurable>, height: Int) =
        measurables.sumOf { it.maxIntrinsicWidth(height) } + Gap.roundToPx() * (measurables.size - 1)
}

/**
 * A column's arrangement that places its children from the last, at the
 * top, to the first, below the others, with any room left under them, as
 * `Arrangement.Top` leaves it: Flutter's `VerticalDirection.up` with
 * `MainAxisAlignment.end`. Assistive tech reads a column's children in the
 * order they are composed, so with it they are read in another order than
 * they are seen in.
 */
private object LastChildOnTop : Arrangement.Vertical {
    override fun Density.arrange(totalSize: Int, sizes: IntArray, outPositions: IntArray) {
        var y = 0
        for (index in sizes.indices.reversed()) {
            outPositions[index] = y
            y += sizes[index]
        }
    }
}

/**
 * Staggered entrance wrapper (30ms per index, fade + 12dp upward glide),
 * automatically disabled when OS Reduced Motion is enabled.
 *
 * When it enters the composition, [content] stays invisible for [index]
 * times [delayPerItemMs] (indexes past 8 wait as long as 8), then fades in
 * with the theme's default effects spring while it glides up 12dp with its
 * default spatial spring (`MaterialTheme.motionScheme`). It plays once;
 * under reduced motion [content] shows at once.
 *
 * @param index the item's position in its list, which sets its delay.
 * @param modifier the [Modifier] for the wrapper.
 * @param delayPerItemMs the delay added per index, in milliseconds.
 * @param content the content that enters, in a box.
 */
@Composable
fun M3EStaggeredEntrance(
    index: Int,
    modifier: Modifier = Modifier,
    delayPerItemMs: Long = M3ETokens.MOTION_STAGGER_DELAY_MS.toLong(),
    content: @Composable () -> Unit,
) {
    val reducedMotion = rememberReducedMotionEnabled()
    val fadeSpec = m3eMotionSpec<Float>(M3EMotion.DefaultEffects, reducedMotion)
    val glideSpec = m3eMotionSpec<Float>(M3EMotion.DefaultSpatial, reducedMotion)
    val alpha = remember { Animatable(if (reducedMotion) 1f else 0f) }
    // The share of the 12dp glide still to go, so the distance is in dp.
    val offsetY = remember { Animatable(if (reducedMotion) 0f else 1f) }

    LaunchedEffect(index, reducedMotion) {
        if (reducedMotion) {
            alpha.snapTo(1f)
            offsetY.snapTo(0f)
        } else {
            delay((index.coerceAtMost(8)) * delayPerItemMs)
            launch { alpha.animateTo(1f, fadeSpec) }
            launch { offsetY.animateTo(0f, glideSpec) }
        }
    }

    Box(
        modifier = modifier.graphicsLayer {
            this.alpha = alpha.value
            translationY = offsetY.value * StaggerGlide.toPx()
        },
    ) {
        content()
    }
}

/**
 * A bar of [M3ECapsuleBarChart].
 *
 * @property label the text under the bar, and in the readout while the bar
 *   is selected; with [formattedValue] it names the bar for assistive tech.
 * @property value the bar's height, relative to the chart's largest value:
 *   the bar of the largest finite value reaches the top, however small it
 *   is. A bar is never drawn lower than 8% of the chart's height, nor lower
 *   than it is wide; when no value is above 0, every bar is that low. A NaN
 *   value draws no bar, and leaves the others as they are.
 * @property formattedValue the value as shown in the readout while the bar is
 *   selected, and said with [label] for the bar to assistive tech.
 */
@Immutable
data class M3EBarDatum(
    val label: String,
    val value: Float,
    val formattedValue: String,
)

/** The space between two bars of [M3ECapsuleBarChart]. */
private val BarGap = 8.dp

/**
 * The least space between two of [M3ECapsuleBarChart]'s labels; labels that
 * would come nearer are not all drawn.
 */
private val BarLabelSpacing = 4.dp

/**
 * Dependency-free capsule bar chart with animated bar growth, tap-to-select
 * highlight, haptic feedback, and live selected readout header.
 *
 * For assistive tech the bars are a single choice, as Compose's
 * `SingleChoiceSegmentedButtonRow`: a selectable group of radio buttons,
 * each named by its label and formatted value, as the readout says them,
 * so that each bar's amount is heard without selecting it. The readout is a
 * polite live region, announced when the selection changes.
 *
 * A full-width card: the selected bar's label and formatted value on top,
 * then the bars, side by side and equally wide, each in a full-height track,
 * with its label under it. The selected bar is `primary`, the others
 * `primary` at 72% alpha. A change of a bar's height animates with the
 * theme's default spatial spring (`MaterialTheme.motionScheme`), or is
 * immediate under reduced motion; a bar never grows past its track.
 *
 * A label is drawn whole, on one line, centred on its bar, never wrapped or
 * cut. When the labels do not all fit side by side 4dp apart (the days of a
 * month, or twelve months on a phone), only every few is drawn: every
 * n-th from the first, n the fewest bars the widest label fits across, and
 * always the selected bar's, in place of those beside it that it would
 * touch. Every bar is still named by its label for assistive tech.
 *
 * @param data the bars, from start to end. When empty, nothing is drawn.
 * @param selectedIndex the index of the selected bar, clamped to [data]'s
 *   indices.
 * @param onSelectIndex called with a bar's index when it is tapped and not
 *   already selected, after a selection haptic.
 * @param modifier the [Modifier] for the card.
 * @param chartHeight the height of the bars' tracks; the card is taller,
 *   with the readout and labels.
 */
@Composable
fun M3ECapsuleBarChart(
    data: List<M3EBarDatum>,
    selectedIndex: Int,
    onSelectIndex: (Int) -> Unit,
    modifier: Modifier = Modifier,
    chartHeight: Dp = 132.dp,
) {
    if (data.isEmpty()) return

    val cs = MaterialTheme.colorScheme
    val ext = M3EThemeTokens.extendedColors
    val typography = M3EThemeTokens.typography
    val haptics = rememberM3EHaptics()
    val reducedMotion = rememberReducedMotionEnabled()
    val safeSelected = selectedIndex.coerceIn(0, data.lastIndex)
    val maxVal = capsuleMaxValue(data)
    val labelStyle = typography.chipLabel
    // The widest label, whole on one line: with a bar's slot it says which
    // labels are drawn, once the slot's width is known.
    val textMeasurer = rememberTextMeasurer()
    val widestLabel = remember(data, labelStyle, textMeasurer) {
        data.maxOf { textMeasurer.measure(it.label, labelStyle, softWrap = false, maxLines = 1).size.width }
    }

    Surface(
        modifier = modifier.fillMaxWidth(),
        shape = M3ERadius.cardShape,
        color = ext.tintedCardColor,
    ) {
        Column(modifier = Modifier.padding(18.dp)) {
            val readout = data[safeSelected]
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    // A polite live region, as DatePicker's headline
                    // (DatePicker.kt:745-747): it says the current label and
                    // value, never the value fading out with the old one.
                    .clearAndSetSemantics {
                        liveRegion = LiveRegionMode.Polite
                        contentDescription = "${readout.label}, ${readout.formattedValue}"
                    },
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Text(
                    text = readout.label,
                    // What the amount leaves, so that a long label wraps
                    // and the amount stays whole.
                    modifier = Modifier
                        .weight(1f, fill = false)
                        .padding(end = 12.dp),
                    style = typography.supportingLabel,
                    color = cs.onSurfaceVariant,
                )
                // 16sp primary on the card leaves no room for dimmed cents.
                M3ECurrencyText(
                    formatted = readout.formattedValue,
                    style = typography.compactMetric,
                    color = cs.primary,
                    dimCents = false,
                )
            }
            Spacer(Modifier.height(14.dp))
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    // Bars BarGap apart, and a tap anywhere picks the nearest:
                    // each bar's slot takes half the gap on each side. The row
                    // is laid out one gap wider and moved half a gap to the
                    // start, so the bars sit where spacedBy(BarGap) puts them.
                    .layout { measurable, constraints ->
                        val gap = BarGap.roundToPx()
                        val placeable = measurable.measure(constraints.offset(horizontal = gap))
                        layout(placeable.width - gap, placeable.height) {
                            placeable.placeRelative(-gap / 2, 0)
                        }
                    }
                    // SegmentedButton.kt:336: one choice of the group.
                    .selectableGroup(),
                verticalAlignment = Alignment.Bottom,
            ) {
                data.forEachIndexed { index, item ->
                    val isSelected = index == safeSelected
                    val targetRatio = (item.value / maxVal).coerceIn(0.08f, 1f)
                    val animatedRatio by animateFloatAsState(
                        targetValue = targetRatio,
                        animationSpec = m3eMotionSpec(M3EMotion.DefaultSpatial, reducedMotion),
                        label = "barRatio$index",
                    )

                    val interactionSource = remember { MutableInteractionSource() }
                    Box(
                        modifier = Modifier
                            .weight(1f)
                            // A radio button, as SegmentedButton's (SegmentedButton.kt:239),
                            // over the whole slot; its ripple stays on the bar's column.
                            .selectable(
                                selected = isSelected,
                                interactionSource = interactionSource,
                                indication = null,
                                role = Role.RadioButton,
                            ) {
                                if (!isSelected) {
                                    haptics.selectionClick()
                                    onSelectIndex(index)
                                }
                            }
                            // Its label and amount, as the readout says them.
                            .semantics { contentDescription = "${item.label}, ${item.formattedValue}" }
                            .padding(horizontal = BarGap / 2),
                    ) {
                        Column(
                            modifier = Modifier.padding(vertical = 4.dp),
                            horizontalAlignment = Alignment.CenterHorizontally,
                        ) {
                            Canvas(
                                modifier = Modifier
                                    .fillMaxWidth()
                                    .height(chartHeight),
                            ) {
                                val barW = capsuleBarWidth(size.width.toDp()).toPx()
                                val left = (size.width - barW) / 2f
                                val radius = CornerRadius(barW / 2f, barW / 2f)

                                // Track
                                drawRoundRect(
                                    color = capsuleTrackColor(cs),
                                    topLeft = Offset(left, 0f),
                                    size = Size(barW, size.height),
                                    cornerRadius = radius,
                                )
                                // Active bar
                                val barH = (size.height * animatedRatio.coerceAtMost(1f)).coerceAtLeast(barW)
                                drawRoundRect(
                                    color = capsuleBarColor(cs, isSelected),
                                    topLeft = Offset(left, size.height - barH),
                                    size = Size(barW, barH),
                                    cornerRadius = radius,
                                )
                            }
                            Spacer(Modifier.height(6.dp))
                            Text(
                                text = item.label,
                                modifier = Modifier
                                    .fillMaxWidth()
                                    // Where the labels do not all fit side by
                                    // side, only every few is drawn, and the
                                    // selected bar's; each still names its bar.
                                    // The column is its slot less the gap.
                                    .drawWithContent {
                                        val step = capsuleLabelStep(
                                            slot = size.width + BarGap.toPx(),
                                            widest = widestLabel.toFloat(),
                                            spacing = BarLabelSpacing.toPx(),
                                            count = data.size,
                                        )
                                        if (capsuleLabelShown(index, safeSelected, step)) drawContent()
                                    }
                                    // Whole, on one line, centred on the bar: it
                                    // may reach past the bar's column, never wraps.
                                    .wrapContentWidth(unbounded = true),
                                style = labelStyle,
                                color = if (isSelected) cs.primary else cs.onSurfaceVariant,
                                maxLines = 1,
                                softWrap = false,
                            )
                        }
                        // The ripple, over the column and clipped to its
                        // corners on a layer of its own, so that a label
                        // reaching past the column is not clipped with it.
                        Box(
                            Modifier
                                .matchParentSize()
                                .clip(M3ERadius.controlShape)
                                .indication(interactionSource, LocalIndication.current),
                        )
                    }
                }
            }
        }
    }
}

/**
 * The value [M3ECapsuleBarChart]'s bars are as high as a share of: the
 * largest finite value in [data] when it is above 0, so that its bar
 * reaches the top however small it is; otherwise 1, so that every bar has
 * its least height. A NaN or infinite value is left out, so that it does
 * not take the other bars with it.
 */
internal fun capsuleMaxValue(data: List<M3EBarDatum>): Float {
    val largest = data.maxOfOrNull { if (it.value.isFinite()) it.value else 0f } ?: 0f
    return if (largest > 0f) largest else 1f
}

/**
 * How wide a bar of [M3ECapsuleBarChart] is in a [column]: 62% of it, 10 to
 * 32dp. A bar is never lower than it is wide, so wider ones, on a wide window
 * or where there are few, would all look as high as each other.
 */
internal fun capsuleBarWidth(column: Dp): Dp = (column * 0.62f).coerceIn(10.dp, 32.dp)

/**
 * Every how many of its [count] bars [M3ECapsuleBarChart] shows a label: 1
 * when the [widest] label and [spacing] fit in a bar's [slot] (its column
 * and half the gap on each side), otherwise the fewest slots they fit
 * across, at most [count], when only the selected bar's label shows, as it
 * does when the slot has no width. [slot], [widest] and [spacing] are in
 * pixels.
 */
internal fun capsuleLabelStep(slot: Float, widest: Float, spacing: Float, count: Int): Int {
    val most = count.coerceAtLeast(1)
    if (slot <= 0f) return most
    return ceil((widest + spacing) / slot).toInt().coerceIn(1, most)
}

/**
 * Whether the bar at [index] shows its label when the chart shows one every
 * [step] bars: the [selected] bar always does; of the others, every
 * [step]-th from the first does, unless it is fewer than [step] bars from
 * the selected one, whose label it would touch.
 */
internal fun capsuleLabelShown(index: Int, selected: Int, step: Int): Boolean =
    index == selected || (index % step == 0 && abs(index - selected) >= step)

/** The capsule chart's track, drawn over the card. */
internal fun capsuleTrackColor(cs: ColorScheme): Color = cs.surfaceContainerHighest.copy(alpha = 0.55f)

/**
 * The alpha of an unselected capsule bar's `primary`: the lowest that keeps
 * WCAG's 3:1 for graphics against the track (over the card) across the
 * golden seeds, light and dark.
 */
internal const val CapsuleUnselectedBarAlpha = 0.72f

/** A capsule bar's colour: `primary`, or [CapsuleUnselectedBarAlpha] of it when unselected. */
internal fun capsuleBarColor(cs: ColorScheme, selected: Boolean): Color =
    if (selected) cs.primary else cs.primary.copy(alpha = CapsuleUnselectedBarAlpha)

/**
 * The trend chip's container: a wash of its [trend] colour over the tile's
 * card. Light enough in the light theme (12%) that the chip's label, in
 * [trend] itself, keeps WCAG AA's 4.5:1.
 */
internal fun trendChipContainer(trend: Color, ext: M3EExtendedColors): Color =
    trend.copy(alpha = if (ext.isLight) 0.12f else 0.18f).compositeOver(ext.tintedCardColor)
