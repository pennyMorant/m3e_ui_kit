package com.m3e.uikit.docs

import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.snap
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.selection.selectableGroup
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.BarChart
import androidx.compose.material.icons.outlined.Home
import androidx.compose.material.icons.outlined.Settings
import androidx.compose.material.icons.rounded.Add
import androidx.compose.material.icons.rounded.BarChart
import androidx.compose.material.icons.rounded.CheckCircle
import androidx.compose.material.icons.rounded.Delete
import androidx.compose.material.icons.rounded.Eco
import androidx.compose.material.icons.rounded.Edit
import androidx.compose.material.icons.rounded.Home
import androidx.compose.material.icons.rounded.Notifications
import androidx.compose.material.icons.rounded.Payments
import androidx.compose.material.icons.rounded.Restaurant
import androidx.compose.material.icons.rounded.Savings
import androidx.compose.material.icons.rounded.Settings
import androidx.compose.material.icons.rounded.ShoppingCart
import androidx.compose.material.icons.rounded.Star
import androidx.compose.material.icons.rounded.Visibility
import androidx.compose.material.icons.rounded.VisibilityOff
import androidx.compose.material.icons.rounded.Wallet
import androidx.compose.material3.Button
import androidx.compose.material3.Card
import androidx.compose.material3.ColorScheme
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.ExperimentalMaterial3ExpressiveApi
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.ListItemDefaults
import androidx.compose.material3.MaterialShapes
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.MotionScheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.SegmentedListItem
import androidx.compose.material3.SnackbarDuration
import androidx.compose.material3.SnackbarHostState
import androidx.compose.material3.SnackbarResult
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.carousel.HorizontalMultiBrowseCarousel
import androidx.compose.material3.carousel.rememberCarouselState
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
import androidx.compose.ui.autofill.ContentType
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.scale
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.input.PasswordVisualTransformation
import androidx.compose.ui.text.input.VisualTransformation
import androidx.compose.ui.unit.dp
import com.m3e.uikit.color.M3ESchemeVariant
import com.m3e.uikit.color.seedColorScheme
import com.m3e.uikit.components.M3EAddFab
import com.m3e.uikit.components.M3EAmountField
import com.m3e.uikit.components.M3EBottomSheet
import com.m3e.uikit.components.M3EConfirmButton
import com.m3e.uikit.components.M3EConfirmDialog
import com.m3e.uikit.components.M3EEmptyStateCard
import com.m3e.uikit.components.M3EErrorStateCard
import com.m3e.uikit.components.M3EExpandablePillTile
import com.m3e.uikit.components.M3EFloatingSnackBar
import com.m3e.uikit.components.M3EFormCard
import com.m3e.uikit.components.M3EInlineErrorCard
import com.m3e.uikit.components.M3EInputField
import com.m3e.uikit.components.M3EOptionSheet
import com.m3e.uikit.components.M3EPillSegmentItem
import com.m3e.uikit.components.M3EPillSegmentedControl
import com.m3e.uikit.components.M3ESearchBar
import com.m3e.uikit.components.M3ESearchView
import com.m3e.uikit.components.M3ESegmentedCardList
import com.m3e.uikit.components.M3ESelectablePillChip
import com.m3e.uikit.components.M3ESelectablePillGroup
import com.m3e.uikit.components.M3ESelectablePillStyle
import com.m3e.uikit.components.M3ESettingRow
import com.m3e.uikit.components.M3ESnackBarHost
import com.m3e.uikit.components.M3EStepSliderCard
import com.m3e.uikit.components.M3EToggleRow
import com.m3e.uikit.components.showM3ESnackBar
import com.m3e.uikit.platform.M3EHapticsConfig
import com.m3e.uikit.platform.rememberM3EHaptics
import com.m3e.uikit.platform.rememberReducedMotionEnabled
import com.m3e.uikit.primitives.M3EAnimatedRingProgress
import com.m3e.uikit.primitives.M3EAppLoadingScreen
import com.m3e.uikit.primitives.M3EBarDatum
import com.m3e.uikit.primitives.M3ECapsuleBarChart
import com.m3e.uikit.primitives.M3ECurrencyText
import com.m3e.uikit.primitives.M3EExpressiveBadge
import com.m3e.uikit.primitives.M3EExpressiveShapes
import com.m3e.uikit.primitives.M3EGappedLinearProgress
import com.m3e.uikit.primitives.M3EIconBadge
import com.m3e.uikit.primitives.M3EPageSkeleton
import com.m3e.uikit.primitives.M3EPressableCard
import com.m3e.uikit.primitives.M3EPulseBox
import com.m3e.uikit.primitives.M3EScallopedBadge
import com.m3e.uikit.primitives.M3EStaggeredEntrance
import com.m3e.uikit.primitives.M3EStatBentoCard
import com.m3e.uikit.primitives.M3ETicketNotchBorder
import com.m3e.uikit.shell.LocalM3ETabActive
import com.m3e.uikit.shell.M3EExpandableFab
import com.m3e.uikit.shell.M3EFabAction
import com.m3e.uikit.shell.M3ENavBar
import com.m3e.uikit.shell.M3ENavBarVariant
import com.m3e.uikit.shell.M3ENavDestination
import com.m3e.uikit.shell.M3ESecondaryAppBar
import com.m3e.uikit.shell.M3EShellAppBar
import com.m3e.uikit.shell.M3EShellNavBarStyle
import com.m3e.uikit.shell.M3ESpringSlideTabStack
import com.m3e.uikit.theme.M3EBaseTypography
import com.m3e.uikit.theme.M3EMetricTone
import com.m3e.uikit.theme.M3ERadius
import com.m3e.uikit.theme.M3ETheme
import com.m3e.uikit.theme.M3EThemeMode
import com.m3e.uikit.theme.M3EThemeTokens
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch

