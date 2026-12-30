package com.m3e.uikit.shell

import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.animateContentSize
import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.animation.core.LinearEasing
import androidx.compose.animation.core.animate
import androidx.compose.animation.core.animateDpAsState
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.spring
import androidx.compose.animation.core.tween
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.gestures.awaitEachGesture
import androidx.compose.foundation.gestures.awaitFirstDown
import androidx.compose.foundation.gestures.awaitHorizontalTouchSlopOrCancellation
import androidx.compose.foundation.gestures.horizontalDrag
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.defaultMinSize
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.selection.selectableGroup
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.PlainTooltip
import androidx.compose.material3.Text
import androidx.compose.material3.TooltipAnchorPosition
import androidx.compose.material3.TooltipBox
import androidx.compose.material3.TooltipDefaults
import androidx.compose.material3.rememberTooltipState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.Immutable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.SideEffect
import androidx.compose.runtime.Stable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.key
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.setValue
import androidx.compose.runtime.snapshotFlow
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Rect
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Outline
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.Shape
import androidx.compose.ui.graphics.takeOrElse
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.input.pointer.positionChange
import androidx.compose.ui.input.pointer.util.VelocityTracker
import androidx.compose.ui.input.pointer.util.addPointerInputChange
import androidx.compose.ui.layout.LayoutCoordinates
import androidx.compose.ui.layout.layout
import androidx.compose.ui.layout.onGloballyPositioned
import androidx.compose.ui.layout.onSizeChanged
import androidx.compose.ui.layout.positionInParent
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.platform.LocalLayoutDirection
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.onClick
import androidx.compose.ui.semantics.onLongClick
import androidx.compose.ui.semantics.role
import androidx.compose.ui.semantics.selected
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Constraints
import androidx.compose.ui.unit.Density
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.unit.dp
import com.m3e.uikit.platform.M3EHapticsConfig
import com.m3e.uikit.platform.drawStadiumWithShadow
import com.m3e.uikit.platform.rememberM3EHaptics
import com.m3e.uikit.platform.rememberReducedMotionEnabled
import com.m3e.uikit.theme.M3EThemeTokens
import kotlin.math.roundToInt
import kotlin.math.sqrt
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Job
import kotlinx.coroutines.launch

/**
 * The nav bar's easing. This component follows the Flutter kit's
 * `M3EShellNavBar`, which uses Flutter's `Curves.easeOutCubic`;
 * Compose's `EaseOutCubic` has different control points.
 */
private val NavEaseOutCubic = CubicBezierEasing(0.215f, 0.61f, 0.355f, 1f)

/** Flutter `SpringDescription(mass: 1, stiffness: 520, damping: 32)`. */
private const val SNAP_STIFFNESS = 520f
private val SNAP_DAMPING_RATIO = 32f / (2f * sqrt(1f * SNAP_STIFFNESS)) // damping / (2·√(mass·stiffness))

/**
 * A destination of [M3EShellNavBar]. A long press on it shows [tooltip], or
 * [label] when there is none, as the Flutter kit's `M3ENavDestination`.
 *
 * [M3ENavBar] takes the same destinations for both its bars.
 *
 * @property label the destination's name: shown beside its icon while it is
 *   selected, and its name for assistive tech. The standard bar shows it
 *   under the icon.
 * @property icon the icon shown while the destination is not selected.
 * @property selectedIcon the icon shown while it is selected, or, in the
 *   floating bar, while the pill is dragged over it, where it fills in over
 *   [icon]. [icon] by default.
 * @property tooltip the floating bar's long-press tooltip, or `null` to show
 *   [label]. The standard bar does not use it.
 */
@Immutable
data class M3ENavDestination(
    val label: String,
    val icon: ImageVector,
    val selectedIcon: ImageVector = icon,
    val tooltip: String? = null,
)

