package com.m3e.uikit.components

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.foundation.selection.selectableGroup
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.Check
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.ListItemDefaults
import androidx.compose.material3.SegmentedListItem
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.vector.ImageVector
import com.m3e.uikit.platform.rememberM3EHaptics
import kotlinx.coroutines.launch

/**
 * The kit's bottom sheet with a list to choose one of [items] from.
 *
 * Each item is Material's [SegmentedListItem]: its [labelOf] text, an
 * optional [supportingOf] line under it and [iconOf] icon before it. The
 * [selected] one is in the selected colours and shape with a check mark
 * after it. A list too long for the screen scrolls, and opens at the
 * selected item.
 *
 * Tapping an item plays a selection haptic, calls [onSelect] with it, also
 * when it is the selected one, and slides the sheet away; then
 * [onDismissRequest] is called, as when the user dismisses the sheet.
 *
 * It shows while it is composed, as [M3EBottomSheet].
 *
 * @param title the header, in the `sectionTitle` style.
 * @param items the options, top to bottom.
 * @param selected the selected option, or `null` for none.
 * @param labelOf an option's text.
 * @param onSelect called with the option the user taps.
 * @param onDismissRequest called once the sheet has closed or the user
 *   dismisses it; remove the sheet from composition then.
 * @param modifier the [Modifier] for the sheet.
 * @param subtitle a line under [title], or `null` (or blank) for none.
 * @param supportingOf the line under an option's text, or `null` (or blank)
 *   for none.
 * @param iconOf the icon before an option's text, or `null` for none;
 *   decorative.
 */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun <T : Any> M3EOptionSheet(
    title: String,
    items: List<T>,
    selected: T?,
    labelOf: (T) -> String,
    onSelect: (T) -> Unit,
    onDismissRequest: () -> Unit,
    modifier: Modifier = Modifier,
    subtitle: String? = null,
    supportingOf: (T) -> String? = { null },
    iconOf: (T) -> ImageVector? = { null },
) {
    val sheetState = rememberM3ESheetState()
    val scope = rememberCoroutineScope()
    val haptics = rememberM3EHaptics()
    val listState = rememberLazyListState(
        initialFirstVisibleItemIndex = items.indexOf(selected).coerceAtLeast(0),
    )
    M3EBottomSheet(title, onDismissRequest, sheetState, modifier, subtitle) {
        LazyColumn(
            modifier = Modifier
                .weight(1f, fill = false)
                .selectableGroup(),
            state = listState,
            verticalArrangement = Arrangement.spacedBy(ListItemDefaults.SegmentedGap),
        ) {
            itemsIndexed(items) { index, item ->
                val isSelected = item == selected
                val icon = iconOf(item)
                val supporting = supportingOf(item)
                SegmentedListItem(
                    selected = isSelected,
                    onClick = {
                        haptics.selectionClick()
                        onSelect(item)
                        scope.launch { sheetState.hide() }.invokeOnCompletion {
                            if (!sheetState.isVisible) onDismissRequest()
                        }
                    },
                    shapes = ListItemDefaults.segmentedShapes(index, items.size),
                    leadingContent = icon?.let { { Icon(it, contentDescription = null) } },
                    trailingContent = if (isSelected) {
                        { Icon(Icons.Rounded.Check, contentDescription = null) }
                    } else {
                        null
                    },
                    supportingContent = supporting?.takeIf { it.isNotBlank() }
                        ?.let { { Text(it) } },
                ) {
                    Text(labelOf(item))
                }
            }
        }
    }
}
