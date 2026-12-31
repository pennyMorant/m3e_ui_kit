import M3EUIKit
import SwiftUI

// The SwiftUI examples in docs/*.md, each between its [START name] and
// [END name] (tools/check_docs.py keeps the guide word for word in step with
// them). They use the kit's public API only: this file imports the kit
// without @testable. DocSnippetsTests renders every one.
//
// This file: theming, buttons and choices, lists and forms. The shell's
// examples are in DocSnippetsShell.swift, the display's in
// DocSnippetsDisplay.swift.

// MARK: - Theming

// [START theme_app]
struct ContentView: View {
    var body: some View {
        NavigationStack {
            Text("Hello")
                .m3eShellAppBar("Overview")
        }
        .m3eTheme() // the brand tint, light or dark as the system is
    }
}
// [END theme_app]

struct ThemeOptionsExample: View {
    var body: some View {
        // [START theme_options]
        // A tint of your own should adapt to dark mode too, as an asset
        // catalog colour with a dark appearance does.
        let purple = M3ETheme.adaptive(
            light: Color(red: 0.40, green: 0.31, blue: 0.64),
            dark: Color(red: 0.82, green: 0.74, blue: 1)
        )
        Text("Themed")
            .m3eTheme(
                themeMode: .dark, // .light, .dark, or .system (the default)
                tint: purple // the kit's brand colour by default
            )
        // [END theme_options]
    }
}

struct ExtendedColorsExample: View {
    // [START extended_colors]
    @Environment(\.m3eColors) private var colors

    var body: some View {
        Text("This month")
            .padding(16)
            .foregroundStyle(colors.onHeroSurface)
            .background(colors.heroSurface, in: M3ERadius.cardShape)
    }
    // [END extended_colors]
}

struct TypographyExample: View {
    // [START typography]
    @Environment(\.m3eTypography) private var type

    var body: some View {
        VStack(alignment: .leading) {
            Text("Overview").font(type.pageTitle)
            Text("Groceries").font(type.listTitle)
            Text("12 entries").font(type.supporting)
            Text("iOS's own styles work too").font(.body)
        }
    }
    // [END typography]
}

struct RadiusExample: View {
    var body: some View {
        // [START radius]
        M3ERadius.controlShape
            .fill(.tint)
            .frame(width: 40, height: 40)
            .padding(16)
            .background(.fill.tertiary, in: M3ERadius.cardShape)
        // [END radius]
    }
}

struct ReducedMotionExample: View {
    var isSelected = true

    // [START reduced_motion]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Image(systemName: "star.fill")
            .scaleEffect(isSelected ? 1.1 : 1)
            .animation(reduceMotion ? nil : .spring, value: isSelected)
    }
    // [END reduced_motion]
}

struct HapticsExample: View {
    var save: () -> Void = {}

    var body: some View {
        // [START haptics]
        Button("Save") {
            M3EHaptics.shared.lightImpact()
            save()
        }
        // [END haptics]
    }
}

@MainActor
func hapticsSettingExample(hapticsOn: Bool) {
    // [START haptics_setting]
    M3EHaptics.shared.isEnabled = hapticsOn // false silences every haptic the kit plays
    // [END haptics_setting]
}

// MARK: - Buttons and choices

struct ConfirmButtonExample: View {
    // [START confirm_button]
    @State private var isSaving = false

    var body: some View {
        M3EConfirmButton("Save", isLoading: isSaving) {
            isSaving = true // start the work; set it back to false when it ends
        }
    }
    // [END confirm_button]
}

struct PillSegmentedControlExample: View {
    // [START pill_segmented_control]
    @State private var period = "Month"

    var body: some View {
        M3EPillSegmentedControl(selection: $period, items: [
            M3EPillSegmentItem("Week", value: "Week"),
            M3EPillSegmentItem("Month", value: "Month"),
            M3EPillSegmentItem("Year", value: "Year"),
        ])
    }
    // [END pill_segmented_control]
}

struct SelectablePillGroupExample: View {
    // [START selectable_pill_group]
    private let categories = ["Food", "Transport", "Rent", "Fun"]
    @State private var category = "Food"

    var body: some View {
        M3ESelectablePillGroup(categories, selection: $category) { Text($0) }
    }
    // [END selectable_pill_group]
}

struct SelectablePillChipExample: View {
    // [START selectable_pill_chip]
    private let periods = ["Week", "Month", "Year"]
    @State private var period = "Month"