// The examples in docs/*.md, each between its [START name] and [END name]
// (tools/check_docs.py keeps the guide word for word in step with them).
// DocSnippetsUiTest renders every one.

// ---------------------------------------------------------------- theming

// [START theme_app]
@Composable
fun MyApp() {
    M3ETheme {
        Scaffold(topBar = { M3EShellAppBar(title = "Overview") }) { padding ->
            Text("Hello", Modifier.padding(padding))
        }
    }
}
// [END theme_app]

@Composable
fun ThemeOptionsSnippet() {
    // [START theme_options]
    M3ETheme(
        themeMode = M3EThemeMode.Dark, // Light, Dark, or System (the default)
        useDynamicColor = false, // true (the default): the system's dynamic colours on Android
        seedColor = Color(0xFF6750A4), // the scheme is generated from this when not dynamic
        schemeVariant = M3ESchemeVariant.TonalSpot, // Expressive is the default
    ) {
        Text("Themed")
    }
    // [END theme_options]
}

@Composable
fun KitTypeScaleSnippet() {
    // [START kit_type_scale]
    // Material's components in the kit's scale too, as the kit's own are.
    M3ETheme(typography = M3EBaseTypography) {
        Text("Themed", style = MaterialTheme.typography.bodyLarge)
    }
    // [END kit_type_scale]
}

fun seedSchemeSnippet(): ColorScheme {
    // [START seed_scheme]
    val scheme = seedColorScheme(seedColor = Color(0xFF6750A4), isDark = false)
    // [END seed_scheme]
    return scheme
}

@Composable
fun ExtendedColorsSnippet() {
    // [START extended_colors]
    val colors = M3EThemeTokens.extendedColors
    Surface(
        color = colors.heroSurface,
        contentColor = colors.onHeroSurface,
        shape = M3ERadius.cardShape,
    ) {
        Text("This month", Modifier.padding(16.dp))
    }
    // [END extended_colors]
}

@Composable
fun TypographySnippet() {
    // [START typography]
    val type = M3EThemeTokens.typography
    Column {
        Text("Overview", style = type.pageTitle)
        Text("Groceries", style = type.listTitle)
        Text("12 entries", style = type.supporting)
        Text("Material's own styles work too", style = MaterialTheme.typography.bodyMedium)
    }
    // [END typography]
}

@Composable
fun RadiusSnippet() {
    // [START radius]
    Card(shape = M3ERadius.cardShape) {
        Box(
            Modifier
                .padding(16.dp)
                .size(40.dp)
                .clip(M3ERadius.controlShape)
                .background(MaterialTheme.colorScheme.primaryContainer),
        )
    }
    // [END radius]
}

