package com.m3e.uikit.ui

import android.app.Activity
import android.view.View
import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.togetherWith
import androidx.compose.material3.Text
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.platform.LocalView
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.v2.runComposeUiTest
import androidx.core.view.WindowCompat
import com.m3e.uikit.theme.M3ETheme
import com.m3e.uikit.theme.M3EThemeMode
import kotlin.test.Test
import kotlin.test.assertEquals

/** The system bars' icons follow the newest M3ETheme on screen. */
@OptIn(ExperimentalTestApi::class)
class M3ESystemBarsUiTest : UiTest() {

    private fun lightBars(view: View): Pair<Boolean, Boolean> {
        val controller = WindowCompat.getInsetsController((view.context as Activity).window, view)
        return controller.isAppearanceLightStatusBars to controller.isAppearanceLightNavigationBars
    }

    @Test
    fun aNestedThemeHandsTheBarsBack() = runComposeUiTest {
        var nested by mutableStateOf(true)
        var view: View? = null
        setContent {
            view = LocalView.current
            M3ETheme(themeMode = M3EThemeMode.Light, useDynamicColor = false) {
                if (nested) {
                    M3ETheme(themeMode = M3EThemeMode.Dark, useDynamicColor = false) { Text("dark") }
                }
            }
        }
        waitForIdle()
        assertEquals(false to false, lightBars(view!!), "under the nested Dark theme")
        nested = false
        waitForIdle()
        assertEquals(true to true, lightBars(view!!), "back under the outer Light theme")
    }

    /** As NavHost does: the incoming screen arrives before the outgoing one leaves. */
    @Test
    fun aCrossfadeBetweenTwoDarkScreensKeepsTheBarsDark() = runComposeUiTest {
        var screen by mutableIntStateOf(0)
        var view: View? = null
        setContent {
            view = LocalView.current
            M3ETheme(themeMode = M3EThemeMode.Light, useDynamicColor = false) {
                AnimatedContent(
                    targetState = screen,
                    transitionSpec = { fadeIn(tween(300)) togetherWith fadeOut(tween(300)) },
                ) { s ->
                    M3ETheme(themeMode = M3EThemeMode.Dark, useDynamicColor = false) { Text("screen $s") }
                }
            }
        }
        waitForIdle()
        assertEquals(false to false, lightBars(view!!), "screen 0")
        screen = 1
        waitForIdle()
        mainClock.advanceTimeBy(1000)
        waitForIdle()
        assertEquals(false to false, lightBars(view!!), "screen 1, after the crossfade")
    }

    @Test
    fun aCrossfadeFromADarkScreenGivesTheBarsBackToTheOuterTheme() = runComposeUiTest {
        var dark by mutableStateOf(true)
        var view: View? = null
        setContent {
            view = LocalView.current
            M3ETheme(themeMode = M3EThemeMode.Light, useDynamicColor = false) {
                AnimatedContent(targetState = dark) { d ->
                    if (d) {
                        M3ETheme(themeMode = M3EThemeMode.Dark, useDynamicColor = false) { Text("dark") }
                    } else {
                        Text("light")
                    }
                }
            }
        }
        waitForIdle()
        dark = false
        waitForIdle()
        mainClock.advanceTimeBy(1000)
        waitForIdle()
        assertEquals(true to true, lightBars(view!!))
    }

    @Test
    fun aModeChangeOnTheNewestThemeReachesTheBars() = runComposeUiTest {
        var mode by mutableStateOf(M3EThemeMode.Dark)
        var view: View? = null
        setContent {
            view = LocalView.current
            M3ETheme(themeMode = M3EThemeMode.Light, useDynamicColor = false) {
                M3ETheme(themeMode = mode, useDynamicColor = false) { Text("inner") }
            }
        }
        waitForIdle()
        assertEquals(false to false, lightBars(view!!))
        mode = M3EThemeMode.Light
        waitForIdle()
        assertEquals(true to true, lightBars(view!!))
    }

    @Test
    fun anOlderThemesModeChangeHoldsWhenTheNewerLeaves() = runComposeUiTest {
        var outer by mutableStateOf(M3EThemeMode.Light)
        var nested by mutableStateOf(true)
        var view: View? = null
        setContent {
            view = LocalView.current
            M3ETheme(themeMode = outer, useDynamicColor = false) {
                if (nested) {
                    M3ETheme(themeMode = M3EThemeMode.Dark, useDynamicColor = false) { Text("dark") }
                }
            }
        }
        waitForIdle()
        outer = M3EThemeMode.Dark
        waitForIdle()
        nested = false
        waitForIdle()
        // The outer theme is Dark now: its light icons stay.
        assertEquals(false to false, lightBars(view!!))
    }
}
