package com.m3e.uikit.sample

import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.EnterTransition
import androidx.compose.animation.ExitTransition
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.slideInHorizontally
import androidx.compose.animation.slideOutHorizontally
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.background
import androidx.compose.foundation.gestures.Orientation
import androidx.compose.foundation.gestures.draggable
import androidx.compose.foundation.gestures.rememberDraggableState
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.consumeWindowInsets
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.selection.selectableGroup
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material.icons.automirrored.filled.MenuOpen
import androidx.compose.material.icons.automirrored.filled.Send
import androidx.compose.material.icons.automirrored.filled.Undo
import androidx.compose.material.icons.automirrored.outlined.Label
import androidx.compose.material.icons.automirrored.rounded.MenuOpen
import androidx.compose.material.icons.automirrored.rounded.ViewSidebar
import androidx.compose.material.icons.filled.Delete
import androidx.compose.material.icons.filled.Edit
import androidx.compose.material.icons.filled.FormatBold
import androidx.compose.material.icons.filled.KeyboardArrowDown
import androidx.compose.material.icons.filled.Menu
import androidx.compose.material.icons.filled.Share
import androidx.compose.material.icons.filled.Star
import androidx.compose.material.icons.filled.StarBorder
import androidx.compose.material.icons.outlined.Archive
import androidx.compose.material.icons.rounded.ContentCopy
import androidx.compose.material.icons.rounded.ContentPaste
import androidx.compose.material.icons.rounded.CreditCard
import androidx.compose.material.icons.rounded.Delete
import androidx.compose.material.icons.rounded.Devices
import androidx.compose.material.icons.rounded.Eco
import androidx.compose.material.icons.rounded.Edit
import androidx.compose.material.icons.rounded.Interests
import androidx.compose.material.icons.rounded.MoreHoriz
import androidx.compose.material.icons.rounded.Payments
import androidx.compose.material.icons.rounded.Restaurant
import androidx.compose.material.icons.rounded.Share
import androidx.compose.material.icons.rounded.SmartButton
import androidx.compose.material.icons.rounded.SpaceBar
import androidx.compose.material.icons.rounded.Star
import androidx.compose.material.icons.rounded.VerticalSplit
import androidx.compose.material.icons.rounded.ViewCarousel
import androidx.compose.material.icons.rounded.Visibility
import androidx.compose.material.icons.rounded.VisibilityOff
import androidx.compose.material.icons.rounded.Waves
import androidx.compose.material.icons.rounded.Web
import androidx.compose.material.icons.rounded.WebAsset
import androidx.compose.material3.AppBarRow
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.ButtonGroup
import androidx.compose.material3.ButtonGroupDefaults
import androidx.compose.material3.CircularWavyProgressIndicator
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.ElevatedToggleButton
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.ExperimentalMaterial3ExpressiveApi
import androidx.compose.material3.FilledTonalButton
import androidx.compose.material3.FilledTonalToggleButton
import androidx.compose.material3.FloatingToolbarDefaults
import androidx.compose.material3.FloatingToolbarDefaults.floatingToolbarVerticalNestedScroll
import androidx.compose.material3.FloatingToolbarExitDirection
import androidx.compose.material3.HorizontalFloatingToolbar
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.LargeFlexibleTopAppBar
import androidx.compose.material3.LinearWavyProgressIndicator
import androidx.compose.material3.ListItem
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.MediumFlexibleTopAppBar
import androidx.compose.material3.ModalWideNavigationRail
import androidx.compose.material3.OutlinedToggleButton
import androidx.compose.material3.Scaffold
import androidx.compose.material3.SplitButtonDefaults
import androidx.compose.material3.SplitButtonLayout
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.ToggleButton
import androidx.compose.material3.TopAppBar
import androidx.compose.material3.TopAppBarDefaults
import androidx.compose.material3.VerticalDragHandle
import androidx.compose.material3.WavyProgressIndicatorDefaults
import androidx.compose.material3.WideNavigationRail
import androidx.compose.material3.WideNavigationRailItem
import androidx.compose.material3.WideNavigationRailValue
import androidx.compose.material3.carousel.CarouselItemScope
import androidx.compose.material3.carousel.HorizontalCenteredHeroCarousel
import androidx.compose.material3.carousel.HorizontalMultiBrowseCarousel
import androidx.compose.material3.carousel.HorizontalUncontainedCarousel
import androidx.compose.material3.carousel.rememberCarouselState
import androidx.compose.material3.rememberWideNavigationRailState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clipToBounds
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.input.nestedscroll.nestedScroll
import androidx.compose.ui.platform.LocalLayoutDirection
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.onClick
import androidx.compose.ui.semantics.role
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.input.PasswordVisualTransformation
import androidx.compose.ui.text.input.VisualTransformation
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.unit.dp
import com.m3e.uikit.components.M3EAddFab
import com.m3e.uikit.components.M3EAmountField
import com.m3e.uikit.components.M3EExpandablePillTile
import com.m3e.uikit.components.M3EFormCard
import com.m3e.uikit.components.M3EInlineErrorCard
import com.m3e.uikit.components.M3EInputField
import com.m3e.uikit.components.M3ESegmentedCardList
import com.m3e.uikit.components.M3ESelectablePillChip
import com.m3e.uikit.components.M3ESettingRow
import com.m3e.uikit.platform.rememberReducedMotionEnabled
import com.m3e.uikit.primitives.M3EAnimatedRingProgress
import com.m3e.uikit.primitives.M3EDashedVerticalLine
import com.m3e.uikit.primitives.M3EExpressiveBadge
import com.m3e.uikit.primitives.M3EExpressiveShapes
import com.m3e.uikit.primitives.M3EGappedLinearProgress
import com.m3e.uikit.primitives.M3EIconBadge
import com.m3e.uikit.primitives.M3EPressableCard
import com.m3e.uikit.primitives.M3EPulseBox
import com.m3e.uikit.primitives.M3EScallopedBadge
import com.m3e.uikit.primitives.M3ETicketNotchBorder
import com.m3e.uikit.shell.M3ENavigationSuiteScaffold
import com.m3e.uikit.shell.M3ESecondaryAppBar
import com.m3e.uikit.theme.M3ERadius
import com.m3e.uikit.theme.M3EThemeTokens
import kotlin.math.roundToInt
import kotlinx.coroutines.launch