@Composable
fun MotionSchemeSnippet() {
    // [START motion_scheme]
    // Calmer motion: Material's standard springs instead of the expressive ones.
    M3ETheme(motionScheme = MotionScheme.standard()) {
        Text("Themed")
    }
    // [END motion_scheme]
}

@Composable
fun ReducedMotionSnippet(selected: Boolean) {
    // [START reduced_motion]
    val reduceMotion = rememberReducedMotionEnabled()
    val scale by animateFloatAsState(
        targetValue = if (selected) 1.1f else 1f,
        animationSpec = if (reduceMotion) snap() else MaterialTheme.motionScheme.fastSpatialSpec(),
    )
    Icon(Icons.Rounded.Star, contentDescription = null, modifier = Modifier.scale(scale))
    // [END reduced_motion]
}

@Composable
fun HapticsSnippet(save: () -> Unit) {
    // [START haptics]
    val haptics = rememberM3EHaptics()
    Button(onClick = {
        haptics.lightImpact()
        save()
    }) {
        Text("Save")
    }
    // [END haptics]
}

fun hapticsSettingSnippet(hapticsOn: Boolean) {
    // [START haptics_setting]
    M3EHapticsConfig.enabled = hapticsOn // false silences every haptic the kit plays
    // [END haptics_setting]
}

// --------------------------------------------------------------- controls

@Composable
fun ConfirmButtonSnippet() {
    // [START confirm_button]
    var saving by remember { mutableStateOf(false) }
    M3EConfirmButton(
        label = "Save",
        onClick = { saving = true }, // start the work; set saving back to false when it ends
        loading = saving,
    )
    // [END confirm_button]
}

@Composable
fun PillSegmentedControlSnippet() {
    // [START pill_segmented_control]
    var period by remember { mutableStateOf("Month") }
    M3EPillSegmentedControl(
        value = period,
        items = listOf(
            M3EPillSegmentItem(value = "Week", label = "Week"),
            M3EPillSegmentItem(value = "Month", label = "Month"),
            M3EPillSegmentItem(value = "Year", label = "Year"),
        ),
        onValueChange = { period = it },
    )
    // [END pill_segmented_control]
}

@Composable
fun SelectablePillGroupSnippet() {
    // [START selectable_pill_group]
    val categories = listOf("Food", "Transport", "Rent", "Fun")
    var category by remember { mutableStateOf(categories.first()) }
    M3ESelectablePillGroup(
        items = categories,
        selected = category,
        labelOf = { it },
        onSelect = { category = it },
    )
    // [END selectable_pill_group]
}

