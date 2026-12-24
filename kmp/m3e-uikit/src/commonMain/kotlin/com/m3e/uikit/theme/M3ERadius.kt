package com.m3e.uikit.theme

import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Shapes
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp

/**
 * Unified 5-step corner radius hierarchy matching the M3 Expressive UI Kit.
 */
object M3ERadius {
    val dialog: Dp = 28.dp
    val card: Dp = 24.dp
    val tile: Dp = 18.dp
    val subCard: Dp = 16.dp
    val control: Dp = 12.dp
    val pill: Dp = 999.dp

    val dialogShape = RoundedCornerShape(dialog)
    val cardShape = RoundedCornerShape(card)
    val tileShape = RoundedCornerShape(tile)
    val subCardShape = RoundedCornerShape(subCard)
    val controlShape = RoundedCornerShape(control)
    val pillShape = CircleShape

    val materialShapes = Shapes(
        extraSmall = RoundedCornerShape(8.dp),
        small = controlShape,
        medium = tileShape,
        large = cardShape,
        extraLarge = dialogShape,
    )
}
