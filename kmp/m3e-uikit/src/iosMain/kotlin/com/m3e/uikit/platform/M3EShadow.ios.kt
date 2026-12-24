package com.m3e.uikit.platform

import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.drawscope.DrawScope
import androidx.compose.ui.graphics.drawscope.drawIntoCanvas
import androidx.compose.ui.graphics.skiaCanvas
import androidx.compose.ui.graphics.toArgb
import org.jetbrains.skia.FilterBlurMode
import org.jetbrains.skia.MaskFilter
import org.jetbrains.skia.RRect
import org.jetbrains.skia.Paint as SkiaPaint

internal actual fun DrawScope.drawStadiumWithShadow(
    fill: Color,
    shadowColor: Color,
    blurRadius: Float,
    offsetY: Float,
) {
    val radius = size.height / 2f
    drawIntoCanvas { canvas ->
        // Straight onto the Skia canvas: Compose 1.13 removed the accessor
        // from its Paint to Skia's, and the blur needs a Skia mask filter.
        val shadowPaint = SkiaPaint().apply {
            color = shadowColor.toArgb()
            isAntiAlias = true
            maskFilter = MaskFilter.makeBlur(FilterBlurMode.NORMAL, blurRadiusToSigma(blurRadius))
        }
        canvas.skiaCanvas.drawRRect(
            RRect.makeLTRB(0f, offsetY, size.width, size.height + offsetY, radius),
            shadowPaint,
        )
    }
    drawRoundRect(color = fill, topLeft = Offset.Zero, size = size, cornerRadius = CornerRadius(radius))
}