@Composable
fun SelectablePillChipSnippet() {
    // [START selectable_pill_chip]
    val periods = listOf("Week", "Month", "Year")
    var period by remember { mutableStateOf("Month") }
    Row(Modifier.selectableGroup(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
        for (option in periods) {
            M3ESelectablePillChip(
                selected = period == option,
                onSelect = { period = option },
                label = option,
                style = M3ESelectablePillStyle.FilledSelectedOutlineRest,
            )
        }
    }
    // [END selectable_pill_chip]
}

@Composable
fun ExpandablePillTileSnippet() {
    // [START expandable_pill_tile]
    var currency by rememberSaveable { mutableStateOf("USD") }
    M3EExpandablePillTile(
        icon = Icons.Rounded.Payments,
        title = "Currency",
        items = listOf("USD", "EUR", "JPY"),
        selected = currency,
        labelOf = { it },
        selectedBadgeLabel = currency,
        onSelect = { currency = it },
    )
    // [END expandable_pill_tile]
}

@Composable
fun SegmentedCardListSnippet(openCurrencyPicker: () -> Unit) {
    // [START segmented_card_list]
    var reminders by remember { mutableStateOf(true) }
    M3ESegmentedCardList(itemCount = 2) { index ->
        when (index) {
            0 -> M3ESettingRow(
                title = "Currency",
                onClick = openCurrencyPicker,
                icon = Icons.Rounded.Payments,
                trailingText = "USD",
            )
            else -> M3EToggleRow(
                title = "Daily reminder",
                checked = reminders,
                onCheckedChange = { reminders = it },
                icon = Icons.Rounded.Notifications,
            )
        }
    }
    // [END segmented_card_list]
}

@Composable
fun StepSliderCardSnippet() {
    // [START step_slider_card]
    var budget by remember { mutableFloatStateOf(500f) }
    M3EStepSliderCard(
        title = "Monthly budget",
        value = budget,
        onValueChange = { budget = it },
        valueRange = 0f..1000f,
        steps = 9, // 9 stops between the ends: 0, 100, 200 … 1000
        valueFormatter = { "$" + it.toInt() },
    )
    // [END step_slider_card]
}

@Composable
fun FormSnippet() {
    // [START form]
    var amount by remember { mutableStateOf("") }
    var note by remember { mutableStateOf("") }
    M3EFormCard(title = "New expense") {
        M3EAmountField(
            value = amount,
            onValueChange = { amount = it },
            label = "Amount",
            currencySymbol = "€",
        )
        Spacer(Modifier.height(12.dp))
        M3EInputField(
            value = note,
            onValueChange = { note = it },
            label = "Note",
            placeholder = "What was it for?",
        )
    }
    // [END form]
}

@Composable
fun PasswordSnippet(signIn: (String) -> Unit) {
    // [START password]
    var password by remember { mutableStateOf("") }
    var shown by remember { mutableStateOf(false) }
    M3EInputField(
        value = password,
        onValueChange = { password = it },
        label = "Password",
        visualTransformation = if (shown) VisualTransformation.None else PasswordVisualTransformation(),
        keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Password, imeAction = ImeAction.Go),
        keyboardActions = KeyboardActions(onGo = { signIn(password) }),
        contentType = ContentType.Password,
        trailingIcon = {
            IconButton(onClick = { shown = !shown }) {
                Icon(
                    if (shown) Icons.Rounded.VisibilityOff else Icons.Rounded.Visibility,
                    contentDescription = if (shown) "Hide password" else "Show password",
                )
            }
        },
    )
    // [END password]
}

@Composable
fun SearchBarSnippet() {
    // [START search_bar]
    var query by remember { mutableStateOf("") }
    M3ESearchBar(
        query = query,
        onQueryChange = { query = it },
        placeholder = "Search entries",
    )
    // [END search_bar]
}

