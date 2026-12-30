package com.m3e.uikit.platform

import android.content.res.Configuration
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.platform.LocalConfiguration
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.onNodeWithContentDescription
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.v2.runComposeUiTest
import com.m3e.uikit.components.M3EAmountField
import com.m3e.uikit.components.M3EAmountFieldDefaults
import com.m3e.uikit.components.M3ESearchBar
import com.m3e.uikit.theme.M3ETheme
import com.m3e.uikit.ui.UiTest
import java.util.Locale
import kotlin.test.Test
import kotlin.test.assertEquals

/**
 * On Android the amount field's default placeholder, and the kit's own
 * words, follow the composition's locale, the first of
 * `LocalConfiguration`'s: a per-app language, or a change of locale while
 * the app runs, reaches them.
 */
@OptIn(ExperimentalTestApi::class)
class M3EAmountFieldLocaleUiTest : UiTest() {
    @Test
    fun theDefaultPlaceholderIsWrittenAsTheCompositionsLocaleWritesNumbers() = runComposeUiTest {
        var locale by mutableStateOf(Locale.GERMANY)
        var placeholder = ""
        setContent {
            val base = LocalConfiguration.current
            val configuration = remember(base, locale) {
                Configuration(base).apply { setLocale(locale) }
            }
            CompositionLocalProvider(LocalConfiguration provides configuration) {
                M3ETheme(useDynamicColor = false) {
                    placeholder = M3EAmountFieldDefaults.placeholder()
                    M3EAmountField(value = "", onValueChange = {}, currencySymbol = "€")
                }
            }
        }
        onNodeWithText("0,00").assertExists()
        onNodeWithText("0.00").assertDoesNotExist()
        assertEquals("0,00", placeholder)

        locale = Locale.US
        waitForIdle()
        onNodeWithText("0.00").assertExists()
        onNodeWithText("0,00").assertDoesNotExist()
        assertEquals("0.00", placeholder)
    }

    @Test
    fun theKitsOwnWordsFollowTheCompositionsLocaleToo() = runComposeUiTest {
        var locale by mutableStateOf(Locale.US)
        setContent {
            val base = LocalConfiguration.current
            val configuration = remember(base, locale) {
                Configuration(base).apply { setLocale(locale) }
            }
            CompositionLocalProvider(LocalConfiguration provides configuration) {
                M3ETheme(useDynamicColor = false) {
                    M3ESearchBar(query = "", onQueryChange = {})
                }
            }
        }
        onNodeWithContentDescription("Search...").assertExists()

        locale = Locale.SIMPLIFIED_CHINESE
        waitForIdle()
        onNodeWithContentDescription("搜索").assertExists()
    }
}
