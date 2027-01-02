package com.m3e.uikit.components

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.RowScope
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.selection.selectableGroup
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
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.stateDescription
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import com.m3e.uikit.platform.M3EString
import com.m3e.uikit.platform.m3eString
import com.m3e.uikit.platform.rememberM3EHaptics
import com.m3e.uikit.theme.M3ERadius
import com.m3e.uikit.theme.M3EThemeTokens

/**
 * Full-width M3E pill confirm button with built-in loading state & haptics.
 *
 * While [loading] it takes no clicks and shows a spinner in place of
 * [label], but keeps [label] as its name: assistive tech hears the label,
 * the button role and that it is disabled.
 *
 * Material's filled `Button`, fully round, 52dp high and as wide as it may be;
 * a [label] too long for one line, as with large text, wraps and makes it
 * higher. It keeps its size while [loading].
 * While pressed its corners squeeze to 12dp (`ButtonDefaults.shapesFor`
 * its height) on the theme's default effects spring, as Compose's
 * Expressive buttons do.
 *
 * @param label the button's text, and its name while [loading].
 * @param onClick called when the button is clicked, after a light-impact
 *   haptic.
 * @param modifier the [Modifier] for the button.
 * @param enabled whether the button takes clicks; when false it is drawn
 *   disabled.
 * @param loading whether to show a spinner instead of [label] and take no
 *   clicks; the button keeps its enabled colours meanwhile. To assistive
 *   tech the button then says it is in progress.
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
    val inProgress = m3eString(M3EString.InProgress)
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
        shapes = ButtonDefaults.shapesFor(52.dp),
        colors = colors,
        // The plain Button's padding, as before the press morph.
        contentPadding = ButtonDefaults.ContentPadding,
        modifier = modifier
            .fillMaxWidth()
            .heightIn(min = 52.dp)
            // The spinner replaces the label's Text, which named the button;
            // name it here instead, on the node that Button itself gives
            // its role (Button.kt:158), and say it is in progress there: the
            // spinner, which would say so as a node of its own, has none.
            .semantics {
                if (loading) {
                    contentDescription = label
                    stateDescription = inProgress
                }
            },
    ) {
        Box(contentAlignment = Alignment.Center) {
            // Unseen and unheard while loading, it keeps the button's height.
            Text(
                text = label,
                modifier = if (loading) Modifier.alpha(0f).clearAndSetSemantics {} else Modifier,
                style = typography.actionLabel,
                textAlign = TextAlign.Center,
            )
            if (loading) {
                CircularProgressIndicator(
                    modifier = Modifier.size(20.dp).clearAndSetSemantics {},
                    strokeWidth = 2.2.dp,
                    color = cs.onPrimary,
                )
            }
        }
    }
}

/**
 * Wrapping row of borderless M3E selectable pills, one
 * [M3ESelectablePillChip] for each of [items].
 *
 * A single choice, as Compose's `SingleChoiceSegmentedButtonRow`: the row
 * is a selectable group and each pill a radio button. Each pill is drawn
 * at its own size but takes at least 48x48dp in the layout, as Compose's
 * `Surface(onClick)` does, so wrapped rows sit further apart than the
 * drawn `8.dp` gap.
 *
 * The selected pill is `secondaryContainer`, the others as [style] says
 * (the extended `insetSurfaceColor` by default); the colour changes with
 * the theme's default effects spring, or at once under reduced motion.
 *
 * @param items the choices, in order from the start side.
 * @param selected the selected choice, compared with [items] by equality;
 *   when none is equal, no pill is selected.
 * @param labelOf the text of a choice's pill.
 * @param onSelect called with a choice when its pill is tapped and it is not
 *   already [selected], after a selection haptic. The group does not change
 *   its own selection: pass the new [selected].
 * @param modifier the [Modifier] for the group, which fills the width it is
 *   given.
 * @param onReselect called, with no haptic, with the [selected] choice when
 *   its pill is tapped again; such a tap does nothing when `null`.
 * @param iconOf the icon of a choice's pill, before its label, or `null`
 *   (or a `null` icon) for none.
 * @param style how the pills draw their unselected state.
 * @param enableHaptics whether selecting a pill plays its selection haptic.
 *   [com.m3e.uikit.platform.M3EHapticsConfig.enabled] turns off every
 *   haptic of the kit; this, this group's only.
 */
@OptIn(ExperimentalLayoutApi::class)
@Composable
fun <T> M3ESelectablePillGroup(
    items: List<T>,
    selected: T,
    labelOf: (T) -> String,
    onSelect: (T) -> Unit,
    modifier: Modifier = Modifier,
    onReselect: ((T) -> Unit)? = null,
    iconOf: ((T) -> ImageVector?)? = null,
    style: M3ESelectablePillStyle = M3ESelectablePillStyle.Filled,
    enableHaptics: Boolean = true,
) {
    FlowRow(
        // SegmentedButton.kt:336: one choice of the group.
        modifier = modifier.fillMaxWidth().selectableGroup(),
        horizontalArrangement = Arrangement.spacedBy(8.dp),
        verticalArrangement = Arrangement.spacedBy(8.dp),
    ) {
        items.forEach { item ->
            M3ESelectablePillChip(
                selected = item == selected,
                onSelect = { onSelect(item) },
                label = labelOf(item),
                onReselect = onReselect?.let { reselect -> { reselect(item) } },
                icon = iconOf?.invoke(item),
                style = style,
                enableHaptics = enableHaptics,
            )
        }
    }
}