/** One of the catalog's pages. */
private class CatalogEntry(
    val title: String,
    val subtitle: String,
    val icon: ImageVector,
    /** Whether it brings its own app bar; it is given how to close it. */
    val isWholePage: Boolean = false,
    val content: @Composable (onBack: () -> Unit) -> Unit,
)

/** The catalog, by family. */
private val catalog: List<Pair<String, List<CatalogEntry>>> = listOf(
    "Actions" to listOf(
        CatalogEntry("Buttons", "Toggle, group, split and add buttons", Icons.Rounded.SmartButton) { ButtonsDemo() },
        CatalogEntry("Floating toolbar", "Leaves as the page scrolls", Icons.Rounded.SpaceBar) { FloatingToolbarDemo() },
        CatalogEntry("Toolbar with a button", "Folds into its button", Icons.Rounded.Edit) { FloatingToolbarFabDemo() },
    ),
    "Navigation" to listOf(
        CatalogEntry("Medium app bar", "Two lines that fold into one", Icons.Rounded.WebAsset, isWholePage = true) {
            MediumAppBarDemo(it)
        },
        CatalogEntry("Large app bar", "Comes back as you scroll down", Icons.Rounded.Web, isWholePage = true) {
            LargeAppBarDemo(it)
        },
        CatalogEntry("App bar actions", "What does not fit goes into a menu", Icons.Rounded.MoreHoriz, isWholePage = true) {
            AppBarRowDemo(it)
        },
        CatalogEntry("Navigation rail", "Opens to show its labels beside", Icons.AutoMirrored.Rounded.ViewSidebar) { RailDemo() },
        CatalogEntry("Modal navigation rail", "Opens over the page", Icons.AutoMirrored.Rounded.MenuOpen) { ModalRailDemo() },
        CatalogEntry("Navigation for any window", "A bar on a phone, a rail on a tablet", Icons.Rounded.Devices) {
            NavigationSuiteDemo()
        },
    ),
    "Content" to listOf(
        CatalogEntry("Progress", "Wavy, ring and loading", Icons.Rounded.Waves) { ProgressDemo() },
        CatalogEntry("Carousels", "Multi-browse, hero and uncontained", Icons.Rounded.ViewCarousel) { CarouselsDemo() },
        CatalogEntry("Cards and forms", "Form card, pressable card, choices", Icons.Rounded.CreditCard) { CardsDemo() },
        CatalogEntry("Shapes and badges", "The kit’s and Material’s", Icons.Rounded.Interests) { ShapesDemo() },
        CatalogEntry("Resizable panes", "A handle between two", Icons.Rounded.VerticalSplit) { DragHandleDemo() },
    ),
)

/**
 * The Catalog tab: every component the other tabs have no place for, a page
 * for each family, as the Flutter example's. What is Material's and was
 * there before Expressive (chips, date pickers) is not here.
 */
