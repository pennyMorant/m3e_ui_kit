import SwiftUI

extension View {
    /// The pointer's highlight on iPadOS (and in visionOS, the gaze's), in
    /// `shape`, for a control the kit draws itself: iOS's own button styles
    /// show one as the pointer moves over them, a custom style or a plain
    /// button none. The other kits show Material's hover state layer on the
    /// same controls. The Mac, where SwiftUI has no hover effects, shows
    /// nothing.
    func m3eHoverHighlight(in shape: some Shape = Rectangle()) -> some View {
        #if os(iOS) || os(visionOS)
        contentShape(.hoverEffect, shape).hoverEffect(.highlight)
        #else
        self
        #endif
    }
}
