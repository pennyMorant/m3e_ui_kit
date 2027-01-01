import M3EUIKit
import SwiftUI

/// The gallery's pages, by name and by family.
@MainActor
enum GalleryPages {
    /// Every page's name, in order: what `tools/swift_gallery.sh` shoots.
    static let names = [
        "1-forms", "2-forms-list", "3-controls", "4-states", "5-display", "6-loading",
        "7-shell", "8-snack-bar", "9-sheet", "10-dialog", "11-loading-screen",
        "12-cards", "13-carousels", "14-fab-menu", "15-tab-stack", "16-navigation", "17-theme",
    ]

    /// A page as the list shows it.
    struct Entry {
        let name: String
        let title: String
        let subtitle: String
        let systemImage: String

        init(_ name: String, _ title: String, _ subtitle: String, _ systemImage: String) {
            self.name = name
            self.title = title
            self.subtitle = subtitle
            self.systemImage = systemImage
        }
    }

    static let families: [(title: String, pages: [Entry])] = [
        ("Input", [
            Entry("1-forms", "Forms", "Cards, rows, fields, a stepped slider", "square.and.pencil"),
            Entry("2-forms-list", "Rows in a List", "The kit's rows in iOS's own list", "list.bullet"),
            Entry("3-controls", "Controls", "Segments, pills, a range, the button", "switch.2"),
        ]),
        ("Content", [
            Entry("5-display", "Figures", "Amounts, stats, a chart, progress", "chart.bar.fill"),
            Entry("12-cards", "Cards and badges", "Pressable, staggered, divided", "rectangle.stack.fill"),
            Entry("13-carousels", "Carousels", "Multi-browse, hero, uncontained", "rectangle.split.3x1.fill"),
            Entry("4-states", "States", "Empty, failed, failed in part", "tray.fill"),
            Entry("6-loading", "Skeleton", "A page that is loading", "rectangle.dashed"),
            Entry("11-loading-screen", "Loading screen", "An app that is starting", "hourglass"),
        ]),
        ("Navigation", [
            Entry("7-shell", "Shell", "Tab bar, app bar, add button, snack bar", "iphone"),
            Entry("14-fab-menu", "FAB menu", "A button that opens its actions", "plus.circle.fill"),
            Entry("15-tab-stack", "Sliding tabs", "Pages that slide on a spring", "rectangle.on.rectangle"),
            Entry("16-navigation", "Any window", "A tab bar, or a sidebar on iPad", "sidebar.left"),
        ]),
        ("Messages", [
            Entry("9-sheet", "Sheets", "A bottom sheet and an option sheet", "rectangle.bottomhalf.filled"),
            Entry("10-dialog", "Dialog", "A question before something is lost", "exclamationmark.bubble.fill"),
        ]),
        ("Kit", [
            Entry("17-theme", "Theme", "Light or dark, the tint, haptics", "paintpalette.fill"),
        ]),
    ]

    @ViewBuilder
    static func page(_ name: String) -> some View {
        switch name {
        case "1-forms": FormsPage()
        case "2-forms-list": FormsListPage()
        case "3-controls": ControlsPage()
        case "4-states": StatesPage()
        case "5-display": DisplayPage()
        case "6-loading": LoadingPage()
        case "7-shell": ShellPage()
        // The snack bar and the FAB both float over the bottom, in every
        // kit, and the app keeps them apart: here one page each.
        case "8-snack-bar": ShellPage(showsFab: false, showsSnackBar: true)
        case "9-sheet": SheetsPage()
        case "10-dialog": DialogPage()
        case "11-loading-screen": LoadingScreenPage()
        case "12-cards": CardsPage()
        case "13-carousels": CarouselsPage()
        case "14-fab-menu": FabMenuPage()
        case "15-tab-stack": TabStackPage()
        case "16-navigation": NavigationPage()
        case "17-theme": ThemePage()
        default: Text(verbatim: "No page \(name)")
        }
    }
}

// MARK: - Input

private struct FormsPage: View {
    @State private var summary = true
    @State private var amount = "12.50"
    @State private var note = "Lunch with Sam"
    @State private var pin = "1234"
    @State private var pinShown = false
    @State private var alert = 80.0

