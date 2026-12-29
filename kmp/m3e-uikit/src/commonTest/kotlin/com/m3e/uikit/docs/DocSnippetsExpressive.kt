package com.m3e.uikit.docs

import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.foundation.background
import androidx.compose.foundation.gestures.Orientation
import androidx.compose.foundation.gestures.draggable
import androidx.compose.foundation.gestures.rememberDraggableState
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.asPaddingValues
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.navigationBars
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.pager.HorizontalPager
import androidx.compose.foundation.pager.rememberPagerState
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.selection.selectable
import androidx.compose.foundation.selection.selectableGroup
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material.icons.automirrored.filled.Send
import androidx.compose.material.icons.automirrored.filled.Undo
import androidx.compose.material.icons.automirrored.outlined.Label
import androidx.compose.material.icons.filled.Delete
import androidx.compose.material.icons.filled.Edit
import androidx.compose.material.icons.filled.FormatBold
import androidx.compose.material.icons.filled.KeyboardArrowDown
import androidx.compose.material.icons.filled.Layers
import androidx.compose.material.icons.filled.Search
import androidx.compose.material.icons.filled.Share
import androidx.compose.material.icons.filled.Star
import androidx.compose.material.icons.filled.StarBorder
import androidx.compose.material.icons.filled.ZoomIn
import androidx.compose.material.icons.filled.ZoomOut
import androidx.compose.material.icons.outlined.Archive
import androidx.compose.material.icons.rounded.Check
import androidx.compose.material.icons.rounded.ContentCopy
import androidx.compose.material.icons.rounded.ContentPaste
import androidx.compose.material.icons.rounded.Delete
import androidx.compose.material.icons.rounded.Info
import androidx.compose.material.icons.rounded.MoreVert
import androidx.compose.material.icons.rounded.Star
import androidx.compose.material.icons.rounded.StarBorder
import androidx.compose.material3.AppBarColumn
import androidx.compose.material3.AppBarRow
import androidx.compose.material3.BottomSheetScaffold
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.ButtonGroup
import androidx.compose.material3.ButtonGroupDefaults
import androidx.compose.material3.CheckableDropdownMenuItem
import androidx.compose.material3.CircularWavyProgressIndicator
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuGroup
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.DropdownMenuPopup
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.ExperimentalMaterial3ExpressiveApi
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
import androidx.compose.material3.MenuDefaults
import androidx.compose.material3.PrimaryTabRow
import androidx.compose.material3.RadioButton
import androidx.compose.material3.RichTooltip
import androidx.compose.material3.Scaffold
import androidx.compose.material3.SelectableDropdownMenuItem
import androidx.compose.material3.Slider
import androidx.compose.material3.SliderDefaults
import androidx.compose.material3.SliderState
import androidx.compose.material3.SplitButtonDefaults
import androidx.compose.material3.SplitButtonLayout
import androidx.compose.material3.SwipeToDismissBox
import androidx.compose.material3.SwipeToDismissBoxValue
import androidx.compose.material3.Tab
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.ToggleButton
import androidx.compose.material3.TooltipAnchorPosition
import androidx.compose.material3.TooltipBox
import androidx.compose.material3.TooltipDefaults
import androidx.compose.material3.TopAppBar
import androidx.compose.material3.TopAppBarDefaults
import androidx.compose.material3.VerticalDragHandle
import androidx.compose.material3.VerticalSlider
import androidx.compose.material3.WavyProgressIndicatorDefaults
import androidx.compose.material3.pulltorefresh.PullToRefreshBox
import androidx.compose.material3.pulltorefresh.PullToRefreshDefaults
import androidx.compose.material3.pulltorefresh.rememberPullToRefreshState
import androidx.compose.material3.rememberBottomSheetScaffoldState
import androidx.compose.material3.rememberSwipeToDismissBoxState
import androidx.compose.material3.rememberTooltipState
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
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.input.nestedscroll.nestedScroll
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.onClick
import androidx.compose.ui.semantics.role
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import kotlinx.coroutines.launch

// Examples for the guide in docs/ of Material's own Expressive components
// (buttons, split buttons, floating toolbars, the drag handle, the wavy
// progress indicators and the flexible app bars), each between its
// [START name] and [END name]. tools/check_docs.py checks that the guide
// shows them word for word; DocSnippetsExpressiveUiTest renders each.

// ----------------------------------------------------------------- buttons

