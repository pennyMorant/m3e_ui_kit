package com.m3e.uikit.primitives

import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.spring
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.LocalIndication
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.indication
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsPressedAsState
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.selection.selectable
import androidx.compose.foundation.selection.selectableGroup
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.ColorScheme
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.Immutable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Shape
import androidx.compose.ui.graphics.compositeOver
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.layout.layout
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.offset
import com.m3e.uikit.platform.rememberM3EHaptics
import com.m3e.uikit.platform.rememberReducedMotionEnabled
import com.m3e.uikit.theme.M3EExtendedColors
import com.m3e.uikit.theme.M3EMetricTileStyle
import com.m3e.uikit.theme.M3EMetricTone
import com.m3e.uikit.theme.M3ERadius
import com.m3e.uikit.theme.M3EThemeTokens
import com.m3e.uikit.theme.M3ETokens
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch

private val EntranceEasing = M3ETokens.EASING_EASE_OUT_CUBIC
private val StaggerGlide = 12.dp

/**
 * Tactile M3E pressable card with subtle `0.975f` press compression and spring release.
 *
 * The press scale is its only press feedback: it has no ripple. Under
 * reduced motion it does not scale.
 *
 * @param onClick called when the card is clicked, after a selection haptic.
 * @param modifier the [Modifier] for the card.
 * @param shape the card's shape, which also clips its content; the kit's
 *   `cardShape` by default.
 * @param containerColor the card's colour; the extended `tintedCardColor` by
 *   default.
 * @param content the card's content, inside its surface.
 */
@Composable
fun M3EPressableCard(
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    shape: Shape = M3ERadius.cardShape,
    containerColor: Color = M3EThemeTokens.extendedColors.tintedCardColor,
    content: @Composable () -> Unit,
) {
    val reducedMotion = rememberReducedMotionEnabled()
    val haptics = rememberM3EHaptics()
    val interactionSource = remember { MutableInteractionSource() }
    val pressed by interactionSource.collectIsPressedAsState()

    val scale by animateFloatAsState(
        targetValue = if (pressed && !reducedMotion) M3ETokens.MOTION_PRESS_SCALE else 1f,
        animationSpec = spring(dampingRatio = 0.65f, stiffness = 480f),
        label = "pressableCardScale",
    )

    Surface(
        modifier = modifier
            .graphicsLayer {
                scaleX = scale
                scaleY = scale
            }
            .clip(shape)
            .clickable(
                interactionSource = interactionSource,
                indication = null,
                onClick = {
                    haptics.selectionClick()
                    onClick()
                },
            ),
        shape = shape,
        color = containerColor,
        content = content,
    )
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
        Column(modifier = Modifier.padding(16.dp)) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically,
            ) {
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
                            text = trendLabel,
                            style = typography.chipLabel,
                            color = trendColor,
                        )
                    }
                }
            }
            Spacer(Modifier.height(14.dp))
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
 * Staggered entrance wrapper (30ms per index, fade + 12dp upward glide),
 * automatically disabled when OS Reduced Motion is enabled.
 *
 * When it enters the composition, [content] stays invisible for [index]
 * times [delayPerItemMs] (indexes past 8 wait as long as 8), then fades in
 * over 220ms while it glides up 12dp over 260ms. It plays once; under
 * reduced motion [content] shows at once.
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
    val alpha = remember { Animatable(if (reducedMotion) 1f else 0f) }
    // The share of the 12dp glide still to go, so the distance is in dp.
    val offsetY = remember { Animatable(if (reducedMotion) 0f else 1f) }

    LaunchedEffect(index, reducedMotion) {
        if (reducedMotion) {
            alpha.snapTo(1f)
            offsetY.snapTo(0f)
        } else {
            delay((index.coerceAtMost(8)) * delayPerItemMs)
            launch { alpha.animateTo(1f, tween(220, easing = EntranceEasing)) }
            launch { offsetY.animateTo(0f, tween(260, easing = EntranceEasing)) }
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
 *   is selected; it also names the bar for assistive tech.
 * @property value the bar's height, relative to the chart's largest value.
 *   A bar is never drawn lower than 8% of the chart's height, nor lower than
 *   it is wide.
 * @property formattedValue the value as shown in the readout while the bar is
 *   selected.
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
 * Dependency-free capsule bar chart with animated bar growth, tap-to-select
 * highlight, haptic feedback, and live selected readout header.
 *
 * For assistive tech the bars are a single choice, as Compose's
 * `SingleChoiceSegmentedButtonRow`: a selectable group of radio buttons,
 * each named by its label. The readout is a polite live region, announced
 * when the selection changes.
 *
 * A full-width card: the selected bar's label and formatted value on top,
 * then the bars, side by side and equally wide, each in a full-height track.
 * The selected bar is `primary`, the others `primary` at 72% alpha. A change
 * of a bar's height animates over 420ms, or is immediate under reduced
 * motion.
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
    val maxVal = (data.maxOfOrNull { it.value } ?: 1f).coerceAtLeast(0.01f)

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
                        animationSpec = tween(if (reducedMotion) 0 else 420, easing = EntranceEasing),
                        label = "barRatio$index",
                    )

                    val interactionSource = remember { MutableInteractionSource() }
                    Column(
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
                            .padding(horizontal = BarGap / 2)
                            .clip(M3ERadius.controlShape)
                            .indication(interactionSource, LocalIndication.current)
                            .padding(vertical = 4.dp),
                        horizontalAlignment = Alignment.CenterHorizontally,
                    ) {
                        Canvas(
                            modifier = Modifier
                                .fillMaxWidth()
                                .height(chartHeight),
                        ) {
                            val barW = (size.width * 0.62f).coerceAtLeast(10.dp.toPx())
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
                            val barH = (size.height * animatedRatio).coerceAtLeast(barW)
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
                            style = typography.chipLabel,
                            color = if (isSelected) cs.primary else cs.onSurfaceVariant,
                        )
                    }
                }
            }
        }
    }
}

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
