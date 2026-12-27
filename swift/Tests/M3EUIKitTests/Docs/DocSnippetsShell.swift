import M3EUIKit
import SwiftUI

// The guide's SwiftUI examples of navigation, and of dialogs, sheets and
// messages (see DocSnippets.swift). Public API only.

/// The destinations of the examples that do not set up their own.
private let docDestinations = [
    M3ENavDestination("Home", systemImage: "house"),
    M3ENavDestination("Stats", systemImage: "chart.bar"),
    M3ENavDestination("Settings", systemImage: "gearshape"),
]

// MARK: - Navigation

struct NavBarExample: View {
    // [START nav_bar]
    private let destinations = [
        M3ENavDestination("Home", systemImage: "house"),
        M3ENavDestination("Stats", systemImage: "chart.bar"),
        M3ENavDestination("Settings", systemImage: "gearshape"),
    ]
    @State private var tab = 0

    var body: some View {
        // The system tab bar, floating in Liquid Glass over the pages.
        M3ENavBar(selection: $tab, destinations: destinations) { index in
            destinations[index].label // the page of the destination at index
        }
    }
    // [END nav_bar]
}

struct NavigationSuiteExample: View {
    var destinations = docDestinations

    // [START navigation_suite]
    @State private var tab = 0

    var body: some View {
        // The tab bar on iPhone; on iPad, a tab bar that turns into a sidebar.
        M3ENavigationSuiteScaffold(selection: $tab, destinations: destinations) { index in
            destinations[index].label
        }
    }
    // [END navigation_suite]
}

struct TabActiveExample: View {
    // [START tab_active]
    @Environment(\.m3eTabActive) private var isActive // false while this tab is hidden
    @State private var now = Date.now

    var body: some View {
        Text(now.formatted(date: .omitted, time: .standard))
            .task(id: isActive) {
                // Restarts as the tab is shown or hidden; ticks only while shown.
                while isActive, !Task.isCancelled {
                    now = .now
                    try? await Task.sleep(for: .seconds(1))
                }
            }
    }
    // [END tab_active]
}

struct ExpandableFabExample: View {
    var addExpense: () -> Void = {}
    var addIncome: () -> Void = {}

    var body: some View {
        // [START expandable_fab]
        Text("Entries")
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .overlay(alignment: .bottomTrailing) {
                // Its actions open in a menu; it keeps its own 16-point margins.
                M3EExpandableFab(actions: [
                    M3EFabAction("Expense", systemImage: "cart", action: addExpense),
                    M3EFabAction("Income", systemImage: "banknote", action: addIncome),
                ])
            }
        // [END expandable_fab]
    }
}

struct AppBarsExample: View {
    var edit: () -> Void = {}

    var body: some View {
        NavigationStack {
            // [START app_bars]
            // A page pushed onto a NavigationStack: the system's back button goes back.
            Text("12 entries")
                .m3eSecondaryAppBar("Groceries") {
                    Button("Edit", systemImage: "pencil", action: edit)
                }
            // [END app_bars]
        }
    }
}

// MARK: - Dialogs, sheets and messages

struct ConfirmDialogExample: View {
    var delete: () -> Void = {}

    // [START confirm_dialog]
    @State private var isAsking = false

    var body: some View {
        Button("Delete entry") { isAsking = true }
            .m3eConfirmDialog(
                "Delete this entry?",
                isPresented: $isAsking,
                confirmTitle: "Delete",
                isDestructive: true
            ) {
                delete()
            } message: {
                Text("It cannot be restored.")
            }
    }
    // [END confirm_dialog]
}

struct BottomSheetExample: View {
    // [START bottom_sheet]
    @State private var isSorting = false

    var body: some View {
        Button("Sort") { isSorting = true }
            .m3eBottomSheet("Sort by", isPresented: $isSorting) {
                M3ESegmentedCardList {
                    M3ESettingRow("Date", showsChevron: false) { isSorting = false }
                    M3ESettingRow("Amount", showsChevron: false) { isSorting = false }
                }
            }
    }
    // [END bottom_sheet]
}

struct OptionSheetExample: View {
    // [START option_sheet]
    private let orders = ["Date", "Amount", "Category"]
    @State private var order = "Date"
    @State private var isChoosing = false

    var body: some View {
        Button("Sort by \(order)") { isChoosing = true }
            .m3eOptionSheet("Sort by", isPresented: $isChoosing, items: orders, selection: $order) {
                Text($0)
            }
    }
    // [END option_sheet]
}

struct FloatingSnackBarExample: View {
    var undo: () -> Void = {}

    // [START floating_snack_bar]
    @State private var isSaved = true

    var body: some View {
        Text("Entries")
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            // Leaves by itself after 4 seconds, or as Undo is tapped.
            .m3eFloatingSnackBar(
                isPresented: $isSaved,
                message: "Entry saved",
                systemImage: "checkmark.circle.fill",
                actionLabel: Text("Undo"),
                action: undo
            )
    }
    // [END floating_snack_bar]
}
