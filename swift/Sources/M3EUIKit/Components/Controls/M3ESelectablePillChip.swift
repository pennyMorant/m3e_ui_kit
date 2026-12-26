import SwiftUI

/// How a ``M3ESelectablePillChip`` draws itself while not selected.
public enum M3ESelectablePillStyle: Sendable, CaseIterable {
    /// Filled with iOS's tertiary fill, without an outline.
    case filled

    /// Clear with a hairline outline in iOS's separator colour; once
    /// selected, tinted as ``filled`` is, without the outline.
    case filledSelectedOutlineRest
}

/// A capsule chip for one choice of several: each chip of a
/// ``M3ESelectablePillGroup``, or a chip in a row the app lays out itself.
///
/// On iOS it is a capsule in the ``M3ETypography/chipLabel`` role, 14 points
/// in from its sides and 8 above and below (11 at the leading side when it
/// has a symbol, 7 points before the title). Selected, it is tinted, as
/// iOS's tinted buttons are: the tint at low opacity, with the title in the
/// tint (in dark mode, in the primary label colour over a deeper wash, as
/// the kit's dark brand tint would not read there). Otherwise it is drawn
/// as `style` says, with the title in iOS's label colour, as iOS's
/// segmented control draws an unselected title: the secondary label colour
/// would read at only about 3:1 on the tertiary fill in light mode, short of
/// the 4.5:1 text needs. The other kits fill a selected chip with
/// Material's secondary container. Its colours change over 160 ms, or at
/// once under Reduce Motion; it neither grows nor changes shape. Disabled
/// with `.disabled(_:)`, it is drawn at half opacity.
///
/// It is drawn at its own size but takes at least 44 by 44 points in the
/// layout, iOS's smallest tap target, as the other kits' take 48. Its title
/// wraps rather than pushing the chip past the width it is given.
///
/// To VoiceOver it is a button that says whether it is selected; iOS has no
/// radio button, which the other kits' chips are.
public struct M3ESelectablePillChip: View {
    private let title: Text
    private let systemImage: String?
    private let isSelected: Bool
    private let style: M3ESelectablePillStyle
    private let enableHaptics: Bool
    private let onReselect: (() -> Void)?
    private let action: () -> Void

    @Environment(\.m3eTypography) private var type
    @Environment(\.m3eColors) private var colors
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// A chip with a localized title.
    ///
    /// - Parameters:
    ///   - titleKey: the chip's title.
    ///   - systemImage: an SF Symbol before the title, or nil for none;
    ///     decorative.
    ///   - isSelected: whether this is the selected chip. The chip does not
    ///     select itself: `action` should make it so.
    ///   - style: how the chip draws itself while not selected.
    ///   - enableHaptics: whether selecting the chip plays its selection
    ///     tick. ``M3EHaptics/isEnabled`` turns off every haptic of the kit;
    ///     this, this chip's only.
    ///   - onReselect: called, with no haptic, when the chip is tapped while
    ///     selected; such a tap does nothing when nil.
    ///   - action: called when the chip is tapped while not selected, after
    ///     a selection tick.
    public init(
        _ titleKey: LocalizedStringKey,
        systemImage: String? = nil,
        isSelected: Bool,
        style: M3ESelectablePillStyle = .filled,
        enableHaptics: Bool = true,
        onReselect: (() -> Void)? = nil,
        action: @escaping () -> Void
    ) {
        self.init(
            title: Text(titleKey), systemImage: systemImage, isSelected: isSelected, style: style,
            enableHaptics: enableHaptics, onReselect: onReselect, action: action
        )
    }

    /// A chip with a title shown as it is, not localized.
    ///
    /// - Parameters:
    ///   - title: the chip's title.
    ///   - systemImage: an SF Symbol before the title, or nil for none;
    ///     decorative.
    ///   - isSelected: whether this is the selected chip. The chip does not
    ///     select itself: `action` should make it so.
    ///   - style: how the chip draws itself while not selected.
    ///   - enableHaptics: whether selecting the chip plays its selection
    ///     tick. ``M3EHaptics/isEnabled`` turns off every haptic of the kit;
    ///     this, this chip's only.
    ///   - onReselect: called, with no haptic, when the chip is tapped while
    ///     selected; such a tap does nothing when nil.
    ///   - action: called when the chip is tapped while not selected, after
    ///     a selection tick.
    @_disfavoredOverload
    public init<S: StringProtocol>(
        _ title: S,
        systemImage: String? = nil,
        isSelected: Bool,
        style: M3ESelectablePillStyle = .filled,
        enableHaptics: Bool = true,
        onReselect: (() -> Void)? = nil,
        action: @escaping () -> Void
    ) {
        self.init(
            title: Text(title), systemImage: systemImage, isSelected: isSelected, style: style,
            enableHaptics: enableHaptics, onReselect: onReselect, action: action
        )
    }