@Composable
fun SearchViewSnippet(places: List<String> = listOf("Berlin", "Bern", "Vienna")) {
    // [START search_view]
    var query by remember { mutableStateOf("") }
    var searching by remember { mutableStateOf(false) }
    M3ESearchView(
        query = query,
        onQueryChange = { query = it },
        expanded = searching,
        onExpandedChange = { searching = it },
        placeholder = "Search places",
    ) {
        LazyColumn {
            items(places.filter { it.contains(query, ignoreCase = true) }) { place ->
                Text(
                    text = place,
                    modifier = Modifier
                        .fillMaxWidth()
                        .clickable {
                            query = place
                            searching = false
                        }
                        .padding(16.dp),
                )
            }
        }
    }
    // [END search_view]
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun CarouselSnippet(albums: List<String> = listOf("Coast", "Forest", "Desert")) {
    // [START carousel]
    HorizontalMultiBrowseCarousel(
        state = rememberCarouselState { albums.size },
        preferredItemWidth = 186.dp,
        itemSpacing = 8.dp,
        modifier = Modifier.height(200.dp),
    ) { index ->
        Box(
            Modifier
                .fillMaxSize()
                .maskClip(MaterialTheme.shapes.extraLarge)
                .background(MaterialTheme.colorScheme.secondaryContainer),
        ) {
            Text(albums[index], Modifier.align(Alignment.BottomStart).padding(16.dp))
        }
    }
    // [END carousel]
}

// ------------------------------------------------------------- navigation

@Composable
fun NavBarSnippet() {
    // [START nav_bar]
    val destinations = listOf(
        M3ENavDestination("Home", Icons.Outlined.Home, selectedIcon = Icons.Rounded.Home),
        M3ENavDestination("Stats", Icons.Outlined.BarChart, selectedIcon = Icons.Rounded.BarChart),
        M3ENavDestination("Settings", Icons.Outlined.Settings, selectedIcon = Icons.Rounded.Settings),
    )
    var tab by rememberSaveable { mutableIntStateOf(0) }
    Box(Modifier.fillMaxSize()) {
        M3ESpringSlideTabStack(currentIndex = tab, tabCount = destinations.size) { index ->
            Text(destinations[index].label, Modifier.padding(24.dp))
        }
        M3ENavBar(
            currentIndex = tab,
            destinations = destinations,
            onDestinationSelected = { tab = it },
            modifier = Modifier
                .align(Alignment.BottomCenter)
                .navigationBarsPadding()
                .padding(16.dp),
        )
    }
    // [END nav_bar]
}

@Composable
fun StandardNavBarSnippet(destinations: List<M3ENavDestination>) {
    // [START nav_bar_standard]
    var tab by rememberSaveable { mutableIntStateOf(0) }
    Scaffold(
        bottomBar = {
            M3ENavBar(
                currentIndex = tab,
                destinations = destinations,
                onDestinationSelected = { tab = it },
                variant = M3ENavBarVariant.Standard,
            )
        },
    ) { padding ->
        Text(destinations[tab].label, Modifier.padding(padding))
    }
    // [END nav_bar_standard]
}

@Composable
fun NavBarStyleSnippet(destinations: List<M3ENavDestination>) {
    // [START nav_bar_style]
    var tab by rememberSaveable { mutableIntStateOf(0) }
    M3ENavBar(
        currentIndex = tab,
        destinations = destinations,
        onDestinationSelected = { tab = it },
        floatingStyle = M3EShellNavBarStyle(
            containerColor = MaterialTheme.colorScheme.surfaceContainerHigh,
            showSelectedLabel = false, // icons only; each keeps its name for screen readers
            enableDrag = false, // taps only
        ),
    )
    // [END nav_bar_style]
}

@Composable
fun TabActiveSnippet(refreshClock: () -> Unit) {
    // [START tab_active]
    val active = LocalM3ETabActive.current // false while this tab is hidden
    LaunchedEffect(active) {
        while (active) {
            refreshClock()
            delay(1_000)
        }
    }
    // [END tab_active]
}

@Composable
fun ExpandableFabSnippet(addExpense: () -> Unit, addIncome: () -> Unit) {
    // [START expandable_fab]
    var fabOpen by remember { mutableStateOf(false) }
    Box(Modifier.fillMaxSize()) {
        M3EExpandableFab(
            expanded = fabOpen,
            onToggle = { fabOpen = !fabOpen },
            actions = listOf(
                M3EFabAction("Expense", Icons.Rounded.ShoppingCart) {
                    fabOpen = false
                    addExpense()
                },
                M3EFabAction("Income", Icons.Rounded.Savings) {
                    fabOpen = false
                    addIncome()
                },
            ),
            modifier = Modifier
                .align(Alignment.BottomEnd)
                .navigationBarsPadding(), // it keeps Material's FAB margins itself
        )
    }
    // [END expandable_fab]
}

@Composable
fun AddFabSnippet(addEntry: () -> Unit) {
    // [START add_fab]
    Scaffold(
        floatingActionButton = { M3EAddFab(onClick = addEntry, tooltip = "Add entry") },
    ) { padding ->
        Text("Entries", Modifier.padding(padding))
    }
    // [END add_fab]
}

@Composable
fun AppBarsSnippet(onBack: () -> Unit, onEdit: () -> Unit) {
    // [START app_bars]
    Scaffold(
        topBar = {
            M3ESecondaryAppBar(
                title = "Groceries",
                onBackClick = onBack,
                actions = {
                    IconButton(onClick = onEdit) {
                        Icon(Icons.Rounded.Edit, contentDescription = "Edit")
                    }
                },
            )
        },
    ) { padding ->
        Text("12 entries", Modifier.padding(padding))
    }
    // [END app_bars]
}

// ------------------------------------------------------ dialogs and states

@Composable
fun ConfirmDialogSnippet(delete: () -> Unit) {
    // [START confirm_dialog]
    var asking by remember { mutableStateOf(false) }
    TextButton(onClick = { asking = true }) { Text("Delete entry") }
    if (asking) {
        M3EConfirmDialog(
            title = "Delete this entry?",
            message = "It cannot be restored.",
            confirmLabel = "Delete",
            onConfirm = {
                asking = false
                delete()
            },
            onDismiss = { asking = false },
            icon = Icons.Rounded.Delete,
            isDestructive = true,
        )
    }
    // [END confirm_dialog]
}

@Composable
fun BottomSheetSnippet() {
    // [START bottom_sheet]
    var sorting by remember { mutableStateOf(false) }
    TextButton(onClick = { sorting = true }) { Text("Sort") }
    if (sorting) {
        M3EBottomSheet(
            title = "Sort by",
            onDismissRequest = { sorting = false },
        ) {
            M3ESettingRow(title = "Date", onClick = { sorting = false }, showChevron = false)
            M3ESettingRow(title = "Amount", onClick = { sorting = false }, showChevron = false)
        }
    }
    // [END bottom_sheet]
}

@Composable
fun OptionSheetSnippet() {
    // [START option_sheet]
    var order by remember { mutableStateOf("Date") }
    var choosing by remember { mutableStateOf(false) }
    TextButton(onClick = { choosing = true }) { Text("Sort by $order") }
    if (choosing) {
        M3EOptionSheet(
            title = "Sort by",
            items = listOf("Date", "Amount", "Category"),
            selected = order,
            labelOf = { it },
            onSelect = { order = it },
            onDismissRequest = { choosing = false }, // also after a choice
        )
    }
    // [END option_sheet]
}

@Composable
fun ListItemSnippet() {
    // [START list_item]
    val accounts = listOf("Checking", "Savings", "Cash")
    var account by remember { mutableStateOf(accounts.first()) }
    Column(
        modifier = Modifier.selectableGroup(),
        verticalArrangement = Arrangement.spacedBy(ListItemDefaults.SegmentedGap),
    ) {
        accounts.forEachIndexed { index, name ->
            SegmentedListItem(
                selected = account == name,
                onClick = { account = name },
                shapes = ListItemDefaults.segmentedShapes(index, accounts.size),
                leadingContent = { Icon(Icons.Rounded.Star, contentDescription = null) },
                supportingContent = { Text("Account ${index + 1}") },
            ) {
                Text(name)
            }
        }
    }
    // [END list_item]
}

@Composable
fun SnackBarHostSnippet(restore: () -> Unit) {
    // [START snack_bar_host]
    val snackBars = remember { SnackbarHostState() }
    val scope = rememberCoroutineScope()
    Box(Modifier.fillMaxSize()) {
        TextButton(
            onClick = {
                scope.launch {
                    val result = snackBars.showM3ESnackBar(
                        message = "Entry deleted",
                        icon = Icons.Rounded.CheckCircle,
                        actionLabel = "Undo",
                        duration = SnackbarDuration.Long,
                    )
                    if (result == SnackbarResult.ActionPerformed) restore()
                }
            },
        ) {
            Text("Delete")
        }
        M3ESnackBarHost(snackBars, Modifier.align(Alignment.BottomCenter))
    }
    // [END snack_bar_host]
}

@Composable
fun FloatingSnackBarSnippet(undo: () -> Unit) {
    // [START floating_snack_bar]
    var saved by remember { mutableStateOf(true) }
    Box(Modifier.fillMaxSize()) {
        if (saved) {
            M3EFloatingSnackBar(
                message = "Entry saved",
                modifier = Modifier.align(Alignment.BottomCenter),
                icon = Icons.Rounded.CheckCircle,
                actionLabel = "Undo",
                onAction = {
                    saved = false
                    undo()
                },
                onDismiss = { saved = false },
            )
        }
    }
    // [END floating_snack_bar]
}

@Composable
fun EmptyStateSnippet(addEntry: () -> Unit) {
    // [START empty_state]
    M3EEmptyStateCard(
        title = "No entries yet",
        subtitle = "Add your first expense to see it here.",
        actionLabel = "Add expense",
        onAction = addEntry,
    )
    // [END empty_state]
}

@Composable
fun ErrorStateSnippet(reload: () -> Unit) {
    // [START error_state]
    M3EErrorStateCard(
        title = "Couldn't load your entries",
        message = "Check your connection and try again.",
        onRetry = reload,
    )
    // [END error_state]
}

@Composable
fun InlineErrorSnippet(reload: () -> Unit) {
    // [START inline_error_card]
    // One section of a page that did load:
    M3EInlineErrorCard(
        message = "Couldn't load this week's chart.",
        onRetry = reload,
        retryLabel = "Try again",
    )
    // [END inline_error_card]
}

// ----------------------------------------------------------- data display

@Composable
fun CurrencyTextSnippet() {
    // [START currency_text]
    M3ECurrencyText(
        formatted = "$1,234.56", // the app formats; the kit draws it
        style = M3EThemeTokens.typography.heroMetric,
        color = MaterialTheme.colorScheme.onSurface,
    )
    // [END currency_text]
}

@Composable
fun ProgressSnippet() {
    // [START progress]
    M3EGappedLinearProgress(progress = 0.62f, modifier = Modifier.fillMaxWidth())
    M3EAnimatedRingProgress(progress = 0.62f) {
        Text("62%", style = M3EThemeTokens.typography.featuredMetric)
    }
    // [END progress]
}

@Composable
fun StatBentoSnippet(openSpending: () -> Unit) {
    // [START stat_bento]
    Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
        M3EStatBentoCard(
            label = "Spent",
            value = "$820",
            icon = Icons.Rounded.ShoppingCart,
            modifier = Modifier.weight(1f),
            trendLabel = "+12%",
            isNegativeTrend = true,
            onClick = openSpending,
        )
        M3EStatBentoCard(
            label = "Saved",
            value = "$310",
            icon = Icons.Rounded.Savings,
            modifier = Modifier.weight(1f),
            tone = M3EMetricTone.Positive,
        )
    }
    // [END stat_bento]
}