@Composable
fun ToggleButtonSnippet() {
    // [START toggle_button]
    var starred by remember { mutableStateOf(false) }
    // Round when off, a primary rounded square when on; the corners squeeze
    // while pressed. ElevatedToggleButton, FilledTonalToggleButton and
    // OutlinedToggleButton take the same arguments.
    ToggleButton(
        checked = starred,
        onCheckedChange = { starred = it },
        icon = {
            Icon(
                if (starred) Icons.Rounded.Star else Icons.Rounded.StarBorder,
                contentDescription = null,
            )
        },
    ) {
        Text("Starred")
    }
    // [END toggle_button]
}

@Composable
fun ButtonGroupSnippet(copy: () -> Unit, paste: () -> Unit, share: () -> Unit) {
    // [START button_group]
    // The pressed button grows and its neighbours give way. Buttons that do
    // not fit go into a menu behind a "more" button.
    ButtonGroup(
        overflowIndicator = { menuState -> ButtonGroupDefaults.OverflowIndicator(menuState) },
    ) {
        clickableItem(
            onClick = copy,
            label = "Copy",
            icon = { Icon(Icons.Rounded.ContentCopy, contentDescription = null) },
        )
        clickableItem(
            onClick = paste,
            label = "Paste",
            icon = { Icon(Icons.Rounded.ContentPaste, contentDescription = null) },
        )
        clickableItem(onClick = share, label = "Share")
    }
    // [END button_group]
}

@Composable
fun ConnectedButtonGroupSnippet() {
    // [START connected_button_group]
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
    // [END connected_button_group]
}

// ------------------------------------------------------------ split button

@Composable
fun SplitButtonSnippet(onSend: () -> Unit, onSchedule: () -> Unit, onSaveDraft: () -> Unit) {
    // [START split_button]
    var menuOpen by remember { mutableStateOf(false) }
    Box {
        SplitButtonLayout(
            leadingButton = {
                SplitButtonDefaults.LeadingButton(onClick = onSend) {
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
                    onSchedule()
                },
            )
            DropdownMenuItem(
                text = { Text("Save draft") },
                onClick = {
                    menuOpen = false
                    onSaveDraft()
                },
            )
        }
    }
    // [END split_button]
}

