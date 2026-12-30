package com.m3e.uikit.sample

import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.slideInVertically
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.asPaddingValues
import androidx.compose.foundation.layout.consumeWindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.navigationBars
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.selection.selectable
import androidx.compose.foundation.selection.selectableGroup
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.rounded.ReceiptLong
import androidx.compose.material.icons.automirrored.rounded.TrendingUp
import androidx.compose.material.icons.outlined.Category
import androidx.compose.material.icons.outlined.Dashboard
import androidx.compose.material.icons.outlined.Palette
import androidx.compose.material.icons.outlined.Widgets
import androidx.compose.material.icons.rounded.Archive
import androidx.compose.material.icons.rounded.AutoAwesome
import androidx.compose.material.icons.rounded.Bolt
import androidx.compose.material.icons.rounded.Category
import androidx.compose.material.icons.rounded.Check
import androidx.compose.material.icons.rounded.Dashboard
import androidx.compose.material.icons.rounded.DeleteOutline
import androidx.compose.material.icons.rounded.Info
import androidx.compose.material.icons.rounded.Palette
import androidx.compose.material.icons.rounded.Refresh
import androidx.compose.material.icons.rounded.Savings
import androidx.compose.material.icons.rounded.Shield
import androidx.compose.material.icons.rounded.Swipe
import androidx.compose.material.icons.rounded.Tune
import androidx.compose.material.icons.rounded.Vibration
import androidx.compose.material.icons.rounded.Widgets
import androidx.compose.material3.Button
import androidx.compose.material3.BottomSheetScaffold
import androidx.compose.material3.CheckableDropdownMenuItem
import androidx.compose.material3.DropdownMenuGroup
import androidx.compose.material3.DropdownMenuPopup
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.ExperimentalMaterial3ExpressiveApi
import androidx.compose.material3.FilledTonalButton
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.ListItem
import androidx.compose.material3.ListItemDefaults
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.MenuDefaults
import androidx.compose.material3.PrimaryTabRow
import androidx.compose.material3.RadioButton
import androidx.compose.material3.RichTooltip
import androidx.compose.material3.Scaffold
import androidx.compose.material3.SegmentedListItem
import androidx.compose.material3.SelectableDropdownMenuItem
import androidx.compose.material3.Slider
import androidx.compose.material3.SliderDefaults
import androidx.compose.material3.SliderState
import androidx.compose.material3.SnackbarDuration
import androidx.compose.material3.SnackbarHostState
import androidx.compose.material3.Surface
import androidx.compose.material3.SwipeToDismissBox
import androidx.compose.material3.SwipeToDismissBoxValue
import androidx.compose.material3.Tab
import androidx.compose.material3.Text
import androidx.compose.material3.TooltipAnchorPosition
import androidx.compose.material3.TooltipBox
import androidx.compose.material3.TooltipDefaults
import androidx.compose.material3.pulltorefresh.PullToRefreshBox
import androidx.compose.material3.pulltorefresh.PullToRefreshDefaults
import androidx.compose.material3.pulltorefresh.rememberPullToRefreshState
import androidx.compose.material3.rememberSwipeToDismissBoxState
import androidx.compose.material3.rememberTooltipState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.clipToBounds
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.toArgb
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.unit.dp
import com.m3e.uikit.components.M3EAmountField
import com.m3e.uikit.components.M3EBottomSheet
import com.m3e.uikit.components.M3EConfirmButton
import com.m3e.uikit.components.M3EConfirmDialog
import com.m3e.uikit.components.M3EEmptyStateCard
import com.m3e.uikit.components.M3EErrorStateCard
import com.m3e.uikit.components.M3EInputField
import com.m3e.uikit.components.M3EOptionSheet
import com.m3e.uikit.components.M3EPillSegmentItem
import com.m3e.uikit.components.M3EPillSegmentedControl
import com.m3e.uikit.components.M3ESearchBar
import com.m3e.uikit.components.M3ESearchView
import com.m3e.uikit.components.M3ESegmentedCardList
import com.m3e.uikit.components.M3ESelectablePillGroup
import com.m3e.uikit.components.M3ESettingRow
import com.m3e.uikit.components.M3ESnackBarHost
import com.m3e.uikit.components.M3EStepSliderCard
import com.m3e.uikit.components.M3EToggleRow
import com.m3e.uikit.components.showM3ESnackBar
import com.m3e.uikit.platform.M3EHapticsConfig
import com.m3e.uikit.platform.rememberReducedMotionEnabled
import com.m3e.uikit.primitives.M3EAnimatedRingProgress
import com.m3e.uikit.primitives.M3EAppLoadingScreen
import com.m3e.uikit.primitives.M3EBarDatum
import com.m3e.uikit.primitives.M3ECapsuleBarChart
import com.m3e.uikit.primitives.M3ECurrencyText
import com.m3e.uikit.primitives.M3EGappedLinearProgress
import com.m3e.uikit.primitives.M3EPageSkeleton
import com.m3e.uikit.primitives.M3EScallopedBadge
import com.m3e.uikit.primitives.M3EStaggeredEntrance
import com.m3e.uikit.primitives.M3EStatBentoCard
import com.m3e.uikit.shell.M3EExpandableFab
import com.m3e.uikit.shell.M3EFabAction
import com.m3e.uikit.shell.M3ENavBar
import com.m3e.uikit.shell.M3ENavBarVariant
import com.m3e.uikit.shell.M3ENavDestination
import com.m3e.uikit.shell.M3EShellAppBar
import com.m3e.uikit.shell.M3EShellNavBar
import com.m3e.uikit.shell.M3ESpringSlideTabStack
import com.m3e.uikit.theme.M3EBrandPrimary
import com.m3e.uikit.theme.M3EMetricTone
import com.m3e.uikit.theme.M3ERadius
import com.m3e.uikit.theme.M3ETheme
import com.m3e.uikit.theme.M3EThemeMode
import com.m3e.uikit.theme.M3EThemeTokens
import kotlin.math.roundToInt
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch

/**
 * Padding for a tab's list: the last item clears the floating bar (64.dp,
 * 16.dp up) and, with 3-button navigation, the system bar under it.
 */
@Composable
internal fun tabListPadding(): PaddingValues {
    val navigationBar = WindowInsets.navigationBars.asPaddingValues().calculateBottomPadding()
    return PaddingValues(start = 16.dp, end = 16.dp, top = 8.dp, bottom = 112.dp + navigationBar)
}

private val SampleSeeds = listOf(
    "Teal" to M3EBrandPrimary,
    "Indigo" to Color(0xFF3F51B5),
    "Terracotta" to Color(0xFFB3472A),
    "Sage" to Color(0xFF3E6B48),
)


internal val sampleDestinations = listOf(
    M3ENavDestination("Overview", Icons.Outlined.Dashboard, Icons.Rounded.Dashboard),
    M3ENavDestination("Kit", Icons.Outlined.Widgets, Icons.Rounded.Widgets),
    M3ENavDestination("Catalog", Icons.Outlined.Category, Icons.Rounded.Category),
    M3ENavDestination("Theme", Icons.Outlined.Palette, Icons.Rounded.Palette),
)

@Composable
fun M3ESampleApp() {
    var themeMode by remember { mutableStateOf(M3EThemeMode.System) }
    var useDynamicColor by remember { mutableStateOf(true) }
    var seedColor by remember { mutableStateOf(M3EBrandPrimary) }
    var hapticsEnabled by remember { mutableStateOf(M3EHapticsConfig.enabled) }

    M3ETheme(
        themeMode = themeMode,
        useDynamicColor = useDynamicColor,
        seedColor = seedColor,
    ) {
        val destinations = sampleDestinations
        var currentIndex by rememberSaveable { mutableIntStateOf(0) }
        var fabExpanded by remember { mutableStateOf(false) }
        var showConfirmDialog by remember { mutableStateOf(false) }
        var showDestructiveDialog by remember { mutableStateOf(false) }
        var catalogPage by rememberSaveable { mutableStateOf<String?>(null) }
        var showQuickSheet by remember { mutableStateOf(false) }
        var showOptionSheet by remember { mutableStateOf(false) }
        var sort by remember { mutableStateOf("Date") }
        val snackBars = remember { SnackbarHostState() }
        val scope = rememberCoroutineScope()
        // Shown at once, in place of any on screen.
        val showSnack: (String) -> Unit = { message ->
            snackBars.currentSnackbarData?.dismiss()
            scope.launch {
                snackBars.showM3ESnackBar(
                    message = message,
                    icon = Icons.Rounded.AutoAwesome,
                    actionLabel = "Dismiss",
                    duration = SnackbarDuration.Short,
                )
            }
        }

        val cs = MaterialTheme.colorScheme
        val reducedMotion = rememberReducedMotionEnabled()

        // A page of the catalog covers the app, to a screen reader too.
        val covered = if (catalogPage == null) Modifier else Modifier.clearAndSetSemantics {}
        Box(modifier = Modifier.fillMaxSize().then(covered)) {
            Scaffold(
                containerColor = cs.surface,
                topBar = {
                    M3EShellAppBar(title = destinations[currentIndex].label)
                },
            ) { innerPadding ->
                M3ESpringSlideTabStack(
                    currentIndex = currentIndex,
                    tabCount = destinations.size,
                    modifier = Modifier.padding(top = innerPadding.calculateTopPadding()),
                ) { tabIndex ->
                    when (tabIndex) {
                        0 -> OverviewShowcaseTab(
                            onShowSnack = showSnack,
                        )
                        1 -> ComponentsShowcaseTab(
                            onShowConfirm = { showConfirmDialog = true },
                            onShowDestructive = { showDestructiveDialog = true },
                            onShowSheet = { showQuickSheet = true },
                            onShowOptions = { showOptionSheet = true },
                            onShowSnack = showSnack,
                        )
                        2 -> CatalogShowcaseTab(onOpen = { catalogPage = it })
                        else -> ThemeShowcaseTab(
                            themeMode = themeMode,
                            onThemeModeChange = { themeMode = it },
                            useDynamicColor = useDynamicColor,
                            onDynamicColorChange = { useDynamicColor = it },
                            seedColor = seedColor,
                            onSeedColorChange = { seedColor = it },
                            hapticsEnabled = hapticsEnabled,
                            onHapticsChange = {
                                hapticsEnabled = it
                                M3EHapticsConfig.enabled = it
                            },
                        )
                    }
                }
            }

            // Floating SnackBar above the bottom NavBar dock
            M3ESnackBarHost(snackBars, Modifier.align(Alignment.BottomCenter))

            AnimatedVisibility(
                visible = fabExpanded,
                enter = fadeIn(tween(if (reducedMotion) 0 else 180)),
                exit = fadeOut(tween(if (reducedMotion) 0 else 150)),
            ) {
                Box(
                    modifier = Modifier
                        .fillMaxSize()
                        .background(cs.scrim.copy(alpha = 0.28f))
                        .clickable(
                            interactionSource = remember { MutableInteractionSource() },
                            indication = null,
                        ) { fabExpanded = false },
                )
            }

            // The FAB menu sits over the content at the bottom end, with
            // Material's own FAB margins (16.dp at the sides and below). The
            // bar is centred in the space to its left, 16.dp up to match.
            Box(
                modifier = Modifier
                    .align(Alignment.BottomCenter)
                    .fillMaxWidth()
                    .navigationBarsPadding(),
            ) {
                Box(
                    modifier = Modifier
                        .align(Alignment.BottomStart)
                        .fillMaxWidth()
                        .padding(start = 16.dp, end = 16.dp + 64.dp + 16.dp, bottom = 16.dp),
                    contentAlignment = Alignment.BottomCenter,
                ) {
                    M3EShellNavBar(
                        currentIndex = currentIndex,
                        destinations = destinations,
                        onDestinationSelected = {
                            fabExpanded = false
                            currentIndex = it
                        },
                    )
                }
                M3EExpandableFab(
                    modifier = Modifier.align(Alignment.BottomEnd),
                    expanded = fabExpanded,
                    onToggle = { fabExpanded = !fabExpanded },
                    actions = listOf(
                        M3EFabAction("Bottom Sheet", Icons.Rounded.Tune) {
                            fabExpanded = false
                            showQuickSheet = true
                        },
                        M3EFabAction("Confirm Dialog", Icons.Rounded.AutoAwesome) {
                            fabExpanded = false
                            showConfirmDialog = true
                        },
                        M3EFabAction("Destructive", Icons.Rounded.DeleteOutline) {
                            fabExpanded = false
                            showDestructiveDialog = true
                        },
                    ),
                )
            }
        }

        CatalogPage(catalogPage, onClose = { catalogPage = null })

        if (showQuickSheet) {
            var amount by remember { mutableStateOf("145.00") }
            var note by remember { mutableStateOf("") }
            M3EBottomSheet(
                title = "Quick Entry Sheet",
                subtitle = "28dp top corners, adaptive scrim & IME-safe padding.",
                onDismissRequest = { showQuickSheet = false },
            ) {
                M3EAmountField(
                    value = amount,
                    onValueChange = { amount = it },
                    label = "Amount",
                )
                Spacer(Modifier.height(12.dp))
                M3EInputField(
                    value = note,
                    onValueChange = { note = it },
                    label = "Note",
                    placeholder = "e.g. Fuel or supplies",
                )
                Spacer(Modifier.height(18.dp))
                M3EConfirmButton(
                    label = "Save Entry",
                    onClick = {
                        showQuickSheet = false
                        showSnack("Saved $$amount")
                    },
                )
            }
        }

        if (showOptionSheet) {
            M3EOptionSheet(
                title = "Sort by",
                items = listOf("Date", "Amount", "Category"),
                selected = sort,
                labelOf = { it },
                onSelect = {
                    sort = it
                    showSnack("Sorted by $it")
                },
                onDismissRequest = { showOptionSheet = false },
                supportingOf = { if (it == "Date") "Newest first" else null },
            )
        }

        if (showConfirmDialog) {
            M3EConfirmDialog(
                title = "M3E Expressive Dialog",
                message = "Centered tonal icon badge, 28dp rounded surface, and full-pill action buttons.",
                confirmLabel = "Got it",
                icon = Icons.Rounded.Shield,
                onConfirm = { showConfirmDialog = false },
                onDismiss = { showConfirmDialog = false },
            )
        }

        if (showDestructiveDialog) {
            M3EConfirmDialog(
                title = "Delete Snapshot?",
                message = "Demonstrates the destructive semantic variant with errorContainer icon badge.",
                confirmLabel = "Delete",
                icon = Icons.Rounded.DeleteOutline,
                isDestructive = true,
                onConfirm = {
                    showDestructiveDialog = false
                    showSnack("Snapshot deleted")
                },
                onDismiss = { showDestructiveDialog = false },
            )
        }
    }
}

