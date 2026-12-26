package com.m3e.uikit.shell

import androidx.compose.foundation.layout.RowScope
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.rounded.ArrowBack
import androidx.compose.material3.CenterAlignedTopAppBar
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.FilledTonalIconButton
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButtonDefaults
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBar
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.m3e.uikit.platform.M3EString
import com.m3e.uikit.platform.m3eString
import com.m3e.uikit.platform.rememberM3EHaptics
import com.m3e.uikit.theme.M3EThemeTokens

/**
 * Primary top-level AppBar; the Flutter kit's counterpart is `M3EShellAppBar`.
 * Seamless `surface` background with left-aligned `pageTitle`.
 *
 * Material's `TopAppBar` in its default colours.
 *
 * @param title the page title, on one line, ellipsized when too long.
 * @param modifier the [Modifier] for the app bar.
 * @param actions the action buttons at the end of the bar, in a [RowScope],
 *   as `TopAppBar`'s `actions`.
 */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun M3EShellAppBar(
    title: String,
    modifier: Modifier = Modifier,
    actions: @Composable RowScope.() -> Unit = {},
) {
    val cs = MaterialTheme.colorScheme
    val typography = M3EThemeTokens.typography
    TopAppBar(
        modifier = modifier,
        title = {
            Text(
                text = title,
                // A heading, as Flutter's AppBar makes its title, so that
                // TalkBack's headings lead to it.
                modifier = Modifier.semantics { heading() },
                style = typography.pageTitle,
                color = cs.onSurface,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
            )
        },
        actions = actions,
        // Colours: Compose's defaults (surface; onSurface for the title).
    )
}

/**
 * Secondary screen AppBar; the Flutter kit's counterpart is `M3ESecondaryAppBar`.
 * Centered title + Compose's `FilledTonalIconButton` as the back button: a
 * 40x40 `secondaryContainer` circle inside its 48x48 touch target, its
 * corners squeezing to 8dp while pressed (`IconButtonDefaults.shapes()`), named
 * [backContentDescription] (English by default: pass the app's own
 * translation).
 *
 * Material's `CenterAlignedTopAppBar` in its default colours.
 *
 * @param title the screen title, centred, on one line, ellipsized when too
 *   long.
 * @param onBackClick called when the back button is clicked, after a
 *   selection haptic.
 * @param modifier the [Modifier] for the app bar.
 * @param showBackButton whether to show the back button.
 * @param backContentDescription the back button's name for assistive tech:
 *   "Back" by default, or in Chinese "返回" (the device's language picks it;
 *   pass the app's own translation for others).
 * @param actions the action buttons at the end of the bar, in a [RowScope],
 *   as `CenterAlignedTopAppBar`'s `actions`.
 */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun M3ESecondaryAppBar(
    title: String,
    onBackClick: () -> Unit,
    modifier: Modifier = Modifier,
    showBackButton: Boolean = true,
    backContentDescription: String = m3eString(M3EString.Back),
    actions: @Composable RowScope.() -> Unit = {},
) {
    val cs = MaterialTheme.colorScheme
    val typography = M3EThemeTokens.typography
    val haptics = rememberM3EHaptics()

    CenterAlignedTopAppBar(
        modifier = modifier,
        title = {
            Text(
                text = title,
                modifier = Modifier.semantics { heading() },
                style = typography.secondaryPageTitle,
                color = cs.onSurface,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
            )
        },
        navigationIcon = {
            if (showBackButton) {
                // secondaryContainer / onSecondaryContainer, a circle, 40dp drawn
                // in a 48dp touch target (IconButton.kt:725, 1189-1200; Surface.kt:225).
                FilledTonalIconButton(
                    onClick = {
                        haptics.selectionClick()
                        onBackClick()
                    },
                    // The circle stays 16dp from the edge: the bar's 4dp inset
                    // (AppBar.kt:2985, 3610-3611), 8dp here and the touch
                    // target's 4dp margin.
                    modifier = Modifier.padding(start = 8.dp),
                    // Round, its corners squeezing to 8dp while pressed.
                    shapes = IconButtonDefaults.shapes(),
                ) {
                    Icon(
                        imageVector = Icons.AutoMirrored.Rounded.ArrowBack,
                        contentDescription = backContentDescription,
                        modifier = Modifier.size(20.dp),
                    )
                }
            }
        },
        actions = actions,
        // Colours: Compose's defaults (surface; onSurface for the title).
    )
}