    var body: some View {
        GalleryScroll("Forms") {
            M3EFormCard("Account", footer: Text("Synced a minute ago")) {
                M3ESettingRow("Currency", value: Text("USD"), systemImage: "dollarsign.circle.fill") {}
                M3ESettingRow("Categories", subtitle: Text("12 in use"), systemImage: "square.grid.2x2.fill", iconTint: .orange) {}
                M3EToggleRow("Daily summary", subtitle: Text("At 9 pm"), systemImage: "bell.fill", iconTint: .red, isOn: $summary)
            }
            M3EFormCard("New entry") {
                M3EAmountField("Amount", text: $amount)
                M3EInputField("Note", text: $note, supportingText: Text("Shown on the receipt"))
                M3EInputField("PIN", text: $pin, isSecure: !pinShown) {
                    Button(pinShown ? "Hide PIN" : "Show PIN", systemImage: pinShown ? "eye.slash" : "eye") {
                        pinShown.toggle()
                    }
                    .labelStyle(.iconOnly)
                }
            }
            M3EStepSliderCard("Budget alert", value: $alert, in: 0...100, step: 10, subtitle: Text("Warn me when I reach it")) { "\(Int($0))%" }
        }
    }
}

private struct FormsListPage: View {
    @State private var summary = false
    @Environment(\.galleryClose) private var close

    var body: some View {
        NavigationStack {
            List {
                Section("Account") {
                    M3ESettingRow("Currency", value: Text("USD"), systemImage: "dollarsign.circle.fill") {}
                    M3EToggleRow("Daily summary", systemImage: "bell.fill", iconTint: .red, isOn: $summary)
                }
                M3ESegmentedCardList {
                    M3ESettingRow("Export", systemImage: "square.and.arrow.up.fill", iconTint: .blue) {}
                    M3ESettingRow("Backup", value: Text("Today"), systemImage: "icloud.fill", iconTint: .cyan) {}
                }
            }
            .navigationTitle("Settings")
            .toolbar { GalleryCloseItem(close: close) }
        }
    }
}

private struct ControlsPage: View {
    @State private var period = 1
    @State private var kind = "income"
    @State private var currency = "EUR"
    @State private var week = "Month"
    @State private var tile = "USD"
    @State private var isExpanded = true
    @State private var price = 100.0...350.0
    @State private var isSaving = false

    var body: some View {
        GalleryScroll("Controls") {
            M3EPillSegmentedControl(selection: $period, items: [
                M3EPillSegmentItem("Day", value: 0),
                M3EPillSegmentItem("Week", value: 1),
                M3EPillSegmentItem("Month", value: 2),
            ])
            M3EPillSegmentedControl(selection: $kind, items: [
                M3EPillSegmentItem("Expense", value: "expense"),
                M3EPillSegmentItem("Income", value: "income"),
                M3EPillSegmentItem("Transfer", value: "transfer"),
            ])
            M3ESelectablePillGroup(["USD", "EUR", "CNY", "JPY", "GBP"], selection: $currency) { Text($0) }
            HStack(spacing: 8) {
                ForEach(["Week", "Month", "Year"], id: \.self) { option in
                    M3ESelectablePillChip(option, isSelected: week == option, style: .filledSelectedOutlineRest) {
                        week = option
                    }
                }
            }
            M3EExpandablePillTile(
                "Currency",
                subtitle: "For new entries",
                systemImage: "dollarsign.circle.fill",
                items: ["USD", "EUR", "CNY"],
                selection: $tile,
                selectedBadgeLabel: Text(tile),
                isExpanded: $isExpanded
            ) { Text($0) }
            .background(Color(uiColor: .secondarySystemGroupedBackground), in: M3ERadius.cardShape)
            M3ERangeSlider("Price", range: $price, in: 0...500, step: 10) { "$\(Int($0))" }
            M3EConfirmButton(isSaving ? "Saving" : "Save entry", isLoading: isSaving) {
                isSaving = true
                Task {
                    try? await Task.sleep(for: .seconds(2))
                    isSaving = false
                }
            }
        }
    }
}

// MARK: - Content

private struct DisplayPage: View {
    private let week = [("Mon", 12.0), ("Tue", 20), ("Wed", 8), ("Thu", 31), ("Fri", 18), ("Sat", 42), ("Sun", 25)]
        .map { M3EBarDatum(label: $0.0, value: $0.1, formattedValue: "$\(Int($0.1)).00") }
    @State private var day = 5
    @State private var spent: Decimal = 1240.5
    @State private var share = 0.6