@Composable
private fun OverviewShowcaseTab(
    onShowSnack: (String) -> Unit,
) {
    val cs = MaterialTheme.colorScheme
    val ext = M3EThemeTokens.extendedColors
    val typography = M3EThemeTokens.typography
    var altAmount by remember { mutableStateOf(false) }
    var ringProgress by remember { mutableFloatStateOf(0.74f) }
    var selectedBar by remember { mutableIntStateOf(4) }

    val weeklyBars = remember {
        listOf(
            M3EBarDatum("Mon", 180f, "$180.00"),
            M3EBarDatum("Tue", 240f, "$240.00"),
            M3EBarDatum("Wed", 155f, "$155.00"),
            M3EBarDatum("Thu", 310f, "$310.00"),
            M3EBarDatum("Fri", 420f, "$420.00"),
            M3EBarDatum("Sat", 365f, "$365.00"),
            M3EBarDatum("Sun", 290f, "$290.00"),
        )
    }

    LazyColumn(
        modifier = Modifier.fillMaxSize(),
        contentPadding = tabListPadding(),
        verticalArrangement = Arrangement.spacedBy(14.dp),
    ) {
        item {
            M3EStaggeredEntrance(index = 0) {
                Surface(
                    shape = M3EThemeTokens.radius.cardShape,
                    color = ext.heroSurface,
                    modifier = Modifier.fillMaxWidth(),
                ) {
                    Column(modifier = Modifier.padding(20.dp)) {
                        Row(
                            modifier = Modifier.fillMaxWidth(),
                            horizontalArrangement = Arrangement.SpaceBetween,
                            verticalAlignment = Alignment.CenterVertically,
                        ) {
                            Column(modifier = Modifier.weight(1f)) {
                                Text(
                                    text = "NET RESERVE",
                                    style = typography.supportingLabel,
                                    color = ext.onHeroSurface.copy(alpha = 0.72f),
                                )
                                Spacer(Modifier.height(6.dp))
                                M3ECurrencyText(
                                    formatted = if (altAmount) "$4,820.50" else "$3,195.25",
                                    style = typography.heroMetric,
                                    color = ext.onHeroSurface,
                                )
                            }
                            M3EScallopedBadge(
                                icon = Icons.Rounded.Shield,
                                containerColor = cs.primary,
                                contentColor = cs.onPrimary,
                            )
                        }
                        Spacer(Modifier.height(16.dp))
                        M3EGappedLinearProgress(
                            progress = ringProgress,
                            activeColor = cs.primary,
                            trackColor = ext.onHeroSurface.copy(alpha = 0.14f),
                        )
                        Spacer(Modifier.height(14.dp))
                        Button(
                            onClick = {
                                altAmount = !altAmount
                                ringProgress = if (altAmount) 0.91f else 0.74f
                            },
                            shape = CircleShape,
                        ) {
                            Text("Animate Metrics", style = typography.actionLabel)
                        }
                    }
                }
            }
        }

        item {
            M3EStaggeredEntrance(index = 1) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.spacedBy(12.dp),
                ) {
                    M3EStatBentoCard(
                        label = "WEEKLY NET",
                        value = "$1,960.00",
                        icon = Icons.AutoMirrored.Rounded.TrendingUp,
                        tone = M3EMetricTone.Positive,
                        trendLabel = "+12.4%",
                        modifier = Modifier.weight(1f),
                        onClick = { onShowSnack("Weekly net tapped") },
                    )
                    M3EStatBentoCard(
                        label = "TAX RESERVE",
                        value = "$490.00",
                        icon = Icons.Rounded.Savings,
                        tone = M3EMetricTone.Primary,
                        trendLabel = "25%",
                        modifier = Modifier.weight(1f),
                        onClick = { onShowSnack("Tax reserve tapped") },
                    )
                }
            }
        }

        item {
            M3EStaggeredEntrance(index = 2) {
                M3ECapsuleBarChart(
                    data = weeklyBars,
                    selectedIndex = selectedBar,
                    onSelectIndex = { selectedBar = it },
                )
            }
        }

        item {
            M3EStaggeredEntrance(index = 3) {
                Surface(
                    shape = M3EThemeTokens.radius.cardShape,
                    color = ext.tintedCardColor,
                    modifier = Modifier.fillMaxWidth(),
                ) {
                    Row(
                        modifier = Modifier.padding(20.dp),
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(20.dp),
                    ) {
                        M3EAnimatedRingProgress(
                            progress = ringProgress,
                            size = 124.dp,
                            strokeWidth = 20.dp,
                        ) {
                            Text(
                                text = "${(ringProgress * 100).toInt()}%",
                                style = typography.supportingMetric,
                                color = cs.onSurface,
                            )
                        }
                        Column(modifier = Modifier.weight(1f)) {
                            Text("Hero Ring Sweep", style = typography.cardTitle, color = cs.onSurface)
                            Spacer(Modifier.height(6.dp))
                            Text(
                                "Material's circular indicator, moved by its progress spring.",
                                style = typography.body,
                                color = cs.onSurfaceVariant,
                            )
                        }
                    }
                }
            }
        }

        item {
            M3EStaggeredEntrance(index = 4) {
                Column {
                    Text("Segmented Card List", style = typography.sectionTitle, color = cs.onSurface)
                    Spacer(Modifier.height(8.dp))
                    val items = listOf(
                        Triple("Spring Slide Tab Stack", "stiffness=340, damping=30", Icons.Rounded.Bolt),
                        Triple("Floating Capsule NavBar", "0.6dp outline + drag physics", Icons.AutoMirrored.Rounded.ReceiptLong),
                        Triple("Tabular Currency Text", "tnum + cents at 69% alpha", Icons.Rounded.AutoAwesome),
                    )
                    M3ESegmentedCardList(itemCount = items.size) { index ->
                        val (title, sub, icon) = items[index]
                        M3ESettingRow(
                            title = title,
                            subtitle = sub,
                            icon = icon,
                            onClick = { onShowSnack(title) },
                        )
                    }
                }
            }
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class, ExperimentalMaterial3ExpressiveApi::class)
@Composable
private fun ComponentsShowcaseTab(
    onShowConfirm: () -> Unit,
    onShowDestructive: () -> Unit,
    onShowSheet: () -> Unit,
    onShowOptions: () -> Unit,
    onShowSnack: (String) -> Unit,
) {
    val cs = MaterialTheme.colorScheme
    val typography = M3EThemeTokens.typography
    val reducedMotion = rememberReducedMotionEnabled()

    var selectedSegment by remember { mutableIntStateOf(0) }
    var query by remember { mutableStateOf("") }
    var selectedChip by remember { mutableStateOf("Q1") }
    var sliderVal by remember { mutableFloatStateOf(2500f) }
    var isSaving by remember { mutableStateOf(false) }
    // The button takes no clicks while loading, so the demo ends it itself.
    LaunchedEffect(isSaving) {
        if (isSaving) {
            delay(1500)
            isSaving = false
        }
    }

    var refreshing by remember { mutableStateOf(false) }
    val refreshState = rememberPullToRefreshState()
    val scope = rememberCoroutineScope()
    PullToRefreshBox(
        isRefreshing = refreshing,
        onRefresh = {
            // Nothing to load here: a wait to show the indicator.
            scope.launch {
                refreshing = true
                delay(1500)
                refreshing = false
            }
        },
        state = refreshState,
        indicator = {
            PullToRefreshDefaults.LoadingIndicator(
                state = refreshState,
                isRefreshing = refreshing,
                modifier = Modifier.align(Alignment.TopCenter),
            )
        },
    ) {
        LazyColumn(
            modifier = Modifier.fillMaxSize(),
            contentPadding = tabListPadding(),
            verticalArrangement = Arrangement.spacedBy(16.dp),
        ) {
            item {
                M3ESearchBar(
                    query = query,
                    onQueryChange = { query = it },
                    placeholder = "Search components...",
                )
            }

            item {
                var place by rememberSaveable { mutableStateOf("") }
                var searching by rememberSaveable { mutableStateOf(false) }
                M3ESearchView(
                    query = place,
                    onQueryChange = { place = it },
                    expanded = searching,
                    onExpandedChange = { searching = it },
                    placeholder = "Search places",
                ) {
                    listOf("Amsterdam", "Berlin", "Bern", "Lisbon", "Paris", "Rome", "Vienna")
                        .filter { it.contains(place, ignoreCase = true) }
                        .forEach {
                            M3ESettingRow(
                                title = it,
                                onClick = {
                                    place = it
                                    searching = false
                                },
                            )
                        }
                }
            }

            item {
                M3EPillSegmentedControl(
                    value = selectedSegment,
                    items = listOf(
                        M3EPillSegmentItem(0, "Forms"),
                        M3EPillSegmentItem(1, "States"),
                        M3EPillSegmentItem(2, "Skeleton"),
                    ),
                    onValueChange = { selectedSegment = it },
                )
            }

            item {
                AnimatedContent(
                    targetState = selectedSegment,
                    transitionSpec = {
                        if (reducedMotion) {
                            fadeIn(tween(0)) togetherWith fadeOut(tween(0))
                        } else {
                            val easeOut = CubicBezierEasing(0.33f, 1f, 0.68f, 1f)
                            val easeIn = CubicBezierEasing(0.32f, 0f, 0.67f, 0f)
                            (fadeIn(tween(190, easing = easeOut)) +
                                slideInVertically(tween(190, easing = easeOut)) { (it * 0.018f).toInt() }) togetherWith
                                fadeOut(tween(190, easing = easeIn))
                        }
                    },
                    label = "kitSubTab",
                ) { tab ->
                    when (tab) {
                        0 -> Column(verticalArrangement = Arrangement.spacedBy(14.dp)) {
                            M3EStepSliderCard(
                                title = "Extra Deduction Simulator",
                                subtitle = "Triggers selectionClick() per step",
                                value = sliderVal,
                                onValueChange = { sliderVal = it },
                                valueRange = 0f..10000f,
                                steps = 19,
                                valueFormatter = { "$${it.roundToInt()}" },
                            )
                            Text("Selectable Pill Group", style = typography.cardTitle, color = cs.onSurface)
                            M3ESelectablePillGroup(
                                items = listOf("Q1", "Q2", "Q3", "Q4", "Annual"),
                                selected = selectedChip,
                                labelOf = { it },
                                onSelect = { selectedChip = it },
                            )
                            M3EConfirmButton(
                                label = "Show Loading State",
                                loading = isSaving,
                                onClick = { isSaving = true },
                            )
                            Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                                FilledTonalButton(
                                    onClick = onShowSheet,
                                    shape = CircleShape,
                                    modifier = Modifier.weight(1f),
                                ) {
                                    Text("Bottom Sheet", style = typography.actionLabel)
                                }
                                FilledTonalButton(
                                    onClick = onShowConfirm,
                                    shape = CircleShape,
                                    modifier = Modifier.weight(1f),
                                ) {
                                    Text("Dialog", style = typography.actionLabel)
                                }
                            }
                            Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                                FilledTonalButton(
                                    onClick = onShowOptions,
                                    shape = CircleShape,
                                    modifier = Modifier.weight(1f),
                                ) {
                                    Text("Option Sheet", style = typography.actionLabel)
                                }
                                MenuShowcase(Modifier.weight(1f))
                            }
                            FilledTonalButton(
                                onClick = { onShowSnack("Floating SnackBar clears NavBar!") },
                                shape = CircleShape,
                                modifier = Modifier.fillMaxWidth(),
                            ) {
                                Text("Preview Floating SnackBar", style = typography.actionLabel)
                            }
                            Text("List Items", style = typography.cardTitle, color = cs.onSurface)
                            ListItemsShowcase()
                            Text("Tabs", style = typography.cardTitle, color = cs.onSurface)
                            TabsShowcase()
                            Text("Radio Buttons", style = typography.cardTitle, color = cs.onSurface)
                            RadioButtonsShowcase()
                            Text("Swipe to Dismiss", style = typography.cardTitle, color = cs.onSurface)
                            SwipeShowcase()
                            CentredSliderShowcase()
                            Text("Bottom Sheet That Stays", style = typography.cardTitle, color = cs.onSurface)
                            StayingSheetShowcase()
                        }

                        1 -> Column(verticalArrangement = Arrangement.spacedBy(14.dp)) {
                            M3EEmptyStateCard(
                                title = "No Records Yet",
                                subtitle = "Unified borderless empty state card using surfaceContainer.",
                                actionLabel = "Add First Item",
                                onAction = onShowSheet,
                            )
                            M3EErrorStateCard(
                                title = "Sync Interrupted",
                                message = "Unified error retry card with errorContainer tonal badge.",
                                onRetry = onShowDestructive,
                                retryIcon = Icons.Rounded.Refresh,
                            )
                        }

                        else -> Box(modifier = Modifier.height(420.dp)) {
                            M3EPageSkeleton()
                        }
                    }
                }
            }

            item {
                Text("Standard Nav Bar", style = typography.sectionTitle, color = cs.onSurface)
                Spacer(Modifier.height(10.dp))
                var standardIndex by remember { mutableIntStateOf(0) }
                // In a card here, not at the screen's bottom edge: take the
                // navigation bar inset away so the bar does not pad for it.
                Surface(
                    shape = M3ERadius.cardShape,
                    color = cs.surfaceContainer,
                    modifier = Modifier.consumeWindowInsets(WindowInsets.navigationBars),
                ) {
                    M3ENavBar(
                        currentIndex = standardIndex,
                        destinations = sampleDestinations,
                        onDestinationSelected = { standardIndex = it },
                        variant = M3ENavBarVariant.Standard,
                    )
                }
            }

            item {
                Text("App Loading Screen", style = typography.sectionTitle, color = cs.onSurface)
                Spacer(Modifier.height(10.dp))
                Surface(shape = M3ERadius.cardShape, modifier = Modifier.height(260.dp)) {
                    M3EAppLoadingScreen()
                }
            }
        }
    }
}

