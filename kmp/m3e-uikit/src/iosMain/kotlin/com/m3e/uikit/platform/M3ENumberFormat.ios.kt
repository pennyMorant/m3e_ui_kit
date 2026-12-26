package com.m3e.uikit.platform

import androidx.compose.runtime.Composable
import androidx.compose.runtime.mutableStateOf
import platform.Foundation.NSCurrentLocaleDidChangeNotification
import platform.Foundation.NSLocale
import platform.Foundation.NSNotificationCenter
import platform.Foundation.NSNumber
import platform.Foundation.NSNumberFormatter
import platform.Foundation.NSNumberFormatterDecimalStyle
import platform.Foundation.NSOperationQueue
import platform.Foundation.currentLocale

internal actual fun zeroAmountText(languageTag: String): String =
    zeroAmountText(NSLocale(localeIdentifier = languageTag))

private fun zeroAmountText(locale: NSLocale): String {
    val formatter = NSNumberFormatter()
    formatter.numberStyle = NSNumberFormatterDecimalStyle
    formatter.minimumFractionDigits = 2u
    formatter.maximumFractionDigits = 2u
    formatter.locale = locale
    return formatter.stringFromNumber(NSNumber(double = 0.0)) ?: "0.00"
}

@Composable
internal actual fun rememberZeroAmountText(): String = CurrentLocaleZeroAmount.text.value

/**
 * [zeroAmountText] in `NSLocale.currentLocale`, kept current: one observer
 * of its change notification for the process, so a new region format set
 * while the app runs reaches fields already on screen.
 */
private object CurrentLocaleZeroAmount {
    val text = mutableStateOf(zeroAmountText(NSLocale.currentLocale))

    init {
        NSNotificationCenter.defaultCenter.addObserverForName(
            name = NSCurrentLocaleDidChangeNotification,
            `object` = null,
            queue = NSOperationQueue.mainQueue,
        ) { _ ->
            text.value = zeroAmountText(NSLocale.currentLocale)
        }
    }
}
