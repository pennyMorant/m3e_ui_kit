package com.m3e.uikit.platform

import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.platform.LocalConfiguration
import java.text.NumberFormat
import java.util.Locale

internal actual fun zeroAmountText(languageTag: String): String =
    zeroAmountText(Locale.forLanguageTag(languageTag))

private fun zeroAmountText(locale: Locale): String =
    NumberFormat.getNumberInstance(locale).apply {
        minimumFractionDigits = 2
        maximumFractionDigits = 2
    }.format(0)

@Composable
internal actual fun rememberZeroAmountText(): String {
    // The composition's locale: a new Configuration (the system's locale
    // changed, or the app set its own) recomposes here.
    val locale = LocalConfiguration.current.locales[0]
    return remember(locale) { zeroAmountText(locale) }
}