@Composable
private fun ThemeShowcaseTab(
    themeMode: M3EThemeMode,
    onThemeModeChange: (M3EThemeMode) -> Unit,
    useDynamicColor: Boolean,
    onDynamicColorChange: (Boolean) -> Unit,
    seedColor: Color,
    onSeedColorChange: (Color) -> Unit,
    hapticsEnabled: Boolean,
    onHapticsChange: (Boolean) -> Unit,
) {
    val cs = MaterialTheme.colorScheme
    val ext = M3EThemeTokens.extendedColors
    val typography = M3EThemeTokens.typography

    LazyColumn(
        modifier = Modifier.fillMaxSize(),
        contentPadding = tabListPadding(),
        verticalArrangement = Arrangement.spacedBy(16.dp),
    ) {
        item {
            Text("Appearance Mode", style = typography.sectionTitle, color = cs.onSurface)
            Spacer(Modifier.height(8.dp))
            M3EPillSegmentedControl(
                value = themeMode,
                items = listOf(
                    M3EPillSegmentItem(M3EThemeMode.System, "System"),
                    M3EPillSegmentItem(M3EThemeMode.Light, "Light"),
                    M3EPillSegmentItem(M3EThemeMode.Dark, "Dark"),
                ),
                onValueChange = onThemeModeChange,
            )
        }

        item {
            M3ESegmentedCardList(itemCount = 2) { index ->
                if (index == 0) {
                    M3EToggleRow(
                        title = "Android 13+ Dynamic Color",
                        subtitle = "Turn off to preview Expressive seed palettes",
                        icon = Icons.Rounded.Palette,
                        checked = useDynamicColor,
                        onCheckedChange = onDynamicColorChange,
                    )
                } else {
                    M3EToggleRow(
                        title = "Haptic Feedback",
                        subtitle = "55ms throttled native micro-ticks",
                        icon = Icons.Rounded.Vibration,
                        checked = hapticsEnabled,
                        onCheckedChange = onHapticsChange,
                    )
                }
            }
        }

        item {
            Text("Expressive Seed Swatches", style = typography.sectionTitle, color = cs.onSurface)
            Spacer(Modifier.height(10.dp))
            Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                SampleSeeds.forEach { (name, color) ->
                    val selected = color == seedColor
                    Column(horizontalAlignment = Alignment.CenterHorizontally) {
                        Box(
                            modifier = Modifier
                                .size(48.dp)
                                .clip(CircleShape)
                                .background(color)
                                .clickable {
                                    onDynamicColorChange(false)
                                    onSeedColorChange(color)
                                },
                            contentAlignment = Alignment.Center,
                        ) {
                            if (selected && !useDynamicColor) {
                                Icon(Icons.Rounded.Check, contentDescription = name, tint = Color.White)
                            }
                        }
                        Spacer(Modifier.height(4.dp))
                        Text(name, style = typography.chipLabel, color = cs.onSurfaceVariant)
                    }
                }
            }
        }

        item {
            Text("Surface & Negative Accent Ladder", style = typography.sectionTitle, color = cs.onSurface)
            Spacer(Modifier.height(8.dp))
            val swatches = listOf(
                "L0 surface" to cs.surface,
                "L1 surfaceContainer" to cs.surfaceContainer,
                "L2 surfaceContainerHigh" to cs.surfaceContainerHigh,
                "L3 surfaceContainerHighest" to cs.surfaceContainerHighest,
                "heroSurface" to ext.heroSurface,
                "negativeAccent" to ext.negativeAccent,
            )
            M3ESegmentedCardList(itemCount = swatches.size) { index ->
                val (label, swatchColor) = swatches[index]
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(horizontal = 16.dp, vertical = 12.dp),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.SpaceBetween,
                ) {
                    Text(label, style = typography.listTitle, color = cs.onSurface)
                    Box(
                        modifier = Modifier
                            .size(width = 56.dp, height = 24.dp)
                            .clip(CircleShape)
                            .background(swatchColor),
                    )
                }
            }
        }

        // The scheme's main roles, each on its own colour with its value, to
        // check a device's dynamic colours against the Flutter example's.
        item {
            Text("Colour Roles", style = typography.sectionTitle, color = cs.onSurface)
            Spacer(Modifier.height(8.dp))
            val roles = listOf(
                Triple("primary", cs.primary, cs.onPrimary),
                Triple("primaryContainer", cs.primaryContainer, cs.onPrimaryContainer),
                Triple("primaryFixed", cs.primaryFixed, cs.onPrimaryFixed),
                Triple("secondary", cs.secondary, cs.onSecondary),
                Triple("secondaryContainer", cs.secondaryContainer, cs.onSecondaryContainer),
                Triple("tertiary", cs.tertiary, cs.onTertiary),
                Triple("tertiaryContainer", cs.tertiaryContainer, cs.onTertiaryContainer),
                Triple("error", cs.error, cs.onError),
                Triple("surface", cs.surface, cs.onSurface),
                Triple("surfaceContainer", cs.surfaceContainer, cs.onSurface),
                Triple("surfaceContainerHighest", cs.surfaceContainerHighest, cs.onSurface),
                Triple("inverseSurface", cs.inverseSurface, cs.inverseOnSurface),
            )
            M3ESegmentedCardList(itemCount = roles.size) { index ->
                val (name, background, foreground) = roles[index]
                val hex = (background.toArgb() and 0xFFFFFF).toString(16).padStart(6, '0').uppercase()
                Text(
                    "$name  #$hex",
                    style = typography.listTitle,
                    color = foreground,
                    modifier = Modifier
                        .fillMaxWidth()
                        .background(background)
                        .padding(horizontal = 16.dp, vertical = 12.dp),
                )
            }
        }
    }
}

