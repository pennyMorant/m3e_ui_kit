package com.m3e.uikit.primitives

import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.SizeTransform
import androidx.compose.animation.core.snap
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.slideInVertically
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.layout.Box
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.SpanStyle
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.buildAnnotatedString
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.text.withStyle
import com.m3e.uikit.platform.rememberReducedMotionEnabled
import com.m3e.uikit.theme.M3ETokens

private val CentsRegex = Regex("([.,]\\d{2})$")
private val EaseOutCubic = M3ETokens.EASING_EASE_OUT_CUBIC
private val EaseInCubic = M3ETokens.EASING_EASE_IN_CUBIC

/**
 * The alpha of dimmed cents: the lowest that keeps WCAG AA on the kit's
 * surfaces across the golden seeds, light and dark: 4.5:1 for `onSurface`
 * cents on `tintedCardColor` (small text) and 3:1 for `onHeroSurface` cents
 * on `heroSurface` (large text). The Flutter kit's `M3ECurrencyText` uses
 * the same.
 */
internal const val CurrencyCentsAlpha = 0.69f

/** [color] as [M3ECurrencyText] draws the cents in it. */
internal fun dimmedCentsColor(color: Color): Color = color.copy(alpha = CurrencyCentsAlpha)

/**
 * Counterpart of the Flutter kit's `M3ECurrencyText`.
 *
 * - Enforces OpenType tabular figures (`tnum`).
 * - When [dimCents], dims a two-digit fraction that ends the text (`.dd` or
 *   `,dd`, any two digits) to 69% alpha. Turn it off where the dimmed
 *   digits would fall below WCAG AA, as in [M3ECapsuleBarChart]'s readout
 *   (16sp `primary` on the card).
 * - Animates value transitions with a 220ms fade + 12% vertical micro-slide.
 */
@Composable
fun M3ECurrencyText(
    formatted: String,
    style: TextStyle,
    color: Color,
    modifier: Modifier = Modifier,
    contentAlignment: Alignment = Alignment.CenterStart,
    dimCents: Boolean = true,
) {
    val reducedMotion = rememberReducedMotionEnabled()
    val tabularStyle = style.copy(
        color = color,
        fontFeatureSettings = "tnum",
    )

    val renderText: @Composable (String) -> Unit = { value ->
        val match = if (dimCents) CentsRegex.find(value) else null
        if (match == null) {
            Text(
                text = value,
                style = tabularStyle,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
            )
        } else {
            val whole = value.substring(0, match.range.first)
            val cents = value.substring(match.range.first)
            Text(
                text = buildAnnotatedString {
                    append(whole)
                    withStyle(SpanStyle(color = dimmedCentsColor(color))) {
                        append(cents)
                    }
                },
                style = tabularStyle,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
            )
        }
    }

    if (reducedMotion) {
        // Same box as the animated path, so modifier and alignment still apply.
        Box(modifier = modifier, contentAlignment = contentAlignment) {
            renderText(formatted)
        }
        return
    }

    AnimatedContent(
        targetState = formatted,
        modifier = modifier,
        contentAlignment = contentAlignment,
        transitionSpec = {
            (fadeIn(tween(M3ETokens.MOTION_CURRENCY_SWITCH_MS, easing = EaseOutCubic)) +
                slideInVertically(tween(M3ETokens.MOTION_CURRENCY_SWITCH_MS, easing = EaseOutCubic)) {
                    (it * 0.12f).toInt()
                }) togetherWith
                fadeOut(tween(M3ETokens.MOTION_CURRENCY_SWITCH_OUT_MS, easing = EaseInCubic)) using
                // The size follows the new value at once, unclipped, as in the
                // Flutter kit's AnimatedSwitcher: a longer value shows whole.
                SizeTransform(clip = false) { _, _ -> snap() }
        },
        label = "M3ECurrencyText",
    ) { target ->
        renderText(target)
    }
}