/**
 * Floating capsule navigation bar whose indicator pill can be dragged across
 * destinations, ported line for line from the Flutter kit's
 * `M3EShellNavBar`.
 *
 * - Bar: `surfaceContainer` stadium, at least 64.dp tall, 8.dp padding,
 *   6.dp elevation, 0.6.dp `outlineVariant` outline (alpha 0.30 light /
 *   0.22 dark). [style] changes these and the values below that it names;
 *   its defaults are the bar described here.
 * - Pill: `secondaryContainer`. Tapping a destination, or changing
 *   [currentIndex], moves it with one spring (stiffness 520, damping 32) that
 *   interpolates both position and width toward the target.
 * - Drag: the pill keeps the point where the finger grabbed it, takes a width
 *   interpolated between the neighbouring destinations, rubber-bands past the
 *   ends, and stretches with drag speed. While dragging it gains a 0.6.dp
 *   outline and a soft shadow. On release it commits the nearest destination
 *   (a fast flick advances one) and springs there from where it was let go.
 *   Only a release back onto the current destination keeps the release
 *   velocity: a new destination restarts the spring from rest, as the
 *   original bar does.
 * - Items: no ripple, 160 ms colour change, 220 ms label expand, the selected
 *   icon fills in radially and bounces when highlighted. A long press shows
 *   the destination's tooltip (Material's plain tooltip, above it) with the
 *   long-press haptic when the kit's haptics are on, as the Flutter kit's
 *   bar does; a drag closes it.
 * - Haptics: a selection haptic on a tap on another destination, when a drag
 *   starts, and each time the pill moves over another destination.
 * - Under reduced motion the pill, colours, label and icon change at once.
 *
 * The bar does not change its selection by itself: it reports the user's
 * choice through [onDestinationSelected], and moves once the app passes the
 * new [currentIndex].
 *
 * @param currentIndex the index of the selected destination, under the pill
 *   and with its label shown.
 * @param destinations the destinations, from start to end (mirrored in
 *   right-to-left layouts). When empty, nothing is drawn; a change in their
 *   number resets the bar.
 * @param onDestinationSelected called with the index of a destination other
 *   than [currentIndex] when the user taps it or releases the pill on it.
 * @param modifier the [Modifier] for the bar.
 * @param onPreviewIndexChanged called with the destination under the pill
 *   while dragging, and with `null` when the drag ends.
 * @param style the bar's colours, sizes, label and switches (drag,
 *   haptics, the current destination's label); see [M3EShellNavBarStyle].
 */
@Composable
fun M3EShellNavBar(
    currentIndex: Int,
    destinations: List<M3ENavDestination>,
    onDestinationSelected: (Int) -> Unit,
    modifier: Modifier = Modifier,
    onPreviewIndexChanged: ((Int?) -> Unit)? = null,
    style: M3EShellNavBarStyle = M3EShellNavBarStyle(),
) {
    if (destinations.isEmpty()) return
    // A different number of destinations starts over, as in the reference.
    key(destinations.size) {
        ShellNavBar(currentIndex, destinations, onDestinationSelected, modifier, onPreviewIndexChanged, style)
    }
}

/** Mutable state of one nav bar. Lengths are in pixels, x in track space. */
@Stable
private class ShellNavBarState(private val count: Int, initialIndex: Int) {
    private val pendingSlots = arrayOfNulls<NavSlot>(count)
    var slots by mutableStateOf<List<NavSlot>>(emptyList())
        private set
    var trackWidth by mutableFloatStateOf(0f)
    val measured: Boolean get() = slots.size == count

    var barCoords: LayoutCoordinates? = null
    var trackCoords: LayoutCoordinates? = null
    var pointerDownX: Float? = null

    var isDragging by mutableStateOf(false)
    var dragLeft by mutableFloatStateOf(0f)
    var dragWidth by mutableFloatStateOf(0f)
    var dragStretch by mutableFloatStateOf(0f)
    var grabAnchor = 0.5f
    var previewIndex by mutableStateOf<Int?>(null)