/** Material's segmented list items, one of which is selected. */
@Composable
private fun ListItemsShowcase() {
    val accounts = listOf("Checking", "Savings", "Cash")
    var selected by remember { mutableIntStateOf(0) }
    Column(verticalArrangement = Arrangement.spacedBy(ListItemDefaults.SegmentedGap)) {
        accounts.forEachIndexed { index, account ->
            SegmentedListItem(
                selected = selected == index,
                onClick = { selected = index },
                shapes = ListItemDefaults.segmentedShapes(index, accounts.size),
                // The default fill is `surface`, as this page is.
                colors = ListItemDefaults.segmentedColors(
                    containerColor = MaterialTheme.colorScheme.surfaceContainer,
                ),
                leadingContent = { Icon(Icons.Rounded.Savings, contentDescription = null) },
                supportingContent = { Text("Account ${index + 1}") },
            ) {
                Text(account)
            }
        }
    }
}

/** Material's Expressive menu, in groups. */
@Composable
private fun MenuShowcase(modifier: Modifier = Modifier) {
    var open by remember { mutableStateOf(false) }
    var sort by remember { mutableStateOf("Date") }
    var totals by remember { mutableStateOf(true) }
    val check: @Composable () -> Unit = {
        Icon(Icons.Rounded.Check, contentDescription = null, Modifier.size(MenuDefaults.LeadingIconSize))
    }
    Box(modifier) {
        FilledTonalButton(
            onClick = { open = true },
            shape = CircleShape,
            modifier = Modifier.fillMaxWidth(),
        ) {
            Text("Menu", style = M3EThemeTokens.typography.actionLabel)
        }
        DropdownMenuPopup(expanded = open, onDismissRequest = { open = false }) {
            DropdownMenuGroup(shapes = MenuDefaults.groupShape(0, 2)) {
                MenuDefaults.DropdownMenuGroupLabel { Text("Sort by") }
                val orders = listOf("Date", "Amount", "Category")
                orders.forEachIndexed { index, order ->
                    SelectableDropdownMenuItem(
                        selected = sort == order,
                        onClick = {
                            sort = order
                            open = false
                        },
                        text = { Text(order) },
                        shapes = MenuDefaults.itemShape(index, orders.size),
                        selectedLeadingIcon = check,
                    )
                }
            }
            Spacer(Modifier.height(MenuDefaults.GroupSpacing))
            DropdownMenuGroup(shapes = MenuDefaults.groupShape(1, 2)) {
                CheckableDropdownMenuItem(
                    checked = totals,
                    onCheckedChange = { totals = it },
                    text = { Text("Show totals") },
                    shapes = MenuDefaults.itemShape(0, 1),
                    checkedLeadingIcon = check,
                )
            }
        }
    }
}

