package com.m3e.uikit.components

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.text.input.TextFieldLineLimits
import androidx.compose.foundation.text.input.TextFieldState
import androidx.compose.foundation.text.input.setTextAndPlaceCursorAtEnd
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.Close
import androidx.compose.material.icons.rounded.Search
import androidx.compose.material3.BottomSheetDefaults
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.SheetState
import androidx.compose.material3.SheetValue
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.minimumInteractiveComponentSize
import androidx.compose.material3.rememberBottomSheetState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.setValue
import androidx.compose.runtime.snapshotFlow
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.semantics.dismiss
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.semantics.paneTitle
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.m3e.uikit.platform.M3EString
import com.m3e.uikit.platform.m3eString
import com.m3e.uikit.platform.rememberM3EHaptics
import com.m3e.uikit.theme.M3EThemeTokens

/**
 * Standard M3 Expressive Modal Bottom Sheet:
 * - `28.dp` top corners, `surfaceContainer` fill
 * - Adaptive scrim: 36% light / 56% dark
 * - Built-in drag handle, title header, and IME/nav-bar safe padding.
 *
 * Material's `ModalBottomSheet`. It opens fully expanded (no half-expanded
 * stop) and shows while it is composed.
 *
 * @param title the header, in the `sectionTitle` style.
 * @param onDismissRequest called when the user dismisses the sheet (a swipe
 *   down, a tap on the scrim, the back gesture); remove the sheet from
 *   composition then.
 * @param modifier the [Modifier] for the sheet.
 * @param subtitle a line under [title], or `null` (or blank) for none.
 * @param content the sheet's body, in a [ColumnScope] below the header,
 *   inset 20dp at the sides and bottom.
 */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun M3EBottomSheet(
    title: String,
    onDismissRequest: () -> Unit,
    modifier: Modifier = Modifier,
    subtitle: String? = null,
    content: @Composable ColumnScope.() -> Unit,
) {
    M3EBottomSheet(title, onDismissRequest, rememberM3ESheetState(), modifier, subtitle, content)
}

/** The kit's sheet state: hidden or fully expanded, with no stop between. */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
internal fun rememberM3ESheetState(): SheetState = rememberBottomSheetState(
    initialValue = SheetValue.Hidden,
    enabledValues = setOf(SheetValue.Hidden, SheetValue.Expanded),
)

/** [M3EBottomSheet] with its [sheetState], for a sheet that closes itself. */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
internal fun M3EBottomSheet(
    title: String,
    onDismissRequest: () -> Unit,
    sheetState: SheetState,
    modifier: Modifier,
    subtitle: String?,
    content: @Composable ColumnScope.() -> Unit,
) {
    val cs = MaterialTheme.colorScheme
    val ext = M3EThemeTokens.extendedColors
    val typography = M3EThemeTokens.typography

    ModalBottomSheet(
        onDismissRequest = onDismissRequest,
        sheetState = sheetState,
        modifier = modifier,
        shape = RoundedCornerShape(topStart = 28.dp, topEnd = 28.dp),
        containerColor = ext.tintedCardColor,
        scrimColor = cs.scrim.copy(alpha = if (ext.isLight) 0.36f else 0.56f),
        dragHandle = {
            BottomSheetDefaults.DragHandle(
                color = cs.onSurfaceVariant.copy(alpha = 0.36f),
            )
        },
    ) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .navigationBarsPadding()
                .imePadding()
                .padding(horizontal = 20.dp)
                .padding(bottom = 20.dp),
        ) {
            Text(
                text = title,
                modifier = Modifier.semantics { heading() },
                style = typography.sectionTitle,
                color = cs.onSurface,
            )
            if (!subtitle.isNullOrBlank()) {
                Spacer(Modifier.height(4.dp))
                Text(
                    text = subtitle,
                    style = typography.body,
                    color = cs.onSurfaceVariant,
                )
            }
            Spacer(Modifier.height(16.dp))
            content()
        }
    }
}

/**
 * Floating M3E SnackBar / Toast pill that automatically clears the floating
 * bottom `M3EShellNavBar` dock via [bottomClearance].
 *
 * Like the snackbars of Compose's SnackbarHost, it is a polite live region,
 * so screen readers announce the message when it appears, and [onDismiss],
 * when given, is its dismiss accessibility action.
 *
 * It shows while it is composed: it neither times out nor animates in or
 * out, so the app decides when to show and hide it. It is an
 * `inverseSurface` card with 20dp corners, 16dp in from the sides.
 *
 * @param message the text.
 * @param modifier the [Modifier] for the snackbar.
 * @param icon an 18dp icon before [message] in `inversePrimary`, or `null`
 *   for none; decorative.
 * @param actionLabel the action button's text. The button shows only when
 *   both [actionLabel] and [onAction] are given.
 * @param onAction called when the action button is clicked, after a
 *   selection haptic.
 * @param bottomClearance the space left below the snackbar, so it clears a
 *   floating nav bar; 96dp by default.
 * @param onDismiss the snackbar's dismiss accessibility action, or `null` for
 *   none. It has no visible dismiss control.
 */
