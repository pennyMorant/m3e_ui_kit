package com.m3e.uikit.platform

import androidx.compose.runtime.Composable

/**
 * Zero with two decimals, as the locale [languageTag] names (a BCP 47 tag,
 * such as `de-DE`) writes numbers: "0.00" in English, "0,00" in German or
 * French, in the locale's own digits where it uses them ("٠٫٠٠" in
 * Egyptian Arabic). A locale the platform has no data for writes it as the
 * root locale does, "0.00".
 *
 * Android formats it with `java.text.NumberFormat`, iOS with an
 * `NSNumberFormatter` in the decimal style, each with two fraction digits.
 */
internal expect fun zeroAmountText(languageTag: String): String

/**
 * [zeroAmountText] in the locale the platform writes the app's numbers in,
 * kept current: a change of that locale while the app runs recomposes the
 * callers.
 *
 * On Android it is the composition's locale, the first of
 * `LocalConfiguration`'s, which follows a per-app language; on iOS the
 * user's region format, `NSLocale.currentLocale`, as iOS's own number fields
 * use. Worked out once for each locale.
 */
@Composable
internal expect fun rememberZeroAmountText(): String
