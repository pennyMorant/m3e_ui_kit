package com.m3e.uikit.ui

import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Shapes
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.v2.runComposeUiTest
import com.m3e.uikit.theme.M3ETheme
import kotlin.test.Test
import kotlin.test.assertEquals

@OptIn(ExperimentalTestApi::class)
class M3EThemeUiTest : UiTest() {

    /** Commit 443c746: Material's own shape scale, as Compose gives it. */
    @Test
    fun materialShapesAreComposeDefaults() = runComposeUiTest {
        var shapes: Shapes? = null
        setContent {
            M3ETheme(useDynamicColor = false) {
                shapes = MaterialTheme.shapes
            }
        }
        waitForIdle()
        assertEquals(Shapes(), shapes)
    }
}