@Composable
internal fun CatalogShowcaseTab(onOpen: (title: String) -> Unit) {
    LazyColumn(
        modifier = Modifier.fillMaxSize(),
        contentPadding = tabListPadding(),
        verticalArrangement = Arrangement.spacedBy(16.dp),
    ) {
        items(catalog) { (title, entries) ->
            Column {
                Text(title, style = M3EThemeTokens.typography.sectionTitle)
                Spacer(Modifier.height(10.dp))
                M3ESegmentedCardList(itemCount = entries.size) { index ->
                    val entry = entries[index]
                    M3ESettingRow(
                        title = entry.title,
                        subtitle = entry.subtitle,
                        icon = entry.icon,
                        onClick = { onOpen(entry.title) },
                    )
                }
            }
        }
    }
}

/** Closes the page on the system's back, where there is one. */
@Composable
internal expect fun SampleBackHandler(onBack: () -> Unit)

/** The catalog's page called [open], over the whole app; nothing while null. */
@Composable
internal fun CatalogPage(open: String?, onClose: () -> Unit) {
    val still = rememberReducedMotionEnabled()
    AnimatedContent(
        targetState = catalog.flatMap { it.second }.find { it.title == open },
        transitionSpec = {
            if (still) {
                EnterTransition.None togetherWith ExitTransition.None
            } else {
                // In from the end over the app, and back out to it.
                (fadeIn(tween(200)) + slideInHorizontally(tween(300)) { it / 6 }) togetherWith
                    (fadeOut(tween(150)) + slideOutHorizontally(tween(200)) { it / 6 })
            }
        },
    ) { entry ->
        if (entry == null) return@AnimatedContent
        SampleBackHandler(onClose)
        Surface(Modifier.fillMaxSize(), color = MaterialTheme.colorScheme.surface) {
            if (entry.isWholePage) {
                entry.content(onClose)
            } else {
                Scaffold(topBar = { M3ESecondaryAppBar(title = entry.title, onBackClick = onClose) }) { padding ->
                    Box(Modifier.fillMaxSize().padding(padding).consumeWindowInsets(padding).clipToBounds()) {
                        entry.content(onClose)
                    }
                }
            }
        }
    }
}

/** A page of demos under each other. */
@Composable
private fun Demos(vararg demos: Pair<String, @Composable () -> Unit>) {
    LazyColumn(
        modifier = Modifier.fillMaxSize(),
        contentPadding = PaddingValues(start = 16.dp, end = 16.dp, top = 8.dp, bottom = 24.dp),
        verticalArrangement = Arrangement.spacedBy(24.dp),
    ) {
        items(demos) { (title, demo) ->
            Column {
                Text(title, style = M3EThemeTokens.typography.sectionTitle)
                Spacer(Modifier.height(12.dp))
                demo()
            }
        }
    }
}

@Composable
private fun ButtonsDemo() {
    Demos(
        "Toggle buttons" to { ToggleButtonsDemo() },
        "Button group" to {
            ButtonGroup(
                overflowIndicator = { menuState -> ButtonGroupDefaults.OverflowIndicator(menuState) },
            ) {
                listOf(
                    "Copy" to Icons.Rounded.ContentCopy,
                    "Paste" to Icons.Rounded.ContentPaste,
                    "Share" to Icons.Rounded.Share,
                    "Delete" to Icons.Rounded.Delete,
                ).forEach { (label, icon) ->
                    clickableItem(onClick = {}, label = label, icon = { Icon(icon, contentDescription = null) })
                }
            }
        },
        "Connected button group" to { ConnectedButtonGroupDemo() },
        "Split button" to { SplitButtonDemo() },
        "Split button, medium" to { SplitButtonSizesDemo() },
        "Add button" to { M3EAddFab(onClick = {}, tooltip = "Add entry") },
    )
}

@Composable
private fun ToggleButtonsDemo() {
    val on = remember { mutableStateListOf(true, false, false, false) }
    FlowRow(
        horizontalArrangement = Arrangement.spacedBy(8.dp),
        verticalArrangement = Arrangement.spacedBy(8.dp),
    ) {
        ToggleButton(checked = on[0], onCheckedChange = { on[0] = it }) { Text("Filled") }
        FilledTonalToggleButton(checked = on[1], onCheckedChange = { on[1] = it }) { Text("Tonal") }
        ElevatedToggleButton(checked = on[2], onCheckedChange = { on[2] = it }) { Text("Elevated") }
        OutlinedToggleButton(checked = on[3], onCheckedChange = { on[3] = it }) { Text("Outlined") }
    }
}

