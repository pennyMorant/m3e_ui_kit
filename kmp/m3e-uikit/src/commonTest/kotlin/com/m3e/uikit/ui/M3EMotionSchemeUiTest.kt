package com.m3e.uikit.ui

import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.MotionScheme
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.v2.runComposeUiTest
import com.m3e.uikit.theme.M3ETheme
import kotlin.test.Test
import kotlin.test.assertSame

/** The scheme an app gives the theme is the one Material's and the kit's components move by. */
@OptIn(ExperimentalTestApi::class)
class M3EMotionSchemeUiTest : UiTest() {

    @Test
    fun theThemePassesItsSchemeToMaterial() = runComposeUiTest {
        val given = MotionScheme.standard()
        var seen: MotionScheme? = null
        setContent { M3ETheme(useDynamicColor = false, motionScheme = given) { seen = MaterialTheme.motionScheme } }
        waitForIdle()
        assertSame(given, seen)
    }
}
