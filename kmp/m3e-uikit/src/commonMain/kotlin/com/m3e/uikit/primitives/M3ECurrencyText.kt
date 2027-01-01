package com.m3e.uikit.primitives

import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.SizeTransform
import androidx.compose.animation.core.snap
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.slideInVertically
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.text.TextAutoSize
import androidx.compose.material3.LocalTextStyle
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalLayoutDirection
import androidx.compose.ui.text.SpanStyle
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.buildAnnotatedString
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.text.withStyle
import androidx.compose.ui.unit.IntOffset
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.unit.em
import androidx.compose.ui.unit.sp
import com.m3e.uikit.platform.rememberReducedMotionEnabled
import com.m3e.uikit.theme.M3EMotion
import com.m3e.uikit.theme.m3eMotionSpec

private val CentsRegex = Regex("([.,]\\d{2})$")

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
 * [figure] as it is drawn: right to left, set apart from the direction around
 * it by Unicode's isolates, which do not show. A figure has no letter that
 * says its direction, so its sign would go to its other end ("12.4%+").
 */
@Composable
internal fun isolatedFigure(figure: String): String =
    if (LocalLayoutDirection.current == LayoutDirection.Rtl) "\u2068$figure\u2069" else figure

/**
 * How far [M3ECurrencyText] may shrink a value that does not fit: as far as
 * it must, as the Flutter kit's `FittedBox(fit: BoxFit.scaleDown)` does.
 */
private val MinAutoSize = 1.sp

/**
 * Counterpart of the Flutter kit's `M3ECurrencyText`.
 *
 * - Enforces OpenType tabular figures (`tnum`).
 * - When [dimCents], dims a two-digit fraction that ends the text (`.dd` or
 *   `,dd`, any two digits) to 69% alpha. Turn it off where the dimmed
 *   digits would fall below WCAG AA, as in [M3ECapsuleBarChart]'s readout
 *   (16sp `primary` on the card).
 * - Shrinks a value that does not fit its width, instead of cutting digits
 *   off: at large font scales an ellipsized amount (`$1,9…`) reads as a
 *   different number. A value that fits keeps the style's size.
 * - Animates value transitions with a fade and a 12% vertical micro-slide:
 *   the new value fades in and rises from 12% of its height below while the
 *   old one fades out, with the theme's default effects spring for the
 *   fades and its default spatial spring for the rise
 *   (`MaterialTheme.motionScheme`). Under reduced motion the new value
 *   shows at once.
 *
 * The text is one line.
 *
 * @param formatted the text to show, already formatted (the kit does not
 *   format numbers).
 * @param style the text style; its font size is the size the text has when
 *   it fits. Its font feature settings are replaced with `tnum`.
 * @param color the text colour, used instead of [style]'s; dimmed cents are
 *   drawn in it at 69% alpha.
 * @param modifier the [Modifier] for the text's box.
 * @param contentAlignment where the text sits in its box when the box is
 *   larger than the text.
 * @param dimCents whether to dim a two-digit fraction at the end of
 *   [formatted].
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
    // The style the text is drawn in when it fits, as Text resolves it.
    val fullStyle = LocalTextStyle.current.merge(style)
    val fullSize = fullStyle.fontSize
    val lineHeight = fullStyle.lineHeight
    val tabularStyle = style.copy(
        color = color,
        fontFeatureSettings = "tnum",
        // In proportion to the size: Android scales small sizes more than
        // large ones for large text, and a line height in sp as the size it
        // goes with, so the lower the text shrank, the higher its line got.
        lineHeight = if (lineHeight.isSp && fullSize.isSp) (lineHeight.value / fullSize.value).em else style.lineHeight,
    )
    val autoSize = if (fullSize.isSp && fullSize > MinAutoSize) {
        TextAutoSize.StepBased(minFontSize = MinAutoSize, maxFontSize = fullSize)
    } else {
        null
    }

    val renderText: @Composable (String) -> Unit = { value ->
        val match = if (dimCents) CentsRegex.find(value) else null
        if (match == null) {
            Text(
                text = isolatedFigure(value),
                style = tabularStyle,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
                autoSize = autoSize,
            )
        } else {
            val figure = isolatedFigure(value)
            val split = figure.indexOf(value) + match.range.first
            val whole = figure.substring(0, split)
            val cents = figure.substring(split)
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
                autoSize = autoSize,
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

    val fadeSpec = m3eMotionSpec<Float>(M3EMotion.DefaultEffects, reducedMotion)
    val riseSpec = m3eMotionSpec<IntOffset>(M3EMotion.DefaultSpatial, reducedMotion)
    AnimatedContent(
        targetState = formatted,
        modifier = modifier,
        contentAlignment = contentAlignment,
        transitionSpec = {
            (fadeIn(fadeSpec) + slideInVertically(riseSpec) { (it * 0.12f).toInt() }) togetherWith
                fadeOut(fadeSpec) using
                // The size follows the new value at once, unclipped, as in the
                // Flutter kit's AnimatedSwitcher: a longer value shows whole.
                SizeTransform(clip = false) { _, _ -> snap() }
        },
        label = "M3ECurrencyText",
    ) { target ->
        renderText(target)
    }
}