@Composable
fun CapsuleBarChartSnippet() {
    // [START capsule_bar_chart]
    val week = listOf(
        M3EBarDatum(label = "Mon", value = 32f, formattedValue = "$32"),
        M3EBarDatum(label = "Tue", value = 18f, formattedValue = "$18"),
        M3EBarDatum(label = "Wed", value = 45f, formattedValue = "$45"),
    )
    var day by remember { mutableIntStateOf(week.lastIndex) }
    M3ECapsuleBarChart(data = week, selectedIndex = day, onSelectIndex = { day = it })
    // [END capsule_bar_chart]
}

@Composable
fun PressableCardSnippet(openBudget: () -> Unit) {
    // [START pressable_card]
    M3EPressableCard(onClick = openBudget, contentPadding = PaddingValues(16.dp)) {
        Column {
            Text("Budget", style = M3EThemeTokens.typography.cardTitle)
            Text("$180 left", style = M3EThemeTokens.typography.supporting)
        }
    }
    // [END pressable_card]
}

// [START badges]
@OptIn(ExperimentalMaterial3ExpressiveApi::class) // MaterialShapes is experimental
@Composable
fun CategoryBadges() {
    Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
        M3EIconBadge(icon = Icons.Rounded.Restaurant)
        M3EScallopedBadge(icon = Icons.Rounded.Star)
        M3EScallopedBadge(icon = Icons.Rounded.Add, shape = MaterialShapes.Sunny)
    }
}
// [END badges]

