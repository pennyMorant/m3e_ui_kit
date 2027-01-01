import M3EUIKit
import SwiftUI

// The guide's SwiftUI examples of empty, error and loading states, figures
// and charts, and badges (see DocSnippets.swift). Public API only.

// MARK: - Empty, error and loading states

struct EmptyStateExample: View {
    var addEntry: () -> Void = {}

    var body: some View {
        // [START empty_state]
        M3EEmptyStateCard(
            "No entries yet",
            description: Text("Add your first expense to see it here."),
            actionTitle: "Add expense",
            action: addEntry
        )
        // [END empty_state]
    }
}

struct ErrorStateExample: View {
    var reload: () -> Void = {}

    var body: some View {
        VStack(spacing: 16) {
            // [START error_state]
            M3EErrorStateCard(
                "Couldn't load your entries",
                description: Text("Check your connection and try again."),
                retryAction: reload
            )
            // [END error_state]
            // [START inline_error_card]
            // One section of a page that did load:
            M3EInlineErrorCard(
                "Couldn't load this week's chart.",
                retryTitle: "Try again",
                retryAction: reload
            )
            // [END inline_error_card]
        }
    }
}

struct LoadingExample: View {
    var isLoading = true

    var body: some View {
        VStack {
            // [START loading]
            if isLoading {
                M3EPageSkeleton() // a whole page's placeholder
            } else {
                Text("Loaded")
            }
            M3EPulseBox(height: 72) // one placeholder block, as wide as it is given
            // [END loading]
        }
    }
}

struct AppLoadingExample: View {
    var body: some View {
        // [START app_loading]
        M3EAppLoadingScreen(systemImage: "wallet.bifold.fill")
        // [END app_loading]
    }
}

struct StaggeredEntranceExample: View {
    var body: some View {
        // [START staggered_entrance]
        let entries = ["Coffee", "Bus", "Lunch"]
        VStack(alignment: .leading) {
            ForEach(Array(entries.enumerated()), id: \.offset) { index, entry in
                M3EStaggeredEntrance(index: index) {
                    Text(entry).padding(12)
                }
            }
        }
        // [END staggered_entrance]
    }
}

// MARK: - Figures and charts

struct CurrencyTextExample: View {
    // [START currency_text]
    @Environment(\.m3eTypography) private var type

    var body: some View {
        VStack(alignment: .leading) {
            M3ECurrencyText(formatted: "$1,234.56") // the app formats; the kit draws it
            M3ECurrencyText(1234.56, currencyCode: "USD") // or the kit formats it
        }
        .font(type.heroMetric)
    }
    // [END currency_text]
}

struct ProgressExample: View {
    // [START progress]
    @Environment(\.m3eTypography) private var type

    var body: some View {
        VStack(spacing: 24) {
            M3EGappedLinearProgress(value: 0.62)
            M3EAnimatedRingProgress(value: 0.62) {
                Text(0.62, format: .percent).font(type.featuredMetric)
            }
        }
    }
    // [END progress]
}

struct StatBentoExample: View {
    var openSpending: () -> Void = {}

    var body: some View {
        // [START stat_bento]
        HStack(alignment: .top, spacing: 12) {
            M3EStatBentoCard(
                "Spent",
                value: "$820",
                systemImage: "cart.fill",
                trend: "+12%",
                isNegativeTrend: true,
                action: openSpending
            )
            M3EStatBentoCard("Saved", value: "$310", systemImage: "banknote.fill", tone: .positive)
        }
        // [END stat_bento]
    }
}

struct CapsuleBarChartExample: View {
    // [START capsule_bar_chart]
    private let week = [
        M3EBarDatum(label: "Mon", value: 32, formattedValue: "$32"),
        M3EBarDatum(label: "Tue", value: 18, formattedValue: "$18"),
        M3EBarDatum(label: "Wed", value: 45, formattedValue: "$45"),
    ]
    @State private var day = 2 // the last

    var body: some View {
        M3ECapsuleBarChart(week, selection: $day)
    }
    // [END capsule_bar_chart]
}

struct PressableCardExample: View {
    var openBudget: () -> Void = {}

    // [START pressable_card]
    @Environment(\.m3eTypography) private var type

    var body: some View {
        M3EPressableCard(
            padding: EdgeInsets(top: 16, leading: 16, bottom: 16, trailing: 16),
            action: openBudget
        ) {
            VStack(alignment: .leading) {
                Text("Budget").font(type.cardTitle)
                Text("$180 left").font(type.supporting)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
    // [END pressable_card]
}

// MARK: - Badges

struct BadgesExample: View {
    var body: some View {
        // [START badges]
        HStack(spacing: 12) {
            M3EIconBadge(systemImage: "fork.knife")
            M3EIconBadge(systemImage: "star.fill", tint: .orange)
        }
        // [END badges]
    }
}