@Composable
private fun ProgressDemo() {
    var value by remember { mutableFloatStateOf(0.4f) }
    val progress by animateFloatAsState(value, WavyProgressIndicatorDefaults.ProgressAnimationSpec)
    val downloading = Modifier.semantics { contentDescription = "Downloading" }
    val syncing = Modifier.semantics { contentDescription = "Syncing" }
    val row = Arrangement.spacedBy(24.dp)
    Demos(
        "Wavy, of a known length" to {
            Column(verticalArrangement = Arrangement.spacedBy(20.dp)) {
                Row(horizontalArrangement = row, verticalAlignment = Alignment.CenterVertically) {
                    LinearWavyProgressIndicator(progress = { progress }, modifier = downloading.weight(1f))
                    CircularWavyProgressIndicator(progress = { progress }, modifier = syncing)
                }
                FilledTonalButton(onClick = { value = if (value >= 1f) 0f else value + 0.2f }, Modifier.fillMaxWidth()) {
                    Text("Go on")
                }
            }
        },
        "Wavy, of an unknown length" to {
            Row(horizontalArrangement = row, verticalAlignment = Alignment.CenterVertically) {
                LinearWavyProgressIndicator(downloading.weight(1f))
                CircularWavyProgressIndicator(syncing)
            }
        },
        "Ring and bar" to {
            Row(horizontalArrangement = row, verticalAlignment = Alignment.CenterVertically) {
                M3EAnimatedRingProgress(progress = value.coerceIn(0f, 1f)) {
                    Text("${(value * 100).roundToInt()}%", style = M3EThemeTokens.typography.featuredMetric)
                }
                M3EGappedLinearProgress(progress = value.coerceIn(0f, 1f), modifier = Modifier.weight(1f))
            }
        },
        "Placeholder" to { M3EPulseBox(height = 72.dp, modifier = Modifier.fillMaxWidth()) },
    )
}

private val albums = listOf("Coast", "Forest", "Desert", "Glacier", "Canyon", "Meadow", "Harbour", "Dunes")

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun CarouselsDemo() {
    val shape = MaterialTheme.shapes.extraLarge
    val rtl = LocalLayoutDirection.current == LayoutDirection.Rtl
    val item: @Composable CarouselItemScope.(Int) -> Unit = { index ->
        val cs = MaterialTheme.colorScheme
        val (color, onColor) = listOf(
            cs.primaryContainer to cs.onPrimaryContainer,
            cs.tertiaryContainer to cs.onTertiaryContainer,
            cs.secondaryContainer to cs.onSecondaryContainer,
            cs.surfaceContainerHighest to cs.onSurface,
        )[index % 4]
        Box(Modifier.fillMaxSize().maskClip(shape).background(color)) {
            Text(
                albums[index],
                style = M3EThemeTokens.typography.cardTitle,
                color = onColor,
                maxLines = 1,
                modifier = Modifier
                    .align(Alignment.BottomStart)
                    .graphicsLayer {
                        // Stays in sight, and fades as its item narrows.
                        val info = carouselItemDrawInfo
                        translationX = if (rtl) {
                            info.maskRect.right - info.maxSize
                        } else {
                            info.maskRect.left
                        }
                        val small = 56.dp.toPx()
                        alpha = ((info.size - small) / (info.maxSize - small).coerceAtLeast(1f)).coerceIn(0f, 1f)
                    }
                    .padding(16.dp),
            )
        }
    }
    Demos(
        "Multi-browse" to {
            HorizontalMultiBrowseCarousel(
                state = rememberCarouselState { albums.size },
                preferredItemWidth = 186.dp,
                itemSpacing = 8.dp,
                modifier = Modifier.height(180.dp),
                content = item,
            )
        },
        "Hero" to {
            HorizontalCenteredHeroCarousel(
                state = rememberCarouselState { albums.size },
                itemSpacing = 8.dp,
                modifier = Modifier.height(220.dp),
                content = item,
            )
        },
        "Uncontained" to {
            HorizontalUncontainedCarousel(
                state = rememberCarouselState { albums.size },
                itemWidth = 186.dp,
                itemSpacing = 8.dp,
                modifier = Modifier.height(180.dp),
                content = item,
            )
        },
    )
}

