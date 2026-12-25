package com.m3e.uikit.components

import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.tween
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.selection.toggleable
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.rounded.KeyboardArrowRight
import androidx.compose.material.icons.rounded.Check
import androidx.compose.material3.ColorScheme
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.OutlinedTextFieldDefaults
import androidx.compose.material3.Slider
import androidx.compose.material3.SliderState
import androidx.compose.material3.Surface
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.material3.minimumInteractiveComponentSize
import androidx.compose.runtime.Composable
import androidx.compose.runtime.SideEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.unit.dp
import com.m3e.uikit.platform.rememberM3EHaptics
import com.m3e.uikit.platform.rememberReducedMotionEnabled
import com.m3e.uikit.primitives.M3EIconBadge
import com.m3e.uikit.theme.M3ERadius
import com.m3e.uikit.theme.M3EThemeTokens
import kotlin.math.roundToInt

/**
 * Standard M3E recessed input field (`surfaceContainerHigh`, `18.dp` radius,
 * borderless unfocused, a `2.dp` primary outline focused: OutlinedTextField's
 * own focused thickness).
 *
 * [label] is drawn above the field and is the field's name for assistive
 * tech (see [fieldNameSemantics]); [placeholder] is in Compose's own
 * placeholder colour, [fieldPlaceholderColor].
 *
 * Material's `OutlinedTextField` in the kit's colours and `tileShape`, as
 * wide as it may be.
 *
 * @param value the text the field shows.
 * @param onValueChange called with the field's new text on each edit.
 * @param modifier the [Modifier] for the field and its label and supporting
 *   text.
 * @param label the label above the field and the field's name, or `null` (or
 *   blank) for none. It turns `error` when [isError].
 * @param placeholder the hint shown while the field is empty, or `null` for
 *   none.
 * @param supportingText a line under the field, or `null` (or blank) for
 *   none. It turns `error` when [isError].
 * @param isError whether the value is in error: the field is in its error
 *   state, with an `error` outline, and the label and supporting text turn
 *   `error`.
 * @param singleLine whether the field keeps its text on one line.
 * @param keyboardOptions the software keyboard's options for the field.
 * @param leadingIcon content at the start of the field, or `null` for none,
 *   as `OutlinedTextField`'s `leadingIcon`.
 * @param trailingIcon content at the end of the field, or `null` for none,
 *   as `OutlinedTextField`'s `trailingIcon`.
 */
@Composable
fun M3EInputField(
    value: String,
    onValueChange: (String) -> Unit,
    modifier: Modifier = Modifier,
    label: String? = null,
    placeholder: String? = null,
    supportingText: String? = null,
    isError: Boolean = false,
    singleLine: Boolean = true,
    keyboardOptions: KeyboardOptions = KeyboardOptions.Default,
    leadingIcon: (@Composable () -> Unit)? = null,
    trailingIcon: (@Composable () -> Unit)? = null,
) {
    val cs = MaterialTheme.colorScheme
    val ext = M3EThemeTokens.extendedColors
    val typography = M3EThemeTokens.typography

    Column(modifier = modifier.fillMaxWidth()) {
        if (!label.isNullOrBlank()) {
            Text(
                text = label,
                style = typography.supportingLabel,
                color = if (isError) cs.error else cs.onSurfaceVariant,
                // The field says it, as its name.
                modifier = Modifier.clearAndSetSemantics {},
            )
            Spacer(Modifier.height(6.dp))
        }
        OutlinedTextField(
            value = value,
            onValueChange = onValueChange,
            modifier = Modifier
                .fillMaxWidth()
                .fieldNameSemantics(label),
            singleLine = singleLine,
            isError = isError,
            textStyle = typography.body.copy(color = cs.onSurface),
            placeholder = placeholder?.let {
                {
                    Text(
                        text = it,
                        style = typography.body,
                        color = fieldPlaceholderColor(cs),
                    )
                }
            },
            leadingIcon = leadingIcon,
            trailingIcon = trailingIcon,
            keyboardOptions = keyboardOptions,
            shape = M3ERadius.tileShape,
            colors = OutlinedTextFieldDefaults.colors(
                focusedContainerColor = ext.insetSurfaceColor,
                unfocusedContainerColor = ext.insetSurfaceColor,
                errorContainerColor = ext.insetSurfaceColor,
                unfocusedBorderColor = Color.Transparent,
                focusedBorderColor = cs.primary,
                errorBorderColor = cs.error,
            ),
        )
        if (!supportingText.isNullOrBlank()) {
            Spacer(Modifier.height(4.dp))
            Text(
                text = supportingText,
                style = typography.supporting,
                color = if (isError) cs.error else cs.onSurfaceVariant,
            )
        }
    }
}

