package com.m3e.uikit.platform

import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Paint
import androidx.compose.ui.graphics.drawscope.DrawScope
import androidx.compose.ui.graphics.drawscope.drawIntoCanvas
import org.jetbrains.skia.FilterBlurMode
import org.jetbrains.skia.MaskFilter

internal actual fun DrawScope.drawStadiumWithShadow(
    fill: Color,
    shadowColor: Color,
    blurRadius: Float,
    offsetY: Float,
) {
    val radius = size.height / 2f
    drawIntoCanvas { canvas ->
        val shadowPaint = Paint().apply { color = shadowColor }
        shadowPaint.asFrameworkPaint().maskFilter =
            MaskFilter.makeBlur(FilterBlurMode.NORMAL, blurRadiusToSigma(blurRadius))
        canvas.drawRoundRect(0f, offsetY, size.width, size.height + offsetY, radius, radius, shadowPaint)
    }
    drawRoundRect(color = fill, topLeft = Offset.Zero, size = size, cornerRadius = CornerRadius(radius))
}
