---
name: macos-menu-bar
description: Design or implement a macOS menu bar icon, live readings and an interactive panel or popover with SwiftUI and AppKit. Use for MenuBarExtra, NSStatusItem, screen-edge clicks and NSPanel content shared with a window toolbar.
---

# macOS menu bar icons and panels

Decide what a person should recognize without clicking, then what they
should be able to do in one click. Start with [Hancho's illustrated example](references/hancho.md)
for the icon variants, Details disclosure, tinted actions and toolbar layout.

## Pick one host for the menu bar item

- For commands, use a SwiftUI `MenuBarExtra` with the default menu style.
  For an interactive view use `.menuBarExtraStyle(.window)` (macOS 13+).
- Use an AppKit `NSStatusItem` when you need measured variable-width readings,
  different primary and secondary clicks, or explicit panel positioning.
  [StatusItem.swift](references/StatusItem.swift) shows a template image,
  an optional reading, an icon-only fallback and top-edge click handling.
- For a second entry point in a window toolbar, share the view, data source,
  actions and preferences. A system popover works for simple content. If it
  mutes Liquid Glass controls or you need precise placement, use the same
  `NSPanel` implementation at both anchors. Show one panel at a time and
  keep toolbar access working when the status item is hidden.

## Make the icon readable at a glance

1. Pick a recognizable silhouette. Start with an SF Symbol or a transparent,
   monochrome template image. Let the system tint the image on light, dark
   and selected backgrounds. Check it at actual menu bar size.
2. Add a value only if it changes a decision. Use monospaced digits, compact
   units and a stable width for likely values. Keep the most useful reading
   first. Use a dash for a missing pinned value so the next value stays put.
3. Budget for the button's screen, menu bar cutout and competing menus.
   Measure with the drawing font. Drop trailing columns before the primary
   signal, then fall back to the icon. Preserve the user's saved choices.
   Refresh the budget and scale when displays change.
4. Derive the image, tooltip and VoiceOver value from the same privacy-filtered
   snapshot. Expand abbreviations and units in speech. A bitmap needs its own
   button accessibility label and value. Skip rendering unchanged pixels even
   when the spoken description changes.

## Build the content from the top down

1. Lead with the answer and its units. Follow with alerts or a few important
   readings. Expand details in place with a plain `DisclosureGroup`. Keep a
   stable label and the native chevron. Let the entire label, including
   whitespace and trailing status, toggle it. Give any trailing action a
   separate hit target.
2. Below a divider, pair the main action with its target. Keep one action
   beside a picker, show progress inside the picker and update the button
   title as the task changes. Keep frequent commands visible, group occasional
   actions in a gear menu and reserve the footer for version, updates and copy.
3. On macOS 26+, group related controls in a `GlassEffectContainer`. Use
   `.glass` for regular buttons and `.glassProminent` with a local `.tint`
   for the primary action. Use `.bordered` and `.borderedProminent` on older
   systems. Give icon buttons a name and help. Keep the disclosure plain.

This minimal macOS 14+ example uses a system window. Supply the latest values
from the shared store. Persist the user's disclosure choice under one key
per panel. Keep transient navigation and alert-driven expansion separate.

```swift
import SwiftUI

struct MemoryExtra: Scene {
    let panel: MemorySummary

    var body: some Scene {
        MenuBarExtra("Memory", systemImage: "memorychip") { panel }
            .menuBarExtraStyle(.window)
    }
}

struct MemorySummary: View {
    let freePercent: Int?
    let pressure: String?
    let readings: [String]
    let customize: () -> Void
    let refresh: () -> Void
    let openApp: () -> Void
    @AppStorage("memory.showDetails") private var expanded = false
    @State private var hovering = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            LabeledContent("Free or cached", value: freePercent.map { "\($0)%" } ?? "Unavailable")
                .monospacedDigit()
            DisclosureGroup(isExpanded: $expanded) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 6) {
                        ForEach(readings.indices, id: \.self) { Text(readings[$0]) }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(maxHeight: 220)
                .scrollBounceBehavior(.basedOnSize)
            } label: {
                HStack {
                    HStack {
                        Text("Details")
                        Spacer()
                        if !expanded, let pressure { Text(pressure).foregroundStyle(.secondary) }
                    }
                    .frame(minHeight: 36)
                    .contentShape(Rectangle())
                    .background(.primary.opacity(hovering ? 0.055 : 0), in: RoundedRectangle(cornerRadius: 6))
                    .onHover { hovering = $0 }
                    .onTapGesture { expanded.toggle() }
                    if expanded {
                        Button("Customize", action: customize).controlSize(.small).panelButtons()
                    }
                }
            }
            Divider()
            HStack {
                Button("Open", action: openApp)
                Spacer()
                Button("Refresh", systemImage: "arrow.clockwise", action: refresh)
                    .labelStyle(.iconOnly)
                    .help("Refresh readings")
                SettingsLink { Label("Settings", systemImage: "gearshape") }
                    .labelStyle(.iconOnly)
                    .help("Settings")
            }
            .panelButtons()
        }
        .padding(16)
        .frame(width: 356)
    }
}

private extension View {
    @ViewBuilder func panelButtons() -> some View {
        if #available(macOS 26, *) {
            GlassEffectContainer(spacing: 6) { self.buttonStyle(.glass) }
        } else {
            buttonStyle(.bordered)
        }
    }
}
```

Use `SettingsLink` with an app `Settings` scene. Provide a route to restore a
hidden item and include Quit if this is the app's only entry point.

## Share a custom panel between two anchors

Give the `NSPanel` a `[.borderless, .nonactivatingPanel]` style mask. Allow
it to become key for search and shortcuts while keeping `canBecomeMain`
false. Present it with `makeKeyAndOrderFront`.
Activate the app when an action explicitly opens its window. Dismiss the
old panel before switching anchors and reset local navigation.

- **Status item.** Center the panel below the button at `.statusBar` level.
  Keep it visible while another app is active and highlight the button.
- **Toolbar.** Use a noninteractive background view to get the button's live
  position. Attach the panel to the window with `addChildWindow(_:ordered:)`,
  inherit its appearance and align trailing edges. Open above the button
  when space below runs out. Reposition after moves and resizes. Dismiss
  when the parent closes or minimizes, or when the app resigns active.

```swift
import AppKit
import SwiftUI

struct ToolbarMemoryButton: View {
    @State private var anchor = NSView()
    let toggle: (NSView) -> Void

    var body: some View {
        Button("Model Status", systemImage: "memorychip") { toggle(anchor) }
            .help("Show memory usage and model status")
            .background { Anchor(view: anchor).allowsHitTesting(false) }
    }

    private struct Anchor: NSViewRepresentable {
        let view: NSView
        func makeNSView(context: Context) -> NSView { view }
        func updateNSView(_ nsView: NSView, context: Context) {}
    }
}
```

Convert either anchor using `window.convertToScreen(anchor.convert(anchor.bounds, to: nil))`.
Clamp to that screen's `visibleFrame`. Keep the top fixed when growing down.
Budget for the header, disclosure **including native insets**, divider and
bottom controls before sizing the scrolling middle. When the controller owns
the frame, set `NSHostingController.sizingOptions` to `[]`. Defer frame changes
until layout completes and verify the same panel is still presented.

## Toggle once per press

Retain the sample `StatusItem` at app scope. Its `toggle` callback
receives the anchor button. Call `install()` when enabled
and `update(freePercent:availableWidth:)` when samples or layout change.
Set `secondaryClick` to show a command menu on right-click or Control-click.

- Toggle on primary mouse **down**. The release can miss the button at the
  screen edge. The example's local monitor handles only the gap above the
  button in its own window. Pass through unrelated events and Command drags.
- Monitor outside clicks only while the panel is open. Exclude the panel,
  child menus and both anchors. A global copy can arrive first. Use
  `item.hitArea?.contains(screenPoint)` to exclude the same top edge even
  when the menu bar auto-hides. If a stale frame caused dismissal, ignore
  a forwarded action with that press's event number. A distinct press
  should work immediately.
- Let Escape back out of a picker before closing. On dismissal remove the
  global monitor, detach any child panel, clear the highlight and cancel
  panel-only work. Keep the example's local monitor installed so the top
  edge can also open the panel. Call `item.remove()` when disabling the item.

## Check on a Mac

Check light, dark and selected icons, a crowded menu bar, long values,
unavailable data and VoiceOver. Try opening with another app active, changing
screens and clicking repeatedly at the very top and just beyond the item's
right edge. Try the chevron, pressure text and Customize independently.
Scroll expanded details and check the bottom controls stay reachable.
Switch anchors, resize the window, then hide and restore the status item.
Check keyboard access, remembered expansion, one sampler across both hosts
and privacy in tooltips, speech, copied text and secondary actions.