@Composable
fun ExpressiveShapesSnippet() {
    // [START expressive_shapes]
    Row {
        M3EExpressiveBadge(shape = M3EExpressiveShapes.clover, size = 56.dp) {
            Icon(Icons.Rounded.Eco, contentDescription = null) // tinted onPrimaryContainer
        }
        Surface(shape = M3ETicketNotchBorder(), color = MaterialTheme.colorScheme.tertiaryContainer) {
            Text("Ticket", Modifier.padding(horizontal = 20.dp, vertical = 12.dp))
        }
    }
    // [END expressive_shapes]
}

// ------------------------------------------------------ loading and motion

@Composable
fun LoadingSnippet(loading: Boolean) {
    // [START loading]
    if (loading) {
        M3EPageSkeleton() // a whole page's placeholder
    } else {
        Text("Loaded")
    }
    M3EPulseBox(height = 72.dp, modifier = Modifier.fillMaxWidth()) // one placeholder block
    // [END loading]
}

@Composable
fun AppLoadingSnippet() {
    // [START app_loading]
    M3EAppLoadingScreen(icon = Icons.Rounded.Wallet)
    // [END app_loading]
}

@Composable
fun StaggeredEntranceSnippet() {
    // [START staggered_entrance]
    val entries = listOf("Coffee", "Bus", "Lunch")
    Column {
        entries.forEachIndexed { index, entry ->
            M3EStaggeredEntrance(index = index) {
                Text(entry, Modifier.padding(12.dp))
            }
        }
    }
    // [END staggered_entrance]
}
