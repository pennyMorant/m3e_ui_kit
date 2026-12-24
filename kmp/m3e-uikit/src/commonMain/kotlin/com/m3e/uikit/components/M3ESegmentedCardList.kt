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
 * 1:1 Compose Multiplatform port of Flutter's `AppSegmentedCardList`.
 * Clips a stacked list inside a `28.dp` outer radius with crisp `3.dp` gaps
 * between items (zero horizontal `Divider` lines).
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
