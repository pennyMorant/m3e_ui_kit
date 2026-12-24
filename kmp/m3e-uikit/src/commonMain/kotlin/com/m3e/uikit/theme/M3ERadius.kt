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
    val dialog: Dp = M3ETokens.RADIUS_DP_DIALOG.dp
    val card: Dp = M3ETokens.RADIUS_DP_CARD.dp
    val tile: Dp = M3ETokens.RADIUS_DP_TILE.dp
    val subCard: Dp = M3ETokens.RADIUS_DP_SUB_CARD.dp
    val control: Dp = M3ETokens.RADIUS_DP_CONTROL.dp
    val pill: Dp = M3ETokens.RADIUS_DP_PILL.dp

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
