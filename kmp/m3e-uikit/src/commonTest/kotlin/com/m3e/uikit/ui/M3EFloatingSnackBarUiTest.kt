package com.m3e.uikit.ui

import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.SemanticsActions
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.SemanticsMatcher
import androidx.compose.ui.test.assert
import androidx.compose.ui.test.hasAnyDescendant
import androidx.compose.ui.test.hasText
import androidx.compose.ui.test.performSemanticsAction
import androidx.compose.ui.test.v2.runComposeUiTest
import com.m3e.uikit.components.M3EFloatingSnackBar
import com.m3e.uikit.theme.M3ETheme
import kotlin.test.Test
import kotlin.test.assertEquals

@OptIn(ExperimentalTestApi::class)
class M3EFloatingSnackBarUiTest : UiTest() {

    private val politeRegion =
        SemanticsMatcher.expectValue(SemanticsProperties.LiveRegion, LiveRegionMode.Polite)

    @Test
    fun isAPoliteLiveRegionThatCanBeDismissed() = runComposeUiTest {
        // KM6: announced as Compose's snackbars are, with a dismiss action.
        var dismissed = 0
        setContent {
            M3ETheme(useDynamicColor = false) {
                M3EFloatingSnackBar(message = "Saved", onDismiss = { dismissed++ })
            }
        }
        onNode(politeRegion and hasAnyDescendant(hasText("Saved")))
            .assert(SemanticsMatcher.keyIsDefined(SemanticsActions.Dismiss))
            .performSemanticsAction(SemanticsActions.Dismiss)
        assertEquals(1, dismissed)
    }

    @Test
    fun hasNoDismissActionWithoutOnDismiss() = runComposeUiTest {
        setContent {
            M3ETheme(useDynamicColor = false) {
                M3EFloatingSnackBar(message = "Saved")
            }
        }
        onNode(politeRegion and hasAnyDescendant(hasText("Saved")))
            .assert(SemanticsMatcher.keyNotDefined(SemanticsActions.Dismiss))
    }
}
