package com.m3e.uikit.components

import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import com.m3e.uikit.theme.M3ERadius
import com.m3e.uikit.theme.M3EThemeTokens

/**
 * Standard M3 Expressive form container card: Material's filled `Card` in
 * `surfaceContainerLow`, with the kit's 24dp card corners, as wide as it may
 * be.
 *
 * Inside its [contentPadding], a header (when there is a [title] or a
 * [trailing]) and, 12dp below it, [content]. The header is [title], in the
 * `cardTitle` style, taking the space left, then [trailing] at its end; at
 * text half as large again or larger, [trailing] goes under the title.
 * Content takes the card's content colour, `contentColorFor`
 * [containerColor] (`onSurface` by default), as in any `Card`.
 *
 * @param modifier the [Modifier] for the card.
 * @param title the header's title, or `null` for none.
 * @param trailing content at the header's end, after [title], such as an
 *   action; or `null` for none.
 * @param contentPadding the space between the card's edge and its content.
 * @param containerColor the card's fill.
 * @param content the card's content, below the header, in a column from the
 *   top.
 */
@Composable
fun M3EFormCard(
    modifier: Modifier = Modifier,
    title: String? = null,
    trailing: (@Composable () -> Unit)? = null,
    contentPadding: PaddingValues = PaddingValues(16.dp),
    containerColor: Color = MaterialTheme.colorScheme.surfaceContainerLow,
    content: @Composable ColumnScope.() -> Unit,
) {
    Card(
        modifier = modifier.fillMaxWidth(),
        shape = M3ERadius.cardShape,
        colors = CardDefaults.cardColors(containerColor = containerColor),
    ) {
        Column(modifier = Modifier.padding(contentPadding)) {
            if (title != null || trailing != null) {
                if (title != null && trailing != null && stacksForLargeText()) {
                    HeaderTitle(title)
                    Spacer(Modifier.height(4.dp))
                    trailing()
                } else {
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        verticalAlignment = Alignment.CenterVertically,
                    ) {
                        if (title != null) {
                            HeaderTitle(title, Modifier.weight(1f))
                        } else {
                            Spacer(Modifier.weight(1f))
                        }
                        trailing?.invoke()
                    }
                }
                Spacer(Modifier.height(12.dp))
            }
            content()
        }
    }
}

/** A heading, so that TalkBack's headings lead from one form section to the next. */
@Composable
private fun HeaderTitle(title: String, modifier: Modifier = Modifier) {
    Text(
        text = title,
        modifier = modifier.semantics { heading() },
        style = M3EThemeTokens.typography.cardTitle,
    )
}
