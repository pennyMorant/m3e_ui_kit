import SwiftUI

/// A page with its navigation that follows the window's size, as the
/// other kits' `M3ENavigationSuiteScaffold` (Material's
/// `NavigationSuiteScaffold`) puts a bar under a narrow window and a rail
/// beside a wide one.
///
/// On iOS it is a `TabView` in the `.sidebarAdaptable` style: the tab bar on
/// iPhone and in a narrow iPad window, and on a wide iPad window a tab bar
/// at the top that the reader can turn into a sidebar, as iPadOS's own apps
/// do. The bar floats in Liquid Glass.
///
/// The other kits' `variant`, `navigationSuiteType` and `floatingStyle`
/// choose between Material's bars and rail and tune them; iOS decides the
/// navigation from the window, so they have no counterpart here. Picking
/// another destination plays no haptic, as Material's navigation suite
/// plays none in the other kits (only the kit's floating bar plays one).
/// Each page reads ``SwiftUICore/EnvironmentValues/m3eTabActive`` and
/// ``SwiftUICore/EnvironmentValues/m3eTabActivationTick``, as in
/// ``M3EShellNavBar``.
public struct M3ENavigationSuiteScaffold<Content: View>: View {
    @Binding private var selection: Int
    private let destinations: [M3ENavDestination]
    private let content: (Int) -> Content

    /// Navigation over the pages of `destinations`.
    ///
    /// - Parameters:
    ///   - selection: the index of the selected destination, whose page is
    ///     shown. It is set when the reader picks a destination; an index out
    ///     of range shows the nearest one.
    ///   - destinations: the destinations, from leading to trailing (top to
    ///     bottom in the sidebar). When empty, nothing is drawn.
    ///   - content: the page of the destination at the given index.
    public init(
        selection: Binding<Int>,
        destinations: [M3ENavDestination],
        @ViewBuilder content: @escaping (Int) -> Content
    ) {
        self._selection = selection
        self.destinations = destinations
        self.content = content
    }

    public var body: some View { tabView }

    /// The tab view the scaffold is, silent as Material's navigation suite
    /// is in the other kits.
    var tabView: ShellTabView<Content> {
        ShellTabView(
            selection: $selection, destinations: destinations, adaptsToSidebar: true,
            playsSelectionHaptic: false, content: content
        )
    }
}

#Preview("Navigation suite scaffold") {
    @Previewable @State var selection = 0
    M3ENavigationSuiteScaffold(
        selection: $selection,
        destinations: [
            M3ENavDestination("Home", systemImage: "house"),
            M3ENavDestination("Ledger", systemImage: "list.bullet.rectangle"),
            M3ENavDestination("Settings", systemImage: "gearshape"),
        ]
    ) { index in
        NavigationStack {
            Text(verbatim: "Page \(index + 1)")
                .navigationTitle(Text(verbatim: "Destination \(index + 1)"))
        }
    }
    .m3eTheme()
}
