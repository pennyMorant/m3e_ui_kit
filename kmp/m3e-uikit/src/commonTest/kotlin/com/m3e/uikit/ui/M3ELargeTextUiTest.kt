package com.m3e.uikit.ui

import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.width
import androidx.compose.material3.Text
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.SemanticsMatcher
import androidx.compose.ui.test.v2.runComposeUiTest
import androidx.compose.ui.unit.Density
import androidx.compose.ui.unit.dp
import com.m3e.uikit.theme.M3ETheme
import kotlin.test.Test
import kotlin.test.assertTrue

/**
 * Every component on a 360dp-wide phone with text at 200%, the largest font
 * scale Android offers, in English and in Chinese. Compose does not report
 * overflow, it clips: so no text may end up outside the screen.
 */
@OptIn(ExperimentalTestApi::class)
class M3ELargeTextUiTest : UiTest() {

    private fun checkNoTextLeavesTheScreen(words: List<String>) {
        val problems = mutableListOf<String>()
        for ((name, content) in ComponentGallery.cases(words)) {
            runComposeUiTest {
                setContent {
                    val density = LocalDensity.current.density
                    CompositionLocalProvider(LocalDensity provides Density(density, fontScale = 2f)) {
                        M3ETheme(useDynamicColor = false) {
                            Box(Modifier.width(360.dp)) { Column { content() } }
                        }
                    }
                }
                waitForIdle()
                val screen = with(density) { 360.dp.toPx() }
                onAllNodes(SemanticsMatcher.keyIsDefined(SemanticsProperties.Text), useUnmergedTree = true)
                    .fetchSemanticsNodes()
                    .forEach { node ->
                        val bounds = node.boundsInRoot
                        if (bounds.left < -0.5f || bounds.right > screen + 0.5f) {
                            val text = node.config[SemanticsProperties.Text].joinToString()
                            problems += "$name: \"$text\" spans ${bounds.left}..${bounds.right} of 0..$screen"
                        }
                    }
            }
        }
        assertTrue(problems.isEmpty(), problems.joinToString("\n"))
    }

    @Test
    fun englishAtTwiceTheSizeStaysOnScreen() = checkNoTextLeavesTheScreen(ComponentGallery.english)

    @Test
    fun chineseAtTwiceTheSizeStaysOnScreen() = checkNoTextLeavesTheScreen(ComponentGallery.chinese)
}
