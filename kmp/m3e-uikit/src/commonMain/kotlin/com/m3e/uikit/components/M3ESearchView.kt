package com.m3e.uikit.components

import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.text.input.rememberTextFieldState
import androidx.compose.foundation.text.input.setTextAndPlaceCursorAtEnd
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.rounded.ArrowBack
import androidx.compose.material.icons.rounded.Close
import androidx.compose.material.icons.rounded.Search
import androidx.compose.material3.ExpandedDockedSearchBarWithGap
import androidx.compose.material3.ExpandedFullScreenContainedSearchBar
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.SearchBar
import androidx.compose.material3.SearchBarDefaults
import androidx.compose.material3.SearchBarValue
import androidx.compose.material3.Text
import androidx.compose.material3.adaptive.currentWindowAdaptiveInfo
import androidx.compose.material3.rememberContainedSearchBarState
import androidx.compose.material3.rememberSearchBarWithGapState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.key
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.setValue
import androidx.compose.runtime.snapshotFlow
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.style.TextOverflow
import androidx.window.core.layout.WindowSizeClass
import com.m3e.uikit.platform.M3EString
import com.m3e.uikit.platform.m3eString
import com.m3e.uikit.platform.rememberM3EHaptics

/**
 * A search bar that opens into a search of its own: Compose's `SearchBar`
 * with its `ExpandedFullScreenContainedSearchBar` in a narrow window, where
 * the bar goes to the top of a page of its own, and its
 * `ExpandedDockedSearchBarWithGap` in a wide one, where [content] drops down
 * from the bar. They are put together here with their icons, and the
 * app owns the query and whether the search is open, as it does the text of
 * the kit's other fields.
 *
 * Back, and in a wide window a press outside, close it. A choice in
 * [content] closes it by the app's setting [expanded] to `false`. For a
 * field that filters the page it is on, use [M3ESearchBar].
 *
 * @param query the text the field shows.
 * @param onQueryChange called with the field's new text on each edit, and
 *   with "" when the clear button is pressed.
 * @param expanded whether the search is open.
 * @param onExpandedChange called when the user opens or closes it; pass the
 *   value back as [expanded].
 * @param modifier the [Modifier] for the closed bar.
 * @param placeholder the hint shown while the field is empty. "Search..."
 *   by default, or in Chinese "搜索" / "搜尋".
 * @param onSearch called with the query when the keyboard's search key is
 *   pressed. The search stays open.
 * @param trailingIcon what ends the closed bar, such as an account's
 *   picture.
 * @param docked whether [content] drops down from the bar instead of taking
 *   the window: by default in a window at least 600dp wide and 480dp high,
 *   Material's medium size. A phone on its side has no room for it above
 *   the keyboard.
 * @param content what has been found, or can be searched for.
 */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun M3ESearchView(
    query: String,
    onQueryChange: (String) -> Unit,
    expanded: Boolean,
    onExpandedChange: (Boolean) -> Unit,
    modifier: Modifier = Modifier,
    placeholder: String = m3eString(M3EString.Search),
    onSearch: (String) -> Unit = {},
    trailingIcon: (@Composable () -> Unit)? = null,
    docked: Boolean = currentWindowAdaptiveInfo().windowSizeClass.isAtLeastBreakpoint(
        WindowSizeClass.WIDTH_DP_MEDIUM_LOWER_BOUND,
        WindowSizeClass.HEIGHT_DP_MEDIUM_LOWER_BOUND,
    ),
    content: @Composable ColumnScope.() -> Unit,
) {
    val haptics = rememberM3EHaptics()

    // As M3ESearchBar: every edit is offered to the app, and the field then
    // takes the query the app has.
    val fieldState = rememberTextFieldState(query)
    var edits by remember { mutableIntStateOf(0) }
    val latestQuery by rememberUpdatedState(query)
    val latestOnQueryChange by rememberUpdatedState(onQueryChange)
    LaunchedEffect(query, edits) {
        if (fieldState.text.toString() != query) fieldState.setTextAndPlaceCursorAtEnd(query)
    }
    LaunchedEffect(fieldState) {
        snapshotFlow { fieldState.text.toString() }.collect { text ->
            if (text != latestQuery) {
                latestOnQueryChange(text)
                edits++
            }
        }
    }

    // A window that changes its size gets the other kind, as open as it was.
    key(docked) {
        val initial = if (expanded) SearchBarValue.Expanded else SearchBarValue.Collapsed
        val state =
            if (docked) rememberSearchBarWithGapState(initial) else rememberContainedSearchBarState(initial)

        // Compose's bar opens and closes by itself. The app hears of it, and
        // the bar then goes where the app has it.
        var moves by remember { mutableIntStateOf(0) }
        val latestExpanded by rememberUpdatedState(expanded)
        val latestOnExpandedChange by rememberUpdatedState(onExpandedChange)
        LaunchedEffect(expanded, moves) {
            val target = if (expanded) SearchBarValue.Expanded else SearchBarValue.Collapsed
            if (state.targetValue == target) return@LaunchedEffect
            if (expanded) state.animateToExpanded() else state.animateToCollapsed()
        }
        LaunchedEffect(state) {
            snapshotFlow { state.targetValue == SearchBarValue.Expanded }.collect { open ->
                if (open != latestExpanded) {
                    latestOnExpandedChange(open)
                    moves++
                }
            }
        }

        val colors = SearchBarDefaults.containedColors(state)
        val inputField = @Composable {
            SearchBarDefaults.InputField(
                textFieldState = fieldState,
                searchBarState = state,
                onSearch = onSearch,
                // As wide as the closed bar: docked, it would be 360dp.
                modifier = Modifier.fillMaxWidth(),
                colors = colors.inputFieldColors,
                // Without corrections, as M3ESearchBar.
                keyboardOptions = KeyboardOptions(autoCorrectEnabled = false),
                placeholder = {
                    Text(placeholder, maxLines = 1, overflow = TextOverflow.Ellipsis)
                },
                leadingIcon = {
                    if (expanded) {
                        IconButton(
                            onClick = {
                                haptics.selectionClick()
                                onExpandedChange(false)
                            },
                        ) {
                            Icon(
                                Icons.AutoMirrored.Rounded.ArrowBack,
                                contentDescription = m3eString(M3EString.Back),
                            )
                        }
                    } else {
                        Icon(Icons.Rounded.Search, contentDescription = null)
                    }
                },
                trailingIcon = when {
                    expanded && query.isNotEmpty() -> {
                        {
                            IconButton(
                                onClick = {
                                    haptics.selectionClick()
                                    onQueryChange("")
                                },
                            ) {
                                Icon(
                                    Icons.Rounded.Close,
                                    contentDescription = m3eString(M3EString.Clear),
                                )
                            }
                        }
                    }
                    expanded -> null
                    else -> trailingIcon
                },
            )
        }
        SearchBar(
            state = state,
            inputField = inputField,
            modifier = modifier.fillMaxWidth(),
            colors = colors,
        )
        if (docked) {
            ExpandedDockedSearchBarWithGap(state = state, inputField = inputField) {
                Column(Modifier.fillMaxWidth(), content = content)
            }
        } else {
            ExpandedFullScreenContainedSearchBar(
                state = state,
                inputField = inputField,
                colors = colors,
            ) {
                // Its end clear of the keyboard, which is up all the while.
                Column(Modifier.fillMaxWidth().imePadding(), content = content)
            }
        }
    }
}
