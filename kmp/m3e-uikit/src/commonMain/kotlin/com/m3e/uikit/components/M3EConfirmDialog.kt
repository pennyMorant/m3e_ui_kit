package com.m3e.uikit.components

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.FilledTonalButton
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.window.Dialog
import com.m3e.uikit.platform.rememberM3EHaptics
import com.m3e.uikit.theme.M3ERadius
import com.m3e.uikit.theme.M3EThemeTokens

/**
 * 1:1 Compose Multiplatform port of Flutter's `M3EConfirmDialog`.
 * Centered tonal icon badge + `28.dp` container + full-pill confirm/cancel actions.
 */
@Composable
fun M3EConfirmDialog(
    title: String,
    message: String,
    confirmLabel: String,
    onConfirm: () -> Unit,
    onDismiss: () -> Unit,
    cancelLabel: String? = "Cancel",
    icon: ImageVector? = null,
    isDestructive: Boolean = false,
) {
    val cs = MaterialTheme.colorScheme
    val ext = M3EThemeTokens.extendedColors
    val typography = M3EThemeTokens.typography
    val haptics = rememberM3EHaptics()

    val badgeBg = if (isDestructive) cs.errorContainer else cs.secondaryContainer
    val badgeFg = if (isDestructive) cs.onErrorContainer else cs.onSecondaryContainer

    Dialog(onDismissRequest = onDismiss) {
        Surface(
            shape = M3ERadius.dialogShape,
            color = ext.tintedCardColor,
            tonalElevation = 0.dp,
            modifier = Modifier.fillMaxWidth(),
        ) {
            Column(
                modifier = Modifier.padding(24.dp),
                horizontalAlignment = Alignment.CenterHorizontally,
            ) {
                if (icon != null) {
                    Box(
                        modifier = Modifier
                            .size(52.dp)
                            .background(color = badgeBg, shape = CircleShape),
                        contentAlignment = Alignment.Center,
                    ) {
                        Icon(
                            imageVector = icon,
                            contentDescription = null,
                            tint = badgeFg,
                            modifier = Modifier.size(24.dp),
                        )
                    }
                    Spacer(Modifier.height(16.dp))
                }

                Text(
                    text = title,
                    style = typography.secondaryPageTitle,
                    color = cs.onSurface,
                    textAlign = TextAlign.Center,
                )
                Spacer(Modifier.height(10.dp))
                Text(
                    text = message,
                    style = typography.body,
                    color = cs.onSurfaceVariant,
                    textAlign = TextAlign.Center,
                )
                Spacer(Modifier.height(24.dp))

                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.spacedBy(10.dp),
                ) {
                    if (cancelLabel != null) {
                        FilledTonalButton(
                            onClick = {
                                haptics.selectionClick()
                                onDismiss()
                            },
                            shape = CircleShape,
                            modifier = Modifier
                                .weight(1f)
                                .height(46.dp),
                        ) {
                            Text(text = cancelLabel, style = typography.actionLabel)
                        }
                    }

                    Button(
                        onClick = {
                            if (isDestructive) haptics.mediumImpact() else haptics.lightImpact()
                            onConfirm()
                        },
                        shape = CircleShape,
                        colors = if (isDestructive) {
                            ButtonDefaults.buttonColors(
                                containerColor = cs.error,
                                contentColor = cs.onError,
                            )
                        } else {
                            ButtonDefaults.buttonColors()
                        },
                        modifier = Modifier
                            .weight(1f)
                            .height(46.dp),
                    ) {
                        Text(text = confirmLabel, style = typography.actionLabel)
                    }
                }
            }
        }
    }
}