/** Material's primary tabs. */
@Composable
private fun TabsShowcase() {
    var selected by remember { mutableIntStateOf(0) }
    PrimaryTabRow(selectedTabIndex = selected) {
        listOf("Expenses", "Income", "Transfers").forEachIndexed { index, tab ->
            Tab(selected = selected == index, onClick = { selected = index }, text = { Text(tab) })
        }
    }
}

/** Material's radio buttons. */
@Composable
private fun RadioButtonsShowcase() {
    var period by remember { mutableStateOf("Monthly") }
    Row(Modifier.selectableGroup()) {
        listOf("Weekly", "Monthly", "Yearly").forEach { item ->
            Row(
                Modifier
                    .weight(1f)
                    .height(48.dp)
                    .selectable(selected = period == item, role = Role.RadioButton) { period = item }
                    .padding(horizontal = 12.dp),
                horizontalArrangement = Arrangement.spacedBy(12.dp),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                RadioButton(selected = period == item, onClick = null)
                Text(item)
            }
        }
    }
}

/** Material's bottom sheet scaffold, in a box in place of a page. */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun StayingSheetShowcase() {
    BottomSheetScaffold(
        sheetContent = {
            LazyColumn {
                items(12) { ListItem(Modifier.fillMaxWidth()) { Text("Track ${it + 1}") } }
            }
        },
        modifier = Modifier.height(320.dp).clipToBounds(),
        sheetPeekHeight = 104.dp,
        containerColor = MaterialTheme.colorScheme.surfaceContainerHigh,
    ) { padding ->
        Box(Modifier.fillMaxSize().padding(padding), contentAlignment = Alignment.Center) {
            Text("Drag the sheet up")
        }
    }
}

