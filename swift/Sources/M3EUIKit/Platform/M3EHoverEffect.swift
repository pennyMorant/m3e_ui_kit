import SwiftUI

extension View {
    /// The pointer's highlight on iPadOS (and in visionOS, the gaze's), in
    /// `shape`, for a control the kit draws itself: iOS's own button styles
    /// show one as the pointer moves over them, a custom style or a plain
    /// button none. The other kits show Material's hover state layer on the
    /// same controls. The Mac, where SwiftUI has no hover effects, shows
    /// nothing. A disabled control shows none, as the other kits' disabled
    /// controls show no hover layer.
    func m3eHoverHighlight(in shape: some Shape = Rectangle()) -> some View {
        modifier(M3EHoverHighlight(shape: shape))
    }
}

private struct M3EHoverHighlight<S: Shape>: ViewModifier {
    let shape: S

    @Environment(\.isEnabled) private var isEnabled

    func body(content: Content) -> some View {
        #if os(iOS) || os(visionOS)
        content.contentShape(.hoverEffect, shape).hoverEffect(.highlight, isEnabled: isEnabled)
        #else
        content
        #endif
    }
}
