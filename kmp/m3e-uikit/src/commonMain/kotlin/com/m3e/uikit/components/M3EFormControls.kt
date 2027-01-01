package com.m3e.uikit.components

import androidx.compose.animation.core.animateFloatAsState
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
import androidx.compose.foundation.text.KeyboardActions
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
import androidx.compose.material3.TextFieldColors
import androidx.compose.material3.minimumInteractiveComponentSize
import androidx.compose.runtime.Composable
import androidx.compose.runtime.SideEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.autofill.ContentType
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.layout.layout
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.contentType
import androidx.compose.ui.semantics.disabled
import androidx.compose.ui.semantics.hideFromAccessibility
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.stateDescription
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.input.VisualTransformation
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import com.m3e.uikit.platform.rememberM3EHaptics
import com.m3e.uikit.platform.rememberReducedMotionEnabled
import com.m3e.uikit.platform.rememberZeroAmountText
import com.m3e.uikit.primitives.M3EIconBadge
import com.m3e.uikit.primitives.isolatedFigure
import com.m3e.uikit.theme.M3EMotion
import com.m3e.uikit.theme.M3ERadius
import com.m3e.uikit.theme.M3EThemeTokens
import com.m3e.uikit.theme.m3eMotionSpec
import kotlin.math.abs
import kotlin.math.floor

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
 * Disabled, it keeps its container and draws its text, label, placeholder,
 * supporting text and icons in Compose's disabled colour, `onSurface` at
 * 38%, in error or not, as `OutlinedTextField` does.
 *
 * @param value the text the field shows.
 * @param onValueChange called with the field's new text on each edit.
 * @param modifier the [Modifier] for the field and its label and supporting
 *   text. A `Modifier.focusRequester` here focuses the field.
 * @param enabled whether the field can be focused and edited. When false
 *   it is drawn disabled, and assistive tech hears that it is.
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
 * @param visualTransformation how the field shows its text, as
 *   `OutlinedTextField`'s: `PasswordVisualTransformation()` hides a
 *   password, and tells assistive tech that it is one.
 * @param keyboardActions what the keyboard's action key does, as
 *   `OutlinedTextField`'s: by default it goes to the next field or closes
 *   the keyboard, as [keyboardOptions]' `imeAction` says.
 * @param contentType what the field is for, such as `ContentType.Password`,
 *   so that a password manager can fill it, or `null` for no word of it.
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
    enabled: Boolean = true,
    label: String? = null,
    placeholder: String? = null,
    supportingText: String? = null,
    isError: Boolean = false,
    singleLine: Boolean = true,
    keyboardOptions: KeyboardOptions = KeyboardOptions.Default,
    visualTransformation: VisualTransformation = VisualTransformation.None,
    keyboardActions: KeyboardActions = KeyboardActions.Default,
    contentType: ContentType? = null,
    leadingIcon: (@Composable () -> Unit)? = null,
    trailingIcon: (@Composable () -> Unit)? = null,
) {
    val cs = MaterialTheme.colorScheme
    val typography = M3EThemeTokens.typography

    Column(modifier = modifier.fillMaxWidth()) {
        if (!label.isNullOrBlank()) {
            Text(
                text = label,
                style = typography.supportingLabel,
                color = fieldAccentColor(cs, enabled, isError),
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
                .fieldNameSemantics(label)
                .then(if (contentType == null) Modifier else Modifier.semantics { this.contentType = contentType }),
            enabled = enabled,
            singleLine = singleLine,
            isError = isError,
            textStyle = fieldTextStyle(typography.body),
            placeholder = placeholder?.let {
                {
                    Text(
                        text = it,
                        style = typography.body,
                        color = fieldPlaceholderColor(cs, enabled),
                    )
                }
            },
            leadingIcon = leadingIcon,
            trailingIcon = trailingIcon,
            visualTransformation = visualTransformation,
            keyboardOptions = keyboardOptions,
            keyboardActions = keyboardActions,
            shape = M3ERadius.tileShape,
            colors = fieldColors(cs),
        )
        if (!supportingText.isNullOrBlank()) {
            Spacer(Modifier.height(4.dp))
            Text(
                text = supportingText,
                style = typography.supporting,
                color = fieldAccentColor(cs, enabled, isError),
            )
        }
    }
}

/**
 * Specialized financial amount input using `amountInput` (`tnum` 36sp bold)
 * and a currency symbol prefix. As [M3EInputField], [label] is drawn above
 * the field and is its name for assistive tech. [placeholder] shows while
 * the field is empty: by default a zero with two decimals as the current
 * locale writes numbers ("0.00", or "0,00" where the decimal separator is
 * a comma, the one the decimal keyboard then offers); see
 * [M3EAmountFieldDefaults.placeholder].
 *
 * A single-line field with the decimal keyboard. It does not check or
 * format what is typed: the app does that in [onValueChange].
 *
 * Disabled, it keeps its container and draws its amount, label,
 * placeholder and currency symbol in Compose's disabled colour, `onSurface`
 * at 38%, in error or not, as [M3EInputField] does.
 *
 * @param value the text the field shows.
 * @param onValueChange called with the field's new text on each edit.
 * @param modifier the [Modifier] for the field and its label.
 * @param enabled whether the field can be focused and edited. When false
 *   it is drawn disabled, and assistive tech hears that it is.
 * @param label the label above the field and the field's name, or `null` (or
 *   blank) for none. It turns `error` when [isError].
 * @param currencySymbol the prefix before the amount, in `primary` and the
 *   `featuredMetric` style.
 * @param isError whether the amount is in error: the field is in its error
 *   state, with an `error` outline, and the label turns `error`.
 * @param placeholder the hint shown while the field is empty; by default
 *   [M3EAmountFieldDefaults.placeholder], a zero with two decimals as the
 *   current locale writes numbers.
 * @param keyboardActions what the decimal keyboard's action key does, as
 *   `OutlinedTextField`'s: by default it closes the keyboard.
 */
@Composable
fun M3EAmountField(
    value: String,
    onValueChange: (String) -> Unit,
    modifier: Modifier = Modifier,
    enabled: Boolean = true,
    label: String? = null,
    currencySymbol: String = "$",
    isError: Boolean = false,
    placeholder: String = M3EAmountFieldDefaults.placeholder(),
    keyboardActions: KeyboardActions = KeyboardActions.Default,
) {
    val cs = MaterialTheme.colorScheme
    val typography = M3EThemeTokens.typography

    Column(modifier = modifier.fillMaxWidth()) {
        if (!label.isNullOrBlank()) {
            Text(
                text = label,
                style = typography.supportingLabel,
                color = fieldAccentColor(cs, enabled, isError),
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
            enabled = enabled,
            singleLine = true,
            isError = isError,
            textStyle = fieldTextStyle(typography.amountInput),
            placeholder = {
                Text(
                    text = placeholder,
                    style = typography.amountInput,
                    color = fieldPlaceholderColor(cs, enabled),
                )
            },
            prefix = {
                Text(
                    text = currencySymbol,
                    style = typography.featuredMetric,
                    // Compose's disabled prefix colour, as its other parts'.
                    color = if (enabled) cs.primary else disabledContentColor(cs),
                    modifier = Modifier.padding(end = 4.dp),
                )
            },
            keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Decimal),
            keyboardActions = keyboardActions,
            shape = M3ERadius.tileShape,
            colors = fieldColors(cs),
        )
    }
}

/** The defaults of [M3EAmountField]. */
object M3EAmountFieldDefaults {
    /**
     * The placeholder [M3EAmountField] shows by default: a zero with two
     * decimals as the current locale writes numbers, so it has the decimal
     * separator the locale's decimal keyboard offers. "0.00" in English or
     * Japanese, "0,00" in German or French, in the locale's own digits where
     * it uses them ("٠٫٠٠" in Egyptian Arabic).
     *
     * On Android the locale is the composition's, the first of
     * `LocalConfiguration`'s locales, which follows a per-app language; on
     * iOS the user's region format (`NSLocale.currentLocale`). It is kept
     * current: a change of locale while the app runs recomposes the
     * callers. Call it for the same zero in a placeholder of the app's own.
     */
    @Composable
    fun placeholder(): String = rememberZeroAmountText()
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
 * fields' `insetSurfaceColor`; disabled, [disabledContentColor], as
 * Compose's (OutlinedTextFieldTokens.DisabledInputColor).
 */
internal fun fieldPlaceholderColor(cs: ColorScheme, enabled: Boolean = true): Color =
    if (enabled) cs.onSurfaceVariant else disabledContentColor(cs)

/**
 * Compose's colour for the content of a disabled list item or text field:
 * `onSurface` at 38% (ListTokens.ItemDisabled*Opacity,
 * OutlinedTextFieldTokens.Disabled*Opacity).
 */
internal fun disabledContentColor(cs: ColorScheme): Color = cs.onSurface.copy(alpha = 0.38f)

/**
 * The colour of a field's label and supporting text, drawn outside it: as
 * Compose's for its own label and supporting text, disabled before in
 * error (TextFieldColors.labelColor).
 */
private fun fieldAccentColor(cs: ColorScheme, enabled: Boolean, isError: Boolean): Color = when {
    !enabled -> disabledContentColor(cs)
    isError -> cs.error
    else -> cs.onSurfaceVariant
}

/**
 * A field's text style with no colour of its own, so `OutlinedTextField`
 * colours the text from its colours (OutlinedTextField.kt:185-190):
 * `onSurface`, and [disabledContentColor] disabled.
 */
private fun fieldTextStyle(style: TextStyle): TextStyle = style.copy(color = Color.Unspecified)

/**
 * The kit's field colours: Compose's outlined field's, on the recessed
 * `insetSurfaceColor` in every state, with no border unless focused or in
 * error. Disabled, the field keeps its container, where Compose's outlined
 * field has none, and its border stays hidden.
 */
@Composable
private fun fieldColors(cs: ColorScheme): TextFieldColors {
    val inset = M3EThemeTokens.extendedColors.insetSurfaceColor
    return OutlinedTextFieldDefaults.colors(
        focusedContainerColor = inset,
        unfocusedContainerColor = inset,
        disabledContainerColor = inset,
        errorContainerColor = inset,
        unfocusedBorderColor = Color.Transparent,
        disabledBorderColor = Color.Transparent,
        focusedBorderColor = cs.primary,
        errorBorderColor = cs.error,
    )
}

/**
 * Measures the element at most [fraction] of the width it is offered. In a
 * row, an element measured before a weighted one so leaves that one the
 * rest, however large the text.
 */
internal fun Modifier.atMostWidthShare(fraction: Float): Modifier = layout { measurable, constraints ->
    val max = if (constraints.hasBoundedWidth) (constraints.maxWidth * fraction).toInt() else constraints.maxWidth
    val placeable = measurable.measure(
        constraints.copy(minWidth = minOf(constraints.minWidth, max), maxWidth = max),
    )
    layout(placeable.width, placeable.height) { placeable.placeRelative(0, 0) }
}

/**
 * Whether the reader's text is so large (half as large again, or more) that
 * what sits beside a text goes under it, as iOS's rows do at its
 * accessibility sizes: side by side, both would break inside their words.
 */
@Composable
internal fun stacksForLargeText(): Boolean = LocalDensity.current.fontScale >= 1.5f

/**
 * The colour a row draws a part in: its own [Color] while enabled; disabled,
 * Compose's for every part of a disabled list item, [disabledContentColor].
 */
private fun rowTone(cs: ColorScheme, enabled: Boolean): (Color) -> Color =
    { color -> if (enabled) color else disabledContentColor(cs) }

/**
 * Standard settings / detail navigation row designed for [M3ESegmentedCardList].
 *
 * The whole row is clickable; without an [onClick] it only shows something,
 * such as the app's version, and has no chevron. From start to end: an optional
 * [M3EIconBadge], [title] over [subtitle], [trailingText], and a chevron.
 *
 * Disabled, every part is in Compose's colour for a disabled list item,
 * `onSurface` at 38% (ListTokens.ItemDisabled*), the badge too: its icon in
 * that colour, on that colour at 9%.
 *
 * @param title the row's title.
 * @param onClick called when the row is clicked, after a selection haptic,
 *   or `null` for a row that only shows something.
 * @param modifier the [Modifier] for the row, which fills the width it is
 *   given.
 * @param enabled whether the row takes clicks and focus. When false it is
 *   drawn disabled, plays no haptic, and assistive tech hears that it is
 *   disabled.
 * @param subtitle a line under [title], or `null` (or blank) for none.
 * @param icon the icon of a leading [M3EIconBadge], or `null` for none.
 * @param iconTint the badge's icon colour, and the tint of its container.
 * @param trailingText a short value before the chevron, in `primary`, or
 *   `null` (or blank) for none. It takes at most half the width it shares
 *   with the title (less the 8dp between), and wraps past that; at text
 *   half as large again or larger it goes under the title.
 * @param showChevron whether to show the trailing chevron, which points to
 *   the end side, on a row with an [onClick].
 */
@Composable
fun M3ESettingRow(
    title: String,
    onClick: (() -> Unit)?,
    modifier: Modifier = Modifier,
    enabled: Boolean = true,
    subtitle: String? = null,
    icon: ImageVector? = null,
    iconTint: Color = MaterialTheme.colorScheme.primary,
    trailingText: String? = null,
    showChevron: Boolean = true,
) {
    val cs = MaterialTheme.colorScheme
    val typography = M3EThemeTokens.typography
    val haptics = rememberM3EHaptics()
    val tone = rowTone(cs, enabled)
    val stacked = stacksForLargeText()
    val value: @Composable (Modifier, TextAlign) -> Unit = { valueModifier, align ->
        Text(
            text = isolatedFigure(trailingText.orEmpty()),
            modifier = valueModifier,
            style = typography.supportingLabel,
            color = tone(cs.primary),
            textAlign = align,
        )
    }

    Row(
        modifier = modifier
            .fillMaxWidth()
            .then(
                if (onClick != null) {
                    Modifier.clickable(enabled = enabled) {
                        haptics.selectionClick()
                        onClick()
                    }
                } else {
                    // One thing to hear, as the clickable row is.
                    Modifier.semantics(mergeDescendants = true) { if (!enabled) disabled() }
                },
            )
            .padding(horizontal = 16.dp, vertical = 14.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        if (icon != null) {
            M3EIconBadge(icon = icon, tint = tone(iconTint))
            Spacer(Modifier.width(14.dp))
        }
        // The title and the value share what the badge and the chevron
        // leave: the value, measured first, takes at most half of it (less
        // the 8dp between), so that with large text the title keeps the rest
        // and the value wraps, as in the Flutter kit's row.
        Row(modifier = Modifier.weight(1f), verticalAlignment = Alignment.CenterVertically) {
            Column(modifier = Modifier.weight(1f)) {
                Text(text = title, style = typography.listTitle, color = tone(cs.onSurface))
                if (!subtitle.isNullOrBlank()) {
                    Spacer(Modifier.height(2.dp))
                    Text(text = subtitle, style = typography.supporting, color = tone(cs.onSurfaceVariant))
                }
                if (!trailingText.isNullOrBlank() && stacked) {
                    Spacer(Modifier.height(2.dp))
                    value(Modifier, TextAlign.Start)
                }
            }
            if (!trailingText.isNullOrBlank() && !stacked) {
                Spacer(Modifier.width(8.dp))
                value(Modifier.atMostWidthShare(0.5f), TextAlign.End)
            }
        }
        if (showChevron && onClick != null) {
            Spacer(Modifier.width(6.dp))
            Icon(
                imageVector = Icons.AutoMirrored.Rounded.KeyboardArrowRight,
                contentDescription = null,
                tint = tone(cs.onSurfaceVariant),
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
 * Disabled, its texts and badge are in Compose's colour for a disabled list
 * item, as [M3ESettingRow]'s, and the switch in its own disabled colours.
 *
 * @param title the row's title.
 * @param checked whether the switch is on.
 * @param onCheckedChange called with the new state when the row is tapped,
 *   after a selection haptic.
 * @param modifier the [Modifier] for the row, which fills the width it is
 *   given.
 * @param enabled whether the row takes taps and focus. When false it is
 *   drawn disabled, plays no haptic, and assistive tech hears that it is
 *   disabled, and still whether it is on.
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
    enabled: Boolean = true,
    subtitle: String? = null,
    icon: ImageVector? = null,
    iconTint: Color = MaterialTheme.colorScheme.primary,
) {
    val cs = MaterialTheme.colorScheme
    val typography = M3EThemeTokens.typography
    val haptics = rememberM3EHaptics()
    val tone = rowTone(cs, enabled)

    Row(
        modifier = modifier
            .fillMaxWidth()
            // The row toggles as Switch itself does (Switch.kt:137-150): a
            // toggleable with the switch role, so its texts and the state
            // merge into one node.
            .toggleable(value = checked, enabled = enabled, role = Role.Switch) {
                haptics.selectionClick()
                onCheckedChange(it)
            }
            .padding(horizontal = 16.dp, vertical = 12.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        if (icon != null) {
            M3EIconBadge(icon = icon, tint = tone(iconTint))
            Spacer(Modifier.width(14.dp))
        }
        Column(modifier = Modifier.weight(1f)) {
            Text(text = title, style = typography.listTitle, color = tone(cs.onSurface))
            if (!subtitle.isNullOrBlank()) {
                Spacer(Modifier.height(2.dp))
                Text(text = subtitle, style = typography.supporting, color = tone(cs.onSurfaceVariant))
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
            enabled = enabled,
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
 * another stop; a continuous one (`steps = 0`) plays none, as Material's
 * `Slider` does. Stops are told apart by their numbers, not their values,
 * so a value a rounding away from the stop the thumb is at is that stop.
 * The readout counts to a new value with the theme's default effects spring
 * (`MaterialTheme.motionScheme`), which never overshoots, through the stops
 * between on a stepped slider; it jumps there under reduced motion.
 *
 * @param title the card's title, and the slider's name for assistive tech.
 * @param value the slider's value. The slider always shows it: within
 *   [valueRange], at the nearest stop on a stepped slider (the lower,
 *   halfway between two, as Material's slider places its thumb), and the
 *   readout shows the same.
 * @param onValueChange called with the new value while the user drags or
 *   taps the slider. On a stepped slider it gets only stops, and only a
 *   stop other than the one the slider shows. The card does not move
 *   itself: give it the new [value].
 * @param valueRange the values the slider spans.
 * @param steps as `Slider`'s: the number of stops between the two ends of
 *   [valueRange], or 0 for a continuous slider.
 * @param valueFormatter the readout's text for a value, which is also the
 *   slider's value for assistive tech. It only gets values
 *   the slider can take, in [valueRange]: while the readout counts to a new
 *   value, the stops between (on a continuous slider, any value between).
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

    // The readout counts between the values the thumb shows: in range, and
    // on a stepped slider at a stop.
    val animatedReadout by animateFloatAsState(
        targetValue = StepSliderMath.snap(value, valueRange, steps),
        // An effects spring: it never overshoots, so the readout never
        // passes the value it counts to.
        animationSpec = m3eMotionSpec(M3EMotion.DefaultEffects, reducedMotion),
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
                    // The slider says the title and the value: screen readers
                    // skip them here.
                    Text(
                        text = title,
                        modifier = Modifier.semantics { hideFromAccessibility() },
                        style = typography.cardTitle,
                        color = cs.onSurface,
                    )
                    if (!subtitle.isNullOrBlank()) {
                        Text(text = subtitle, style = typography.supporting, color = cs.onSurfaceVariant)
                    }
                }
                Text(
                    text = isolatedFigure(valueFormatter(StepSliderMath.snap(animatedReadout, valueRange, steps))),
                    modifier = Modifier.semantics { hideFromAccessibility() },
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
                // Named by the title, and its value the readout's text, not
                // a percentage of the range.
                modifier = Modifier.semantics {
                    contentDescription = title
                    stateDescription = valueFormatter(StepSliderMath.snap(value, valueRange, steps))
                },
                onValueChange = { next ->
                    val stop = StepSliderMath.stopIndex(next, valueRange, steps)
                    when {
                        // Continuous: the value as it is, and no haptic.
                        stop == null -> onValueChange(next)
                        // Material's slider may name the stop its thumb is
                        // at by another Float (its accessibility action
                        // works stops out in Float, its state in Double):
                        // nothing has moved.
                        stop == StepSliderMath.stopIndex(sliderState.value, valueRange, steps) -> Unit
                        else -> {
                            if (StepSliderMath.reachesAnotherStop(ticker.value, next, valueRange, steps)) {
                                ticker.value = next
                                haptics.selectionClick()
                            }
                            onValueChange(StepSliderMath.stopValue(stop, valueRange, steps))
                        }
                    }
                },
            )
        }
    }
}

/** The value [M3EStepSliderCard] last played a haptic for. */
private class StepTicker(var value: Float)

/**
 * The stops of [M3EStepSliderCard]'s slider, as material3's `SliderState`
 * places its thumb on them: the two ends of the range and the `steps`
 * between, numbered from 0 at the start to `steps + 1` at the end.
 *
 * Stops are told apart by their numbers, not their values: Material's
 * slider can name one stop by two Floats. Its state works a stop's value
 * out in Double (`snapValueToTick`), its accessibility action in Float
 * (`setProgress`), so the fourth stop of 0..100 in 9 steps is 30 in one and
 * 30.000002 in the other. Both are stop 3.
 */
internal object StepSliderMath {
    /**
     * The number of the stop nearest [value]; halfway between two, the
     * lower, as `SliderState` keeps the first of equally near stops. A value
     * outside [range] is at the nearer end, one that is not a number at the
     * start. Null on a continuous slider (`steps = 0`) or a range with no
     * stops to number: empty, or with an end that is infinite or not a
     * number.
     */
    fun stopIndex(value: Float, range: ClosedFloatingPointRange<Float>, steps: Int): Long? {
        val start = range.start
        val end = range.endInclusive
        if (steps <= 0 || !(end > start) || !start.isFinite() || !end.isFinite()) return null
        val last = steps.toLong() + 1
        val clamped = clamp(value, range)
        // The stop at or below it, found in Double (no Float range overflows
        // there), and the next; of the two, the nearer as SliderState
        // measures them, in Float.
        val position = (clamped.toDouble() - start) / (end.toDouble() - start) * last
        val below = floor(position).toLong().coerceIn(0L, last - 1)
        val low = stopValue(below, start, end, last)
        val high = stopValue(below + 1, start, end, last)
        return if (abs(high - clamped) < abs(low - clamped)) below + 1 else below
    }

    /**
     * The value of the stop numbered [index] (see [stopIndex]): as
     * `SliderState` works it out, the start of [range] and the index's share
     * of its span, in Double; the last stop is the range's end.
     */
    fun stopValue(index: Long, range: ClosedFloatingPointRange<Float>, steps: Int): Float =
        stopValue(index, range.start, range.endInclusive, steps.toLong() + 1)

    private fun stopValue(index: Long, start: Float, end: Float, last: Long): Float = when {
        index <= 0 -> start
        index >= last -> end
        else -> (start + (end.toDouble() - start) * index / last).toFloat()
    }

    /**
     * [value] where the slider shows it: on a stepped slider the value of the
     * nearest stop (see [stopIndex]); on a continuous one, or a range with no
     * stops, [value] within [range], or its start if it is not a number.
     */
    fun snap(value: Float, range: ClosedFloatingPointRange<Float>, steps: Int): Float {
        val index = stopIndex(value, range, steps) ?: return clamp(value, range)
        return stopValue(index, range, steps)
    }

    /**
     * Whether moving from [from] to [to] lands on another stop: on a stepped
     * slider, whether the two are nearest different stops; on a continuous
     * one, never, as Material's slider plays no haptic.
     */
    fun reachesAnotherStop(from: Float, to: Float, range: ClosedFloatingPointRange<Float>, steps: Int): Boolean {
        val stop = stopIndex(from, range, steps) ?: return false
        return stop != stopIndex(to, range, steps)
    }

    /** [value] within [range]; a value that is not a number, the start. */
    private fun clamp(value: Float, range: ClosedFloatingPointRange<Float>): Float {
        val start = range.start
        val end = range.endInclusive
        return if (value.isNaN() || !(end >= start)) start else value.coerceIn(start, end)
    }
}