/** Swiped to either side, and brought back, as nothing is deleted here. */
@Composable
private fun SwipeShowcase() {
    val cs = MaterialTheme.colorScheme
    val state = rememberSwipeToDismissBoxState()
    val scope = rememberCoroutineScope()
    SwipeToDismissBox(
        state = state,
        onDismiss = { scope.launch { state.reset() } },
        backgroundContent = {
            if (state.dismissDirection != SwipeToDismissBoxValue.Settled) {
                Box(
                    Modifier
                        .fillMaxSize()
                        .background(
                            if (state.targetValue == SwipeToDismissBoxValue.Settled) {
                                cs.surfaceContainerHighest
                            } else {
                                cs.tertiaryContainer
                            },
                        )
                        .padding(horizontal = 24.dp),
                    contentAlignment = if (state.dismissDirection == SwipeToDismissBoxValue.StartToEnd) {
                        Alignment.CenterStart
                    } else {
                        Alignment.CenterEnd
                    },
                ) {
                    Icon(Icons.Rounded.Archive, contentDescription = null)
                }
            }
        },
    ) {
        ListItem(
            Modifier.fillMaxWidth(),
            leadingContent = { Icon(Icons.Rounded.Swipe, contentDescription = null) },
        ) {
            Text("Swipe me")
        }
    }
}

