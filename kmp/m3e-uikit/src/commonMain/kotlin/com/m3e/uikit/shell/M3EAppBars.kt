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
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBar
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.m3e.uikit.platform.rememberM3EHaptics
import com.m3e.uikit.theme.M3EThemeTokens

/**
 * Primary top-level AppBar; the Flutter kit's counterpart is `M3EShellAppBar`.
 * Seamless `surface` background with left-aligned `pageTitle`.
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
 * 40x40 `secondaryContainer` circle inside its 48x48 touch target, named
 * [backContentDescription] (English by default: pass the app's own
 * translation).
 */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun M3ESecondaryAppBar(
    title: String,
    onBackClick: () -> Unit,
    modifier: Modifier = Modifier,
    showBackButton: Boolean = true,
    backContentDescription: String = "Back",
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