    var snapFromLeft by mutableStateOf<Float?>(null)
    var snapFromWidth by mutableStateOf<Float?>(null)
    var snapProgress by mutableFloatStateOf(1f)
    var snapRunning by mutableStateOf(false)
    private var snapJob: Job? = null

    /** The index the last composition showed; used to spot external changes. */
    var lastIndex = initialIndex

    fun setSlot(index: Int, slot: NavSlot) {
        pendingSlots[index] = slot
        if (pendingSlots.any { it == null }) return
        val next = pendingSlots.map { it!! }
        val changed = next.size != slots.size || next.indices.any { !next[it].closeTo(slots[it]) }
        if (changed) slots = next
    }

    fun metricFor(index: Int): NavSlot? =
        if (slots.isEmpty()) null else slots[index.coerceIn(0, slots.lastIndex)]

    /** Bar-local x (pointer input space) to track-local x. */
    fun toTrackX(barX: Float): Float? {
        val bar = barCoords ?: return null
        val track = trackCoords ?: return null
        if (!bar.isAttached || !track.isAttached) return null
        return track.localPositionOf(bar, Offset(barX, 0f)).x
    }

    /**
     * The pill's on-screen (left, width). While a snap runs it is interpolated
     * toward [targetIndex].
     */
    fun displayedPill(targetIndex: Int, minWidth: Float, maxOvershoot: Float): Pair<Float, Float>? {
        if (isDragging) return dragLeft to dragWidth
        val target = metricFor(targetIndex) ?: return null
        val fromLeft = snapFromLeft
        val fromWidth = snapFromWidth
        if (fromLeft == null || fromWidth == null || !snapRunning) return target.left to target.width
        return ShellNavBarMath.snappedPill(
            fromLeft, fromWidth, target, snapProgress, trackWidth, minWidth, maxOvershoot,
        )
    }

    /** Springs the pill from the snap origin to [targetIndex]. */
    fun runSnap(
        scope: CoroutineScope,
        targetIndex: Int,
        velocityPxPerSec: Float,
        minTravel: Float,
        reducedMotion: Boolean,
    ) {
        snapJob?.cancel()
        if (reducedMotion) {
            snapProgress = 1f
            snapRunning = false
            return
        }
        val velocity = ShellNavBarMath.snapVelocity(
            velocityPxPerSec, snapFromLeft, metricFor(targetIndex)?.left, minTravel,
        )
        snapProgress = 0f
        snapRunning = true
        snapJob = scope.launch {
            animate(
                initialValue = 0f,
                targetValue = 1f,
                initialVelocity = velocity,
                animationSpec = spring(
                    dampingRatio = SNAP_DAMPING_RATIO,
                    stiffness = SNAP_STIFFNESS,
                    visibilityThreshold = 0.001f,
                ),
            ) { value, _ -> snapProgress = value }
            snapRunning = false
        }
    }
}

/** Lengths from the reference, converted to pixels once per density. */
private class NavMetrics(density: Density) {
    val minSnapWidth = with(density) { 44.dp.toPx() }
    val maxOvershoot = with(density) { 4.dp.toPx() }
    val minTravel = with(density) { 8.dp.toPx() }
    val fullStretchDelta = with(density) { 22.dp.toPx() }
    val fallbackWidth = with(density) { 48.dp.toPx() }
    val flingVelocity = with(density) { 450.dp.toPx() }
    val shadowBlur = with(density) { 12.dp.toPx() }
    val shadowOffsetY = with(density) { 3.dp.toPx() }
    val dragOutline = with(density) { 0.6.dp.toPx() }
}

