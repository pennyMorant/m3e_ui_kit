package com.m3e.uikit.components

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Surface
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.m3e.uikit.theme.M3EThemeTokens

/**
 * Counterpart of the Flutter kit's `M3ESegmentedCardList`.
 * Clips a stacked list inside a `28.dp` outer radius with crisp `3.dp` gaps
 * between items (zero horizontal `Divider` lines).
 *
 * Only the list's outer corners are round: the items meet the gaps square.
 *
 * @param itemCount the number of items. When 0 or less, nothing is drawn.
 * @param modifier the [Modifier] for the list, which fills the width it is
 *   given.
 * @param gap the transparent space between two items.
 * @param outerCornerRadius the radius of the list's four outer corners.
 * @param segmentColor each item's surface colour; the extended
 *   `tintedCardColor` by default.
 * @param itemContent the content of the item at the given index, drawn in its
 *   full-width surface.
 */
@Composable
fun M3ESegmentedCardList(
    itemCount: Int,
    modifier: Modifier = Modifier,
    gap: Dp = 3.dp,
    outerCornerRadius: Dp = 28.dp,
    segmentColor: Color = M3EThemeTokens.extendedColors.tintedCardColor,
    itemContent: @Composable (index: Int) -> Unit,
) {
    if (itemCount <= 0) return

    Column(
        modifier = modifier
            .fillMaxWidth()
            .clip(RoundedCornerShape(outerCornerRadius)),
        verticalArrangement = Arrangement.spacedBy(gap),
    ) {
        for (index in 0 until itemCount) {
            Surface(
                modifier = Modifier.fillMaxWidth(),
                color = segmentColor,
            ) {
                itemContent(index)
            }
        }
    }
}