    var body: some View {
        GalleryScroll("Figures") {
            M3ECurrencyText(spent, currencyCode: "USD")
                .font(.system(.largeTitle, design: .rounded).bold())
                .frame(maxWidth: .infinity)
            HStack(alignment: .top, spacing: 12) {
                M3EStatBentoCard("Spent", amount: spent, currencyCode: "USD", systemImage: "creditcard.fill", trend: "+4%") {
                    spent += 25
                }
                M3EStatBentoCard("Saved", amount: 320, currencyCode: "USD", systemImage: "leaf.fill", tone: .positive, trend: "-2%", isNegativeTrend: true)
            }
            M3ECapsuleBarChart(week, selection: $day)
            HStack(spacing: 24) {
                M3EAnimatedRingProgress(value: share, size: 120, lineWidth: 18) {
                    Text(share, format: .percent.precision(.fractionLength(0))).font(.headline)
                }
                VStack(spacing: 20) {
                    M3EGappedLinearProgress(value: share)
                    Button("Go on") { share = share >= 1 ? 0 : min(share + 0.2, 1) }
                        .buttonStyle(.bordered)
                }
            }
        }
    }
}

private struct CardsPage: View {
    @State private var presses = 0
    @State private var round = 0
    @Environment(\.m3eTypography) private var type

