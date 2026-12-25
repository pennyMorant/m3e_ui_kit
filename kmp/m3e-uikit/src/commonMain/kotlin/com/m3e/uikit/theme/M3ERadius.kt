package com.m3e.uikit.theme

import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp

/**
 * The kit's six corner radii, from dialog down to pill.
 *
 * These are the kit's own components' radii. Material's components keep
 * Material's standard shape scale (`Shapes()`): [M3ETheme] does not
 * replace it, so a Card or a Button has the shape it has in any Compose app.
 */
object M3ERadius {
    /** The corner radius of dialogs: 28dp. */
    val dialog: Dp = M3ETokens.RADIUS_DP_DIALOG.dp

    /** The corner radius of the kit's cards: 24dp. */
    val card: Dp = M3ETokens.RADIUS_DP_CARD.dp

    /** The corner radius of tiles and the kit's text fields: 18dp. */
    val tile: Dp = M3ETokens.RADIUS_DP_TILE.dp

    /** The corner radius of sub-cards, nested inside a card: 16dp. */
    val subCard: Dp = M3ETokens.RADIUS_DP_SUB_CARD.dp

    /** The corner radius of small controls: 12dp. */
    val control: Dp = M3ETokens.RADIUS_DP_CONTROL.dp

    /**
     * The corner radius of pills: 999dp, more than half of any control's
     * height, so the ends are fully round.
     */
    val pill: Dp = M3ETokens.RADIUS_DP_PILL.dp

    /** [dialog] on all four corners. */
    val dialogShape = RoundedCornerShape(dialog)

    /** [card] on all four corners. */
    val cardShape = RoundedCornerShape(card)

    /** [tile] on all four corners. */
    val tileShape = RoundedCornerShape(tile)

    /** [subCard] on all four corners. */
    val subCardShape = RoundedCornerShape(subCard)

    /** [control] on all four corners. */
    val controlShape = RoundedCornerShape(control)

    /** A fully round stadium: Compose's [CircleShape], the shape [pill] gives. */
    val pillShape = CircleShape
}
