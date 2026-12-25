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
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.rounded.KeyboardArrowRight
import androidx.compose.material.icons.rounded.Check
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.OutlinedTextFieldDefaults
import androidx.compose.material3.Slider
import androidx.compose.material3.SliderState
import androidx.compose.material3.Surface
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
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
            )
            Spacer(Modifier.height(6.dp))
        }
        OutlinedTextField(
            value = value,
            onValueChange = onValueChange,
            modifier = Modifier.fillMaxWidth(),
            singleLine = singleLine,
            isError = isError,
            textStyle = typography.body.copy(color = cs.onSurface),
            placeholder = placeholder?.let {
                {
                    Text(
                        text = it,
                        style = typography.body,
                        color = cs.onSurfaceVariant.copy(alpha = 0.55f),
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
 * and a currency symbol prefix.
 */
@Composable
fun M3EAmountField(
    value: String,
    onValueChange: (String) -> Unit,
    modifier: Modifier = Modifier,
    label: String? = null,
    currencySymbol: String = "$",
    isError: Boolean = false,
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
            )
            Spacer(Modifier.height(6.dp))
        }
        OutlinedTextField(
            value = value,
            onValueChange = onValueChange,
            modifier = Modifier.fillMaxWidth(),
            singleLine = true,
            isError = isError,
            textStyle = typography.amountInput.copy(color = cs.onSurface),
            placeholder = {
                Text(
                    text = "0.00",
                    style = typography.amountInput,
                    color = cs.onSurfaceVariant.copy(alpha = 0.42f),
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
 * Standard settings / detail navigation row designed for [M3ESegmentedCardList].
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
            .clickable {
                haptics.selectionClick()
                onCheckedChange(!checked)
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
        Switch(
            checked = checked,
            onCheckedChange = {
                haptics.selectionClick()
                onCheckedChange(it)
            },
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
    var lastBucket by remember { mutableIntStateOf(-1) }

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
                    text = valueFormatter(animatedReadout),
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
                    val span = (valueRange.endInclusive - valueRange.start).coerceAtLeast(0.001f)
                    val bucketCount = (steps + 1).coerceAtLeast(1)
                    val bucket = (((next - valueRange.start) / span) * bucketCount).roundToInt()
                    if (bucket != lastBucket) {
                        lastBucket = bucket
                        haptics.selectionClick()
                    }
                    onValueChange(next)
                },
            )
        }
    }
}