/**
 * Specialized financial amount input using `amountInput` (`tnum` 36sp bold)
 * and a currency symbol prefix. As [M3EInputField], [label] is drawn above
 * the field and is its name for assistive tech. [placeholder] shows while
 * the field is empty.
 *
 * A single-line field with the decimal keyboard. It does not check or
 * format what is typed: the app does that in [onValueChange].
 *
 * @param value the text the field shows.
 * @param onValueChange called with the field's new text on each edit.
 * @param modifier the [Modifier] for the field and its label.
 * @param label the label above the field and the field's name, or `null` (or
 *   blank) for none. It turns `error` when [isError].
 * @param currencySymbol the prefix before the amount, in `primary` and the
 *   `featuredMetric` style.
 * @param isError whether the amount is in error: the field is in its error
 *   state, with an `error` outline, and the label turns `error`.
 * @param placeholder the hint shown while the field is empty.
 */
@Composable
fun M3EAmountField(
    value: String,
    onValueChange: (String) -> Unit,
    modifier: Modifier = Modifier,
    label: String? = null,
    currencySymbol: String = "$",
    isError: Boolean = false,
    placeholder: String = "0.00",
) {
    val cs = MaterialTheme.colorScheme
    val ext = M3EThemeTokens.extendedColors
    val typography = M3EThemeTokens.typography

    Column(modifier = modifier.fillMaxWidth()) {
        if (!label.isNullOrBlank()) {
            Text(
                text = label,
                style = typography.supportingLabel,
                color = if (isError) cs.error else cs.onSurfaceVariant,
                // The field says it, as its name.
                modifier = Modifier.clearAndSetSemantics {},
            )
            Spacer(Modifier.height(6.dp))
        }
        OutlinedTextField(
            value = value,
            onValueChange = onValueChange,
            modifier = Modifier
                .fillMaxWidth()
                .fieldNameSemantics(label),
            singleLine = true,
            isError = isError,
            textStyle = typography.amountInput.copy(color = cs.onSurface),
            placeholder = {
                Text(
                    text = placeholder,
                    style = typography.amountInput,
                    color = fieldPlaceholderColor(cs),
                )
            },
            prefix = {
                Text(
                    text = currencySymbol,
                    style = typography.featuredMetric,
                    color = cs.primary,
                    modifier = Modifier.padding(end = 4.dp),
                )
            },
            keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Decimal),
            shape = M3ERadius.tileShape,
            colors = OutlinedTextFieldDefaults.colors(
                focusedContainerColor = ext.insetSurfaceColor,
                unfocusedContainerColor = ext.insetSurfaceColor,
                errorContainerColor = ext.insetSurfaceColor,
                unfocusedBorderColor = Color.Transparent,
                focusedBorderColor = cs.primary,
                errorBorderColor = cs.error,
            ),
        )
    }
}

/**
 * Names a text field drawn with its label outside it: the label becomes the
 * field's content description, as Compose's search bar names its input
 * field (SearchBar.kt:2201-2202). Compose's TextField instead draws its
 * label inside the field's decoration box, where BasicTextField's merged
 * semantics take it in (TextFieldImpl.kt:2219-2220); moving the kit's
 * label there (TextFieldLabelPosition.Above) would move it by the insets
 * and gap Compose gives it (TextFieldImpl.kt:613-632). A blank [name]
 * leaves the field unnamed, as no label does in Compose.
 */
internal fun Modifier.fieldNameSemantics(name: String?): Modifier =
    if (name.isNullOrBlank()) this else semantics { contentDescription = name }

/**
 * The placeholder colour of the kit's fields: Compose's own for a text field
 * (OutlinedTextFieldTokens.InputPlaceholderColor, OutlinedTextFieldTokens.kt:165),
 * `onSurfaceVariant` at full alpha, which keeps WCAG AA's 4.5:1 on the
 * fields' `insetSurfaceColor`.
 */
internal fun fieldPlaceholderColor(cs: ColorScheme): Color = cs.onSurfaceVariant

