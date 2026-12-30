import M3EUIKit
import SwiftUI

/// One of the guide's examples by itself (`-example NAME`), for its picture
/// in docs/: see tools/guide_shots.py. With `-press LABEL` the button of that
/// name is pressed first, to show what it opens.
struct GalleryExample: View {
    let name: String
    let press: String?

    /// The examples that fill a page; the others are as high as they are, in
    /// a page's middle, with a margin.
    private static let pages: Set = [
        "add_fab", "nav_bar", "navigation_suite", "tab_active", "expandable_fab",
        "app_bars", "floating_snack_bar", "app_loading",
    ]

    var body: some View {
        Group {
            if let example = DocExamples.all.first(where: { $0.name == name })?.view {
                if Self.pages.contains(name) {
                    example
                } else {
                    example
                        .padding(24)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color(uiColor: .systemGroupedBackground))
                }
            } else {
                Text("No example named \(name)")
            }
        }
        .statusBarHidden()
        .persistentSystemOverlays(.hidden)
        .task {
            guard let press else { return }
            try? await Task.sleep(for: .seconds(1))
            let windows = UIApplication.shared.connectedScenes
                .compactMap { $0 as? UIWindowScene }.flatMap(\.windows)
            for window in windows where activate(press, in: window) { break }
        }
    }

    /// Presses the first element whose name starts with `label`, as VoiceOver would.
    private func activate(_ label: String, in element: NSObject) -> Bool {
        if element.isAccessibilityElement, element.accessibilityLabel?.hasPrefix(label) == true {
            return element.accessibilityActivate()
        }
        let count = element.accessibilityElementCount()
        let children = count != NSNotFound && count > 0
            ? (0..<count).compactMap { element.accessibilityElement(at: $0) as? NSObject }
            : []
        let subviews: [NSObject] = (element as? UIView)?.subviews ?? []
        return (children + subviews).contains { activate(label, in: $0) }
    }
}