@Composable
private fun CardsDemo() {
    var period by remember { mutableStateOf("Month") }
    var taps by remember { mutableIntStateOf(0) }
    Demos(
        "Form card" to { FormCardDemo() },
        "Expandable choice" to { ExpandableTileDemo() },
        "Pills by themselves" to {
            Row(Modifier.selectableGroup(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                listOf("Week", "Month", "Year").forEach { option ->
                    M3ESelectablePillChip(selected = period == option, onSelect = { period = option }, label = option)
                }
            }
        },
        "Pressable card" to {
            M3EPressableCard(onClick = { taps++ }) {
                Column(Modifier.fillMaxWidth().padding(16.dp)) {
                    Text("Budget", style = M3EThemeTokens.typography.cardTitle)
                    Text("Pressed $taps times", style = M3EThemeTokens.typography.supporting)
                }
            }
        },
        "Inline error" to {
            M3EInlineErrorCard(message = "Couldn’t load this week’s chart.", onRetry = {})
        },
    )
}

@OptIn(ExperimentalMaterial3ExpressiveApi::class) // MaterialShapes is experimental
@Composable
private fun ShapesDemo() {
    val cs = MaterialTheme.colorScheme
    Demos(
        "Expressive badges" to {
            FlowRow(
                horizontalArrangement = Arrangement.spacedBy(16.dp),
                verticalArrangement = Arrangement.spacedBy(16.dp),
            ) {
                listOf(
                    M3EExpressiveShapes.scallopedCookie,
                    M3EExpressiveShapes.clover,
                    M3EExpressiveShapes.softHexagon,
                    M3EExpressiveShapes.scallopedStamp,
                    M3EExpressiveShapes.beveledOctagon,
                    M3EExpressiveShapes.flatBaseArch,
                ).forEach { shape ->
                    M3EExpressiveBadge(shape = shape, size = 64.dp) { Icon(Icons.Rounded.Eco, contentDescription = null) }
                }
            }
        },
        "Icon badges" to {
            Row(horizontalArrangement = Arrangement.spacedBy(16.dp), verticalAlignment = Alignment.CenterVertically) {
                M3EIconBadge(icon = Icons.Rounded.Restaurant)
                M3EScallopedBadge(icon = Icons.Rounded.Star)
            }
        },
        "Ticket and divider" to {
            Surface(shape = M3ETicketNotchBorder(), color = cs.tertiaryContainer, contentColor = cs.onTertiaryContainer) {
                Row(
                    Modifier.fillMaxWidth().height(72.dp),
                    horizontalArrangement = Arrangement.SpaceEvenly,
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Text("Ticket")
                    M3EDashedVerticalLine(color = cs.onTertiaryContainer)
                    Text("Gate 7")
                }
            }
        },
    )
}

// What follows is the guide's, one function for each example of it.

@Composable
private fun Pane(title: String, modifier: Modifier) {
    Text(
        title,
        modifier
            .fillMaxHeight()
            .padding(8.dp)
            .background(MaterialTheme.colorScheme.surfaceContainer, M3ERadius.cardShape)
            .padding(16.dp),
        style = M3EThemeTokens.typography.cardTitle,
        maxLines = 1,
        overflow = TextOverflow.Ellipsis,
    )
}

@Composable
private fun ConnectedButtonGroupDemo() {
    val ranges = listOf("Day", "Week", "Month")
    var selected by remember { mutableIntStateOf(0) }
    // Toggle buttons 2 apart, round only at the group's ends; the selected
    // one turns fully round.
    Row(horizontalArrangement = Arrangement.spacedBy(ButtonGroupDefaults.ConnectedSpaceBetween)) {
        ranges.forEachIndexed { index, range ->
            ToggleButton(
                checked = selected == index,
                onCheckedChange = { selected = index },
                modifier = Modifier
                    .weight(1f)
                    .semantics { role = Role.RadioButton }, // radio buttons to TalkBack
                shapes = when (index) {
                    0 -> ButtonGroupDefaults.connectedLeadingButtonShapes()
                    ranges.lastIndex -> ButtonGroupDefaults.connectedTrailingButtonShapes()
                    else -> ButtonGroupDefaults.connectedMiddleButtonShapes()
                },
            ) {
                Text(range)
            }
        }
    }
}

@Composable
private fun SplitButtonDemo() {
    var menuOpen by remember { mutableStateOf(false) }
    Box {
        SplitButtonLayout(
            leadingButton = {
                SplitButtonDefaults.LeadingButton(onClick = {}) {
                    Icon(
                        Icons.AutoMirrored.Filled.Send,
                        contentDescription = null,
                        modifier = Modifier.size(SplitButtonDefaults.LeadingIconSize),
                    )
                    Spacer(Modifier.size(ButtonDefaults.IconSpacing))
                    Text("Send")
                }
            },
            // Checked while the menu is open: it turns round, and its arrow
            // turns over.
            trailingButton = {
                SplitButtonDefaults.TrailingButton(
                    checked = menuOpen,
                    onCheckedChange = { menuOpen = it },
                    modifier = Modifier.semantics { contentDescription = "More send options" },
                ) {
                    val rotation by animateFloatAsState(if (menuOpen) 180f else 0f)
                    Icon(
                        Icons.Filled.KeyboardArrowDown,
                        contentDescription = null,
                        modifier = Modifier
                            .size(SplitButtonDefaults.TrailingIconSize)
                            .graphicsLayer { rotationZ = rotation },
                    )
                }
            },
        )
        DropdownMenu(expanded = menuOpen, onDismissRequest = { menuOpen = false }) {
            DropdownMenuItem(
                text = { Text("Schedule send") },
                onClick = {
                    menuOpen = false
                },
            )
            DropdownMenuItem(
                text = { Text("Save draft") },
                onClick = {
                    menuOpen = false
                },
            )
        }
    }
}

@Composable
private fun SplitButtonSizesDemo() {
    var expanded by remember { mutableStateOf(false) }
    // Both buttons get the medium height, and that size's shapes, padding,
    // icon sizes and type.
    val height = SplitButtonDefaults.MediumContainerHeight
    SplitButtonLayout(
        leadingButton = {
            SplitButtonDefaults.TonalLeadingButton(
                onClick = {},
                modifier = Modifier.heightIn(height),
                shapes = SplitButtonDefaults.leadingButtonShapesFor(height),
                contentPadding = SplitButtonDefaults.leadingButtonContentPaddingFor(height),
            ) {
                Icon(
                    Icons.Filled.Share,
                    contentDescription = null,
                    modifier = Modifier.size(SplitButtonDefaults.leadingButtonIconSizeFor(height)),
                )
                Spacer(Modifier.size(ButtonDefaults.iconSpacingFor(height)))
                Text("Share", style = ButtonDefaults.textStyleFor(height))
            }
        },
        trailingButton = {
            SplitButtonDefaults.TonalTrailingButton(
                checked = expanded,
                onCheckedChange = { expanded = it },
                modifier = Modifier
                    .heightIn(height)
                    .semantics { contentDescription = "Share options" },
                shapes = SplitButtonDefaults.trailingButtonShapesFor(height),
                contentPadding = SplitButtonDefaults.trailingButtonContentPaddingFor(height),
            ) {
                val rotation by animateFloatAsState(if (expanded) 180f else 0f)
                Icon(
                    Icons.Filled.KeyboardArrowDown,
                    contentDescription = null,
                    modifier = Modifier
                        .size(SplitButtonDefaults.trailingButtonIconSizeFor(height))
                        .graphicsLayer { rotationZ = rotation },
                )
            }
        },
    )
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun FloatingToolbarDemo() {
    // Hides the toolbar as the list is pulled up, shows it as it is pulled
    // down.
    val scrollBehavior = FloatingToolbarDefaults.exitAlwaysScrollBehavior(
        exitDirection = FloatingToolbarExitDirection.Bottom,
    )
    Box(Modifier.fillMaxSize().nestedScroll(scrollBehavior)) {
        LazyColumn {
            items(50) { index ->
                ListItem { Text("Paragraph ${index + 1}") }
            }
        }
        HorizontalFloatingToolbar(
            expanded = true,
            modifier = Modifier
                .align(Alignment.BottomCenter)
                .offset(y = -FloatingToolbarDefaults.ScreenOffset),
            scrollBehavior = scrollBehavior,
            leadingContent = {
                IconButton(onClick = {}) {
                    Icon(Icons.AutoMirrored.Filled.Undo, contentDescription = "Undo")
                }
            },
        ) {
            IconButton(onClick = {}) {
                Icon(Icons.Filled.FormatBold, contentDescription = "Bold")
            }
            IconButton(onClick = {}) {
                Icon(Icons.Filled.Share, contentDescription = "Share")
            }
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun FloatingToolbarFabDemo() {
    var expanded by rememberSaveable { mutableStateOf(true) }
    Box(Modifier.fillMaxSize()) {
        // Collapses the toolbar into its button as the list scrolls down,
        // and expands it again as the list scrolls back.
        LazyColumn(
            Modifier.floatingToolbarVerticalNestedScroll(
                expanded = expanded,
                onExpand = { expanded = true },
                onCollapse = { expanded = false },
            ),
        ) {
            items(50) { index ->
                ListItem { Text("Message ${index + 1}") }
            }
        }
        HorizontalFloatingToolbar(
            expanded = expanded,
            floatingActionButton = {
                FloatingToolbarDefaults.VibrantFloatingActionButton(onClick = {}) {
                    Icon(Icons.Filled.Edit, contentDescription = "Compose")
                }
            },
            modifier = Modifier
                .align(Alignment.BottomEnd)
                .offset(
                    x = -FloatingToolbarDefaults.ScreenOffset,
                    y = -FloatingToolbarDefaults.ScreenOffset,
                ),
            colors = FloatingToolbarDefaults.vibrantFloatingToolbarColors(),
        ) {
            IconButton(onClick = {}) {
                Icon(Icons.Outlined.Archive, contentDescription = "Archive")
            }
            IconButton(onClick = {}) {
                Icon(Icons.AutoMirrored.Outlined.Label, contentDescription = "Label")
            }
        }
    }
}

@Composable
private fun DragHandleDemo() {
    // The list pane's share of the width.
    var split by remember { mutableFloatStateOf(0.5f) }
    BoxWithConstraints {
        val listWidth = maxWidth * split
        val widthPx = constraints.maxWidth.toFloat()
        // The handle draws its pressed and dragged looks from the drag's
        // interactions.
        val interactionSource = remember { MutableInteractionSource() }
        Row(verticalAlignment = Alignment.CenterVertically) {
            Pane("Inbox", Modifier.width(listWidth))
            VerticalDragHandle(
                modifier = Modifier
                    .draggable(
                        state = rememberDraggableState { delta ->
                            split = (split + delta / widthPx).coerceIn(0.2f, 0.8f)
                        },
                        orientation = Orientation.Horizontal,
                        interactionSource = interactionSource,
                    )
                    // Screen reader users move the split by steps instead.
                    .semantics {
                        contentDescription = "Resize panes"
                        onClick {
                            split = if (split < 0.65f) split + 0.15f else 0.35f
                            true
                        }
                    },
                interactionSource = interactionSource,
            )
            Pane("Message", Modifier.weight(1f))
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun MediumAppBarDemo(onBack: () -> Unit) {
    val scrollBehavior = TopAppBarDefaults.exitUntilCollapsedScrollBehavior()
    Scaffold(
        modifier = Modifier.nestedScroll(scrollBehavior.nestedScrollConnection),
        topBar = {
            // 136dp with its subtitle, collapsing to 64dp as the list scrolls.
            MediumFlexibleTopAppBar(
                title = { Text("Inbox") },
                subtitle = { Text("3 unread") },
                navigationIcon = {
                    IconButton(onClick = onBack) {
                        Icon(Icons.AutoMirrored.Filled.ArrowBack, contentDescription = "Back")
                    }
                },
                scrollBehavior = scrollBehavior,
            )
        },
    ) { padding ->
        LazyColumn(contentPadding = padding) {
            items(30) { index ->
                ListItem { Text("Message ${index + 1}") }
            }
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun LargeAppBarDemo(onBack: () -> Unit) {
    // Collapses as the page scrolls up, and comes back as soon as it
    // scrolls down.
    val scrollBehavior = TopAppBarDefaults.enterAlwaysScrollBehavior()
    Scaffold(
        modifier = Modifier.nestedScroll(scrollBehavior.nestedScrollConnection),
        topBar = {
            LargeFlexibleTopAppBar(
                title = { Text("Photos") },
                subtitle = { Text("Shared with you") },
                navigationIcon = {
                    IconButton(onClick = onBack) {
                        Icon(Icons.AutoMirrored.Filled.ArrowBack, contentDescription = "Back")
                    }
                },
                titleHorizontalAlignment = Alignment.CenterHorizontally,
                scrollBehavior = scrollBehavior,
            )
        },
    ) { padding ->
        val cs = MaterialTheme.colorScheme
        val colors = listOf(cs.primaryContainer, cs.tertiaryContainer, cs.surfaceContainerHighest)
        LazyColumn(
            contentPadding = PaddingValues(
                start = 16.dp,
                end = 16.dp,
                top = padding.calculateTopPadding() + 8.dp,
                bottom = padding.calculateBottomPadding() + 16.dp,
            ),
            verticalArrangement = Arrangement.spacedBy(8.dp),
        ) {
            items(9) { index ->
                Spacer(Modifier.fillMaxWidth().height(180.dp).background(colors[index % 3], M3ERadius.tileShape))
            }
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun AppBarRowDemo(onBack: () -> Unit) {
    var starred by remember { mutableStateOf(false) }
    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text("Note") },
                navigationIcon = {
                    IconButton(onClick = onBack) {
                        Icon(Icons.AutoMirrored.Filled.ArrowBack, contentDescription = "Back")
                    }
                },
                actions = {
                    // Two items and the overflow indicator: Share and Delete go
                    // into its menu.
                    AppBarRow(maxItemCount = 3) {
                        clickableItem(
                            onClick = {},
                            icon = { Icon(Icons.Filled.Edit, contentDescription = "Edit") },
                            label = "Edit",
                        )
                        toggleableItem(
                            checked = starred,
                            onCheckedChange = { starred = it },
                            icon = {
                                Icon(
                                    if (starred) Icons.Filled.Star else Icons.Filled.StarBorder,
                                    contentDescription = "Star",
                                )
                            },
                            label = "Star",
                        )
                        clickableItem(
                            onClick = {},
                            icon = { Icon(Icons.Filled.Share, contentDescription = "Share") },
                            label = "Share",
                        )
                        clickableItem(
                            onClick = {},
                            icon = { Icon(Icons.Filled.Delete, contentDescription = "Delete") },
                            label = "Delete",
                        )
                    }
                },
            )
        },
    ) { padding ->
        Text(
            "Two actions show; the rest are in the menu at the end, by name.",
            Modifier.padding(padding).padding(16.dp),
        )
    }
}

@Composable
private fun RailDemo() {
    val destinations = sampleDestinations
    val state = rememberWideNavigationRailState()
    val scope = rememberCoroutineScope()
    val expanded = state.targetValue == WideNavigationRailValue.Expanded
    var selected by rememberSaveable { mutableIntStateOf(0) }
    Row {
        WideNavigationRail(
            state = state,
            header = {
                // Centers the button on the collapsed rail.
                IconButton(
                    onClick = { scope.launch { state.toggle() } },
                    modifier = Modifier.padding(start = 24.dp),
                ) {
                    Icon(
                        if (expanded) Icons.AutoMirrored.Filled.MenuOpen else Icons.Filled.Menu,
                        contentDescription = if (expanded) "Collapse rail" else "Expand rail",
                    )
                }
            },
        ) {
            destinations.forEachIndexed { index, destination ->
                WideNavigationRailItem(
                    selected = selected == index,
                    onClick = { selected = index },
                    icon = {
                        Icon(
                            if (selected == index) destination.selectedIcon else destination.icon,
                            contentDescription = null,
                        )
                    },
                    // Below the icon while collapsed, beside it while expanded.
                    label = { Text(destination.label) },
                    railExpanded = expanded,
                )
            }
        }
        Box(Modifier.weight(1f).fillMaxHeight(), contentAlignment = Alignment.Center) {
            Text(destinations[selected].label)
        }
    }
}

@Composable
private fun ModalRailDemo() {
    val destinations = sampleDestinations
    val state = rememberWideNavigationRailState()
    val scope = rememberCoroutineScope()
    val expanded = state.targetValue == WideNavigationRailValue.Expanded
    var selected by rememberSaveable { mutableIntStateOf(0) }
    Row {
        // Collapsed, it is a rail in the row; expanded, it opens over the
        // screen, above a scrim, and the row doesn't change. A tap on the
        // scrim, Escape or back collapses it.
        ModalWideNavigationRail(
            state = state,
            header = {
                IconButton(
                    onClick = { scope.launch { state.toggle() } },
                    modifier = Modifier.padding(start = 24.dp),
                ) {
                    Icon(
                        if (expanded) Icons.AutoMirrored.Filled.MenuOpen else Icons.Filled.Menu,
                        contentDescription = if (expanded) "Collapse rail" else "Expand rail",
                    )
                }
            },
        ) {
            destinations.forEachIndexed { index, destination ->
                WideNavigationRailItem(
                    selected = selected == index,
                    onClick = {
                        selected = index
                        scope.launch { state.collapse() }
                    },
                    icon = {
                        Icon(
                            if (selected == index) destination.selectedIcon else destination.icon,
                            contentDescription = null,
                        )
                    },
                    label = { Text(destination.label) },
                    railExpanded = expanded,
                )
            }
        }
        Box(Modifier.weight(1f).fillMaxHeight(), contentAlignment = Alignment.Center) {
            Text(destinations[selected].label)
        }
    }
}

@Composable
private fun NavigationSuiteDemo() {
    val destinations = sampleDestinations
    var tab by rememberSaveable { mutableIntStateOf(0) }
    // The floating bar on a phone, Material's rail on a tablet or desktop.
    M3ENavigationSuiteScaffold(
        currentIndex = tab,
        destinations = destinations,
        onDestinationSelected = { tab = it },
    ) {
        Text(destinations[tab].label, Modifier.padding(24.dp))
    }
}

@Composable
private fun FormCardDemo() {
    var amount by remember { mutableStateOf("") }
    var note by remember { mutableStateOf("") }
    var pin by rememberSaveable { mutableStateOf("1234") }
    var pinShown by rememberSaveable { mutableStateOf(false) }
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
        Spacer(Modifier.height(12.dp))
        M3EInputField(
            value = pin,
            onValueChange = { pin = it },
            label = "PIN",
            visualTransformation = if (pinShown) VisualTransformation.None else PasswordVisualTransformation(),
            keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.NumberPassword),
            trailingIcon = {
                IconButton(onClick = { pinShown = !pinShown }) {
                    Icon(
                        if (pinShown) Icons.Rounded.VisibilityOff else Icons.Rounded.Visibility,
                        contentDescription = if (pinShown) "Hide PIN" else "Show PIN",
                    )
                }
            },
        )
    }
}

@Composable
private fun ExpandableTileDemo() {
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
}

