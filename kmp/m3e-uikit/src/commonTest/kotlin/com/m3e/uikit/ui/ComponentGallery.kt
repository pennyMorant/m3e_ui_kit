package com.m3e.uikit.ui

import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Add
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material.icons.filled.Home
import androidx.compose.material.icons.filled.Person
import androidx.compose.material.icons.filled.Settings
import androidx.compose.material.icons.filled.Star
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.adaptive.navigationsuite.NavigationSuiteType
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.m3e.uikit.components.M3EAddFab
import com.m3e.uikit.components.M3EAmountField
import com.m3e.uikit.components.M3EConfirmButton
import com.m3e.uikit.components.M3EEmptyStateCard
import com.m3e.uikit.components.M3EErrorStateCard
import com.m3e.uikit.components.M3EExpandablePillTile
import com.m3e.uikit.components.M3EFloatingSnackBar
import com.m3e.uikit.components.M3EFormCard
import com.m3e.uikit.components.M3EInlineErrorCard
import com.m3e.uikit.components.M3EInputField
import com.m3e.uikit.components.M3EPillSegmentItem
import com.m3e.uikit.components.M3EPillSegmentedControl
import com.m3e.uikit.components.M3ESearchBar
import com.m3e.uikit.components.M3ESearchView
import com.m3e.uikit.components.M3ESegmentedCardList
import com.m3e.uikit.components.M3ESelectablePillChip
import com.m3e.uikit.components.M3ESelectablePillGroup
import com.m3e.uikit.components.M3ESettingRow
import com.m3e.uikit.components.M3EStepSliderCard
import com.m3e.uikit.components.M3EToggleRow
import com.m3e.uikit.primitives.M3EAnimatedRingProgress
import com.m3e.uikit.primitives.M3EAppLoadingScreen
import com.m3e.uikit.primitives.M3EBarDatum
import com.m3e.uikit.primitives.M3ECapsuleBarChart
import com.m3e.uikit.primitives.M3ECurrencyText
import com.m3e.uikit.primitives.M3EPageSkeleton
import com.m3e.uikit.primitives.M3EPressableCard
import com.m3e.uikit.primitives.M3EStatBentoCard
import com.m3e.uikit.shell.M3EExpandableFab
import com.m3e.uikit.shell.M3EFabAction
import com.m3e.uikit.shell.M3ENavBar
import com.m3e.uikit.shell.M3ENavBarVariant
import com.m3e.uikit.shell.M3ENavigationSuiteScaffold
import com.m3e.uikit.shell.M3ENavDestination
import com.m3e.uikit.shell.M3ESecondaryAppBar
import com.m3e.uikit.shell.M3EShellAppBar
import com.m3e.uikit.shell.M3EShellNavBarStyle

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
        "M3ESelectablePillChip" to {
            M3ESelectablePillChip(selected = false, onSelect = {}, label = w[1], icon = Icons.Filled.Star)
        },
        "M3EExpandablePillTile" to {
            M3EExpandablePillTile(
                icon = Icons.Filled.Settings,
                title = w[1],
                items = w,
                selected = w[4],
                labelOf = { it },
                selectedBadgeLabel = w[4],
                onSelect = {},
                subtitle = w[3],
            )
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
        "M3ESearchView" to {
            M3ESearchView(
                query = "",
                onQueryChange = {},
                expanded = false,
                onExpandedChange = {},
                placeholder = w[1],
            ) {}
        },
        "M3EFormCard" to {
            M3EFormCard(
                title = w[1],
                trailing = {
                    IconButton(onClick = {}) { Icon(Icons.Filled.Settings, contentDescription = w[2]) }
                },
            ) { Text(w[3]) }
        },
        "M3EEmptyStateCard" to {
            M3EEmptyStateCard(title = w[1], subtitle = w[3], actionLabel = w[2], onAction = {})
        },
        "M3EErrorStateCard" to {
            M3EErrorStateCard(title = w[1], message = w[3], onRetry = {}, retryLabel = w[2])
        },
        "M3EInlineErrorCard" to { M3EInlineErrorCard(message = w[3], onRetry = {}, retryLabel = w[2]) },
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
        "M3EStatBentoCard, pressable" to {
            M3EStatBentoCard(label = w[1], value = "¥12,345.67", icon = Icons.Filled.Star, onClick = {})
        },
        "M3EAnimatedRingProgress" to {
            M3EAnimatedRingProgress(progress = 0.62f) { Text(w[4]) }
        },
        "M3EPressableCard" to {
            M3EPressableCard(onClick = {}) { Text(w[1], Modifier.padding(16.dp)) }
        },
        "M3EFloatingSnackBar" to {
            M3EFloatingSnackBar(
                message = w[3],
                icon = Icons.Filled.CheckCircle,
                actionLabel = w[2],
                onAction = {},
                bottomClearance = 0.dp,
            )
        },
        "M3EAppLoadingScreen" to { M3EAppLoadingScreen(Modifier.height(480.dp)) },
        "M3ECurrencyText" to {
            M3ECurrencyText(
                formatted = "¥1,234,567.89",
                style = TextStyle(fontSize = 32.sp),
                color = MaterialTheme.colorScheme.onSurface,
            )
        },
        "M3EPageSkeleton" to { M3EPageSkeleton(Modifier.height(480.dp)) },
        "M3EShellAppBar" to { M3EShellAppBar(title = w[1]) },
        "M3ESecondaryAppBar" to { M3ESecondaryAppBar(title = w[3], onBackClick = {}) },
        "M3ENavBar, floating" to {
            M3ENavBar(currentIndex = 1, destinations = destinations(w), onDestinationSelected = {})
        },
        "M3ENavBar, floating, styled" to {
            M3ENavBar(
                currentIndex = 1,
                destinations = destinations(w),
                onDestinationSelected = {},
                floatingStyle = M3EShellNavBarStyle(showSelectedLabel = false, iconSize = 26.dp),
            )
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
        "M3EAddFab" to { M3EAddFab(onClick = {}, tooltip = w[2]) },
        "M3ENavigationSuiteScaffold, phone" to {
            M3ENavigationSuiteScaffold(
                currentIndex = 1,
                destinations = destinations(w),
                onDestinationSelected = {},
                modifier = Modifier.height(480.dp),
                navigationSuiteType = NavigationSuiteType.ShortNavigationBarCompact,
            ) { Text(w[1]) }
        },
        "M3ENavigationSuiteScaffold, tablet" to {
            M3ENavigationSuiteScaffold(
                currentIndex = 1,
                destinations = destinations(w),
                onDestinationSelected = {},
                modifier = Modifier.height(480.dp),
                navigationSuiteType = NavigationSuiteType.WideNavigationRailCollapsed,
            ) { Text(w[1]) }
        },
    )
}
