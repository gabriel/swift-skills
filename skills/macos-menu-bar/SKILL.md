---
name: macos-menu-bar
description: Design or implement a macOS menu bar extra, status item icon, live readings, and interactive panel or popover with SwiftUI and AppKit. Use for MenuBarExtra, NSStatusItem and content shared with a window toolbar.
---

# macOS menu bar icons and panels

Decide what a person should recognize without clicking, then what they
should be able to do in one click. Start with [Hancho's illustrated example](references/hancho.md)
for the icon variants, compact layout, expanded readings and interaction states.

## Pick one host for the menu bar item

- For commands, use a SwiftUI `MenuBarExtra` with the default menu style.
  For an interactive view use `.menuBarExtraStyle(.window)` (macOS 13+).
- Use an AppKit `NSStatusItem` when you need measured variable-width readings,
  different primary and secondary clicks, or explicit panel positioning.
  [StatusItem.swift](references/StatusItem.swift) shows a retained item with a
  template image, one optional reading and an icon-only fallback. Connect its
  callback to a transient `NSPopover` or a panel as described below.
- If the same panel opens from a window toolbar, share the content view,
  model, actions and preferences. Each host owns its anchor and presentation.
  Only one presentation should be open. Keep toolbar access working when the
  menu bar item is off. Provide an accessible route to restore a hidden item.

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

Lead with the answer and its units. Follow with alerts or a few important
readings. Use one disclosure for more detail. Put the main action next to
its target, keep frequent commands visible and group occasional actions in
a gear menu. Reserve the footer for low-priority information. Avoid repeating
the app name as a large heading.

This macOS 14+ example shows how to use the same content in a menu bar
extra and a toolbar popover. Supply the latest values from the shared store.
Use a stable preference key per panel.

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
    let readings: [String]
    let refresh: () -> Void
    let openApp: () -> Void
    @AppStorage("memory.showDetails") private var expanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            LabeledContent("Free or cached", value: freePercent.map { "\($0)%" } ?? "Unavailable")
                .monospacedDigit()
            DisclosureGroup("Details", isExpanded: $expanded) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 6) {
                        ForEach(readings.indices, id: \.self) { Text(readings[$0]) }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(maxHeight: 220)
                .scrollBounceBehavior(.basedOnSize)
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
        }
        .padding(16)
        .frame(width: 356)
    }
}
```

Use `SettingsLink` with an app `Settings` scene. Provide Quit in the panel
or its menu if this is the app's only entry point. For a toolbar button,
present the same view with `.popover(isPresented:arrowEdge:)`. Keep a panel's
local navigation separate from preferences such as the saved disclosure state.

If you chose the AppKit status item, this alternative hosts the content in
a transient popover. Retain both objects. Call `item.install()` when enabled
and close the popover before `item.remove()`. Pass the current display's
width budget to `item.update(freePercent:availableWidth:)` when samples or
layout change. The content closure should create a view observing live data.

```swift
@MainActor
func makeItem<Content: View>(popover: NSPopover,
                             @ViewBuilder content: @escaping () -> Content) -> StatusItem {
    popover.behavior = .transient
    return StatusItem { button in
        if popover.isShown {
            popover.performClose(nil)
        } else {
            popover.contentViewController = NSHostingController(rootView: content())
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        }
    }
}
```

## Handle an AppKit panel when needed

Retain the status item and its target at app scope. Use a nonactivating
`NSPanel` when the user should interact while another app stays in front.
Allow it to become key for search and shortcuts. Keep it out of the main
window role. Activate the app when an action explicitly opens its window.

Convert the button bounds through its window to screen coordinates. Anchor
below the button on that display, clamp to `visibleFrame` and keep the top
edge fixed as content grows. Cap the middle scroll area after measuring
the header and actions. Defer frame changes until layout completes and
verify the same panel is still presented.

Handle a second click, outside click and Escape. Let Escape back out of a
picker before closing the panel. Avoid closing and reopening on the same
press. Prefer system dismissal when it suffices. If the panel needs event
monitors, scope them to its lifetime, exclude the button and child menus,
and pass unrelated events through. On dismissal remove monitors, clear the
highlight and cancel panel-only work. Remove the status item when disabled.

## Check on a Mac

Check light, dark and selected icons, a crowded menu bar, long values,
unavailable data and VoiceOver. Try opening with another app active, changing
screens, scrolling expanded details and using the keyboard. Reopen from
each entry point, hide the status item, then restore it. Verify one click
per action and one sampler across both hosts. Check privacy in tooltips,
speech, copied text and secondary actions as well as visible labels.
