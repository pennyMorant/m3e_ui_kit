import M3EUIKit
import SwiftUI

/// The gallery's pages, by name: the kit's components as an app shows them.
@MainActor
enum GalleryPages {
    /// Every page's name, in order.
    static let names = [
        "1-forms", "2-forms-list", "3-controls", "4-states", "5-display", "6-loading",
        "7-shell", "8-snack-bar", "9-sheet", "10-dialog", "11-loading-screen",
    ]

    @ViewBuilder
    static func page(_ name: String) -> some View {
        switch name {
        case "1-forms": forms()
        case "2-forms-list": formsInAList()
        case "3-controls": controls()
        case "4-states": states()
        case "5-display": display()
        case "6-loading": loading()
        case "7-shell": shell()
        // The snack bar and the FAB both float over the bottom, in every
        // kit, and the app keeps them apart: here one page each.
        case "8-snack-bar": shell(showsFab: false, showsSnackBar: true)
        case "9-sheet": GallerySheetPage()
        case "10-dialog": GalleryDialogPage()
        case "11-loading-screen": M3EAppLoadingScreen()
        default: Text(verbatim: "No page \(name)")
        }
    }

    @ViewBuilder static func forms() -> some View {
        ScrollView {
            VStack(spacing: 24) {
                M3EFormCard("Account", footer: Text("Synced a minute ago")) {
                    M3ESettingRow("Currency", value: Text("USD"), systemImage: "dollarsign.circle.fill") {}
                    M3ESettingRow("Categories", subtitle: Text("12 in use"), systemImage: "square.grid.2x2.fill", iconTint: .orange) {}
                    M3EToggleRow("Daily summary", subtitle: Text("At 9 pm"), systemImage: "bell.fill", iconTint: .red, isOn: .constant(true))
                }
                M3EFormCard("New entry") {
                    M3EAmountField("Amount", text: .constant("12.50"))
                    M3EInputField("Note", text: .constant("Lunch with Sam"), supportingText: Text("Shown on the receipt"))
                }
                M3EStepSliderCard("Budget alert", value: .constant(80), in: 0...100, step: 10, subtitle: Text("Warn me when I reach it")) { "\(Int($0))%" }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 24)
        }
        .background(Color(uiColor: .systemGroupedBackground))
    }

    @ViewBuilder static func formsInAList() -> some View {
        NavigationStack {
            List {
                Section("Account") {
                    M3ESettingRow("Currency", value: Text("USD"), systemImage: "dollarsign.circle.fill") {}
                    M3EToggleRow("Daily summary", systemImage: "bell.fill", iconTint: .red, isOn: .constant(false))
                }
                M3ESegmentedCardList {
                    M3ESettingRow("Export", systemImage: "square.and.arrow.up.fill", iconTint: .blue) {}
                    M3ESettingRow("Backup", value: Text("Today"), systemImage: "icloud.fill", iconTint: .cyan) {}
                }
            }
            .navigationTitle("Settings")
        }
    }