/** A slider with its bar from the middle, and a rich tooltip about it. */
@OptIn(ExperimentalMaterial3Api::class, ExperimentalMaterial3ExpressiveApi::class)
@Composable
private fun CentredSliderShowcase() {
    val balance = remember { SliderState(value = 0f, trackRange = -1f..1f) }
    val tooltip = rememberTooltipState(isPersistent = true)
    val scope = rememberCoroutineScope()
    Column {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Text(
                "Centred Slider",
                style = M3EThemeTokens.typography.cardTitle,
                color = MaterialTheme.colorScheme.onSurface,
                modifier = Modifier.weight(1f),
            )
            TooltipBox(
                positionProvider = TooltipDefaults.rememberTooltipPositionProvider(TooltipAnchorPosition.Above),
                tooltip = {
                    RichTooltip(
                        title = { Text("Centred slider") },
                        caretShape = TooltipDefaults.caretShape(),
                    ) {
                        Text("For a value that goes both ways from a neutral one.")
                    }
                },
                state = tooltip,
            ) {
                IconButton(onClick = { scope.launch { tooltip.show() } }) {
                    Icon(Icons.Rounded.Info, contentDescription = "About the slider")
                }
            }
        }
        Slider(
            state = balance,
            onValueChange = { balance.value = it },
            track = { SliderDefaults.CenteredTrack(it) },
        )
    }
}
