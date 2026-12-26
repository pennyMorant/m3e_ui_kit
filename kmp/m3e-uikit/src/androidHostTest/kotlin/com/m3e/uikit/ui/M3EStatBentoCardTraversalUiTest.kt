package com.m3e.uikit.ui

import android.accessibilityservice.AccessibilityServiceInfo
import android.view.View
import android.view.accessibility.AccessibilityManager
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.Shield
import androidx.compose.ui.platform.LocalView
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.v2.runComposeUiTest
import com.m3e.uikit.primitives.M3EStatBentoCard
import com.m3e.uikit.theme.M3ETheme
import org.robolectric.RuntimeEnvironment
import org.robolectric.Shadows
import kotlin.test.Test
import kotlin.test.assertEquals

/**
 * The order TalkBack moves through a plain [M3EStatBentoCard] in: its
 * label, its figure, then its trend, though the trend chip is drawn above
 * them. Compose gives each node the node it is read before (as a test
 * extra, beside `setTraversalBefore`), and works it out only while a screen
 * reader is on: Robolectric's accessibility manager says one is.
 */
@OptIn(ExperimentalTestApi::class)
class M3EStatBentoCardTraversalUiTest : UiTest() {

    /** Compose's `ExtraDataTestTraversalBeforeVal`. */
    private val traversalBefore = "android.view.accessibility.extra.EXTRA_DATA_TEST_TRAVERSALBEFORE_VAL"

    @Test
    fun talkBackReadsTheLabelThenTheFigureThenTheTrend() = runComposeUiTest {
        val accessibility = RuntimeEnvironment.getApplication().getSystemService(AccessibilityManager::class.java)
        Shadows.shadowOf(accessibility).apply {
            setEnabled(true)
            setTouchExplorationEnabled(true)
            setEnabledAccessibilityServiceList(listOf(AccessibilityServiceInfo()))
        }
        var view: View? = null
        setContent {
            view = LocalView.current
            M3ETheme(useDynamicColor = false) {
                M3EStatBentoCard(label = "Income", value = "\$1.00", icon = Icons.Rounded.Shield, trendLabel = "+4%")
            }
        }
        waitForIdle()
        val provider = view!!.accessibilityNodeProvider
        fun id(text: String) = onNodeWithText(text, useUnmergedTree = true).fetchSemanticsNode().id
        fun readBefore(text: String) =
            provider.createAccessibilityNodeInfo(id(text))!!.extras.getInt(traversalBefore, View.NO_ID)

        assertEquals(id("\$1.00"), readBefore("Income"), "the label is read before the figure")
        assertEquals(id("+4%"), readBefore("\$1.00"), "the figure is read before the trend")
        assertEquals(View.NO_ID, readBefore("+4%"), "the trend is read last")
    }
}
