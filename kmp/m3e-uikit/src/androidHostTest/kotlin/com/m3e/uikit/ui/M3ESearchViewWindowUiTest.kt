package com.m3e.uikit.ui

import androidx.compose.foundation.layout.Column
import androidx.compose.material3.Text
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.test.ComposeUiTest
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.getBoundsInRoot
import androidx.compose.ui.test.hasAnyAncestor
import androidx.compose.ui.test.hasSetTextAction
import androidx.compose.ui.test.isDialog
import androidx.compose.ui.test.isPopup
import androidx.compose.ui.test.v2.runComposeUiTest
import androidx.compose.ui.unit.dp
import com.m3e.uikit.components.M3ESearchView
import com.m3e.uikit.theme.M3ETheme
import kotlin.test.Test
import kotlin.test.assertEquals
import org.robolectric.annotation.Config

/** Which of Compose's searches a window gets, and how wide it is. */
@OptIn(ExperimentalTestApi::class)
class M3ESearchViewWindowUiTest : UiTest() {
    private var expanded by mutableStateOf(false)

    private fun ComposeUiTest.open() {
        setContent {
            M3ETheme(useDynamicColor = false) {
                Column {
                    M3ESearchView("", {}, expanded, { expanded = it }) { Text("Result") }
                }
            }
        }
        expanded = true
        waitForIdle()
    }

    @Test
    @Config(qualifiers = "w1000dp-h800dp")
    fun aWideWindowHasItUnderTheBarAsWideAsTheBar() = runComposeUiTest {
        open()
        val field = onNode(hasSetTextAction() and hasAnyAncestor(isPopup())).getBoundsInRoot()
        assertEquals(0.dp, field.left)
        assertEquals(1000.dp, field.right)
    }

    @Test
    @Config(qualifiers = "w800dp-h360dp")
    fun aPhoneOnItsSideHasItFullScreen() = runComposeUiTest {
        open()
        onNode(hasSetTextAction() and hasAnyAncestor(isDialog())).assertExists()
    }
}
