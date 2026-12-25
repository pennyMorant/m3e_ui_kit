package com.m3e.uikit.ui

import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Add
import androidx.compose.material.icons.filled.Home
import androidx.compose.material.icons.filled.Person
import androidx.compose.material.icons.filled.Settings
import androidx.compose.material.icons.filled.Star
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import com.m3e.uikit.components.M3EAmountField
import com.m3e.uikit.components.M3EConfirmButton
import com.m3e.uikit.components.M3EEmptyStateCard
import com.m3e.uikit.components.M3EErrorStateCard
import com.m3e.uikit.components.M3EInputField
import com.m3e.uikit.components.M3EPillSegmentItem
import com.m3e.uikit.components.M3EPillSegmentedControl
import com.m3e.uikit.components.M3ESearchBar
import com.m3e.uikit.components.M3ESegmentedCardList
import com.m3e.uikit.components.M3ESelectablePillGroup
import com.m3e.uikit.components.M3ESettingRow
import com.m3e.uikit.components.M3EStepSliderCard
import com.m3e.uikit.components.M3EToggleRow
import com.m3e.uikit.primitives.M3EBarDatum
import com.m3e.uikit.primitives.M3ECapsuleBarChart
import com.m3e.uikit.primitives.M3EStatBentoCard
import com.m3e.uikit.shell.M3EExpandableFab
import com.m3e.uikit.shell.M3EFabAction
import com.m3e.uikit.shell.M3ENavBar
import com.m3e.uikit.shell.M3ENavBarVariant
import com.m3e.uikit.shell.M3ENavDestination
import com.m3e.uikit.shell.M3ESecondaryAppBar
import com.m3e.uikit.shell.M3EShellAppBar

/**
 * The components the page-level tests (large text, accessibility checks) go
 * through, built from five words of the language under test.
 */
internal object ComponentGallery {
    val english = listOf("Overview", "Statistics", "Settings", "Profile", "Month")
    val chinese = listOf("总览", "统计分析", "设置", "我的账户", "本月")

    private fun destinations(w: List<String>) = listOf(
        M3ENavDestination(w[0], Icons.Filled.Home),
        M3ENavDestination(w[1], Icons.Filled.Star),
        M3ENavDestination(w[2], Icons.Filled.Settings),
        M3ENavDestination(w[3], Icons.Filled.Person),
    )

    fun cases(w: List<String>): List<Pair<String, @Composable () -> Unit>> = listOf(
        "M3EConfirmButton" to { M3EConfirmButton(label = w[2], onClick = {}) },
        "M3EPillSegmentedControl" to {
            M3EPillSegmentedControl(
                value = 0,
                items = (0..2).map { M3EPillSegmentItem(it, w[it]) },
                onValueChange = {},
            )
        },
        "M3ESelectablePillGroup" to {
            M3ESelectablePillGroup(items = w, selected = w[0], labelOf = { it }, onSelect = {})
        },
        "M3ESegmentedCardList" to {
            M3ESegmentedCardList(itemCount = 3) { Text(w[it] + " · " + w[4]) }
        },
        "M3ESettingRow" to {
            M3ESettingRow(title = w[1], subtitle = w[3], icon = Icons.Filled.Settings, trailingText = w[4], onClick = {})
        },
        "M3EToggleRow" to {
            M3EToggleRow(title = w[1], subtitle = w[3], icon = Icons.Filled.Settings, checked = true, onCheckedChange = {})
        },
        "M3EStepSliderCard" to {
            M3EStepSliderCard(
                title = w[1],
                subtitle = w[3],
                value = 3f,
                onValueChange = {},
                valueRange = 0f..10f,
                steps = 9,
                valueFormatter = { "${it.toInt()} ${w[4]}" },
            )
        },
        "M3EInputField" to { M3EInputField(value = w[3], onValueChange = {}, label = w[1], supportingText = w[2]) },
        "M3EAmountField" to { M3EAmountField(value = "1234567.89", onValueChange = {}, label = w[1], currencySymbol = "¥") },
        "M3ESearchBar" to { M3ESearchBar(query = "", onQueryChange = {}, placeholder = w[1]) },
        "M3EEmptyStateCard" to {
            M3EEmptyStateCard(title = w[1], subtitle = w[3], actionLabel = w[2], onAction = {})
        },
        "M3EErrorStateCard" to {
            M3EErrorStateCard(title = w[1], message = w[3], onRetry = {}, retryLabel = w[2])
        },
        "M3EStatBentoCard" to {
            M3EStatBentoCard(label = w[1], value = "¥12,345.67", icon = Icons.Filled.Star, trendLabel = "+12% ${w[4]}")
        },
        "M3ECapsuleBarChart" to {
            M3ECapsuleBarChart(
                data = (0..6).map { M3EBarDatum(label = w[it % 5].take(3), value = it + 1f, formattedValue = "¥${it}00") },
                selectedIndex = 2,
                onSelectIndex = {},
            )
        },
        "M3EShellAppBar" to { M3EShellAppBar(title = w[1]) },
        "M3ESecondaryAppBar" to { M3ESecondaryAppBar(title = w[3], onBackClick = {}) },
        "M3ENavBar, floating" to {
            M3ENavBar(currentIndex = 1, destinations = destinations(w), onDestinationSelected = {})
        },
        "M3ENavBar, standard" to {
            M3ENavBar(
                currentIndex = 1,
                destinations = destinations(w),
                onDestinationSelected = {},
                variant = M3ENavBarVariant.Standard,
            )
        },
        "M3EExpandableFab, open" to {
            M3EExpandableFab(
                expanded = true,
                onToggle = {},
                actions = w.take(3).map { M3EFabAction(it, Icons.Filled.Add) {} },
            )
        },
    )
}
