package com.m3e.uikit.components

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.sizeIn
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.verticalScroll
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
import androidx.compose.ui.layout.Layout
import androidx.compose.ui.semantics.paneTitle
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.Constraints
import androidx.compose.ui.unit.dp
import androidx.compose.ui.window.Dialog
import com.m3e.uikit.platform.M3EString
import com.m3e.uikit.platform.m3eString
import com.m3e.uikit.platform.rememberM3EHaptics
import com.m3e.uikit.theme.M3ERadius
import com.m3e.uikit.theme.M3EThemeTokens

/**
 * Counterpart of the Flutter kit's `showM3EConfirmDialog`.
 * Centered tonal icon badge + `28.dp` container + full-pill confirm/cancel actions.
 *
 * Laid out as Compose's `AlertDialog`: between `280.dp` and `560.dp` wide,
 * filling the width the platform gives a dialog; a long [message] scrolls
 * so the title and the buttons stay on screen; the buttons are at least
 * `46.dp` high, of equal widths side by side, or, where that would wrap a
 * label, one above the other with the confirm button on top. The dialog's
 * pane title, which screen readers announce as it opens, is [title].
 *
 * The dialog shows while it is composed: neither button closes it, so hide
 * it from [onConfirm] and [onDismiss].
 *
 * @param title the headline, centred.
 * @param message the body text, centred under [title].
 * @param confirmLabel the confirm button's text.
 * @param onConfirm called when the confirm button is clicked, after a haptic:
 *   a medium impact when [isDestructive], a light one otherwise.
 * @param onDismiss called when the cancel button is clicked (after a
 *   selection haptic), and when the user dismisses the dialog with the back
 *   gesture or a tap outside it.
 * @param modifier the [Modifier] for the dialog's container.
 * @param cancelLabel the cancel button's text, or `null` for no cancel
 *   button: "Cancel" by default, or in Chinese "取消" (the device's language
 *   picks it; pass the app's own translation for others).
 * @param icon an icon in a tonal circle above [title], or `null` for none;
 *   decorative.
 * @param isDestructive whether confirming destroys something: the confirm
 *   button is then `error` and the icon's circle `errorContainer`.
 */
@Composable
fun M3EConfirmDialog(
    title: String,
    message: String,
    confirmLabel: String,
    onConfirm: () -> Unit,
    onDismiss: () -> Unit,
    modifier: Modifier = Modifier,
    cancelLabel: String? = m3eString(M3EString.Cancel),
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
            // [modifier] first, as BasicAlertDialog applies its own.
            modifier = modifier
                // AlertDialog's width range (AlertDialog.kt:147, 409-412) and
                // pane title (AlertDialog.kt:148; Compose names it "Dialog").
                .sizeIn(minWidth = 280.dp, maxWidth = 560.dp)
                .fillMaxWidth()
                .semantics { paneTitle = title },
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
                // As AlertDialog's text (AlertDialog.kt:358): it takes the height
                // left once the rest is laid out, and scrolls within it.
                Text(
                    text = message,
                    style = typography.body,
                    color = cs.onSurfaceVariant,
                    textAlign = TextAlign.Center,
                    modifier = Modifier
                        .weight(1f, fill = false)
                        .verticalScroll(rememberScrollState()),
                )
                Spacer(Modifier.height(24.dp))

                // Each button is drawn at least 46dp high and grows to fit a
                // label that wraps even alone, as Compose's Button does; like
                // any Button it takes 48dp in the layout (Surface.kt:225).
                DialogButtons {
                    if (cancelLabel != null) {
                        FilledTonalButton(
                            onClick = {
                                haptics.selectionClick()
                                onDismiss()
                            },
                            shapes = ButtonDefaults.shapes(),
                            contentPadding = ButtonDefaults.ContentPadding,
                            modifier = Modifier.heightIn(min = 46.dp),
                        ) {
                            Text(
                                text = cancelLabel,
                                style = typography.actionLabel,
                                textAlign = TextAlign.Center,
                            )
                        }
                    }

                    Button(
                        onClick = {
                            if (isDestructive) haptics.mediumImpact() else haptics.lightImpact()
                            onConfirm()
                        },
                        shapes = ButtonDefaults.shapes(),
                        contentPadding = ButtonDefaults.ContentPadding,
                        colors = if (isDestructive) {
                            ButtonDefaults.buttonColors(
                                containerColor = cs.error,
                                contentColor = cs.onError,
                            )
                        } else {
                            ButtonDefaults.buttonColors()
                        },
                        modifier = Modifier.heightIn(min = 46.dp),
                    ) {
                        Text(
                            text = confirmLabel,
                            style = typography.actionLabel,
                            textAlign = TextAlign.Center,
                        )
                    }
                }
            }
        }
    }
}

/**
 * The dialog's buttons: of equal widths side by side, or, where a label
 * would not fit on one line there, each as wide as the dialog with the last
 * (the confirm button) on top, as `AlertDialog` stacks its own
 * (AlertDialogFlowRow).
 */
@Composable
private fun DialogButtons(content: @Composable () -> Unit) {
    Layout(content, Modifier.fillMaxWidth()) { measurables, constraints ->
        val gap = 10.dp.roundToPx()
        val width = constraints.maxWidth
        val column = (width - gap * (measurables.size - 1)) / measurables.size
        val stacked = measurables.any { it.maxIntrinsicWidth(Constraints.Infinity) > column }
        val placeables = measurables.map { it.measure(Constraints.fixedWidth(if (stacked) width else column)) }
        val height = if (stacked) {
            placeables.sumOf { it.height } + gap * (placeables.size - 1)
        } else {
            placeables.maxOf { it.height }
        }
        layout(width, height) {
            var x = 0
            var y = 0
            for (placeable in if (stacked) placeables.asReversed() else placeables) {
                placeable.placeRelative(x, y)
                if (stacked) y += placeable.height + gap else x += column + gap
            }
        }
    }
}
