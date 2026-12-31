---
name: macos-windows
description: Build or review native macOS workspace windows in SwiftUI and AppKit. Use for split views with a collapsible or permanently hidden sidebar, unified toolbars, button placement, window titles and content scrolling under the title bar.
---

# Native macOS workspace windows

Use one window structure for both layouts. Let `NSSplitViewController` own
the sidebar, divider and detail. Let the window own the title, traffic lights,
dragging, toolbar overflow and scroll edge. This pattern is useful when an app
needs the same detail behavior in both layouts or precise control over collapse.
Keep a working `NavigationSplitView` for ordinary SwiftUI navigation.

## Choose the sidebar policy once per window

Use [WorkspaceSplit.swift](references/WorkspaceSplit.swift) with this example
(macOS 14+). Both initializers install a native sidebar item and a detail item.
The choice belongs to the window. An empty project list can still have a sidebar.

```swift
import SwiftUI

struct WorkspaceScene: Scene {
    let workspace: Workspace

    var body: some Scene {
        Window("Workspace", id: "workspace") { workspace }
            .defaultSize(width: 960, height: 760)
            .windowToolbarStyle(.unified)
    }
}

struct Workspace: View {
    let hasSidebar: Bool
    let projects: [String]
    let messages: [String]
    let newChat: () -> Void
    let openModels: () -> Void

    @State private var actions = SidebarActions()
    @State private var selection: String?

    var body: some View {
        GeometryReader { geometry in
            if hasSidebar {
                WorkspaceSplit(width: geometry.size.width, actions: actions) {
                    List(projects, id: \.self, selection: $selection) { Text($0) }
                } detail: {
                    conversation
                }
            } else {
                WorkspaceSplit(width: geometry.size.width) { conversation }
            }
        }
        .ignoresSafeArea(.container, edges: .top)
        .frame(minWidth: hasSidebar ? 560 : 320, minHeight: 440)
        .navigationTitle(selection ?? "Workspace")
        .toolbar {
            if hasSidebar {
                ToolbarItem(placement: .navigation) {
                    Button("Toggle Sidebar", systemImage: "sidebar.left", action: actions.toggle)
                        .help("Toggle Sidebar")
                }
            }
            ToolbarItem(placement: .navigation) {
                Button("New Chat", systemImage: "square.and.pencil", action: newChat)
            }
            ToolbarItem(placement: .primaryAction) {
                Button("Models", systemImage: "cpu", action: openModels)
            }
        }
    }

    private var conversation: some View {
        ScrollView {
            LazyVStack(alignment: .leading) {
                ForEach(messages.indices, id: \.self) { Text(messages[$0]) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
    }
}
```

Declare this scene in the app's scene builder. Use `WindowGroup` for multiple
independent windows and create each window's actions and selection inside
its root view. Use stable model IDs for editable lists. Connect selection to the active
project and its messages in the app's model. The sample uses unique project
names and a static transcript for brevity.

- **Collapsible sidebar.** Keep the split and its two hosting controllers alive.
  Update their `rootView` values in place. Route the toolbar and View menu
  shortcut to the same window's `toggleSidebar(_:)`. Disable the command while
  another window or sheet owns focus. For restoration, give the split a stable
  `autosaveName` scoped to the workspace. Bound the sidebar by the available
  width after reserving the detail minimum and divider. Adapt the sample
  dimensions to the longest controls and the actual divider thickness.
- **Permanently hidden sidebar.** Supply `EmptyView`, set `canCollapse` and
  `isSpringLoaded` to false, then set `isCollapsed` before installing the items.
  Omit restoration, the toggle and its shortcut. The small controller override
  ignores direct responder-chain toggles. A sidebar that starts hidden but can
  reopen should use the collapsible policy with an initial collapsed state.

## Place the title and controls

For a SwiftUI scene, put `.navigationTitle` and one `.toolbar` on the outer root.
For an AppKit window use `.titled` and `.fullSizeContentView` alongside
the desired standard window buttons. Set `window.toolbarStyle = .unified`,
keep `titleVisibility = .visible` and set `window.title` when selection changes.
Set `representedURL` for an attached folder and clear it when detached.

| Intent | Native placement |
| --- | --- |
| Show the app, document or project name | Let macOS position the window title. Reserve `.principal` for a genuine custom control. |
| Toggle the sidebar, start a chat or open history | Use `.navigation` for leading buttons. With a visible sidebar these can appear in the detail column. |
| Open models or show status and other actions | Use `.primaryAction` for trailing items. Anchor a popover to its own button. |
| Keep related controls together | Use `ToolbarItemGroup`. On macOS 26+ a `ToolbarSpacer(.fixed, placement: …)` can separate groups. |

Give symbol buttons a text label, concise help and an enabled state. Let
lower-priority items overflow. Avoid a second title, hand-positioned traffic
lights, custom title-bar accessories and spacers intended to center text.

## Preserve the native scroll edge

- For an AppKit-owned window set the root `NSHostingController`'s
  `sceneBridgingOptions = .toolbars`. The split's child hosts have independent
  SwiftUI roots. Disable their scene bridging and explicitly pass required
  storage, theme, focus actions and window-opening callbacks.
- Extend the **split** through the top safe area. Let each child respect its
  own safe area. Give the detail scroll view the full height. A fixed top
  inset, opaque strip or clipped detail surface can cut off scrolling early.
  Keep system toolbar background behavior. Leave blur, dividers and pointer
  behavior to macOS.
- Check the first row at rest, then scroll a heading under the title. In a
  full-size window, convert the scroll view bounds to window coordinates and
  compare the top with the window height. Inspect the actual window in light
  and dark appearances, at minimum width and after reopening. Verify the title
  updates, commands work and no toolbar duplicates appear.
- Drag and toggle the visible sidebar, then resize and restore the window.
  Verify selection, draft and focus survive. In detail-only mode send a direct
  toggle, resize and drag near the edge. The detail should still fill the window.

See [Hancho's detail-only window](https://github.com/gabriel/hancho/blob/1bcc07bc326619a3b1b269efc7757b30e65738f0/Sources/Hancho/ChatWindow.swift)
and Fritz's [resizable split](https://github.com/gabriel/fritz/blob/d429617006f40885caa855f2161d81f3e3f1006d/app/Sources/Fritz/Views/ProjectsSidebar.swift)
and [window controller](https://github.com/gabriel/fritz/blob/d429617006f40885caa855f2161d81f3e3f1006d/app/Sources/Fritz/WorkspaceWindowController.swift).
For a status button shared with the system menu bar, see [macOS menu bar](../macos-menu-bar/SKILL.md).
