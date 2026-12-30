package com.m3e.uikit.ui

import androidx.activity.OnBackPressedDispatcher
import androidx.activity.compose.LocalOnBackPressedDispatcherOwner
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Add
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.v2.runComposeUiTest
import com.m3e.uikit.shell.M3EExpandableFab
import com.m3e.uikit.shell.M3EFabAction
import com.m3e.uikit.theme.M3ETheme
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse

/** Android's back closes an open FAB menu, and leaves the page with it closed. */
@OptIn(ExperimentalTestApi::class)
class M3EExpandableFabBackUiTest : UiTest() {
    @Test
    fun backClosesTheMenuFirst() = runComposeUiTest {
        var expanded by mutableStateOf(true)
        lateinit var back: OnBackPressedDispatcher
        setContent {
            back = LocalOnBackPressedDispatcherOwner.current!!.onBackPressedDispatcher
            M3ETheme(useDynamicColor = false) {
                M3EExpandableFab(
                    expanded = expanded,
                    onToggle = { expanded = !expanded },
                    actions = listOf(M3EFabAction("New", Icons.Filled.Add) {}),
                )
            }
        }
        waitForIdle()
        runOnUiThread { back.onBackPressed() }
        waitForIdle()
        assertEquals(false, expanded)
        // The next one is the page's.
        assertFalse(back.hasEnabledCallbacks())
    }
}
