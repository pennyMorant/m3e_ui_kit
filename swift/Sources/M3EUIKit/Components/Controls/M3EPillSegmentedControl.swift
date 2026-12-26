import SwiftUI

/// A segment of ``M3EPillSegmentedControl``: the value it stands for, its
/// title, and an optional SF Symbol before the title.
public struct M3EPillSegmentItem<Value: Equatable> {
    /// The value the segment stands for; the control selects the segment
    /// whose value equals its selection.
    public let value: Value

    /// The SF Symbol before the title, or nil for none; decorative.
    public let systemImage: String?

    let title: Text

    /// A segment with a localized title.
    ///
    /// - Parameters:
    ///   - titleKey: the segment's title, on one line at the usual text
    ///     sizes.
    ///   - value: the value the segment stands for.
    ///   - systemImage: an SF Symbol before the title, or nil for none;
    ///     decorative.
    public init(_ titleKey: LocalizedStringKey, value: Value, systemImage: String? = nil) {
        self.title = Text(titleKey)
        self.value = value
        self.systemImage = systemImage
    }

    /// A segment with a title shown as it is, not localized.
    ///
    /// - Parameters:
    ///   - title: the segment's title, on one line at the usual text sizes.
    ///   - value: the value the segment stands for.
    ///   - systemImage: an SF Symbol before the title, or nil for none;
    ///     decorative.
    @_disfavoredOverload
    public init<S: StringProtocol>(_ title: S, value: Value, systemImage: String? = nil) {
        self.title = Text(title)
        self.value = value
        self.systemImage = systemImage
    }
}

/// A capsule segmented control: one choice of a few, as iOS's segmented
/// control, with the kit's pill look.
///
/// On iOS the segments sit in a capsule track of iOS's tertiary fill, and
/// the selected one is a capsule in the tint, with a white title, that
/// slides to the segment tapped (a `matchedGeometryEffect`, on an iOS spring
/// over the kits' 180 ms segment morph; it jumps under Reduce Motion). The
/// other kits draw each segment as its own filled pill, 3 points apart,
/// whose corners round fully when selected; here the 3 points are the
/// track's inset and the gap between segments. Each segment is at least 40
/// points high, growing with Dynamic Type. A title stays on one line and
/// is never cut short: when the titles do not fit side by side, as at
/// accessibility text sizes, the segments scroll sideways, each as wide as
/// its title.
///
/// Tapping a segment not yet selected plays a selection tick and sets
/// `selection`; tapping the selected one does nothing. To VoiceOver the
/// control is a tab bar, and each segment a tab that says whether it is
/// selected, as the other kits' are tabs of one group.
///
/// ```swift
/// M3EPillSegmentedControl(selection: $period, items: [
///     M3EPillSegmentItem("Week", value: .week),
///     M3EPillSegmentItem("Month", value: .month),
/// ])
/// ```
public struct M3EPillSegmentedControl<Value: Equatable>: View {
    @Binding private var selection: Value
    private let items: [M3EPillSegmentItem<Value>]
    private let equalWidth: Bool
    private let scrollable: Bool

