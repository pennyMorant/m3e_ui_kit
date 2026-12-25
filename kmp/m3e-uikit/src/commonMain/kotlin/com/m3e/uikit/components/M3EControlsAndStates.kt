package com.m3e.uikit.components

import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.tween
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.selection.selectable
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.ErrorOutline
import androidx.compose.material.icons.rounded.Inbox
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.FilledTonalButton
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import com.m3e.uikit.platform.rememberM3EHaptics
import com.m3e.uikit.platform.rememberReducedMotionEnabled
import com.m3e.uikit.theme.M3ERadius
import com.m3e.uikit.theme.M3EThemeTokens

/**
 * Full-width M3E pill confirm button with built-in loading state & haptics.
 */
@Composable
fun M3EConfirmButton(
    label: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    enabled: Boolean = true,
    loading: Boolean = false,
) {
    val cs = MaterialTheme.colorScheme
    val typography = M3EThemeTokens.typography
    val haptics = rememberM3EHaptics()
    // While loading the button takes no clicks but keeps its colours, as in
    // the Flutter kit, so the spinner (onPrimary) stays visible on primary.
    val colors = ButtonDefaults.buttonColors().let {
        if (loading) {
            it.copy(disabledContainerColor = it.containerColor, disabledContentColor = it.contentColor)
        } else {
            it
        }
    }

    Button(
        onClick = {
            haptics.lightImpact()
            onClick()
        },
        enabled = enabled && !loading,
        shape = CircleShape,
        colors = colors,
        modifier = modifier
            .fillMaxWidth()
            .height(52.dp),
    ) {
        if (loading) {
            CircularProgressIndicator(
                modifier = Modifier.size(20.dp),
                strokeWidth = 2.2.dp,
                color = cs.onPrimary,
            )
        } else {
            Text(text = label, style = typography.actionLabel)
        }
    }
}

/**
 * Wrapping row of borderless M3E selectable pill chips.
 */
@OptIn(ExperimentalLayoutApi::class)
@Composable
fun <T> M3ESelectablePillGroup(
    items: List<T>,
    selected: T,
    labelOf: (T) -> String,
    onSelect: (T) -> Unit,
    modifier: Modifier = Modifier,
) {
    val cs = MaterialTheme.colorScheme
    val ext = M3EThemeTokens.extendedColors
    val typography = M3EThemeTokens.typography
    val haptics = rememberM3EHaptics()
    val reducedMotion = rememberReducedMotionEnabled()

    FlowRow(
        modifier = modifier.fillMaxWidth(),
        horizontalArrangement = Arrangement.spacedBy(8.dp),
        verticalArrangement = Arrangement.spacedBy(8.dp),
    ) {
        items.forEach { item ->
            val isSelected = item == selected
            val bg by animateColorAsState(
                targetValue = if (isSelected) cs.secondaryContainer else ext.insetSurfaceColor,
                animationSpec = tween(if (reducedMotion) 0 else 160),
                label = "pillChipBg",
            )
            val fg by animateColorAsState(
                targetValue = if (isSelected) cs.onSecondaryContainer else cs.onSurfaceVariant,
                animationSpec = tween(if (reducedMotion) 0 else 160),
                label = "pillChipFg",
            )
            Box(
                modifier = Modifier
                    .clip(CircleShape)
                    .background(bg)
                    // Selected and a button, as the Flutter kit's chips.
                    .selectable(selected = isSelected, role = Role.Button) {
                        if (!isSelected) {
                            haptics.selectionClick()
                            onSelect(item)
                        }
                    }
                    .padding(horizontal = 14.dp, vertical = 8.dp),
                contentAlignment = Alignment.Center,
            ) {
                Text(
                    text = labelOf(item),
                    style = typography.chipLabel,
                    color = fg,
                )
            }
        }
    }
}

/**
 * Unified M3E empty state card.
 */
@Composable
fun M3EEmptyStateCard(
    title: String,
    subtitle: String,
    modifier: Modifier = Modifier,
    icon: ImageVector = Icons.Rounded.Inbox,
    actionLabel: String? = null,
    onAction: (() -> Unit)? = null,
) {
    val cs = MaterialTheme.colorScheme
    val ext = M3EThemeTokens.extendedColors
    val typography = M3EThemeTokens.typography

    Surface(
        modifier = modifier.fillMaxWidth(),
        shape = M3ERadius.cardShape,
        color = ext.tintedCardColor,
    ) {
        Column(
            modifier = Modifier.padding(24.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
        ) {
            Box(
                modifier = Modifier
                    .size(52.dp)
                    .background(cs.secondaryContainer, CircleShape),
                contentAlignment = Alignment.Center,
            ) {
                Icon(
                    imageVector = icon,
                    contentDescription = null,
                    tint = cs.onSecondaryContainer,
                    modifier = Modifier.size(24.dp),
                )
            }
            Spacer(Modifier.height(14.dp))
            Text(
                text = title,
                style = typography.cardTitle,
                color = cs.onSurface,
                textAlign = TextAlign.Center,
            )
            Spacer(Modifier.height(6.dp))
            Text(
                text = subtitle,
                style = typography.body,
                color = cs.onSurfaceVariant,
                textAlign = TextAlign.Center,
            )
            if (actionLabel != null && onAction != null) {
                Spacer(Modifier.height(16.dp))
                FilledTonalButton(onClick = onAction, shape = CircleShape) {
                    Text(text = actionLabel, style = typography.actionLabel)
                }
            }
        }
    }
}

/**
 * Unified M3E error retry card.
 */
@Composable
fun M3EErrorStateCard(
    title: String,
    message: String,
    retryLabel: String = "Retry",
    onRetry: () -> Unit,
    modifier: Modifier = Modifier,
) {
    val cs = MaterialTheme.colorScheme
    val ext = M3EThemeTokens.extendedColors
    val typography = M3EThemeTokens.typography

    Surface(
        modifier = modifier.fillMaxWidth(),
        shape = M3ERadius.cardShape,
        color = ext.tintedCardColor,
    ) {
        Column(
            modifier = Modifier.padding(24.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
        ) {
            Box(
                modifier = Modifier
                    .size(52.dp)
                    .background(cs.errorContainer, CircleShape),
                contentAlignment = Alignment.Center,
            ) {
                Icon(
                    imageVector = Icons.Rounded.ErrorOutline,
                    contentDescription = null,
                    tint = cs.onErrorContainer,
                    modifier = Modifier.size(24.dp),
                )
            }
            Spacer(Modifier.height(14.dp))
            Text(
                text = title,
                style = typography.cardTitle,
                color = cs.onSurface,
                textAlign = TextAlign.Center,
            )
            Spacer(Modifier.height(6.dp))
            Text(
                text = message,
                style = typography.body,
                color = cs.onSurfaceVariant,
                textAlign = TextAlign.Center,
            )
            Spacer(Modifier.height(16.dp))
            FilledTonalButton(onClick = onRetry, shape = CircleShape) {
                Text(text = retryLabel, style = typography.actionLabel)
            }
        }
    }
}