@Composable
fun DropdownMenuSnippet(onShare: () -> Unit) {
    // [START dropdown_menu]
    var open by remember { mutableStateOf(false) }
    var order by remember { mutableStateOf("Date") }
    var totals by remember { mutableStateOf(true) }
    val check: @Composable () -> Unit = {
        Icon(Icons.Rounded.Check, contentDescription = null, Modifier.size(MenuDefaults.LeadingIconSize))
    }
    Box {
        IconButton(onClick = { open = true }) {
            Icon(Icons.Rounded.MoreVert, contentDescription = "More")
        }
        DropdownMenuPopup(expanded = open, onDismissRequest = { open = false }) {
            // Each group is a card, shaped for its place in the menu, as
            // each item is for its place in the group.
            DropdownMenuGroup(shapes = MenuDefaults.groupShape(0, 3)) {
                DropdownMenuItem(
                    onClick = {
                        open = false
                        onShare()
                    },
                    text = { Text("Share") },
                    shape = MenuDefaults.standaloneItemShape,
                )
            }
            Spacer(Modifier.height(MenuDefaults.GroupSpacing))
            DropdownMenuGroup(shapes = MenuDefaults.groupShape(1, 3)) {
                MenuDefaults.DropdownMenuGroupLabel { Text("Sort by") }
                val orders = listOf("Date", "Amount")
                orders.forEachIndexed { index, item ->
                    SelectableDropdownMenuItem(
                        selected = order == item,
                        onClick = {
                            order = item
                            open = false
                        },
                        text = { Text(item) },
                        shapes = MenuDefaults.itemShape(index, orders.size),
                        selectedLeadingIcon = check,
                    )
                }
            }
            Spacer(Modifier.height(MenuDefaults.GroupSpacing))
            DropdownMenuGroup(shapes = MenuDefaults.groupShape(2, 3)) {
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
    // [END dropdown_menu]
}

@Composable
fun RadioButtonSnippet() {
    // [START radio_button]
    var period by remember { mutableStateOf("Monthly") }
    Column(Modifier.selectableGroup()) {
        listOf("Weekly", "Monthly", "Yearly").forEach { item ->
            // The whole row selects, and is read as one.
            Row(
                Modifier
                    .fillMaxWidth()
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
    // [END radio_button]
}

@Composable
fun SwipeToDismissSnippet() {
    // [START swipe_to_dismiss]
    val entries = remember { mutableStateListOf("Coffee", "Lunch", "Taxi") }
    LazyColumn {
        items(entries, key = { it }) { entry ->
            val state = rememberSwipeToDismissBoxState()
            SwipeToDismissBox(
                state = state,
                enableDismissFromStartToEnd = false,
                onDismiss = { entries -= entry },
                backgroundContent = {
                    // Coloured once letting go would delete.
                    val color = when (state.targetValue) {
                        SwipeToDismissBoxValue.Settled -> MaterialTheme.colorScheme.surfaceContainerHighest
                        else -> MaterialTheme.colorScheme.errorContainer
                    }
                    Box(
                        Modifier.fillMaxSize().background(color).padding(horizontal = 24.dp),
                        contentAlignment = Alignment.CenterEnd,
                    ) {
                        Icon(Icons.Rounded.Delete, contentDescription = null)
                    }
                },
                modifier = Modifier.animateItem(), // the rest of the list moves up
            ) {
                ListItem(Modifier.fillMaxWidth()) { Text(entry) }
            }
        }
    }
    // [END swipe_to_dismiss]
}

@OptIn(ExperimentalMaterial3Api::class, ExperimentalMaterial3ExpressiveApi::class)
@Composable
fun SliderSnippet() {
    // [START slider]
    val balance = remember { SliderState(value = 0f, trackRange = -1f..1f) }
    val volume = remember { SliderState(value = 0.4f) }
    Column {
        // The bar grows from the middle to either side.
        Slider(
            state = balance,
            onValueChange = { balance.value = it },
            track = { SliderDefaults.CenteredTrack(it) },
        )
        VerticalSlider(
            state = volume,
            onValueChange = { volume.value = it },
            modifier = Modifier.height(200.dp),
            topToBottom = false, // louder is up
        )
    }
    // [END slider]
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun RichTooltipSnippet(onLearnMore: () -> Unit) {
    // [START rich_tooltip]
    val state = rememberTooltipState(isPersistent = true) // time to reach the action
    val scope = rememberCoroutineScope()
    TooltipBox(
        positionProvider = TooltipDefaults.rememberTooltipPositionProvider(TooltipAnchorPosition.Above),
        tooltip = {
            RichTooltip(
                title = { Text("Budget left") },
                action = {
                    TextButton(
                        onClick = {
                            state.dismiss()
                            onLearnMore()
                        },
                    ) {
                        Text("Learn more")
                    }
                },
            ) {
                Text("What is left of this month's budget.")
            }
        },
        state = state,
        hasAction = true,
    ) {
        // A tap shows it too, not only a long press.
        IconButton(onClick = { scope.launch { state.show() } }) {
            Icon(Icons.Rounded.Info, contentDescription = "About")
        }
    }
    // [END rich_tooltip]
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun BottomSheetScaffoldSnippet(tracks: List<String>) {
    // [START bottom_sheet_scaffold]
    val state = rememberBottomSheetScaffoldState()
    val scope = rememberCoroutineScope()
    val navigationBar = WindowInsets.navigationBars.asPaddingValues().calculateBottomPadding()
    BottomSheetScaffold(
        sheetContent = {
            LazyColumn { // the list drags the sheet too
                items(tracks) { ListItem(Modifier.fillMaxWidth()) { Text(it) } }
            }
        },
        scaffoldState = state,
        // The handle's 48 and a line, clear of the navigation bar.
        sheetPeekHeight = 96.dp + navigationBar,
    ) { padding ->
        Box(Modifier.fillMaxSize().padding(padding), contentAlignment = Alignment.Center) {
            Button(onClick = { scope.launch { state.bottomSheetState.expand() } }) {
                Text("Show the queue")
            }
        }
    }
    // [END bottom_sheet_scaffold]
}

@Composable
fun TabsSnippet() {
    // [START tabs]
    val tabs = listOf("Expenses", "Income", "Transfers")
    val pager = rememberPagerState { tabs.size }
    val scope = rememberCoroutineScope()
    Column {
        PrimaryTabRow(selectedTabIndex = pager.currentPage) {
            tabs.forEachIndexed { index, tab ->
                Tab(
                    selected = pager.currentPage == index,
                    onClick = { scope.launch { pager.animateScrollToPage(index) } },
                    text = { Text(tab) },
                )
            }
        }
        HorizontalPager(pager, Modifier.weight(1f)) { page ->
            Box(Modifier.fillMaxSize(), contentAlignment = Alignment.Center) {
                Text("No ${tabs[page].lowercase()}")
            }
        }
    }
    // [END tabs]
}

@OptIn(ExperimentalMaterial3Api::class, ExperimentalMaterial3ExpressiveApi::class)
@Composable
fun PullToRefreshSnippet(entries: List<String>, reload: suspend () -> Unit) {
    // [START pull_to_refresh]
    var refreshing by remember { mutableStateOf(false) }
    val state = rememberPullToRefreshState()
    val scope = rememberCoroutineScope()
    PullToRefreshBox(
        isRefreshing = refreshing,
        onRefresh = {
            scope.launch {
                refreshing = true
                try {
                    reload()
                } finally {
                    refreshing = false
                }
            }
        },
        state = state,
        indicator = {
            // Leave this out for the arrow and spinner.
            PullToRefreshDefaults.LoadingIndicator(
                state = state,
                isRefreshing = refreshing,
                modifier = Modifier.align(Alignment.TopCenter),
            )
        },
    ) {
        LazyColumn(Modifier.fillMaxSize()) {
            items(entries) { entry -> ListItem { Text(entry) } }
        }
    }
    // [END pull_to_refresh]
}

@Composable
fun SplitButtonSizesSnippet(onShare: () -> Unit) {
    // [START split_button_sizes]
    var expanded by remember { mutableStateOf(false) }
    // Both buttons get the medium height, and that size's shapes, padding,
    // icon sizes and type.
    val height = SplitButtonDefaults.MediumContainerHeight
    SplitButtonLayout(
        leadingButton = {
            SplitButtonDefaults.TonalLeadingButton(
                onClick = onShare,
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
    // [END split_button_sizes]
}

// ------------------------------------------------------- floating toolbars

@Composable
fun FloatingToolbarSnippet(onUndo: () -> Unit, onFormat: () -> Unit, onShare: () -> Unit) {
    // [START floating_toolbar]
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
                IconButton(onClick = onUndo) {
                    Icon(Icons.AutoMirrored.Filled.Undo, contentDescription = "Undo")
                }
            },
        ) {
            IconButton(onClick = onFormat) {
                Icon(Icons.Filled.FormatBold, contentDescription = "Bold")
            }
            IconButton(onClick = onShare) {
                Icon(Icons.Filled.Share, contentDescription = "Share")
            }
        }
    }
    // [END floating_toolbar]
}

@Composable
fun FloatingToolbarFabSnippet(onCompose: () -> Unit, onArchive: () -> Unit) {
    // [START floating_toolbar_fab]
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
                FloatingToolbarDefaults.VibrantFloatingActionButton(onClick = onCompose) {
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
            IconButton(onClick = onArchive) {
                Icon(Icons.Outlined.Archive, contentDescription = "Archive")
            }
            IconButton(onClick = {}) {
                Icon(Icons.AutoMirrored.Outlined.Label, contentDescription = "Label")
            }
        }
    }
    // [END floating_toolbar_fab]
}

// ------------------------------------------------------------- drag handle

@Composable
fun VerticalDragHandleSnippet() {
    // [START vertical_drag_handle]
    // The list pane's share of the width.
    var split by remember { mutableFloatStateOf(0.5f) }
    BoxWithConstraints {
        val listWidth = maxWidth * split
        val widthPx = constraints.maxWidth.toFloat()
        // The handle draws its pressed and dragged looks from the drag's
        // interactions.
        val interactionSource = remember { MutableInteractionSource() }
        Row(verticalAlignment = Alignment.CenterVertically) {
            Text("Inbox", Modifier.width(listWidth))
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
            Text("Message", Modifier.weight(1f))
        }
    }
    // [END vertical_drag_handle]
}

// ---------------------------------------------------------- wavy progress

@Composable
fun LinearWavyProgressSnippet(downloaded: Float?) {
    // [START wavy_progress_linear]
    // downloaded: null until the size is known, then 0 to 1.
    val label = Modifier.semantics { contentDescription = "Downloading" }
    if (downloaded == null) {
        LinearWavyProgressIndicator(modifier = label)
    } else {
        // The indicator jumps between values; ease each step.
        val progress by animateFloatAsState(
            targetValue = downloaded,
            animationSpec = WavyProgressIndicatorDefaults.ProgressAnimationSpec,
        )
        LinearWavyProgressIndicator(progress = { progress }, modifier = label)
    }
    // [END wavy_progress_linear]
}

@Composable
fun CircularWavyProgressSnippet(synced: Float?) {
    // [START wavy_progress_circular]
    // synced: null while the count is unknown, then 0 to 1.
    val label = Modifier.semantics { contentDescription = "Syncing" }
    if (synced == null) {
        CircularWavyProgressIndicator(modifier = label)
    } else {
        CircularWavyProgressIndicator(progress = { synced }, modifier = label)
    }
    // [END wavy_progress_circular]
}

// --------------------------------------------------------------- app bars

@Composable
fun TopAppBarSubtitleSnippet(onBack: () -> Unit, onSearch: () -> Unit) {
    // [START top_app_bar_subtitle]
    // Turns surfaceContainer when the list scrolls under it.
    val scrollBehavior = TopAppBarDefaults.pinnedScrollBehavior()
    Scaffold(
        modifier = Modifier.nestedScroll(scrollBehavior.nestedScrollConnection),
        topBar = {
            TopAppBar(
                title = { Text("Inbox") },
                subtitle = { Text("3 unread") },
                titleHorizontalAlignment = Alignment.CenterHorizontally,
                navigationIcon = {
                    IconButton(onClick = onBack) {
                        Icon(Icons.AutoMirrored.Filled.ArrowBack, contentDescription = "Back")
                    }
                },
                actions = {
                    IconButton(onClick = onSearch) {
                        Icon(Icons.Filled.Search, contentDescription = "Search")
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
    // [END top_app_bar_subtitle]
}

@Composable
fun MediumFlexibleTopAppBarSnippet(onBack: () -> Unit) {
    // [START medium_flexible_top_app_bar]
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
    // [END medium_flexible_top_app_bar]
}

@Composable
fun LargeFlexibleTopAppBarSnippet() {
    // [START large_flexible_top_app_bar]
    // Collapses as the page scrolls up, and comes back as soon as it
    // scrolls down.
    val scrollBehavior = TopAppBarDefaults.enterAlwaysScrollBehavior()
    Scaffold(
        modifier = Modifier.nestedScroll(scrollBehavior.nestedScrollConnection),
        topBar = {
            LargeFlexibleTopAppBar(
                title = { Text("Photos") },
                subtitle = { Text("Shared with you") },
                titleHorizontalAlignment = Alignment.CenterHorizontally,
                scrollBehavior = scrollBehavior,
            )
        },
    ) { padding ->
        Column(Modifier.fillMaxSize().padding(padding).verticalScroll(rememberScrollState())) {
            Spacer(Modifier.height(2000.dp))
        }
    }
    // [END large_flexible_top_app_bar]
}

@Composable
fun AppBarRowSnippet(onEdit: () -> Unit, onShare: () -> Unit, onDelete: () -> Unit) {
    // [START app_bar_row]
    var starred by remember { mutableStateOf(false) }
    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text("Note") },
                actions = {
                    // Two items and the overflow indicator: Share and Delete go
                    // into its menu.
                    AppBarRow(maxItemCount = 3) {
                        clickableItem(
                            onClick = onEdit,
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
                            onClick = onShare,
                            icon = { Icon(Icons.Filled.Share, contentDescription = "Share") },
                            label = "Share",
                        )
                        clickableItem(
                            onClick = onDelete,
                            icon = { Icon(Icons.Filled.Delete, contentDescription = "Delete") },
                            label = "Delete",
                        )
                    }
                },
            )
        },
    ) {}
    // [END app_bar_row]
}

@Composable
fun AppBarColumnSnippet(onZoomIn: () -> Unit, onZoomOut: () -> Unit, onLayers: () -> Unit) {
    // [START app_bar_column]
    // What does not fit in 120dp goes into the overflow menu.
    AppBarColumn(Modifier.height(120.dp)) {
        clickableItem(
            onClick = onZoomIn,
            icon = { Icon(Icons.Filled.ZoomIn, contentDescription = "Zoom in") },
            label = "Zoom in",
        )
        clickableItem(
            onClick = onZoomOut,
            icon = { Icon(Icons.Filled.ZoomOut, contentDescription = "Zoom out") },
            label = "Zoom out",
        )
        clickableItem(
            onClick = onLayers,
            icon = { Icon(Icons.Filled.Layers, contentDescription = "Layers") },
            label = "Layers",
        )
    }
    // [END app_bar_column]
}
