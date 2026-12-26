package com.m3e.uikit.ui

import androidx.compose.material3.ColorScheme
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.MotionScheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.ui.platform.LocalLayoutDirection
import androidx.compose.ui.semantics.SemanticsActions
import androidx.compose.ui.test.ComposeUiTest
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.SemanticsNodeInteraction
import androidx.compose.ui.text.TextLayoutResult
import androidx.compose.ui.unit.LayoutDirection
import com.m3e.uikit.platform.LocalM3EHapticsOverride
import com.m3e.uikit.platform.LocalM3EReducedMotionOverride
import com.m3e.uikit.platform.M3EHapticFeedback
import com.m3e.uikit.platform.M3EHapticStyle
import com.m3e.uikit.theme.M3ETheme

/** Records the haptics the kit's components play, in order. */
internal class RecordingM3EHaptics : M3EHapticFeedback {
    val played = mutableListOf<M3EHapticStyle>()

    override fun perform(style: M3EHapticStyle) {
        played += style
    }
}

/**
 * Shows [content] in the kit's light seed theme, with [haptics] recording,
 * reduced motion as [reducedMotion] says, the layout in [direction] and the
 * springs of [motionScheme];
 * returns the colour scheme it used.
 */
@OptIn(ExperimentalTestApi::class)
internal fun ComposeUiTest.showKit(
    haptics: RecordingM3EHaptics = RecordingM3EHaptics(),
    reducedMotion: Boolean = false,
    direction: LayoutDirection = LayoutDirection.Ltr,
    motionScheme: MotionScheme = MotionScheme.expressive(),
    content: @Composable () -> Unit,
): Lazy<ColorScheme> {
    var scheme: ColorScheme? = null
    setContent {
        M3ETheme(useDynamicColor = false, motionScheme = motionScheme) {
            scheme = MaterialTheme.colorScheme
            CompositionLocalProvider(
                LocalM3EHapticsOverride provides haptics,
                LocalM3EReducedMotionOverride provides reducedMotion,
                LocalLayoutDirection provides direction,
                content = content,
            )
        }
    }
    return lazy { scheme!! }
}

/** How the text of this node was laid out: its style, size and lines. */
internal fun SemanticsNodeInteraction.textLayout(): TextLayoutResult {
    val layouts = mutableListOf<TextLayoutResult>()
    val _ = fetchSemanticsNode().config[SemanticsActions.GetTextLayoutResult].action!!(layouts)
    return layouts.single()
}
