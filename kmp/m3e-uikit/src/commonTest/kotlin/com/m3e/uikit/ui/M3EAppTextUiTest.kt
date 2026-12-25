package com.m3e.uikit.ui

import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.Add
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Typography
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.onNodeWithContentDescription
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.v2.runComposeUiTest
import androidx.compose.ui.text.font.FontFamily
import com.m3e.uikit.components.M3EAmountField
import com.m3e.uikit.shell.M3EExpandableFab
import com.m3e.uikit.shell.M3EFabAction
import com.m3e.uikit.shell.M3ESecondaryAppBar
import com.m3e.uikit.theme.M3ETheme
import com.m3e.uikit.theme.M3EThemeTokens
import com.m3e.uikit.theme.M3ETypography
import kotlin.test.Test
import kotlin.test.assertEquals

/** What the kit says and draws in the app's words and font. */
@OptIn(ExperimentalTestApi::class)
class M3EAppTextUiTest : UiTest() {

    @Test
    fun theBackButtonTakesTheAppsName() = runComposeUiTest {
        setContent {
            M3ETheme(useDynamicColor = false) {
                M3ESecondaryAppBar(title = "Einstellungen", onBackClick = {}, backContentDescription = "Zurück")
            }
        }
        onNodeWithContentDescription("Zurück").assertExists()
        onNodeWithContentDescription("Back").assertDoesNotExist()
    }

    @Test
    fun theFabMenuTakesTheAppsNames() = runComposeUiTest {
        var expanded by mutableStateOf(false)
        setContent {
            M3ETheme(useDynamicColor = false) {
                M3EExpandableFab(
                    expanded = expanded,
                    onToggle = { expanded = !expanded },
                    actions = listOf(M3EFabAction("Neu", Icons.Rounded.Add) {}),
                    openContentDescription = "Aktionen",
                    closeContentDescription = "Schließen",
                )
            }
        }
        onNodeWithContentDescription("Aktionen").assertExists()
        expanded = true
        waitForIdle()
        onNodeWithContentDescription("Schließen").assertExists()
        onNodeWithContentDescription("Aktionen").assertDoesNotExist()
    }

    @Test
    fun theAmountFieldShowsTheAppsPlaceholder() = runComposeUiTest {
        setContent {
            M3ETheme(useDynamicColor = false) {
                M3EAmountField(value = "", onValueChange = {}, currencySymbol = "€", placeholder = "0,00")
            }
        }
        onNodeWithText("0,00").assertExists()
        onNodeWithText("0.00").assertDoesNotExist()
    }

    @Test
    fun aFontFamilyReachesEveryStyle() = runComposeUiTest {
        lateinit var material: Typography
        lateinit var kit: M3ETypography
        setContent {
            M3ETheme(useDynamicColor = false, fontFamily = FontFamily.Serif) {
                material = MaterialTheme.typography
                kit = M3EThemeTokens.typography
            }
        }
        waitForIdle()
        val materialStyles = with(material) {
            listOf(
                displayLarge, displayMedium, displaySmall, headlineLarge, headlineMedium, headlineSmall,
                titleLarge, titleMedium, titleSmall, bodyLarge, bodyMedium, bodySmall,
                labelLarge, labelMedium, labelSmall,
                displayLargeEmphasized, displayMediumEmphasized, displaySmallEmphasized,
                headlineLargeEmphasized, headlineMediumEmphasized, headlineSmallEmphasized,
                titleLargeEmphasized, titleMediumEmphasized, titleSmallEmphasized,
                bodyLargeEmphasized, bodyMediumEmphasized, bodySmallEmphasized,
                labelLargeEmphasized, labelMediumEmphasized, labelSmallEmphasized,
            )
        }
        assertEquals(List(materialStyles.size) { FontFamily.Serif }, materialStyles.map { it.fontFamily })
        assertEquals(FontFamily.Serif, kit.pageTitle.fontFamily)
        assertEquals(FontFamily.Serif, kit.heroMetric.fontFamily)
        assertEquals(FontFamily.Serif, kit.body.fontFamily)
    }
}