/**
 * Standard settings / detail navigation row designed for [M3ESegmentedCardList].
 *
 * The whole row is clickable. From start to end: an optional
 * [M3EIconBadge], [title] over [subtitle], [trailingText], and a chevron.
 *
 * @param title the row's title.
 * @param onClick called when the row is clicked, after a selection haptic.
 * @param modifier the [Modifier] for the row, which fills the width it is
 *   given.
 * @param subtitle a line under [title], or `null` (or blank) for none.
 * @param icon the icon of a leading [M3EIconBadge], or `null` for none.
 * @param iconTint the badge's icon colour, and the tint of its container.
 * @param trailingText a short value before the chevron, in `primary`, or
 *   `null` (or blank) for none.
 * @param showChevron whether to show the trailing chevron, which points to
 *   the end side.
 */
@Composable
fun M3ESettingRow(
    title: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    subtitle: String? = null,
    icon: ImageVector? = null,
    iconTint: Color = MaterialTheme.colorScheme.primary,
    trailingText: String? = null,
    showChevron: Boolean = true,
) {
    val cs = MaterialTheme.colorScheme
    val typography = M3EThemeTokens.typography
    val haptics = rememberM3EHaptics()

    Row(
        modifier = modifier
            .fillMaxWidth()
            .clickable {
                haptics.selectionClick()
                onClick()
            }
            .padding(horizontal = 16.dp, vertical = 14.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        if (icon != null) {
            M3EIconBadge(icon = icon, tint = iconTint)
            Spacer(Modifier.width(14.dp))
        }
        Column(modifier = Modifier.weight(1f)) {
            Text(text = title, style = typography.listTitle, color = cs.onSurface)
            if (!subtitle.isNullOrBlank()) {
                Spacer(Modifier.height(2.dp))
                Text(text = subtitle, style = typography.supporting, color = cs.onSurfaceVariant)
            }
        }
        if (!trailingText.isNullOrBlank()) {
            Spacer(Modifier.width(8.dp))
            Text(text = trailingText, style = typography.supportingLabel, color = cs.primary)
        }
        if (showChevron) {
            Spacer(Modifier.width(6.dp))
            Icon(
                imageVector = Icons.AutoMirrored.Rounded.KeyboardArrowRight,
                contentDescription = null,
                tint = cs.onSurfaceVariant,
                modifier = Modifier.size(20.dp),
            )
        }
    }
}

/**
 * Standard M3E toggle row with checkmark-thumb Switch and haptics.
 *
 * The whole row is the switch: one focus stop that says the title (and
 * subtitle), the switch role and whether it is on, toggled by a tap
 * anywhere on it.
 *
 * @param title the row's title.
 * @param checked whether the switch is on.
 * @param onCheckedChange called with the new state when the row is tapped,
 *   after a selection haptic.
 * @param modifier the [Modifier] for the row, which fills the width it is
 *   given.
 * @param subtitle a line under [title], or `null` (or blank) for none.
 * @param icon the icon of a leading [M3EIconBadge], or `null` for none.
 * @param iconTint the badge's icon colour, and the tint of its container.
 */
@Composable
fun M3EToggleRow(
    title: String,
    checked: Boolean,
    onCheckedChange: (Boolean) -> Unit,
    modifier: Modifier = Modifier,
    subtitle: String? = null,
    icon: ImageVector? = null,
    iconTint: Color = MaterialTheme.colorScheme.primary,
) {
    val cs = MaterialTheme.colorScheme
    val typography = M3EThemeTokens.typography
    val haptics = rememberM3EHaptics()

    Row(
        modifier = modifier
            .fillMaxWidth()
            // The row toggles as Switch itself does (Switch.kt:137-150): a
            // toggleable with the switch role, so its texts and the state
            // merge into one node.
            .toggleable(value = checked, role = Role.Switch) {
                haptics.selectionClick()
                onCheckedChange(it)
            }
            .padding(horizontal = 16.dp, vertical = 12.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        if (icon != null) {
            M3EIconBadge(icon = icon, tint = iconTint)
            Spacer(Modifier.width(14.dp))
        }
        Column(modifier = Modifier.weight(1f)) {
            Text(text = title, style = typography.listTitle, color = cs.onSurface)
            if (!subtitle.isNullOrBlank()) {
                Spacer(Modifier.height(2.dp))
                Text(text = subtitle, style = typography.supporting, color = cs.onSurfaceVariant)
            }
        }
        Spacer(Modifier.width(12.dp))
        // Passive: "not interactable, unless something else handles its input
        // events" (Switch.kt:75-76), the row here. A passive Switch drops the
        // 48dp slot it takes when interactive (Switch.kt:138-139); keep it,
        // so the row stays as tall as before.
        Switch(
            checked = checked,
            onCheckedChange = null,
            modifier = Modifier.minimumInteractiveComponentSize(),
            thumbContent = if (checked) {
                {
                    Icon(
                        imageVector = Icons.Rounded.Check,
                        contentDescription = null,
                        modifier = Modifier.size(14.dp),
                    )
                }
            } else {
                null
            },
        )
    }
}

/**
 * Tactile M3E step slider card with animated value readout and per-step haptic ticks.
 *
 * A full-width card with [title] and [subtitle] at the start, the readout in
 * `primary` at the end, and Material's `Slider` below. As the user moves a
 * stepped slider, a selection haptic plays each time the value reaches
 * another step; a continuous one (`steps = 0`) plays none, as Material's
 * `Slider` does. The readout counts to a new value over 160ms (through the
 * stops between, on a stepped slider), or jumps there under reduced motion.
 *
 * @param title the card's title.
 * @param value the slider's value; the slider always shows this one.
 * @param onValueChange called with the new value while the user drags or
 *   taps the slider.
 * @param valueRange the values the slider spans.
 * @param steps as `Slider`'s: the number of stops between the two ends of
 *   [valueRange], or 0 for a continuous slider.
 * @param valueFormatter the readout's text for a value. It only gets values
 *   the slider can take: while the readout counts to a new value, the steps
 *   between (on a continuous slider, any value between).
 * @param modifier the [Modifier] for the card.
 * @param subtitle a line under [title], or `null` (or blank) for none.
 */
@Composable
fun M3EStepSliderCard(
    title: String,
    value: Float,
    onValueChange: (Float) -> Unit,
    valueRange: ClosedFloatingPointRange<Float>,
    steps: Int,
    valueFormatter: (Float) -> String,
    modifier: Modifier = Modifier,
    subtitle: String? = null,
) {
    val cs = MaterialTheme.colorScheme
    val ext = M3EThemeTokens.extendedColors
    val typography = M3EThemeTokens.typography
    val haptics = rememberM3EHaptics()
    val reducedMotion = rememberReducedMotionEnabled()

    val animatedReadout by animateFloatAsState(
        targetValue = value,
        animationSpec = tween(if (reducedMotion) 0 else 160),
        label = "sliderReadout",
    )
    // The value the last haptic was for: the caller's, until the user moves
    // the slider to another stop. Not state: nothing reads it to draw.
    val ticker = remember { StepTicker(value) }
    SideEffect { ticker.value = value }

    Surface(
        modifier = modifier.fillMaxWidth(),
        shape = M3ERadius.cardShape,
        color = ext.tintedCardColor,
    ) {
        Column(modifier = Modifier.padding(horizontal = 18.dp, vertical = 16.dp)) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Column(modifier = Modifier.weight(1f)) {
                    Text(text = title, style = typography.cardTitle, color = cs.onSurface)
                    if (!subtitle.isNullOrBlank()) {
                        Text(text = subtitle, style = typography.supporting, color = cs.onSurfaceVariant)
                    }
                }
                Text(
                    text = valueFormatter(StepSliderMath.snap(animatedReadout, valueRange, steps)),
                    style = typography.compactMetric,
                    color = cs.primary,
                )
            }
            Spacer(Modifier.height(8.dp))
            // As material3's own value-based Slider (deprecated in 1.5) did:
            // the caller's value always wins.
            val sliderState = remember(steps, valueRange) { SliderState(value, steps, valueRange) }
            sliderState.value = value
            Slider(
                state = sliderState,
                onValueChange = { next ->
                    // A stepped Slider only reports values on its stops.
                    if (steps > 0 && next != ticker.value) {
                        ticker.value = next
                        haptics.selectionClick()
                    }
                    onValueChange(next)
                },
            )
        }
    }
}

/** The value [M3EStepSliderCard] last played a haptic for. */
private class StepTicker(var value: Float)

/** The steps of [M3EStepSliderCard]'s slider. */
internal object StepSliderMath {
    /**
     * [value] moved to the nearest of the slider's stops: the two ends of
     * [range] and the [steps] between. On a continuous slider (`steps = 0`),
     * [value] as it is.
     */
    fun snap(value: Float, range: ClosedFloatingPointRange<Float>, steps: Int): Float {
        val span = range.endInclusive - range.start
        if (steps <= 0 || span <= 0f) return value
        val fraction = ((value - range.start) / span).coerceIn(0f, 1f)
        val stop = (fraction * (steps + 1)).roundToInt()
        return range.start + span * stop / (steps + 1)
    }
}
