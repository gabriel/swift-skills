import AppKit
import SwiftUI

/// Keep one instance per window. The split retains its children, and the
/// toolbar only needs a weak link back to the current controller.
@MainActor
final class SidebarActions {
    fileprivate weak var controller: NSSplitViewController?

    func toggle() {
        controller?.toggleSidebar(nil)
    }
}

private final class DetailOnlyController: NSSplitViewController {
    // A menu command can reach the responder chain even without a button.
    override func toggleSidebar(_ sender: Any?) {}
}

/// macOS 14+. Choose the sidebar policy once per window identity.
/// The parent reserves at least 560 points for two columns, or 320 for one.
struct WorkspaceSplit<Sidebar: View, Detail: View>: NSViewControllerRepresentable {
    let width: CGFloat
    private let actions: SidebarActions?
    private let sidebar: Sidebar
    private let detail: Detail

    init(width: CGFloat, actions: SidebarActions,
         @ViewBuilder sidebar: () -> Sidebar, @ViewBuilder detail: () -> Detail) {
        self.width = width
        self.actions = actions
        self.sidebar = sidebar()
        self.detail = detail()
    }

    init(width: CGFloat, @ViewBuilder detail: () -> Detail) where Sidebar == EmptyView {
        self.width = width
        actions = nil
        sidebar = EmptyView()
        self.detail = detail()
    }

    @MainActor
    final class Coordinator {
        let sidebar: NSHostingController<Sidebar>
        let detail: NSHostingController<Detail>

        init(sidebar: Sidebar, detail: Detail) {
            self.sidebar = NSHostingController(rootView: sidebar)
            self.detail = NSHostingController(rootView: detail)
            // AppKit sizes the panes. The outer SwiftUI root owns the toolbar.
            self.sidebar.sizingOptions = []
            self.detail.sizingOptions = []
            self.sidebar.sceneBridgingOptions = []
            self.detail.sceneBridgingOptions = []
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(sidebar: sidebar, detail: detail)
    }

    private var sidebarLimit: CGFloat {
        min(340, max(220, width - 320 - 1))
    }

    func makeNSViewController(context: Context) -> NSSplitViewController {
        let split = actions == nil ? DetailOnlyController() : NSSplitViewController()
        split.splitView.isVertical = true
        let left = NSSplitViewItem(sidebarWithViewController: context.coordinator.sidebar)
        let right = NSSplitViewItem(viewController: context.coordinator.detail)
        right.minimumThickness = 320
        if let actions {
            left.minimumThickness = 220
            left.maximumThickness = sidebarLimit
            left.canCollapseFromWindowResize = false
            left.collapseBehavior = .preferResizingSiblingsWithFixedSplitView
            actions.controller = split
        } else {
            left.canCollapse = false
            left.isSpringLoaded = false
            left.isCollapsed = true
        }
        split.splitViewItems = [left, right]
        return split
    }

    func updateNSViewController(_ split: NSSplitViewController, context: Context) {
        if actions != nil, let left = split.splitViewItems.first, left.maximumThickness != sidebarLimit {
            left.maximumThickness = sidebarLimit
        }
        context.coordinator.sidebar.rootView = sidebar
        context.coordinator.detail.rootView = detail
    }

    func sizeThatFits(_ proposal: ProposedViewSize, nsViewController: NSSplitViewController,
                      context: Context) -> CGSize? {
        guard let width = proposal.width, let height = proposal.height,
              width.isFinite, height.isFinite else { return nil }
        return CGSize(width: width, height: height)
    }
}