@Composable
fun M3EFloatingSnackBar(
    message: String,
    modifier: Modifier = Modifier,
    icon: ImageVector? = null,
    actionLabel: String? = null,
    onAction: (() -> Unit)? = null,
    bottomClearance: Dp = 96.dp,
    onDismiss: (() -> Unit)? = null,
) {
    val snackBarPaneTitle = m3eString(M3EString.SnackBarPaneTitle)

    M3ESnackBarCard(
        message = message,
        icon = icon,
        actionLabel = actionLabel,
        onAction = onAction,
        modifier = modifier
            .fillMaxWidth()
            .padding(horizontal = 16.dp)
            .padding(bottom = bottomClearance)
            // As Material's SnackbarHost (SnackbarHost.kt:364-372): a polite
            // live region, and a pane whose title TalkBack is told of as it
            // appears, which a new live region alone is not.
            .semantics {
                liveRegion = LiveRegionMode.Polite
                paneTitle = snackBarPaneTitle
                if (onDismiss != null) {
                    dismiss {
                        onDismiss()
                        true
                    }
                }
            },
    )
}

/** The snack bar's card, without the semantics a host gives it. */
@Composable
internal fun M3ESnackBarCard(
    message: String,
    icon: ImageVector?,
    actionLabel: String?,
    onAction: (() -> Unit)?,
    modifier: Modifier,
) {
    val cs = MaterialTheme.colorScheme
    val typography = M3EThemeTokens.typography
    val haptics = rememberM3EHaptics()

    Surface(
        modifier = modifier,
        shape = RoundedCornerShape(20.dp),
        color = cs.inverseSurface,
        shadowElevation = 4.dp,
    ) {
        Row(
            modifier = Modifier.padding(
                start = 16.dp,
                end = if (actionLabel != null) 8.dp else 16.dp,
                top = 12.dp,
                bottom = 12.dp,
            ),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            if (icon != null) {
                Icon(
                    imageVector = icon,
                    contentDescription = null,
                    tint = cs.inversePrimary,
                    modifier = Modifier.size(18.dp),
                )
                Spacer(Modifier.width(10.dp))
            }
            Text(
                text = message,
                style = typography.body,
                color = cs.inverseOnSurface,
                modifier = Modifier.weight(1f),
            )
            if (actionLabel != null && onAction != null) {
                TextButton(
                    onClick = {
                        haptics.selectionClick()
                        onAction()
                    },
                ) {
                    Text(
                        text = actionLabel,
                        style = typography.actionLabel,
                        color = cs.inversePrimary,
                    )
                }
            }
        }
    }
}

/**
 * Borderless M3E floating search capsule using `surfaceContainerHigh`.
 *
 * [query] is the source of truth: each edit goes to [onQueryChange], and
 * once the app has recomposed, the field shows the query it then has, so an
 * app may reject or trim an edit. [placeholder], shown in Compose's
 * placeholder colour while the field is empty, is also the field's name for
 * assistive tech, which it keeps once a query is typed. The clear button is
 * named [clearContentDescription].
 *
 * A single-line field, fully round and 50dp high, as wide as it may be, with
 * a search icon before it and, while [query] is not empty, a clear button
 * after it.
 *
 * Disabled, the capsule stays and its icon, text, placeholder and clear
 * icon are in Compose's disabled colour, `onSurface` at 38%, as in
 * Compose's disabled search field (SearchBarDefaults.inputFieldColors).
 *
 * @param query the text the field shows.
 * @param onQueryChange called with the field's new text on each edit, and
 *   with `""` when the clear button is clicked (after a selection haptic).
 * @param modifier the [Modifier] for the search bar.
 * @param enabled whether the field can be focused and edited, and the clear
 *   button clicked. When false they are drawn disabled, and assistive tech
 *   hears that they are.
 * @param placeholder the hint shown while the field is empty, and the field's
 *   name: "Search..." by default, or in Chinese "搜索" / "搜尋" (the device's
 *   language picks it; pass the app's own translation for others).
 * @param clearContentDescription the clear button's name for assistive tech:
 *   "Clear" by default, or in Chinese "清除".
 * @param onSearch called with the field's text when the keyboard's search
 *   key is pressed, as Compose's `SearchBarDefaults.InputField`'s
 *   `onSearch`. The keyboard shows a search key whether it is given or not.
 */
