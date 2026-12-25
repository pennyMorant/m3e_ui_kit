package com.m3e.uikit.shell

import androidx.compose.foundation.layout.RowScope
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.rounded.ArrowBack
import androidx.compose.material3.CenterAlignedTopAppBar
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBar
import androidx.compose.material3.TopAppBarDefaults
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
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
        colors = TopAppBarDefaults.topAppBarColors(
            containerColor = cs.surface,
            scrolledContainerColor = cs.surfaceContainer,
            titleContentColor = cs.onSurface,
        ),
    )
}

/**
 * Secondary screen AppBar; the Flutter kit's counterpart is `M3ESecondaryAppBar`.
 * Centered title + 40x40 circular `secondaryContainer` back button.
 */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun M3ESecondaryAppBar(
    title: String,
    onBackClick: () -> Unit,
    modifier: Modifier = Modifier,
    showBackButton: Boolean = true,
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
                Surface(
                    onClick = {
                        haptics.selectionClick()
                        onBackClick()
                    },
                    shape = CircleShape,
                    color = cs.secondaryContainer,
                    modifier = Modifier
                        .padding(start = 12.dp)
                        .size(40.dp),
                ) {
                    androidx.compose.foundation.layout.Box(contentAlignment = Alignment.Center) {
                        Icon(
                            imageVector = Icons.AutoMirrored.Rounded.ArrowBack,
                            contentDescription = "Back",
                            tint = cs.onSecondaryContainer,
                            modifier = Modifier.size(20.dp),
                        )
                    }
                }
            }
        },
        actions = actions,
        colors = TopAppBarDefaults.topAppBarColors(
            containerColor = cs.surface,
            scrolledContainerColor = cs.surfaceContainer,
            titleContentColor = cs.onSurface,
        ),
    )
}
