import M3EUIKit
import SwiftUI

/// The SwiftUI kit's gallery: one page of components at a time, picked by
/// the launch argument `-page NAME` (the first page without one). Built and
/// screenshot by `tools/swift_gallery.sh`.
@main
struct GalleryApp: App {
    private let name: String = {
        let arguments = ProcessInfo.processInfo.arguments
        if let index = arguments.firstIndex(of: "-page"), index + 1 < arguments.count {
            return arguments[index + 1]
        }
        return GalleryPages.names[0]
    }()

    var body: some Scene {
        WindowGroup {
            GalleryPages.page(name).m3eTheme()
        }
    }
}

/// The shell with the bottom sheet open.
struct GallerySheetPage: View {
    @State private var isPresented = false

    var body: some View {
        GalleryPages.shell(showsFab: false)
            .m3eBottomSheet("Filter entries", isPresented: $isPresented, subtitle: "Pick what to show") {
                M3ESelectablePillGroup(["All", "Food", "Travel", "Home"], selection: .constant("Food")) { Text($0) }
            }
            .task { isPresented = true }
    }
}

/// The controls with the confirm dialog open.
struct GalleryDialogPage: View {
    @State private var isPresented = false

    var body: some View {
        GalleryPages.controls()
            .m3eConfirmDialog("Delete entry?", isPresented: $isPresented, confirmTitle: "Delete", isDestructive: true) {
            } message: {
                Text("This can't be undone.")
            }
            .task { isPresented = true }
    }
}