    @Namespace private var namespace
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.m3eTypography) private var type
    @ScaledMetric(relativeTo: .subheadline) private var segmentHeight: CGFloat = 40

    /// A segmented control.
    ///
    /// - Parameters:
    ///   - selection: the selected value; the segment whose value equals it
    ///     is selected, and none is when no segment's does. A tap on another
    ///     segment sets it.
    ///   - items: the segments, in order from the leading side. When empty,
    ///     nothing is drawn.
    ///   - equalWidth: whether the control fills the width it is given and
    ///     shares it equally among the segments; when false each segment is
    ///     as wide as its title. Not used when `scrollable`.
    ///   - scrollable: whether the segments, each as wide as its title,
    ///     scroll sideways when they do not fit.
    public init(
        selection: Binding<Value>,
        items: [M3EPillSegmentItem<Value>],
        equalWidth: Bool = true,
        scrollable: Bool = false
    ) {
        self._selection = selection
        self.items = items
        self.equalWidth = equalWidth
        self.scrollable = scrollable
    }

    public var body: some View {
        if items.isEmpty {
            EmptyView()
        } else if scrollable {
            ScrollView(.horizontal, showsIndicators: false) {
                track(fillsWidth: false)
            }
        } else {
            // Rather than break a word or cut a title short, the segments
            // scroll when their titles do not fit side by side.
            ViewThatFits(in: .horizontal) {
                track(fillsWidth: equalWidth)
                ScrollView(.horizontal, showsIndicators: false) {
                    track(fillsWidth: false, selectionID: "selection-scrolling")
                }
            }
        }
    }

    private var selectedIndex: Int? {
        items.firstIndex { $0.value == selection }
    }

    /// The segments on their track. `selectionID` names the sliding
    /// capsule, one name for each track drawn at once.
    private func track(fillsWidth: Bool, selectionID: String = "selection") -> some View {
        HStack(spacing: Self.gap) {
            ForEach(items.indices, id: \.self) { index in
                segment(items[index], fillsWidth: fillsWidth, selectionID: selectionID)
            }
        }
        .padding(Self.gap)
        .background(.fill.tertiary, in: Capsule())
        .animation(ControlsMotion.animation(ControlsMotion.segment, reduceMotion: reduceMotion), value: selectedIndex)
        // As the other kits' tab row: the segments are tabs of one bar.
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isTabBar)
    }

    private func segment(_ item: M3EPillSegmentItem<Value>, fillsWidth: Bool, selectionID: String) -> some View {
        let isSelected = item.value == selection
        return Button {
            ControlsInteraction.segmentTap(item.value, selection: &selection, haptics: .shared)
        } label: {
            HStack(spacing: 5) {
                if let systemImage = item.systemImage {
                    Image(systemName: systemImage)
                        .imageScale(.small)
                        .accessibilityHidden(true)
                }
                item.title
                    .lineLimit(1)
                    // Where the titles fit side by side but one's share of
                    // the width falls short, it shrinks a little.
                    .minimumScaleFactor(0.8)
            }
            .font(type.segmentLabel)
            .foregroundStyle(isSelected ? AnyShapeStyle(Color.white) : AnyShapeStyle(.secondary))
            .padding(.horizontal, 12)
            .padding(.vertical, 4)
            .frame(maxWidth: fillsWidth ? .infinity : nil, minHeight: segmentHeight)
            .background {
                if isSelected {
                    Capsule()
                        .fill(.tint)
                        .matchedGeometryEffect(id: selectionID, in: namespace)
                }
            }
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    /// The track's inset, and the gap between two segments: the other
    /// kits' 3-point divider.
    nonisolated static var gap: CGFloat { 3 }
}

#Preview("Segmented control") {
    @Previewable @State var period = "month"
    @Previewable @State var kind = "expense"
    VStack(spacing: 24) {
        M3EPillSegmentedControl(selection: $period, items: [
            M3EPillSegmentItem("Week", value: "week"),
            M3EPillSegmentItem("Month", value: "month"),
            M3EPillSegmentItem("Year", value: "year"),
        ])
        M3EPillSegmentedControl(selection: $kind, items: [
            M3EPillSegmentItem("Expense", value: "expense", systemImage: "arrow.up.right"),
            M3EPillSegmentItem("Income", value: "income", systemImage: "arrow.down.left"),
        ], equalWidth: false)
        M3EPillSegmentedControl(selection: $period, items: [
            M3EPillSegmentItem("Day", value: "day"),
            M3EPillSegmentItem("Week", value: "week"),
            M3EPillSegmentItem("Month", value: "month"),
            M3EPillSegmentItem("Quarter", value: "quarter"),
            M3EPillSegmentItem("Year", value: "year"),
            M3EPillSegmentItem("All time", value: "all"),
        ], scrollable: true)
    }
    .padding()
    .m3eTheme()
}

#Preview("Segmented control, dark") {
    @Previewable @State var period = "week"
    M3EPillSegmentedControl(selection: $period, items: [
        M3EPillSegmentItem("Week", value: "week"),
        M3EPillSegmentItem("Month", value: "month"),
        M3EPillSegmentItem("Year", value: "year"),
    ])
    .padding()
    .m3eTheme(themeMode: .dark)
}