@Composable
private fun ShellNavBar(
    currentIndex: Int,
    destinations: List<M3ENavDestination>,
    onDestinationSelected: (Int) -> Unit,
    modifier: Modifier,
    onPreviewIndexChanged: ((Int?) -> Unit)?,
    style: M3EShellNavBarStyle,
) {
    val cs = MaterialTheme.colorScheme
    val isDark = !M3EThemeTokens.extendedColors.isLight
    val reducedMotion = rememberReducedMotionEnabled()
    val haptics = rememberM3EHaptics()
    // Read when a haptic would play: the gesture handler outlives a
    // composition, and a style may come with the next one.
    val hapticsOn by rememberUpdatedState(style.enableHaptics)
    val indicatorColor = style.indicatorColor.takeOrElse { cs.secondaryContainer }
    val itemColors = NavItemColors(
        selected = style.selectedContentColor.takeOrElse { cs.onSecondaryContainer },
        unselected = style.unselectedContentColor.takeOrElse { cs.onSurfaceVariant },
        fallbackPill = indicatorColor,
    )
    val labelStyle = style.labelStyle ?: M3EThemeTokens.typography.segmentLabel
    val density = LocalDensity.current
    val metrics = remember(density) { NavMetrics(density) }
    val scope = rememberCoroutineScope()
    val state = remember { ShellNavBarState(destinations.size, currentIndex) }

    val latestIndex by rememberUpdatedState(currentIndex)
    val latestOnSelected by rememberUpdatedState(onDestinationSelected)
    val latestOnPreview by rememberUpdatedState(onPreviewIndexChanged)
    val latestReducedMotion by rememberUpdatedState(reducedMotion)
    val isRtl by rememberUpdatedState(LocalLayoutDirection.current == LayoutDirection.Rtl)

    // An index change from outside (a tap, a release, or the app) springs the
    // pill from wherever it is drawn right now. Runs before this frame's
    // layout, so the pill never flashes at the target first.
    SideEffect {
        val previous = state.lastIndex
        if (previous == currentIndex) return@SideEffect
        state.lastIndex = currentIndex
        if (state.isDragging) return@SideEffect
        val origin = state.displayedPill(previous, metrics.minSnapWidth, metrics.maxOvershoot)
        state.snapFromLeft = origin?.first
        state.snapFromWidth = origin?.second
        state.runSnap(scope, currentIndex, 0f, metrics.minTravel, reducedMotion)
    }

    fun selectionHaptic() {
        if (hapticsOn) haptics.selectionClick()
    }

    fun updateDrag(fingerX: Float, deltaX: Float) {
        val width = ShellNavBarMath.interpolatedWidth(state.slots, fingerX, metrics.fallbackWidth)
        val maxLeft = (state.trackWidth - width).coerceAtLeast(0f)
        val left = ShellNavBarMath.rubberBandLeft(
            fingerX - width * state.grabAnchor, maxLeft, metrics.maxOvershoot,
        )
        val nearest = ShellNavBarMath.nearestSlot(state.slots, left + width / 2f)
        if (nearest != state.previewIndex) {
            selectionHaptic()
            latestOnPreview?.invoke(nearest)
        }
        state.dragLeft = left
        state.dragWidth = width
        state.dragStretch = ShellNavBarMath.dragStretch(deltaX, metrics.fullStretchDelta)
        state.previewIndex = nearest
    }

    fun startDrag(fingerX: Float) {
        if (destinations.size <= 1 || !state.measured) return
        val index = latestIndex
        val (pillLeft, pillWidth) =
            state.displayedPill(index, metrics.minSnapWidth, metrics.maxOvershoot) ?: return
        state.grabAnchor = ShellNavBarMath.grabAnchor(state.pointerDownX ?: fingerX, pillLeft, pillWidth)
        state.isDragging = true
        state.dragLeft = pillLeft
        state.dragWidth = pillWidth
        state.dragStretch = 0f
        state.previewIndex = index
        state.snapFromLeft = null
        state.snapFromWidth = null
        selectionHaptic()
        updateDrag(fingerX, 0f)
    }

    fun finishDrag(velocity: Float, commit: Boolean) {
        if (!state.isDragging) return
        val index = latestIndex
        val target = if (commit && state.measured) {
            ShellNavBarMath.releaseTarget(
                previewIndex = state.previewIndex ?: index,
                currentIndex = index,
                count = destinations.size,
                velocity = velocity,
                pillCenterOffset = state.dragLeft + state.dragWidth / 2f - state.slots[index].center,
                flingVelocity = metrics.flingVelocity,
                minTravel = metrics.minTravel,
                rtl = isRtl,
            )
        } else {
            index
        }
        state.isDragging = false
        state.dragStretch = 0f
        state.previewIndex = null
        state.snapFromLeft = state.dragLeft
        state.snapFromWidth = state.dragWidth
        latestOnPreview?.invoke(null)
        state.runSnap(scope, index, if (commit) velocity else 0f, metrics.minTravel, latestReducedMotion)
        if (target != index) latestOnSelected(target)
    }

    // Turning the drag off removes its gesture handler: a drag under way
    // ends there, back on the current destination.
    LaunchedEffect(style.enableDrag) {
        if (!style.enableDrag) finishDrag(velocity = 0f, commit = false)
    }

    val highlightedIndex = if (state.isDragging) state.previewIndex ?: currentIndex else currentIndex
    val (targetScaleX, targetScaleY) =
        if (state.isDragging) ShellNavBarMath.dragScale(state.dragStretch, style.dragScale) else 1f to 1f
    val pillScaleX by animateFloatAsState(
        targetValue = targetScaleX,
        animationSpec = tween(if (reducedMotion) 0 else 110, easing = NavEaseOutCubic),
        label = "pillScaleX",
    )
    val pillScaleY by animateFloatAsState(
        targetValue = targetScaleY,
        animationSpec = tween(if (reducedMotion) 0 else 110, easing = NavEaseOutCubic),
        label = "pillScaleY",
    )

    // Flutter's ColorScheme.shadow; Compose has none, and scrim is the same tone (neutral 0).
    val barShadow = style.shadowColor.takeOrElse { cs.scrim.copy(alpha = if (isDark) 0.45f else 0.20f) }
    val dragGesture = if (!style.enableDrag) {
        Modifier
    } else {
        Modifier.pointerInput(state, metrics, haptics) {
            awaitEachGesture {
                val down = awaitFirstDown(requireUnconsumed = false)
                state.pointerDownX = state.toTrackX(down.position.x)
                val velocityTracker = VelocityTracker()
                velocityTracker.addPointerInputChange(down)
                val dragStart = awaitHorizontalTouchSlopOrCancellation(down.id) { change, _ ->
                    change.consume()
                }
                if (dragStart == null) {
                    state.pointerDownX = null
                    return@awaitEachGesture
                }
                velocityTracker.addPointerInputChange(dragStart)
                state.toTrackX(dragStart.position.x)?.let(::startDrag)
                val completed = horizontalDrag(dragStart.id) { change ->
                    velocityTracker.addPointerInputChange(change)
                    if (state.isDragging) {
                        state.toTrackX(change.position.x)?.let { updateDrag(it, change.positionChange().x) }
                    }
                    change.consume()
                }
                state.pointerDownX = null
                finishDrag(
                    velocity = if (completed) velocityTracker.calculateVelocity().x else 0f,
                    commit = completed,
                )
            }
        }
    }
    Box(
        modifier = modifier
            .onGloballyPositioned { state.barCoords = it }
            .then(dragGesture)
            .shadow(style.elevation, CircleShape, clip = false, ambientColor = barShadow, spotColor = barShadow)
            .clip(CircleShape)
            .background(style.containerColor.takeOrElse { cs.surfaceContainer })
            .border(0.6.dp, cs.outlineVariant.copy(alpha = if (isDark) 0.22f else 0.30f), CircleShape)
            .defaultMinSize(minHeight = style.minHeight)
            .padding(style.contentPadding),
    ) {
        Box(modifier = Modifier.onGloballyPositioned { state.trackCoords = it }) {
            if (state.slots.isNotEmpty()) {
                val indicator = indicatorColor
                val dragging = state.isDragging
                val pillShadow = cs.scrim.copy(alpha = if (isDark) 0.34f else 0.14f)
                val pillOutline = cs.onSecondaryContainer.copy(alpha = if (isDark) 0.14f else 0.08f)
                Box(
                    modifier = Modifier
                        .matchParentSize()
                        .layout { measurable, constraints ->
                            val pill = state.displayedPill(
                                latestIndex, metrics.minSnapWidth, metrics.maxOvershoot,
                            )
                            val width = (pill?.second ?: 0f).roundToInt().coerceAtLeast(0)
                            val placeable = measurable.measure(Constraints.fixed(width, constraints.maxHeight))
                            layout(constraints.maxWidth, constraints.maxHeight) {
                                placeable.place((pill?.first ?: 0f).roundToInt(), 0)
                            }
                        }
                        .graphicsLayer {
                            scaleX = pillScaleX
                            scaleY = pillScaleY
                        }
                        .drawBehind {
                            val radius = CornerRadius(size.height / 2f)
                            if (dragging) {
                                drawStadiumWithShadow(indicator, pillShadow, metrics.shadowBlur, metrics.shadowOffsetY)
                                val inset = metrics.dragOutline / 2f
                                drawRoundRect(
                                    color = pillOutline,
                                    topLeft = Offset(inset, inset),
                                    size = Size(size.width - 2 * inset, size.height - 2 * inset),
                                    cornerRadius = CornerRadius(radius.x - inset),
                                    style = Stroke(width = metrics.dragOutline),
                                )
                            } else {
                                drawRoundRect(color = indicator, cornerRadius = radius)
                            }
                        },
                )
            }

            Row(
                modifier = Modifier
                    .onSizeChanged { state.trackWidth = it.width.toFloat() }
                    // As NavigationBar's row (NavigationBar.kt:129): one selected
                    // tab of the group.
                    .selectableGroup(),
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(style.itemSpacing),
            ) {
                destinations.forEachIndexed { index, destination ->
                    ShellNavItem(
                        destination = destination,
                        // Measured after the others, in the room they leave: on
                        // a narrow window or with large text its label is cut
                        // short, rather than the last destinations.
                        modifier = if (index == currentIndex) Modifier.weight(1f, fill = false) else Modifier,
                        selected = index == currentIndex,
                        expanded = style.showSelectedLabel && index == currentIndex,
                        highlighted = index == highlightedIndex,
                        showFallbackPill = !state.measured && index == currentIndex,
                        reducedMotion = reducedMotion,
                        dragging = state.isDragging,
                        style = style,
                        colors = itemColors,
                        labelStyle = labelStyle,
                        onPositioned = { coords ->
                            state.setSlot(index, NavSlot(coords.positionInParent().x, coords.size.width.toFloat()))
                        },
                        onClick = {
                            if (index != latestIndex) {
                                selectionHaptic()
                                latestOnSelected(index)
                            }
                        },
                    )
                }
            }
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun ShellNavItem(
    destination: M3ENavDestination,
    selected: Boolean,
    expanded: Boolean,
    highlighted: Boolean,
    showFallbackPill: Boolean,
    reducedMotion: Boolean,
    dragging: Boolean,
    style: M3EShellNavBarStyle,
    colors: NavItemColors,
    labelStyle: TextStyle,
    onPositioned: (LayoutCoordinates) -> Unit,
    modifier: Modifier = Modifier,
    onClick: () -> Unit,
) {
    val tooltipState = rememberTooltipState()
    val hapticFeedback = LocalHapticFeedback.current
    val hapticsOn by rememberUpdatedState(style.enableHaptics)
    // The Flutter kit's bar, a Flutter Tooltip, vibrates as it opens
    // (Feedback.forLongPress: Android's LONG_PRESS, which
    // HapticFeedbackType.LongPress also is), when the kit's haptics and the
    // bar's are on.
    LaunchedEffect(tooltipState) {
        snapshotFlow { tooltipState.isVisible }.collect { visible ->
            if (visible && M3EHapticsConfig.enabled && hapticsOn) {
                hapticFeedback.performHapticFeedback(HapticFeedbackType.LongPress)
            }
        }
    }
    // A drag owns the gesture: no long press while it lasts, and a tooltip
    // already open closes (removing the input mid-press would leave it open).
    LaunchedEffect(dragging) {
        if (dragging) tooltipState.dismiss()
    }
    val scope = rememberCoroutineScope()
    // The slot is measured on this Box, the track's direct child: TooltipBox
    // wraps the item in boxes of its own.
    //
    // It is also the item's one semantics node, a tab of the track's
    // selectable group, with the tooltip's long press. TooltipBox puts its
    // long press on a node of its own around the content; Compose's own
    // components hand that action down to theirs (an internal childSemantics),
    // which the kit cannot call. Left as it is, every item would be two stops
    // for a screen reader, one of them without a name, and the group could
    // not count its tabs. Touch input is unchanged.
    Box(
        modifier = modifier
            .onGloballyPositioned(onPositioned)
            .clearAndSetSemantics {
                role = Role.Tab
                this.selected = selected
                contentDescription = destination.label
                onClick {
                    onClick()
                    true
                }
                if (!dragging) {
                    onLongClick {
                        scope.launch { tooltipState.show() }
                        true
                    }
                }
            },
    ) {
        TooltipBox(
            positionProvider = TooltipDefaults.rememberTooltipPositionProvider(TooltipAnchorPosition.Above),
            tooltip = { PlainTooltip { Text(destination.tooltip ?: destination.label) } },
            state = tooltipState,
            enableUserInput = !dragging,
        ) {
            ShellNavItemContent(
                destination = destination,
                selected = selected,
                expanded = expanded,
                highlighted = highlighted,
                showFallbackPill = showFallbackPill,
                reducedMotion = reducedMotion,
                style = style,
                colors = colors,
                labelStyle = labelStyle,
                onClick = onClick,
            )
        }
    }
}

@Composable
private fun ShellNavItemContent(
    destination: M3ENavDestination,
    selected: Boolean,
    expanded: Boolean,
    highlighted: Boolean,
    showFallbackPill: Boolean,
    reducedMotion: Boolean,
    style: M3EShellNavBarStyle,
    colors: NavItemColors,
    labelStyle: TextStyle,
    onClick: () -> Unit,
) {
    val fg by animateColorAsState(
        targetValue = if (highlighted) colors.selected else colors.unselected,
        animationSpec = tween(if (reducedMotion) 0 else 160, easing = NavEaseOutCubic),
        label = "navItemFg",
    )
    val horizontalPadding by animateDpAsState(
        targetValue = if (expanded) 16.dp else 12.dp,
        animationSpec = tween(if (reducedMotion) 0 else style.snapDurationMillis, easing = NavEaseOutCubic),
        label = "navItemPadding",
    )

    Row(
        modifier = Modifier
            .semantics { this.selected = selected }
            .clickable(
                interactionSource = remember { MutableInteractionSource() },
                indication = null,
                role = Role.Tab,
                onClick = onClick,
            )
            .then(if (showFallbackPill) Modifier.background(colors.fallbackPill, CircleShape) else Modifier)
            .defaultMinSize(minWidth = 48.dp, minHeight = 48.dp)
            .padding(horizontal = horizontalPadding, vertical = 10.dp),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.Center,
    ) {
        ShellNavIcon(
            icon = destination.icon,
            selectedIcon = destination.selectedIcon,
            size = style.iconSize,
            color = fg,
            highlighted = highlighted,
            reducedMotion = reducedMotion,
            // The label says it when shown; otherwise the icon does.
            contentDescription = if (expanded) null else destination.label,
        )
        // Grows from the start side and clips, like Flutter's AnimatedSize: the
        // label is revealed as it expands and vanishes at once on collapse.
        Box(
            modifier = Modifier.animateContentSize(
                animationSpec = tween(if (reducedMotion) 0 else style.snapDurationMillis, easing = NavEaseOutCubic),
                alignment = Alignment.CenterStart,
            ),
        ) {
            if (expanded) {
                Text(
                    text = destination.label,
                    modifier = Modifier.padding(start = 8.dp).widthIn(max = style.maxLabelWidth),
                    style = labelStyle,
                    color = fg,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis,
                )
            }
        }
    }
}

@Composable
private fun ShellNavIcon(
    icon: ImageVector,
    selectedIcon: ImageVector,
    size: Dp,
    color: Color,
    highlighted: Boolean,
    reducedMotion: Boolean,
    contentDescription: String?,
) {
    val fill = remember { Animatable(if (highlighted) 1f else 0f) }
    val bounce = remember { Animatable(0f) }
    val scope = rememberCoroutineScope()
    val lastHighlighted = remember { booleanArrayOf(highlighted) }

    LaunchedEffect(highlighted) {
        if (lastHighlighted[0] == highlighted) return@LaunchedEffect
        lastHighlighted[0] = highlighted
        if (reducedMotion) {
            fill.snapTo(if (highlighted) 1f else 0f)
            return@LaunchedEffect
        }
        if (highlighted) {
            // The bounce outlives a quick un-highlight, as in the reference.
            scope.launch {
                bounce.snapTo(0f)
                bounce.animateTo(1f, tween(240, easing = LinearEasing))
            }
            // Like an AnimationController: the time left scales with the distance left.
            fill.animateTo(1f, tween(((1f - fill.value) * 240).roundToInt(), easing = LinearEasing))
        } else {
            fill.animateTo(0f, tween((fill.value * 180).roundToInt(), easing = LinearEasing))
        }
    }

    Box(
        modifier = Modifier
            .size(size)
            .graphicsLayer {
                val scale = ShellNavBarMath.iconBounceScale(bounce.value, NavEaseOutCubic::transform)
                scaleX = scale
                scaleY = scale
            },
        contentAlignment = Alignment.Center,
    ) {
        if (icon == selectedIcon) {
            Icon(icon, contentDescription, tint = color, modifier = Modifier.size(size))
        } else {
            Icon(
                imageVector = icon,
                contentDescription = contentDescription,
                tint = color,
                modifier = Modifier
                    .size(size)
                    .graphicsLayer {
                        alpha = (1f - NavEaseOutCubic.transform(fill.value) * 0.78f).coerceIn(0f, 1f)
                    },
            )
            Icon(
                imageVector = selectedIcon,
                contentDescription = null,
                tint = color,
                modifier = Modifier
                    .size(size)
                    .graphicsLayer {
                        val t = NavEaseOutCubic.transform(fill.value)
                        alpha = if (t > 0.001f) t.coerceIn(0f, 1f) else 0f
                        scaleX = 0.78f + 0.22f * t
                        scaleY = 0.78f + 0.22f * t
                        shape = RadialFillShape(t)
                        clip = true
                    },
            )
        }
    }
}

/** The resolved colours of [ShellNavItem]: [M3EShellNavBarStyle]'s or the scheme's. */
@Immutable
private class NavItemColors(val selected: Color, val unselected: Color, val fallbackPill: Color)

/** A circle at the centre whose radius grows to 0.75 × the longest side. */
private class RadialFillShape(private val progress: Float) : Shape {
    override fun createOutline(size: Size, layoutDirection: LayoutDirection, density: Density): Outline {
        val radius = maxOf(size.width, size.height) * 0.75f * progress.coerceIn(0f, 1f)
        val center = Offset(size.width / 2f, size.height / 2f)
        return Outline.Generic(Path().apply { addOval(Rect(center, radius)) })
    }
}