    init(
        title: Text,
        systemImage: String?,
        isSelected: Bool,
        style: M3ESelectablePillStyle,
        enableHaptics: Bool,
        onReselect: (() -> Void)?,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.systemImage = systemImage
        self.isSelected = isSelected
        self.style = style
        self.enableHaptics = enableHaptics
        self.onReselect = onReselect
        self.action = action
    }

    public var body: some View {
        Button {
            ControlsInteraction.pillTap(
                isSelected: isSelected,
                enableHaptics: enableHaptics,
                haptics: .shared,
                select: action,
                reselect: onReselect
            )
        } label: {
            HStack(spacing: 7) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .imageScale(.large)
                        .accessibilityHidden(true)
                }
                title
            }
            .font(type.chipLabel)
            // Not selected, the label colour: the secondary one reads at
            // about 3:1 on the tertiary fill in light mode.
            .foregroundStyle(isSelected ? ControlsTinted.label(colorScheme) : AnyShapeStyle(.primary))
            .padding(.leading, systemImage == nil ? 14 : 11)
            .padding(.trailing, 14)
            .padding(.vertical, 8)
            .background { background }
            .frame(minWidth: 44, minHeight: 44)
            .contentShape(Rectangle())
            .m3eHoverHighlight(in: Capsule())
        }
        .buttonStyle(.plain)
        .opacity(isEnabled ? 1 : 0.5)
        .animation(ControlsMotion.animation(ControlsMotion.pill, reduceMotion: reduceMotion), value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    @ViewBuilder
    private var background: some View {
        switch (isSelected, style) {
        case (true, _):
            Capsule().fill(ControlsTinted.fill(colorScheme))
        case (false, .filled):
            Capsule().fill(.fill.tertiary)
        case (false, .filledSelectedOutlineRest):
            Capsule().strokeBorder(colors.subtleOutline, lineWidth: 1)
        }
    }
}

/// A wrapping group of ``M3ESelectablePillChip``s, one for each of `items`,
/// of which one is selected.
///
/// On iOS the chips run from the leading side and wrap onto further lines,
/// 8 points apart each way (further between lines, as each chip takes at
/// least 44 points in the layout, as the other kits' take 48). The group
/// fills the width it is given.
///
/// Tapping a chip not yet selected plays its selection tick and sets
/// `selection`; tapping the selected one calls `onReselect`, with no
/// haptic. To VoiceOver the group contains its chips, each a button that
/// says whether it is selected: iOS's nearest to the other kits' group of
/// radio buttons.
///
/// ```swift
/// M3ESelectablePillGroup(Currency.allCases, selection: $currency) { Text($0.code) }
/// ```
public struct M3ESelectablePillGroup<Item: Equatable>: View {
    private let items: [Item]
    @Binding private var selection: Item
    private let style: M3ESelectablePillStyle
    private let enableHaptics: Bool
    private let onReselect: ((Item) -> Void)?
    private let systemImage: ((Item) -> String?)?
    private let label: (Item) -> Text

    /// A group of chips.
    ///
    /// - Parameters:
    ///   - items: the choices, a chip each, in order from the leading side.
    ///   - selection: the selected choice, compared with `items` by
    ///     equality; when none is equal, no chip is selected. A tap on
    ///     another chip sets it.
    ///   - style: how the chips draw themselves while not selected.
    ///   - enableHaptics: whether selecting a chip plays its selection
    ///     tick. ``M3EHaptics/isEnabled`` turns off every haptic of the kit;
    ///     this, this group's only.
    ///   - onReselect: called, with no haptic, with the selected choice when
    ///     its chip is tapped again; such a tap does nothing when nil.
    ///   - systemImage: the SF Symbol before a choice's title, or nil (or a
    ///     nil symbol) for none.
    ///   - label: the title of a choice's chip.
    public init(
        _ items: [Item],
        selection: Binding<Item>,
        style: M3ESelectablePillStyle = .filled,
        enableHaptics: Bool = true,
        onReselect: ((Item) -> Void)? = nil,
        systemImage: ((Item) -> String?)? = nil,
        label: @escaping (Item) -> Text
    ) {
        self.items = items
        self._selection = selection
        self.style = style
        self.enableHaptics = enableHaptics
        self.onReselect = onReselect
        self.systemImage = systemImage
        self.label = label
    }

