package com.m3e.uikit.primitives

import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.slideInVertically
import androidx.compose.animation.togetherWith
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

private val CentsRegex = Regex("([.,]\\d{2})$")
private val EaseOutCubic = CubicBezierEasing(0.33f, 1f, 0.68f, 1f)
private val EaseInCubic = CubicBezierEasing(0.32f, 0f, 0.67f, 0f)

/**
 * 1:1 Compose Multiplatform port of Flutter's `M3ECurrencyText`.
 *
 * - Enforces OpenType tabular figures (`tnum`).
 * - Automatically dims trailing `.00` / `,00` fractional digits to 54% alpha.
 * - Animates value transitions with a 220ms fade + 12% vertical micro-slide.
 */
@Composable
fun M3ECurrencyText(
    formatted: String,
    style: TextStyle,
    color: Color,
    modifier: Modifier = Modifier,
    contentAlignment: Alignment = Alignment.CenterStart,
) {
    val reducedMotion = rememberReducedMotionEnabled()
    val tabularStyle = style.copy(
        color = color,
        fontFeatureSettings = "tnum",
    )

    val renderText: @Composable (String) -> Unit = { value ->
        val match = CentsRegex.find(value)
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
                    withStyle(SpanStyle(color = color.copy(alpha = 0.54f))) {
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
        renderText(formatted)
        return
    }

    AnimatedContent(
        targetState = formatted,
        modifier = modifier,
        contentAlignment = contentAlignment,
        transitionSpec = {
            (fadeIn(tween(220, easing = EaseOutCubic)) +
                slideInVertically(tween(220, easing = EaseOutCubic)) { (it * 0.12f).toInt() }) togetherWith
                fadeOut(tween(180, easing = EaseInCubic))
        },
        label = "M3ECurrencyText",
    ) { target ->
        renderText(target)
    }
}