    var body: some View {
        GalleryScroll("Cards and badges") {
            GallerySection("Pressable card") {
                M3EPressableCard { presses += 1 } content: {
                    VStack(alignment: .leading) {
                        Text("Budget").font(type.cardTitle)
                        Text("Pressed \(presses) times").font(type.supporting)
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            GallerySection("Icon badges") {
                HStack(spacing: 12) {
                    M3EIconBadge(systemImage: "fork.knife")
                    M3EIconBadge(systemImage: "star.fill", tint: .orange)
                    M3EIconBadge(systemImage: "leaf.fill", tint: .green)
                    M3EIconBadge(systemImage: "airplane", tint: .blue)
                }
            }
            GallerySection("Dashed line") {
                HStack {
                    Text("Ticket").frame(maxWidth: .infinity)
                    M3EDashedVerticalLine()
                    Text("Gate 7").frame(maxWidth: .infinity)
                }
                .frame(height: 72)
                .background(Color(uiColor: .secondarySystemGroupedBackground), in: M3ERadius.cardShape)
            }
            GallerySection("Staggered entrance") {
                VStack(spacing: 8) {
                    ForEach(Array(["Coffee", "Bus", "Lunch", "Books"].enumerated()), id: \.offset) { index, entry in
                        M3EStaggeredEntrance(index: index, delayPerItem: 0.08) {
                            Text(entry)
                                .padding(16)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color(uiColor: .secondarySystemGroupedBackground), in: M3ERadius.tileShape)
                        }
                    }
                }
                .id(round) // new to the page, they enter again
                Button("Enter again") { round += 1 }.buttonStyle(.bordered)
            }
            GallerySection("Placeholder") {
                M3EPulseBox(height: 72)
            }
        }
    }
}

private struct CarouselsPage: View {
    private struct Album: Identifiable {
        let id: Int
        let name: String
        var color: Color { [.blue, .purple, .orange, .teal, .pink, .green][id % 6] }
    }

    /// Stays in sight, and fades as its item narrows.
    private struct Caption: View {
        let name: String
        @Environment(\.m3eCarouselItem) private var item

        var body: some View {
            Text(name)
                .bold()
                .foregroundStyle(.white)
                .lineLimit(1)
                .fixedSize()
                .padding()
                .opacity(item.shownFraction)
                .padding(.leading, item.inset)
        }
    }

    private let albums = ["Coast", "Forest", "Desert", "Glacier", "Canyon", "Meadow", "Harbour", "Dunes"]
        .enumerated().map { Album(id: $0, name: $1) }
    @State private var shown = [0, 0, 0]

    var body: some View {
        GalleryScroll("Carousels") {
            GallerySection("Multi-browse") { carousel(.multiBrowse(), 0) }
            GallerySection("Hero") { carousel(.hero, 1) }
            GallerySection("Uncontained") { carousel(.uncontained(), 2) }
        }
    }

    private func carousel(_ style: M3ECarouselStyle, _ index: Int) -> some View {
        M3ECarousel(albums, style: style, selection: $shown[index]) { album in
            Rectangle()
                .fill(album.color.gradient)
                .overlay(alignment: .bottomLeading) { Caption(name: album.name) }
                .accessibilityElement()
                .accessibilityLabel(album.name)
        }
        .frame(height: 180)
    }
}

private struct StatesPage: View {
    @State private var tries = 0

    var body: some View {
        GalleryScroll("States") {
            M3EEmptyStateCard("No entries yet", systemImage: "tray", description: Text("Entries you add show here."), actionTitle: "Add entry") {}
            M3EErrorStateCard("Couldn't sync", description: Text("Tried \(tries) times. Check your connection.")) { tries += 1 }
            M3EInlineErrorCard("Couldn't load exchange rates") { tries += 1 }
        }
    }
}

private struct LoadingPage: View {
    @Environment(\.galleryClose) private var close

    var body: some View {
        NavigationStack {
            M3EPageSkeleton()
                .background(Color(uiColor: .systemGroupedBackground))
                .toolbar { GalleryCloseItem(close: close) }
        }
    }
}

private struct LoadingScreenPage: View {
    @Environment(\.galleryClose) private var close

    var body: some View {
        NavigationStack {
            M3EAppLoadingScreen().toolbar { GalleryCloseItem(close: close) }
        }
    }
}

// MARK: - Navigation

private let destinations = [
    M3ENavDestination("Home", systemImage: "house", selectedSystemImage: "house.fill"),
    M3ENavDestination("Stats", systemImage: "chart.bar", selectedSystemImage: "chart.bar.fill"),
    M3ENavDestination("Settings", systemImage: "gearshape", selectedSystemImage: "gearshape.fill"),
]

private struct ShellPage: View {
    var showsFab = true
    @State var showsSnackBar = false
    @State private var tab = 0
    @State private var query = ""
    @State private var entries = ["Groceries", "Rent", "Coffee", "Train"]
    @Environment(\.galleryClose) private var close

    var body: some View {
        M3EShellNavBar(selection: $tab, destinations: destinations) { index in
            NavigationStack {
                List {
                    Section {
                        M3ESearchBar(text: $query)
                            .listRowBackground(Color.clear)
                            .listRowInsets(EdgeInsets())
                    }
                    ForEach(entries.filter { query.isEmpty || $0.localizedStandardContains(query) }, id: \.self) { item in
                        M3ESettingRow(LocalizedStringKey(item), value: Text("$12.00"), systemImage: "cart.fill") {}
                    }
                }
                .m3eShellAppBar(["Home", "Stats", "Settings"][index]) {
                    Button("Shuffle", systemImage: "shuffle") { withAnimation { entries.shuffle() } }
                }
                .toolbar { GalleryCloseItem(close: close) }
                .overlay(alignment: .bottomTrailing) {
                    if showsFab, !showsSnackBar {
                        M3EAddFab("Add entry") {
                            entries.insert("Entry \(entries.count + 1)", at: 0)
                            showsSnackBar = true
                        }
                        .padding(16)
                    }
                }
            }
            // On the tab's content, so it floats above the tab bar.
            .m3eFloatingSnackBar(
                isPresented: $showsSnackBar, message: "Entry saved",
                systemImage: "checkmark.circle.fill", actionLabel: Text("Undo"),
                action: { if entries.count > 4 { entries.removeFirst() } },
                duration: showsFab ? .seconds(4) : nil
            )
        }
    }
}

private struct FabMenuPage: View {
    @State private var added = "Nothing added yet"
    @Environment(\.galleryClose) private var close

    var body: some View {
        NavigationStack {
            Text(added)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(uiColor: .systemGroupedBackground))
                .overlay(alignment: .bottomTrailing) {
                    M3EExpandableFab(actions: [
                        M3EFabAction("Expense", systemImage: "cart") { added = "Added an expense" },
                        M3EFabAction("Income", systemImage: "banknote") { added = "Added an income" },
                        M3EFabAction("Transfer", systemImage: "arrow.left.arrow.right") { added = "Added a transfer" },
                    ])
                }
                .m3eSecondaryAppBar("FAB menu", showsBackButton: false)
                .toolbar { GalleryCloseItem(close: close) }
        }
    }
}

private struct TabStackPage: View {
    private struct Counter: View {
        let title: String
        @State private var count = 0

        var body: some View {
            VStack(spacing: 16) {
                Text(title).font(.largeTitle.bold())
                Button("Counted \(count)") { count += 1 }.buttonStyle(.borderedProminent)
                Text("Each page keeps its count while another shows.")
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(24)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private let titles = ["Day", "Week", "Month"]
    @State private var index = 0
    @Environment(\.galleryClose) private var close

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                M3EPillSegmentedControl(
                    selection: $index,
                    items: titles.enumerated().map { M3EPillSegmentItem($1, value: $0) }
                )
                .padding(16)
                M3ESpringSlideTabStack(currentIndex: index, tabCount: titles.count) { Counter(title: titles[$0]) }
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .m3eSecondaryAppBar("Sliding tabs", showsBackButton: false)
            .toolbar { GalleryCloseItem(close: close) }
        }
    }
}

private struct NavigationPage: View {
    @State private var tab = 0
    @Environment(\.galleryClose) private var close