    public var body: some View {
        ControlsFlowLayout(spacing: 8, lineSpacing: 8) {
            ForEach(items.indices, id: \.self) { index in
                let item = items[index]
                M3ESelectablePillChip(
                    title: label(item),
                    systemImage: systemImage?(item),
                    isSelected: item == selection,
                    style: style,
                    enableHaptics: enableHaptics,
                    onReselect: onReselect.map { reselect in { reselect(item) } },
                    action: { selection = item }
                )
            }
        }
        .accessibilityElement(children: .contain)
    }
}

/// Lays its views out in lines from the leading side, starting a new line
/// where the next would not fit, as the other kits' `FlowRow`/`Wrap` do.
/// It fills the width it is offered.
struct ControlsFlowLayout: Layout {
    /// The gap between two views on a line.
    var spacing: CGFloat
    /// The gap between two lines.
    var lineSpacing: CGFloat

    /// Where each of views of `sizes` goes, from the top leading corner,
    /// within `maxWidth` (no limit when nil), and the size they take.
    /// A view wider than `maxWidth` is narrowed to it.
    static func arrange(
        _ sizes: [CGSize],
        maxWidth: CGFloat?,
        spacing: CGFloat,
        lineSpacing: CGFloat
    ) -> (frames: [CGRect], size: CGSize) {
        let limit = maxWidth ?? .infinity
        var frames: [CGRect] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var lineHeight: CGFloat = 0
        var widest: CGFloat = 0
        for size in sizes {
            let width = min(size.width, limit)
            if x > 0, x + width > limit {
                y += lineHeight + lineSpacing
                x = 0
                lineHeight = 0
            }
            frames.append(CGRect(x: x, y: y, width: width, height: size.height))
            widest = max(widest, x + width)
            x += width + spacing
            lineHeight = max(lineHeight, size.height)
        }
        return (frames, CGSize(width: widest, height: sizes.isEmpty ? 0 : y + lineHeight))
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width.flatMap { $0.isFinite ? $0 : nil }
        let arranged = Self.arrange(
            measure(subviews, maxWidth: maxWidth), maxWidth: maxWidth, spacing: spacing, lineSpacing: lineSpacing
        )
        return CGSize(width: maxWidth ?? arranged.size.width, height: arranged.size.height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let arranged = Self.arrange(
            measure(subviews, maxWidth: bounds.width), maxWidth: bounds.width, spacing: spacing, lineSpacing: lineSpacing
        )
        for (subview, frame) in zip(subviews, arranged.frames) {
            subview.place(
                at: CGPoint(x: bounds.minX + frame.minX, y: bounds.minY + frame.minY),
                anchor: .topLeading,
                proposal: ProposedViewSize(frame.size)
            )
        }
    }

    private func measure(_ subviews: Subviews, maxWidth: CGFloat?) -> [CGSize] {
        subviews.map { $0.sizeThatFits(ProposedViewSize(width: maxWidth, height: nil)) }
    }
}

#Preview("Selectable pills") {
    @Previewable @State var currency = "USD"
    @Previewable @State var tag = "Food"
    @Previewable @State var isOn = true
    VStack(alignment: .leading, spacing: 24) {
        M3ESelectablePillGroup(["USD", "EUR", "GBP", "JPY", "CNY", "HKD", "TWD"], selection: $currency) {
            Text($0)
        }
        M3ESelectablePillGroup(
            ["Food", "Transport", "Housing", "Fun"],
            selection: $tag,
            style: .filledSelectedOutlineRest,
            systemImage: { $0 == "Food" ? "fork.knife" : $0 == "Transport" ? "car.fill" : nil },
            label: { Text($0) }
        )
        HStack {
            M3ESelectablePillChip("Recurring", systemImage: "repeat", isSelected: isOn) { isOn = true }
            M3ESelectablePillChip("Disabled", isSelected: false) {}
                .disabled(true)
        }
    }
    .padding()
    .m3eTheme()
}

#Preview("Selectable pills, dark") {
    @Previewable @State var currency = "EUR"
    M3ESelectablePillGroup(["USD", "EUR", "GBP", "JPY"], selection: $currency) { Text($0) }
        .padding()
        .m3eTheme(themeMode: .dark)
}
