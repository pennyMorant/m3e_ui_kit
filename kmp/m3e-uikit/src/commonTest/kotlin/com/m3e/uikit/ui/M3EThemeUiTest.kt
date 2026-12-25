package com.m3e.uikit.ui

import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Shapes
import androidx.compose.material3.Typography
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.v2.runComposeUiTest
import com.m3e.uikit.theme.M3EBaseTypography
import com.m3e.uikit.theme.M3ETheme
import com.m3e.uikit.theme.M3EThemeTokens
import com.m3e.uikit.theme.M3ETypography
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

    /** Material's components take Compose's own type scale by default. */
    @Test
    fun materialTypographyIsComposesByDefault() = runComposeUiTest {
        var typography: Typography? = null
        var roles: M3ETypography? = null
        setContent {
            M3ETheme(useDynamicColor = false) {
                typography = MaterialTheme.typography
                roles = M3EThemeTokens.typography
            }
        }
        waitForIdle()
        assertEquals(Typography(), typography)
        assertEquals(M3ETypography.from(M3EBaseTypography), roles)
    }

    /** The kit's scale, given, is Material's too; the kit's roles stay. */
    @Test
    fun theKitsScaleCanBeGivenToMaterial() = runComposeUiTest {
        var typography: Typography? = null
        var roles: M3ETypography? = null
        setContent {
            M3ETheme(useDynamicColor = false, typography = M3EBaseTypography) {
                typography = MaterialTheme.typography
                roles = M3EThemeTokens.typography
            }
        }
        waitForIdle()
        assertEquals(M3EBaseTypography, typography)
        assertEquals(M3ETypography.from(M3EBaseTypography), roles)
    }
}
