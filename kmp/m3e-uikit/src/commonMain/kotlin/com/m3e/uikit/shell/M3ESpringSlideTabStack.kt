package com.m3e.uikit.shell

import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.spring
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.compositionLocalOf
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveableStateHolder
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clipToBounds
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.input.pointer.PointerEventPass
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.layout.Layout
import androidx.compose.ui.platform.LocalLayoutDirection
import androidx.compose.ui.unit.LayoutDirection
import com.m3e.uikit.platform.rememberReducedMotionEnabled
import com.m3e.uikit.theme.M3ETokens
import kotlin.math.sqrt

/**
 * Broadcasts an incrementing tick whenever a tab becomes active so child
 * badges or entrance micro-animations can replay cleanly.
 *
 * Inside a tab of [M3ESpringSlideTabStack], the number of times that tab has
 * been switched to (counted again from 0 when the stack's tab count
 * changes). It is 0 in the tab shown first until it is switched back to,
 * and outside a tab stack. [com.m3e.uikit.primitives.M3EScallopedBadge] and
 * [com.m3e.uikit.primitives.M3EExpressiveBadge] pop when it changes.
 */
val LocalM3ETabActivationTick = compositionLocalOf { 0 }

/**
 * False inside a tab of [M3ESpringSlideTabStack] that is not the current one:
 * the counterpart of the Flutter kit's `TickerMode` there. Hidden tabs stay
 * composed, so their continuous animations would keep asking for frames; the
 * kit's own (skeleton pulse, loading indicator) stop while this is false.
 * Read it to pause your own.
 */
val LocalM3ETabActive = compositionLocalOf { true }

/**
 * The spring tab stack the Flutter kit's `M3ESpringSlideTabStack` also is.
 *
 * Physics:
 * - Unbounded spring: stiffness = 340f, damping = 30f (dampingRatio ≈ 0.813f),
 *   initialVelocity = 0.4f, visibilityThreshold = 0.0005f.
 * - Entering tab: `dx = direction * (1f - t) * width` (NO clamp: overshoots ~5-6dp
 *   past 0 and rebounds cleanly), opacity = 1f. `direction` is 1 when a later
 *   tab comes in (from the right) and -1 for an earlier one, mirrored in
 *   right-to-left layouts.
 * - Exiting tab: `exitProgress = t.coerceIn(0f, 1f)` (clamped so it never bounces
 *   back into view), `dx = -direction * exitProgress * width`,
 *   `opacity = (1f - exitProgress * 0.45f).coerceIn(0f, 1f)`.
 * - Lazy keep-alive: tabs mount on first visit and remain composed without losing
 *   scroll position or internal state. Tabs that are not current get
 *   [LocalM3ETabActive] false. A change of [tabCount] starts over: only the
 *   current tab stays composed, and the others get back their saveable state
 *   (rememberSaveable, scroll positions) when next shown, but not what they
 *   kept in plain `remember`. (The Flutter kit keeps its built tabs whole.)
 * - Under reduced motion a switch is immediate, without the slide.
 * - Only the current tab takes touch input; while it slides out, the old one
 *   takes none.
 *
 * @param currentIndex the index of the tab to show, clamped to
 *   `0 until tabCount`. A change slides the new tab in.
 * @param tabCount the number of tabs. When 0 or less, nothing is drawn.
 * @param modifier the [Modifier] for the stack, which fills the size it is
 *   given and clips the tabs to it.
 * @param tabContent the content of the tab at the given index, filling the
 *   stack. It is first called when the tab is first shown, and reads
 *   [LocalM3ETabActive] and [LocalM3ETabActivationTick] for its tab.
 */
