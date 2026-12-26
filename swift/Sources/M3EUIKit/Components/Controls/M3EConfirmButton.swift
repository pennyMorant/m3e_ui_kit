import SwiftUI

/// A full-width button that confirms a form or a step, and shows progress
/// while the work it started runs.
///
/// On iOS it is a prominent capsule in the tint, as wide as it may be, at
/// iOS's large control size, in Liquid Glass (`.glassProminent`). Its label is in the
/// kit's ``M3ETypography/actionLabel`` role and grows with Dynamic Type.
/// The other kits draw a 52-point Material filled button; iOS's large
/// control is about as high at the standard text size.
///
/// A tap plays a light impact, then calls `action`. While `isLoading` it
/// shows a spinner in its label's place and does nothing when tapped, but
/// keeps its colours, so the spinner stays visible on the tint; a tap on
/// it then does not reach what is beneath it either. VoiceOver still hears
/// its title, as a dimmed button, then "In progress" (进行中, 處理中), as the
/// other kits name it and say it while loading.
///
/// Disable it with SwiftUI's `.disabled(_:)`, as any button.
///
/// ```swift
/// M3EConfirmButton("Save", isLoading: isSaving) { save() }
/// ```
public struct M3EConfirmButton: View {
    private let title: Text
    private let isLoading: Bool
    private let action: () -> Void

    @Environment(\.m3eTypography) private var type
    @Environment(\.locale) private var locale

    /// A confirm button with a localized title.
    ///
    /// - Parameters:
    ///   - titleKey: the button's title, and its name for VoiceOver while
    ///     it is loading.
    ///   - isLoading: whether to show a spinner instead of the title and
    ///     do nothing when tapped; the button keeps its colours meanwhile.
    ///   - action: what the button does, called after a light impact.
    public init(_ titleKey: LocalizedStringKey, isLoading: Bool = false, action: @escaping () -> Void) {
        self.init(title: Text(titleKey), isLoading: isLoading, action: action)
    }

    /// A confirm button with a title shown as it is, not localized.
    ///
    /// - Parameters:
    ///   - title: the button's title, and its name for VoiceOver while it
    ///     is loading.
    ///   - isLoading: whether to show a spinner instead of the title and
    ///     do nothing when tapped; the button keeps its colours meanwhile.
    ///   - action: what the button does, called after a light impact.
    @_disfavoredOverload
    public init<S: StringProtocol>(_ title: S, isLoading: Bool = false, action: @escaping () -> Void) {
        self.init(title: Text(title), isLoading: isLoading, action: action)
    }

    init(title: Text, isLoading: Bool, action: @escaping () -> Void) {
        self.title = title
        self.isLoading = isLoading
        self.action = action
    }

    public var body: some View {
        Button(action: tap) {
            // The title stays in the layout under the spinner, so the button
            // keeps its size as it starts and stops loading.
            ZStack {
                title
                    .font(type.actionLabel)
                    .multilineTextAlignment(.center)
                    .opacity(isLoading ? 0 : 1)
                if isLoading {
                    ProgressView()
                        .progressViewStyle(.circular)
                        .controlSize(.regular)
                        .tint(.white)
                }
            }
            .frame(maxWidth: .infinity)
        }
        .controlsProminentButtonStyle()
        .buttonBorderShape(.capsule)
        .controlSize(.large)
        // While loading, a clear capsule over the button takes its taps and
        // does nothing with them: they neither reach the button nor fall
        // through to what is beneath it, as they would if the button were
        // left out of hit testing. Disabling the button instead would grey
        // its tint out from under the spinner.
        .overlay {
            if isLoading {
                Color.clear
                    .contentShape(Capsule())
                    .onTapGesture {}
            }
        }
        // VoiceOver hears a button with the title, dimmed while loading, and
        // then In progress, as the other kits' buttons say.
        .accessibilityRepresentation {
            Button(action: tap) { title }
                .disabled(isLoading)
                .accessibilityValue(isLoading ? Text(M3EString.inProgress.forLocale(locale)) : Text(verbatim: ""))
        }
    }

    private func tap() {
        ControlsInteraction.confirm(isLoading: isLoading, haptics: .shared, action: action)
    }
}

#Preview("Confirm button") {
    @Previewable @State var isLoading = false
    VStack(spacing: 16) {
        M3EConfirmButton("Save", isLoading: isLoading) { isLoading = true }
        M3EConfirmButton("Saving", isLoading: true) {}
        M3EConfirmButton("Unavailable") {}
            .disabled(true)
    }
    .padding()
    .m3eTheme()
}

#Preview("Confirm button, dark") {
    VStack(spacing: 16) {
        M3EConfirmButton("Save") {}
        M3EConfirmButton("Saving", isLoading: true) {}
    }
    .padding()
    .m3eTheme(themeMode: .dark)
}