/**
 * Unified M3E empty state card.
 *
 * A full-width card (`tintedCardColor`, 24dp corners) with, centred: [icon]
 * in a 52dp `secondaryContainer` circle, [title], [subtitle], and an optional
 * tonal action button.
 *
 * @param title the headline.
 * @param subtitle the explanation under [title].
 * @param modifier the [Modifier] for the card.
 * @param icon the icon above [title]; decorative.
 * @param actionLabel the action button's text. The button shows only when
 *   both [actionLabel] and [onAction] are given.
 * @param onAction called when the action button is clicked, after a light
 *   haptic, as the kit's other buttons play.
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
    val haptics = rememberM3EHaptics()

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
                FilledTonalButton(
                    onClick = {
                        haptics.lightImpact()
                        onAction()
                    },
                    shapes = ButtonDefaults.shapes(),
                    contentPadding = ButtonDefaults.ContentPadding,
                ) {
                    Text(text = actionLabel, style = typography.actionLabel)
                }
            }
        }
    }
}

/**
 * Unified M3E error retry card.
 *
 * A full-width card (`tintedCardColor`, 24dp corners) with, centred: an
 * error icon in a 52dp `errorContainer` circle, [title], [message], and a
 * tonal retry button.
 *
 * @param title the headline.
 * @param message what went wrong, under [title].
 * @param onRetry called when the retry button is clicked, after a light
 *   haptic, as the kit's other buttons play.
 * @param modifier the [Modifier] for the card.
 * @param retryLabel the retry button's text: "Retry" by default, or in
 *   Chinese "重试" / "重試" (the device's language picks it; pass the app's
 *   own translation for others).
 * @param retryIcon an 18dp icon before the retry button's text, or `null` for
 *   none; decorative.
 */
@Composable
fun M3EErrorStateCard(
    title: String,
    message: String,
    onRetry: () -> Unit,
    modifier: Modifier = Modifier,
    retryLabel: String = m3eString(M3EString.Retry),
    retryIcon: ImageVector? = null,
) {
    val cs = MaterialTheme.colorScheme
    val ext = M3EThemeTokens.extendedColors
    val typography = M3EThemeTokens.typography
    val haptics = rememberM3EHaptics()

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
            FilledTonalButton(
                onClick = {
                    haptics.lightImpact()
                    onRetry()
                },
                shapes = ButtonDefaults.shapes(),
                contentPadding = if (retryIcon == null) {
                    ButtonDefaults.ContentPadding
                } else {
                    ButtonDefaults.ButtonWithIconContentPadding
                },
            ) {
                if (retryIcon != null) {
                    Icon(retryIcon, contentDescription = null, Modifier.size(18.dp))
                    Spacer(Modifier.width(8.dp))
                }
                Text(text = retryLabel, style = typography.actionLabel)
            }
        }
    }
}

/**
 * A smaller error card for one section of a page, inline with the rest;
 * [M3EErrorStateCard] stands for a whole page.
 *
 * A full-width card (`errorContainer` at 45% alpha, 24dp corners, 16dp of
 * padding) with, in a row from the start side: an `error` error icon, 12dp,
 * [message] in `onSurface` and the `body` style, taking the space left, 8dp,
 * and a retry button styled as [M3EErrorStateCard]'s: Material's tonal
 * button (`onSecondaryContainer` on `secondaryContainer`), fully round, with
 * an `actionLabel` label. At text half as large again or larger the button
 * goes under the message.
 *
 * @param message what went wrong.
 * @param onRetry called when the retry button is clicked, after a light
 *   haptic, as the kit's other buttons play.
 * @param modifier the [Modifier] for the card.
 * @param retryLabel the retry button's text: "Retry" by default, or in
 *   Chinese "重试" / "重試" (the device's language picks it; pass the app's
 *   own translation for others).
 */
@Composable
fun M3EInlineErrorCard(
    message: String,
    onRetry: () -> Unit,
    modifier: Modifier = Modifier,
    retryLabel: String = m3eString(M3EString.Retry),
) {
    val cs = MaterialTheme.colorScheme
    val typography = M3EThemeTokens.typography
    val haptics = rememberM3EHaptics()

    Surface(
        modifier = modifier.fillMaxWidth(),
        shape = M3ERadius.cardShape,
        color = cs.errorContainer.copy(alpha = 0.45f),
        contentColor = cs.onSurface,
    ) {
        val text: @Composable RowScope.() -> Unit = {
            Icon(
                imageVector = Icons.Rounded.ErrorOutline,
                contentDescription = null,
                tint = cs.error,
            )
            Spacer(Modifier.width(12.dp))
            Text(
                text = message,
                modifier = Modifier.weight(1f),
                style = typography.body,
                color = cs.onSurface,
            )
        }
        val button: @Composable () -> Unit = {
            FilledTonalButton(
                onClick = {
                    haptics.lightImpact()
                    onRetry()
                },
                shapes = ButtonDefaults.shapes(),
                contentPadding = ButtonDefaults.ContentPadding,
            ) {
                Text(text = retryLabel, style = typography.actionLabel)
            }
        }
        if (stacksForLargeText()) {
            Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
                Row(content = text)
                button()
            }
        } else {
            Row(
                modifier = Modifier.padding(16.dp),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                text()
                Spacer(Modifier.width(8.dp))
                button()
            }
        }
    }
}