@Composable
fun M3ESpringSlideTabStack(
    currentIndex: Int,
    tabCount: Int,
    modifier: Modifier = Modifier,
    tabContent: @Composable (index: Int) -> Unit,
) {
    if (tabCount <= 0) return

    val safeCurrentIndex = currentIndex.coerceIn(0, tabCount - 1)
    val reducedMotion = rememberReducedMotionEnabled()
    val stateHolder = rememberSaveableStateHolder()

    val visited = remember(tabCount) {
        mutableStateListOf<Boolean>().apply {
            repeat(tabCount) { idx -> add(idx == safeCurrentIndex) }
        }
    }
    val activationTicks = remember(tabCount) {
        mutableStateListOf<Int>().apply { repeat(tabCount) { add(0) } }
    }

    var previousIndex by remember(tabCount) { mutableIntStateOf(safeCurrentIndex) }
    var exitingIndex by remember(tabCount) { mutableStateOf<Int?>(null) }
    var direction by remember(tabCount) { mutableIntStateOf(1) }
    val progress = remember(tabCount) { Animatable(1f) }

    LaunchedEffect(safeCurrentIndex, tabCount) {
        if (!visited[safeCurrentIndex]) {
            visited[safeCurrentIndex] = true
        }
        if (safeCurrentIndex != previousIndex) {
            activationTicks[safeCurrentIndex] = activationTicks[safeCurrentIndex] + 1
            if (reducedMotion) {
                exitingIndex = null
                previousIndex = safeCurrentIndex
                progress.snapTo(1f)
            } else {
                exitingIndex = previousIndex
                direction = if (safeCurrentIndex > previousIndex) 1 else -1
                previousIndex = safeCurrentIndex
                progress.snapTo(0f)
                progress.animateTo(
                    targetValue = 1f,
                    initialVelocity = M3ETokens.MOTION_TAB_SPRING_INITIAL_VELOCITY,
                    animationSpec = spring(
                        dampingRatio = TabSpringDampingRatio,
                        stiffness = M3ETokens.MOTION_TAB_SPRING_STIFFNESS,
                        visibilityThreshold = M3ETokens.MOTION_TAB_SPRING_VISIBILITY_THRESHOLD,
                    ),
                )
                exitingIndex = null
            }
        }
    }

    BoxWithConstraints(
        modifier = modifier
            .fillMaxSize()
            .clipToBounds(),
    ) {
        val widthPx = constraints.maxWidth.toFloat()
        // The LaunchedEffect above starts a switch only after this frame is
        // composed. Until it has, draw the switch's first frame from the
        // previous index, so the new tab never shows at rest (or, on a first
        // visit, blank) before sliding in.
        val pendingFrom = previousIndex.takeIf {
            it != safeCurrentIndex && !reducedMotion && it in 0 until tabCount
        }
        val shownExitingIndex = pendingFrom ?: exitingIndex
        val forward = when {
            pendingFrom == null -> direction
            safeCurrentIndex > pendingFrom -> 1
            else -> -1
        }
        // Later tabs come in from the end side: the right, or the left in
        // right-to-left layouts, where the nav bar's later items are.
        // translationX is not mirrored, so mirror the direction.
        val shownDirection =
            if (LocalLayoutDirection.current == LayoutDirection.Rtl) -forward else forward

        Layout(
            content = {
                for (index in 0 until tabCount) {
                    val isCurrent = index == safeCurrentIndex
                    val isExiting = index == shownExitingIndex && !isCurrent

                    Box(
                        modifier = Modifier
                            .fillMaxSize()
                            // The switch's progress is read here, in the layer,
                            // so each frame of it redraws the two tabs' layers
                            // without recomposing them.
                            .graphicsLayer {
                                val t = if (pendingFrom != null) 0f else progress.value
                                val isAnimating = pendingFrom != null || progress.isRunning
                                val exitProgress = t.coerceIn(0f, 1f)
                                translationX = when {
                                    isExiting -> -shownDirection * exitProgress * widthPx
                                    isCurrent && isAnimating -> shownDirection * (1f - t) * widthPx
                                    else -> 0f
                                }
                                alpha = if (isExiting) {
                                    (1f - exitProgress * M3ETokens.MOTION_TAB_SPRING_EXIT_FADE_FACTOR)
                                        .coerceIn(0f, 1f)
                                } else {
                                    1f
                                }
                            }
                            .then(
                                if (!isCurrent) {
                                    Modifier.pointerInput(Unit) {
                                        awaitPointerEventScope {
                                            while (true) {
                                                awaitPointerEvent(PointerEventPass.Initial)
                                                    .changes
                                                    .forEach { it.consume() }
                                            }
                                        }
                                    }
                                } else {
                                    Modifier
                                },
                            ),
                    ) {
                        if (visited[index] || isCurrent) {
                            stateHolder.SaveableStateProvider(key = "m3e-tab-$index") {
                                CompositionLocalProvider(
                                    LocalM3ETabActivationTick provides activationTicks[index],
                                    LocalM3ETabActive provides isCurrent,
                                ) {
                                    tabContent(index)
                                }
                            }
                        }
                    }
                }
            },
        ) { measurables, childConstraints ->
            val placeables = measurables.mapIndexed { index, measurable ->
                val isVisible = index == safeCurrentIndex || index == shownExitingIndex
                if (isVisible) measurable.measure(childConstraints) else null
            }
            layout(childConstraints.maxWidth, childConstraints.maxHeight) {
                // Draw exiting tab underneath, current tab on top.
                shownExitingIndex?.let { exitIdx ->
                    if (exitIdx != safeCurrentIndex && exitIdx in placeables.indices) {
                        placeables[exitIdx]?.place(0, 0)
                    }
                }
                placeables.getOrNull(safeCurrentIndex)?.place(0, 0)
            }
        }
    }
}

/**
 * The tab spring's damping ratio, from the same damping, stiffness and mass
 * the Flutter kit's SpringDescription takes:
 * damping / (2·√(stiffness·mass)), about 0.813.
 */
private val TabSpringDampingRatio: Float =
    M3ETokens.MOTION_TAB_SPRING_DAMPING /
        (2f * sqrt(M3ETokens.MOTION_TAB_SPRING_STIFFNESS * M3ETokens.MOTION_TAB_SPRING_MASS))