    @ViewBuilder static func controls() -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                M3EPillSegmentedControl(selection: .constant(1), items: [
                    M3EPillSegmentItem("Day", value: 0),
                    M3EPillSegmentItem("Week", value: 1),
                    M3EPillSegmentItem("Month", value: 2),
                ])
                M3EPillSegmentedControl(selection: .constant("income"), items: [
                    M3EPillSegmentItem("Expense", value: "expense"),
                    M3EPillSegmentItem("Income", value: "income"),
                    M3EPillSegmentItem("Transfer", value: "transfer"),
                ])
                M3ESelectablePillGroup(["USD", "EUR", "CNY", "JPY", "GBP"], selection: .constant("EUR")) { Text($0) }
                M3EExpandablePillTile(
                    "Currency",
                    subtitle: "For new entries",
                    systemImage: "dollarsign.circle.fill",
                    items: ["USD", "EUR", "CNY"],
                    selection: .constant("USD"),
                    selectedBadgeLabel: Text("USD"),
                    isExpanded: .constant(true)
                ) { Text($0) }
                .background(Color(uiColor: .secondarySystemGroupedBackground), in: M3ERadius.cardShape)
                M3ERangeSlider("Price", range: .constant(100...350), in: 0...500)
                M3ECarousel((0..<6).map(GalleryAlbum.init), style: .hero, selection: .constant(1)) { album in
                    Rectangle().fill(album.color.gradient)
                }
                .frame(height: 140)
                M3EConfirmButton("Save entry") {}
                M3EConfirmButton("Saving", isLoading: true) {}
            }
            .padding(16)
        }
        .background(Color(uiColor: .systemGroupedBackground))
    }

    @ViewBuilder static func states() -> some View {
        ScrollView {
            VStack(spacing: 16) {
                M3EEmptyStateCard("No entries yet", systemImage: "tray", description: Text("Entries you add show here."), actionTitle: "Add entry") {}
                M3EErrorStateCard("Couldn't sync", description: Text("Check your connection and try again.")) {}
                M3EInlineErrorCard("Couldn't load exchange rates") {}
            }
            .padding(16)
        }
        .background(Color(uiColor: .systemGroupedBackground))
    }

    @ViewBuilder static func display() -> some View {
    let week = [("Mon", 12.0), ("Tue", 20), ("Wed", 8), ("Thu", 31), ("Fri", 18), ("Sat", 42), ("Sun", 25)]
        .map { M3EBarDatum(label: $0.0, value: $0.1, formattedValue: "$\(Int($0.1)).00") }
        ScrollView {
            VStack(spacing: 16) {
                M3ECurrencyText(1240.5, currencyCode: "USD")
                    .font(.system(.largeTitle, design: .rounded).bold())
                HStack(spacing: 12) {
                    M3EStatBentoCard("Spent", amount: 1240.5, currencyCode: "USD", systemImage: "creditcard.fill", trend: "+4%")
                    M3EStatBentoCard("Saved", amount: 320, currencyCode: "USD", systemImage: "leaf.fill", tone: .positive, trend: "-2%", isNegativeTrend: true)
                }
                M3ECapsuleBarChart(week, selection: .constant(5))
                    .padding(16)
                    .background(Color(uiColor: .secondarySystemGroupedBackground), in: M3ERadius.cardShape)
                HStack(spacing: 24) {
                    M3EAnimatedRingProgress(value: 0.68, size: 120, lineWidth: 18)
                    VStack(alignment: .leading, spacing: 12) {
                        M3EGappedLinearProgress(value: 0.4)
                        M3EGappedLinearProgress(value: 0.85)
                    }
                }
            }
            .padding(16)
        }
        .background(Color(uiColor: .systemGroupedBackground))
    }

    @ViewBuilder static func loading() -> some View {
        M3EPageSkeleton()
            .background(Color(uiColor: .systemGroupedBackground))
    }

    static func shell(showsFab: Bool = true, showsSnackBar: Bool = false) -> some View {
        let destinations = [
            M3ENavDestination("Home", systemImage: "house", selectedSystemImage: "house.fill"),
            M3ENavDestination("Stats", systemImage: "chart.bar", selectedSystemImage: "chart.bar.fill"),
            M3ENavDestination("Settings", systemImage: "gearshape", selectedSystemImage: "gearshape.fill"),
        ]
        return M3EShellNavBar(selection: .constant(0), destinations: destinations) { _ in
            NavigationStack {
                List {
                    Section {
                        M3ESearchBar(text: .constant(""))
                            .listRowBackground(Color.clear)
                            .listRowInsets(EdgeInsets())
                    }
                    ForEach(["Groceries", "Rent", "Coffee", "Train"], id: \.self) { item in
                        M3ESettingRow(LocalizedStringKey(item), value: Text("$12.00"), systemImage: "cart.fill") {}
                    }
                }
                .m3eShellAppBar("Home") {
                    Button("Filter", systemImage: "line.3.horizontal.decrease") {}
                }
                .overlay(alignment: .bottomTrailing) {
                    if showsFab {
                        M3EAddFab("Add entry") {}.padding(16)
                    }
                }
            }
            // On the tab's content, so it floats above the tab bar.
            .m3eFloatingSnackBar(
                isPresented: .constant(showsSnackBar), message: "Entry saved",
                systemImage: "checkmark.circle.fill", actionLabel: Text("Undo"), action: {}, duration: nil
            )
        }
    }
}

private struct GalleryAlbum: Identifiable {
    let id: Int
    var color: Color { [.blue, .purple, .orange, .teal, .pink, .green][id % 6] }
}
