import SwiftUI

/// A tap target larger than what is drawn, that moves nothing around it:
/// lays out its one view at least 44 by 44 points, iOS's smallest tap
/// target, centred where the view sits, while the view takes only its own
/// size in its parent's layout. The other kits keep Material's 48-dp touch
/// target the same way, around a control drawn smaller.
///
/// Give the view a flexible frame (`.frame(maxWidth: .infinity, maxHeight:
/// .infinity)`, inside a button's label so that the button's frame, which
/// takes the taps, is that large), within which it draws at its own size.
/// Its own size is its ideal size, or as high as it needs at the width its
/// parent offers when that is less. The target may reach past its parent's
/// bounds, into the padding around it.
struct M3ETapTarget: Layout {
    /// iOS's smallest tap target, each way.
    static let minimumSize: CGFloat = 44

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard let view = subviews.first else { return .zero }
        let ideal = view.sizeThatFits(.unspecified)
        guard let width = proposal.width, width < ideal.width else { return ideal }
        return view.sizeThatFits(ProposedViewSize(width: width, height: nil))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard let view = subviews.first else { return }
        let size = CGSize(width: max(bounds.width, Self.minimumSize), height: max(bounds.height, Self.minimumSize))
        view.place(at: CGPoint(x: bounds.midX, y: bounds.midY), anchor: .center, proposal: ProposedViewSize(size))
    }
}
