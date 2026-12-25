package com.m3e.uikit.ui

import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.width
import androidx.compose.material3.MaterialTheme
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.toPixelMap
import androidx.compose.ui.semantics.ProgressBarRangeInfo
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.SemanticsMatcher
import androidx.compose.ui.test.assertIsNotEnabled
import androidx.compose.ui.test.captureToImage
import androidx.compose.ui.test.hasProgressBarRangeInfo
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.v2.runComposeUiTest
import androidx.compose.ui.unit.dp
import com.m3e.uikit.components.M3EConfirmButton
import com.m3e.uikit.theme.M3ETheme
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

@OptIn(ExperimentalTestApi::class)
class M3EConfirmButtonUiTest : UiTest() {

    @Test
    fun loadingKeepsTheSpinnerVisibleOnPrimary() = runComposeUiTest {
        // K3: while loading the button takes no clicks but keeps its enabled
        // colours, so the onPrimary spinner shows on primary (not on the
        // disabled container, where it vanished).
        var primary = Color.Unspecified
        var onPrimary = Color.Unspecified
        var clicks = 0
        setContent {
            M3ETheme(useDynamicColor = false) {
                primary = MaterialTheme.colorScheme.primary
                onPrimary = MaterialTheme.colorScheme.onPrimary
                Box(Modifier.width(320.dp)) {
                    M3EConfirmButton(label = "Save", onClick = { clicks++ }, loading = true)
                }
            }
        }
        val button = onNode(SemanticsMatcher.expectValue(SemanticsProperties.Role, Role.Button))
        button.assertIsNotEnabled().performClick()
        assertEquals(0, clicks)

        val buttonBounds = button.fetchSemanticsNode().boundsInRoot
        val spinner = onNode(
            hasProgressBarRangeInfo(ProgressBarRangeInfo.Indeterminate),
            useUnmergedTree = true,
        ).fetchSemanticsNode().boundsInRoot
        val pixels = button.captureToImage().toPixelMap()
        // The container is primary, beside the spinner and inside its ring.
        val midY = pixels.height / 2f
        val beside = pixels[spinner.left - buttonBounds.left - with(density) { 24.dp.toPx() }, midY]
        assertTrue(beside.isNear(primary), "container beside the spinner: $beside, primary $primary")
        val inside = pixels[spinner.center.x - buttonBounds.left, spinner.center.y - buttonBounds.top]
        assertTrue(inside.isNear(primary), "container inside the ring: $inside, primary $primary")
        // The spinner's arc is onPrimary.
        val arc = pixels.count(
            (spinner.left - buttonBounds.left).toInt(),
            (spinner.top - buttonBounds.top).toInt(),
            (spinner.right - buttonBounds.left).toInt(),
            (spinner.bottom - buttonBounds.top).toInt(),
        ) { it.isNear(onPrimary) }
        assertTrue(arc > 0, "spinner pixels in onPrimary")
    }
}
