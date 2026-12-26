import SwiftUI

/// A segment of ``M3EPillSegmentedControl``: the value it stands for, its
/// title, and an optional SF Symbol before the title.
public struct M3EPillSegmentItem<Value: Equatable> {
    /// The value the segment stands for; the control selects the segment
    /// whose value equals its selection, the first if more than one's does.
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

/// Segments of a Sendable value are Sendable, so a fixed set of them can be
/// kept in a static.
extension M3EPillSegmentItem: Sendable where Value: Sendable {}

/// A capsule segmented control: one choice of a few, as iOS's segmented
/// control, with the kit's pill look.
///
/// On iOS the segments sit in a capsule track of iOS's tertiary fill, their
/// titles in iOS's label colour, as in iOS's segmented control (the
/// secondary label colour would read at only about 3:1 on the fill in light
/// mode, short of the 4.5:1 text needs), and the selected one is a capsule
/// in the tint, with a white title, that slides to the segment tapped (a
/// `matchedGeometryEffect`, on an iOS spring over the kits' 180 ms segment
/// morph; it jumps under Reduce Motion). The
/// other kits draw each segment as its own filled pill, 3 points apart,
/// whose corners round fully when selected; here the 3 points are the
/// track's inset and the gap between segments. Each segment is at least 40
/// points high, growing with Dynamic Type, and takes taps across the
/// track's whole height, its inset too: at least 44 points, iOS's smallest
/// tap target, as the other kits' segments take Material's 48.
///
/// A title stays on one line and is never cut short, where the other kits'
/// end in an ellipsis. Equal segments are each as wide as the widest needs;
/// where those would not fit, each segment is as wide as its title, and the
/// control still fills its width, sharing what is over equally among them.
/// When the titles do not fit side by side even so, as at accessibility
/// text sizes, the segments scroll sideways, each as wide as its title.
/// Segments that scroll keep the selected one in view, centred where it
/// can be: it is there as the control appears, and the segments scroll to
/// it as the capsule slides (at once under Reduce Motion).
///
/// Tapping a segment not yet selected plays a selection tick and sets
/// `selection`; tapping the selected one does nothing, and leaves
/// `selection` unwritten. To VoiceOver the control is a tab bar, and each
/// segment a tab that says whether it is selected, as the other kits' are
/// tabs of one group.
///
/// Give each segment its own value. Where two share one, only the first of
/// them is selected, as the one capsule can be under only one segment; the
/// other kits draw both selected.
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
    ///     is selected (the first, if more than one's does), and none is
    ///     when no segment's does. A tap on another segment sets it; a tap
    ///     on the selected one leaves it unwritten.
    ///   - items: the segments, in order from the leading side. When empty,
    ///     nothing is drawn.
    ///   - equalWidth: whether the control fills the width it is given and
    ///     shares it equally among the segments, where that leaves each
    ///     title its whole width; where it does not, each segment is as wide
    ///     as its title, with what is over shared among them. When false
    ///     each segment is as wide as its title. Not used when `scrollable`.
    ///   - scrollable: whether the segments, each as wide as its title,
    ///     scroll sideways when they do not fit, keeping the selected one in
    ///     view.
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
            scrollingTrack(selectionID: "selection")
        } else {
            // Rather than break a word or cut a title short, the segments
            // fall back to their titles' widths, then scroll. ViewThatFits
            // sizes every track and draws only the one it picks; each still
            // names its capsule apart, as they are all in its layout.
            ViewThatFits(in: .horizontal) {
                if equalWidth {
                    track(equalWidths: true, fills: true, selectionID: "selection-equal")
                }
                track(equalWidths: false, fills: equalWidth, selectionID: "selection-titles")
                scrollingTrack(selectionID: "selection-scrolling")
            }
        }
    }

    /// The selected segment: the first whose value is the selection.
    private var selectedIndex: Int? {
        items.firstIndex { $0.value == selection }
    }

    /// The segments on their track (see ``ControlsSegmentLayout``).
    /// `selectionID` names the sliding capsule, one name for each track in
    /// the layout at once.
    private func track(equalWidths: Bool, fills: Bool, selectionID: String) -> some View {
        let selectedIndex = selectedIndex
        return ControlsSegmentLayout(equalWidths: equalWidths, fills: fills, spacing: Self.gap) {
            ForEach(items.indices, id: \.self) { index in
                segment(items[index], isSelected: index == selectedIndex, selectionID: selectionID)
                    // What the scrolling track scrolls to.
                    .id(index)
            }
        }
        // Above and below, the inset is each segment's own (see `segment`).
        .padding(.horizontal, Self.gap)
        .background(.fill.tertiary, in: Capsule())
        .animation(ControlsMotion.animation(ControlsMotion.segment, reduceMotion: reduceMotion), value: selectedIndex)
        // As the other kits' tab row: the segments are tabs of one bar.
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isTabBar)
    }

    /// The segments, each as wide as its title, scrolling sideways, with
    /// the selected one scrolled into view: at once as they appear, and
    /// with the capsule's slide as the selection changes.
    private func scrollingTrack(selectionID: String) -> some View {
        ScrollViewReader { scroller in
            ScrollView(.horizontal, showsIndicators: false) {
                track(equalWidths: false, fills: false, selectionID: selectionID)
            }
            .onAppear { reveal(selectedIndex, in: scroller, animation: nil) }
            .onChange(of: selectedIndex) { _, index in
                reveal(
                    index, in: scroller,
                    animation: ControlsMotion.animation(ControlsMotion.segment, reduceMotion: reduceMotion)
                )
            }
        }
    }

    /// Scrolls the segment at `index`, if any, to the middle, or as near
    /// as the segments' ends allow.
    private func reveal(_ index: Int?, in scroller: ScrollViewProxy, animation: Animation?) {
        guard let index else { return }
        withAnimation(animation) {
            scroller.scrollTo(index, anchor: .center)
        }
    }

    private func segment(_ item: M3EPillSegmentItem<Value>, isSelected: Bool, selectionID: String) -> some View {
        Button {
            select(item.value, haptics: .shared)
        } label: {
            HStack(spacing: 5) {
                if let systemImage = item.systemImage {
                    Image(systemName: systemImage)
                        .imageScale(.small)
                        .accessibilityHidden(true)
                }
                item.title
                    .lineLimit(1)
                    // The track gives a title at least its own width; should
                    // rounding leave it a hair short, it shrinks rather than
                    // lose letters.
                    .minimumScaleFactor(0.8)
            }
            .font(type.segmentLabel)
            // Not selected, the label colour: the secondary one reads at
            // about 3:1 on the track's fill in light mode.
            .foregroundStyle(isSelected ? AnyShapeStyle(Color.white) : AnyShapeStyle(.primary))
            .padding(.horizontal, 12)
            .padding(.vertical, 4)
            // As wide as the track makes it.
            .frame(maxWidth: .infinity, minHeight: segmentHeight)
            .background {
                if isSelected {
                    Capsule()
                        .fill(.tint)
                        .matchedGeometryEffect(id: selectionID, in: namespace)
                }
            }
            // The track's inset above and below is the segment's, so the
            // segment takes taps across the track's whole height (46 points
            // at the standard text size), never less than iOS's 44-point tap
            // target, where its capsule is 40.
            .padding(.vertical, Self.gap)
            .frame(minHeight: M3ETapTarget.minimumSize)
            .contentShape(Rectangle())
            .m3eHoverHighlight()
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    /// A tap on the segment of `value`: as
    /// ``ControlsInteraction/segmentTap(_:selection:haptics:)``, writing
    /// `selection` only when it changes, so the app's binding hears
    /// nothing of a tap on the selected segment.
    func select(_ value: Value, haptics: M3EHaptics) {
        // A copy: the binding passed inout would be written back unchanged.
        var newSelection = selection
        if ControlsInteraction.segmentTap(value, selection: &newSelection, haptics: haptics) {
            selection = newSelection
        }
    }

    /// The track's inset, and the gap between two segments: the other
    /// kits' 3-point divider.
    nonisolated static var gap: CGFloat { 3 }
}

/// The segmented control's track: the segments side by side, `spacing`
/// apart, each as wide as the widest (`equalWidths`) or as its own title.
///
/// Its own width is what that takes, so `ViewThatFits` passes over a
/// track that would cut a title short, as it would not over an `HStack`
/// sharing the width equally. Given more width, it shares what is over
/// equally among the segments when it `fills`, and otherwise keeps to its
/// own width. Each segment is offered the track's height and centred in
/// it, as in an `HStack`.
struct ControlsSegmentLayout: Layout {
    var equalWidths: Bool
    var fills: Bool
    var spacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let widths = segmentWidths(subviews, in: proposal.width)
        let height = zip(subviews, widths).map { subview, width in
            subview.sizeThatFits(ProposedViewSize(width: width, height: proposal.height)).height
        }.max() ?? 0
        return CGSize(width: widths.reduce(0, +) + spacing * CGFloat(max(0, subviews.count - 1)), height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        for (subview, width) in zip(subviews, segmentWidths(subviews, in: bounds.width)) {
            subview.place(
                at: CGPoint(x: x, y: bounds.midY), anchor: .leading,
                proposal: ProposedViewSize(width: width, height: bounds.height)
            )
            x += width + spacing
        }
    }

    private func segmentWidths(_ subviews: Subviews, in width: CGFloat?) -> [CGFloat] {
        Self.widths(
            subviews.map { $0.sizeThatFits(.unspecified).width },
            in: width, equalWidths: equalWidths, fills: fills, spacing: spacing
        )
    }

    /// Each segment's width, from the width each takes on its own (`own`)
    /// and the track's: `width`, or its own when that is nil or infinite.
    /// Short of its own width, the track narrows each segment by its share.
    static func widths(
        _ own: [CGFloat], in width: CGFloat?, equalWidths: Bool, fills: Bool, spacing: CGFloat
    ) -> [CGFloat] {
        guard let widest = own.max() else { return [] }
        let wanted = equalWidths ? own.map { _ in widest } : own
        let total = wanted.reduce(0, +)
        guard let width, width.isFinite else { return wanted }
        let room = max(0, width - spacing * CGFloat(own.count - 1))
        if room < total {
            return total > 0 ? wanted.map { $0 * room / total } : wanted
        }
        guard fills else { return wanted }
        let over = (room - total) / CGFloat(own.count)
        return wanted.map { $0 + over }
    }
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