@Composable
fun M3ESearchBar(
    query: String,
    onQueryChange: (String) -> Unit,
    modifier: Modifier = Modifier,
    enabled: Boolean = true,
    placeholder: String = m3eString(M3EString.Search),
    clearContentDescription: String = m3eString(M3EString.Clear),
    onSearch: (String) -> Unit = {},
) {
    val cs = MaterialTheme.colorScheme
    val ext = M3EThemeTokens.extendedColors
    val typography = M3EThemeTokens.typography
    val haptics = rememberM3EHaptics()

    val fieldState = rememberHoistedTextFieldState(query, onQueryChange)

    Surface(
        modifier = modifier
            .fillMaxWidth()
            .height(50.dp),
        shape = CircleShape,
        color = ext.insetSurfaceColor,
    ) {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                // 16dp to the clear button's drawn circle: its 48dp touch
                // target reaches 10dp past it.
                .padding(start = 16.dp, end = 6.dp),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(10.dp),
        ) {
            Icon(
                imageVector = Icons.Rounded.Search,
                contentDescription = null,
                tint = if (enabled) cs.onSurfaceVariant else disabledContentColor(cs),
                modifier = Modifier.size(20.dp),
            )
            Box(modifier = Modifier.weight(1f)) {
                // As Compose's search field: while the field is empty.
                if (fieldState.text.isEmpty()) {
                    Text(
                        text = placeholder,
                        style = typography.body,
                        color = fieldPlaceholderColor(cs, enabled),
                        // On the field's one line, as the field's own text:
                        // the capsule is 50dp high.
                        maxLines = 1,
                        overflow = TextOverflow.Ellipsis,
                        // The field says it, as its name.
                        modifier = Modifier.clearAndSetSemantics {},
                    )
                }
                BasicTextField(
                    state = fieldState,
                    enabled = enabled,
                    lineLimits = TextFieldLineLimits.SingleLine,
                    // A search key, as Compose's search field (SearchBar.kt:2421-2422).
                    // Without corrections: iOS corrects the last word as a tap
                    // ends the editing, and the query, and the results under
                    // the finger, would change with it.
                    keyboardOptions = KeyboardOptions(
                        autoCorrectEnabled = false,
                        imeAction = ImeAction.Search,
                    ),
                    onKeyboardAction = { onSearch(fieldState.text.toString()) },
                    textStyle = typography.body.copy(
                        color = if (enabled) cs.onSurface else disabledContentColor(cs),
                    ),
                    cursorBrush = SolidColor(cs.primary),
                    modifier = Modifier
                        .fillMaxWidth()
                        // As Compose's search bar names its field (SearchBar.kt:2201-2202).
                        .fieldNameSemantics(placeholder),
                )
            }
            if (query.isNotEmpty()) {
                Box(
                    modifier = Modifier
                        // A 28dp circle in a 48dp touch target, as an
                        // IconButton's (IconButton.kt:1189-1200).
                        .minimumInteractiveComponentSize()
                        .size(28.dp)
                        .clip(CircleShape)
                        .background(cs.surfaceContainerHighest)
                        .clickable(enabled = enabled, role = Role.Button) {
                            haptics.selectionClick()
                            onQueryChange("")
                        },
                    contentAlignment = Alignment.Center,
                ) {
                    Icon(
                        imageVector = Icons.Rounded.Close,
                        contentDescription = clearContentDescription,
                        tint = if (enabled) cs.onSurfaceVariant else disabledContentColor(cs),
                        modifier = Modifier.size(16.dp),
                    )
                }
            }
        }
    }
}

/**
 * The state of a field whose text the app owns, as a `value` and an
 * `onValueChange`. Every edit is offered to the app; after the recomposition
 * it causes, the field takes the text the app has then: the edit itself, or
 * what the app made of it. Unless more has been typed by then: that is
 * offered next, and the answer to what came before it would take it away.
 *
 * (The String overload of `BasicTextField`, which does this itself, is
 * deprecated.)
 */
@Composable
internal fun rememberHoistedTextFieldState(
    value: String,
    onValueChange: (String) -> Unit,
): TextFieldState {
    // Not saved, as `rememberTextFieldState`'s: a field that comes back shows
    // the text the app has, not the one it had itself.
    val state = remember { TextFieldState(value) }
    val latestValue by rememberUpdatedState(value)
    val latestOnValueChange by rememberUpdatedState(onValueChange)
    // The text the app was offered last, or gave, and how often it was offered.
    val offered = remember { arrayOf(value) }
    var edits by remember { mutableIntStateOf(0) }
    val answered = edits
    LaunchedEffect(value, answered) {
        // More has been typed, or offered, than this answers.
        if (answered != edits || state.text.toString() != offered[0]) return@LaunchedEffect
        if (offered[0] != value) {
            offered[0] = value
            state.setTextAndPlaceCursorAtEnd(value)
        }
    }
    LaunchedEffect(state) {
        snapshotFlow { state.text.toString() }.collect { text ->
            if (text == offered[0]) return@collect
            offered[0] = text
            if (text != latestValue) latestOnValueChange(text)
            edits++
        }
    }
    return state
}
