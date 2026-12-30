import M3EUIKit
import SwiftUI

/// The SwiftUI kit's gallery: a list of pages, each showing some of the kit's
/// components at work. The launch argument `-page NAME` opens one page by
/// itself, which `tools/swift_gallery.sh` uses to screenshot them; `-example
/// NAME` shows one of the guide's examples, for the guide's pictures.
@main
struct GalleryApp: App {
    @State private var theme = GalleryTheme()

    private let page = argument("-page")
    private let example = argument("-example")

    /// What follows `name` among the launch arguments.
    private static func argument(_ name: String) -> String? {
        let arguments = ProcessInfo.processInfo.arguments
        guard let index = arguments.firstIndex(of: name), index + 1 < arguments.count else { return nil }
        return arguments[index + 1]
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if let page {
                    GalleryPages.page(page)
                } else if let example {
                    GalleryExample(name: example, press: Self.argument("-press"))
                } else {
                    GalleryHome()
                }
            }
            .environment(theme)
            .m3eTheme(themeMode: theme.mode, tint: theme.tint)
        }
    }
}

/// What the theme page changes and the whole gallery reads.
@Observable
final class GalleryTheme {
    var mode = M3EThemeMode.system
    var tint = M3ETheme.brandColor
}

/// The list of pages.
struct GalleryHome: View {
    @State private var open: String?
    @Environment(GalleryTheme.self) private var theme

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    ForEach(GalleryPages.families, id: \.title) { family in
                        M3EFormCard(LocalizedStringKey(family.title)) {
                            ForEach(family.pages, id: \.name) { page in
                                M3ESettingRow(
                                    LocalizedStringKey(page.title),
                                    subtitle: Text(LocalizedStringKey(page.subtitle)),
                                    systemImage: page.systemImage
                                ) { open = page.name }
                            }
                        }
                    }
                }
                .padding(16)
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .m3eShellAppBar("Gallery")
        }
        .fullScreenCover(isPresented: Binding(get: { open != nil }, set: { if !$0 { open = nil } })) {
            if let open {
                GalleryPages.page(open)
                    .environment(\.galleryClose, GalleryClose { self.open = nil })
                    .m3eTheme(themeMode: theme.mode, tint: theme.tint)
            }
        }
    }
}

/// Goes back to the list; a page opened by itself has none.
struct GalleryClose {
    let action: () -> Void
}

extension EnvironmentValues {
    @Entry var galleryClose: GalleryClose?
}

/// The button of a page's bar that goes back to the list.
struct GalleryCloseItem: ToolbarContent {
    let close: GalleryClose?

    var body: some ToolbarContent {
        if let close {
            ToolbarItem(placement: .cancellationAction) {
                Button("Close", systemImage: "xmark", role: .cancel, action: close.action)
            }
        }
    }
}

/// A page of components under each other, with the page's title in its bar.
struct GalleryScroll<Content: View>: View {
    let title: LocalizedStringKey
    @ViewBuilder let content: Content
    @Environment(\.galleryClose) private var close

    init(_ title: LocalizedStringKey, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) { content }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .m3eSecondaryAppBar(title, showsBackButton: false)
            .toolbar { GalleryCloseItem(close: close) }
        }
    }
}

/// A titled part of a page.
struct GallerySection<Content: View>: View {
    let title: LocalizedStringKey
    @ViewBuilder let content: Content
    @Environment(\.m3eTypography) private var type

    init(_ title: LocalizedStringKey, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title).font(type.sectionTitle).accessibilityAddTraits(.isHeader)
            content
        }
    }
}
