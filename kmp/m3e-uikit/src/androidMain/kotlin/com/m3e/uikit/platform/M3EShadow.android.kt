package com.m3e.uikit.platform

import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Paint
import androidx.compose.ui.graphics.drawscope.DrawScope
import androidx.compose.ui.graphics.drawscope.drawIntoCanvas
import androidx.compose.ui.graphics.nativePaint
import androidx.compose.ui.graphics.toArgb

// setShadowLayer on shapes is hardware accelerated from API 28; minSdk is 33.
internal actual fun DrawScope.drawStadiumWithShadow(
    fill: Color,
    shadowColor: Color,
    blurRadius: Float,
    offsetY: Float,
) {
    val radius = size.height / 2f
    drawIntoCanvas { canvas ->
        val paint = Paint().apply { color = fill }
        paint.nativePaint.setShadowLayer(blurRadius, 0f, offsetY, shadowColor.toArgb())
        canvas.drawRoundRect(0f, 0f, size.width, size.height, radius, radius, paint)
    }
}
