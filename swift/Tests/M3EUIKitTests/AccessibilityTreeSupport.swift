#if canImport(AppKit)
import Accessibility
import AppKit
import SwiftUI

/// A view in a window that is never shown, with SwiftUI's accessibility tree
/// turned on as an assistive app turns it on, so a test can read what
/// VoiceOver reads and act as VoiceOver acts.
///
/// SwiftUI builds its accessibility tree on the Mac only once an assistive
/// app asks for it, which it does by setting `AXEnhancedUserInterface` on
/// the application; the host sets it too.
@MainActor
final class AccessibilityHost {
    private let window: NSWindow
    private let host: NSView

    init(_ view: some View, width: CGFloat = 360, height: CGFloat = 600) {
        _ = NSApplication.shared.perform(
            NSSelectorFromString("accessibilitySetValue:forAttribute:"),
            with: NSNumber(value: true),
            with: "AXEnhancedUserInterface"
        )
        host = NSHostingView(rootView: view
            .m3eTheme()
            .environment(\.colorScheme, .light)
            .environment(\.locale, Locale(identifier: "en_US")))
        window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: width, height: height),
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        window.isReleasedWhenClosed = false
        window.contentView = host
        settle()
    }

    /// Lets SwiftUI apply pending changes and update the tree.
    func settle() {
        host.layoutSubtreeIfNeeded()
        RunLoop.main.run(until: Date().addingTimeInterval(0.05))
    }

    /// The elements directly under the window's content.
    var elements: [AccessibilityElement] {
        AccessibilityElement(host).children
    }

    /// Every element in the tree, depth first.
    var allElements: [AccessibilityElement] {
        func flatten(_ element: AccessibilityElement) -> [AccessibilityElement] {
            [element] + element.children.flatMap(flatten)
        }
        return elements.flatMap(flatten)
    }
}

/// An element of the accessibility tree, read through AppKit's
/// accessibility protocol.
@MainActor
struct AccessibilityElement {
    let object: NSObject

    init(_ object: NSObject) {
        self.object = object
    }

    private func attribute(_ name: String) -> Any? {
        object.responds(to: NSSelectorFromString(name)) ? object.value(forKey: name) : nil
    }

    /// The element's role, such as `AXButton`.
    var role: String? { attribute("accessibilityRole") as? String }

    /// What VoiceOver reads first.
    var label: String? { attribute("accessibilityLabel") as? String }

    /// What VoiceOver reads after the label: a static text's text, or
    /// another element's value.
    var value: String? {
        attribute("accessibilityValue") as? String ?? attribute("accessibilityValueDescription") as? String
    }

    /// The element's value when it is a number, such as a progress
    /// indicator's share done.
    var number: Double? { (attribute("accessibilityValue") as? NSNumber)?.doubleValue }

    /// What VoiceOver reads last, after a pause: the element's hint.
    var hint: String? { attribute("accessibilityHelp") as? String }

    /// Whether the element is enabled: false for a control VoiceOver hears
    /// as dimmed.
    var isEnabled: Bool? {
        object.responds(to: NSSelectorFromString("isAccessibilityEnabled"))
            ? object.value(forKey: "accessibilityEnabled") as? Bool : nil
    }

    /// The description of a chart, for its audio graph.
    var chartDescriptor: AXChartDescriptor? { attribute("accessibilityChartDescriptor") as? AXChartDescriptor }

    var children: [AccessibilityElement] {
        (attribute("accessibilityChildren") as? [Any] ?? []).compactMap { ($0 as? NSObject).map(AccessibilityElement.init) }
    }

    /// VoiceOver's swipe up on an adjustable element.
    func increment() {
        _ = object.perform(NSSelectorFromString("accessibilityPerformIncrement"))
    }

    /// VoiceOver's swipe down on an adjustable element.
    func decrement() {
        _ = object.perform(NSSelectorFromString("accessibilityPerformDecrement"))
    }
}
#endif