    var body: some View {
        M3ENavigationSuiteScaffold(selection: $tab, destinations: destinations) { index in
            NavigationStack {
                destinations[index].label
                    .font(.largeTitle.bold())
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color(uiColor: .systemGroupedBackground))
                    .toolbar { GalleryCloseItem(close: close) }
            }
        }
    }
}

// MARK: - Messages

/// Opens its bottom sheet as the page shows.
private struct SheetsPage: View {
    private let orders = ["Date", "Amount", "Category"]
    @State private var isFiltering = false
    @State private var isSorting = false
    @State private var filter = "Food"
    @State private var order = "Date"

    var body: some View {
        GalleryScroll("Sheets") {
            Button("Filter: \(filter)") { isFiltering = true }.buttonStyle(.bordered)
            Button("Sort by: \(order)") { isSorting = true }.buttonStyle(.bordered)
                .m3eOptionSheet("Sort by", isPresented: $isSorting, items: orders, selection: $order) { Text($0) }
        }
        .m3eBottomSheet("Filter entries", isPresented: $isFiltering, subtitle: "Pick what to show") {
            M3ESelectablePillGroup(["All", "Food", "Travel", "Home"], selection: $filter) { Text($0) }
        }
        .task { isFiltering = true }
    }
}

/// Opens its dialog as the page shows.
private struct DialogPage: View {
    @State private var isAsking = false
    @State private var isDeleted = false

    var body: some View {
        GalleryScroll("Dialog") {
            Text(isDeleted ? "The entry is gone." : "One entry.")
            Button("Delete entry", role: .destructive) { isAsking = true }.buttonStyle(.bordered)
        }
        .m3eConfirmDialog("Delete entry?", isPresented: $isAsking, confirmTitle: "Delete", isDestructive: true) {
            isDeleted = true
        } message: {
            Text("This can't be undone.")
        }
        .task { isAsking = true }
    }
}

// MARK: - Kit

private struct ThemePage: View {
    private let tints: [(name: String, color: Color)] = [
        ("Brand", M3ETheme.brandColor), ("Blue", .blue), ("Purple", .purple), ("Orange", .orange),
    ]
    @State private var haptics = M3EHaptics.shared.isEnabled
    @Environment(GalleryTheme.self) private var theme
    @Environment(\.m3eTypography) private var type
    @Environment(\.m3eColors) private var colors

    var body: some View {
        @Bindable var theme = theme
        let tint = Binding {
            tints.first { $0.color == theme.tint }?.name ?? tints[0].name
        } set: { name in
            theme.tint = tints.first { $0.name == name }?.color ?? M3ETheme.brandColor
        }
        GalleryScroll("Theme") {
            GallerySection("Appearance") {
                M3EPillSegmentedControl(selection: $theme.mode, items: [
                    M3EPillSegmentItem("System", value: M3EThemeMode.system),
                    M3EPillSegmentItem("Light", value: .light),
                    M3EPillSegmentItem("Dark", value: .dark),
                ])
            }
            GallerySection("Tint") {
                M3ESelectablePillGroup(tints.map(\.name), selection: tint) { Text($0) }
            }
            GallerySection("The kit's colours and type") {
                VStack(alignment: .leading, spacing: 4) {
                    Text("This month").font(type.supporting)
                    Text("1,240.00").font(type.heroMetric)
                }
                .padding(20)
                .frame(maxWidth: .infinity, alignment: .leading)
                .foregroundStyle(colors.onHeroSurface)
                .background(colors.heroSurface, in: M3ERadius.cardShape)
            }
            GallerySection("Haptics") {
                M3EFormCard("On a device") {
                    M3EToggleRow("Haptic feedback", systemImage: "hand.tap.fill", isOn: $haptics)
                }
                HStack {
                    Button("Light") { M3EHaptics.shared.lightImpact() }
                    Button("Medium") { M3EHaptics.shared.mediumImpact() }
                    Button("Heavy") { M3EHaptics.shared.heavyImpact() }
                }
                .buttonStyle(.bordered)
            }
        }
        .onChange(of: haptics) { M3EHaptics.shared.isEnabled = haptics }
    }
}