    var body: some View {
        HStack(spacing: 8) {
            ForEach(periods, id: \.self) { option in
                M3ESelectablePillChip(
                    option,
                    isSelected: period == option,
                    style: .filledSelectedOutlineRest
                ) {
                    period = option
                }
            }
        }
    }
    // [END selectable_pill_chip]
}

struct ExpandablePillTileExample: View {
    // [START expandable_pill_tile]
    @State private var currency = "USD"

    var body: some View {
        M3EExpandablePillTile(
            "Currency",
            systemImage: "dollarsign.circle.fill",
            items: ["USD", "EUR", "JPY"],
            selection: $currency,
            selectedBadgeLabel: Text(currency)
        ) { Text($0) }
    }
    // [END expandable_pill_tile]
}

struct StepSliderCardExample: View {
    // [START step_slider_card]
    @State private var budget = 500.0

    var body: some View {
        M3EStepSliderCard(
            "Monthly budget",
            value: $budget,
            in: 0...1000,
            step: 100 // stops at 0, 100, 200 … 1000
        ) { "$\(Int($0))" }
    }
    // [END step_slider_card]
}

struct AddFabExample: View {
    var addEntry: () -> Void = {}

    var body: some View {
        // [START add_fab]
        Text("Entries")
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .overlay(alignment: .bottomTrailing) {
                M3EAddFab("Add entry", action: addEntry)
                    .padding()
            }
        // [END add_fab]
    }
}

// MARK: - Lists and forms

struct SegmentedCardListExample: View {
    var openCurrencyPicker: () -> Void = {}

    // [START segmented_card_list]
    @State private var reminders = true

    var body: some View {
        M3ESegmentedCardList {
            M3ESettingRow("Currency", value: Text("USD"), systemImage: "dollarsign.circle.fill") {
                openCurrencyPicker()
            }
            M3EToggleRow("Daily reminder", systemImage: "bell.fill", isOn: $reminders)
        }
    }
    // [END segmented_card_list]
}

struct FormExample: View {
    // [START form]
    @State private var amount = ""
    @State private var note = ""

    var body: some View {
        M3EFormCard("New expense") {
            M3EAmountField("Amount", text: $amount, currencySymbol: "€")
            M3EInputField("Note", text: $note, prompt: Text("What was it for?"))
        }
    }
    // [END form]
}

struct PasswordExample: View {
    var signIn: () -> Void = {}

    // [START password]
    @State private var password = ""
    @State private var shown = false

    var body: some View {
        M3EInputField("Password", text: $password, isSecure: !shown) {
            Button(shown ? "Hide password" : "Show password", systemImage: shown ? "eye.slash" : "eye") {
                shown.toggle()
            }
            .labelStyle(.iconOnly)
        }
        .textContentType(.password)
        .submitLabel(.go)
        .onSubmit(signIn)
    }
    // [END password]
}

struct RangeSliderExample: View {
    // [START range_slider]
    @State private var price = 100.0...350.0

    var body: some View {
        M3ERangeSlider("Price", range: $price, in: 0...500, step: 10) { "$\(Int($0))" }
    }
    // [END range_slider]
}

struct CarouselExample: View {
    struct Album: Identifiable {
        let id: Int
        let name: String
    }

    var albums = ["Coast", "Forest", "Desert"].enumerated().map { Album(id: $0, name: $1) }

    // [START carousel]
    @State private var album = 0

    var body: some View {
        M3ECarousel(albums, style: .hero, selection: $album) { album in
            Rectangle()
                .fill(.tint.opacity(0.3))
                .overlay(alignment: .bottomLeading) { AlbumCaption(name: album.name) }
                // Also while the caption has faded.
                .accessibilityElement()
                .accessibilityLabel(album.name)
        }
        .frame(height: 200)
    }

    /// Stays in sight, and fades as its item narrows.
    struct AlbumCaption: View {
        let name: String
        @Environment(\.m3eCarouselItem) private var item

        var body: some View {
            Text(name)
                .padding()
                .opacity(item.shownFraction)
                .padding(.leading, item.inset)
        }
    }
    // [END carousel]
}

struct SearchBarExample: View {
    // [START search_bar]
    @State private var query = ""

    var body: some View {
        M3ESearchBar(text: $query, prompt: Text("Search entries"))
    }
    // [END search_bar]
}
