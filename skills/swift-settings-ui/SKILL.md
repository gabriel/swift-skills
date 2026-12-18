---
name: swift-settings-ui
description: Build macOS Settings windows with gabriel/swift-settings-ui. Use for SettingsBrowser search and history, pane selection, or a custom SettingsSplitView sidebar. For form controls alone use swift-forms-ui.
---

# Settings windows with SettingsUI

The Swift 6 package [swift-settings-ui](https://github.com/gabriel/swift-settings-ui/tree/0.1.8) at 0.1.8 targets macOS 15+. Link `.product(name: "SettingsUI", package: "swift-settings-ui")`. The app supplies the SwiftUI `Settings { Preferences() }` scene, window sizing and stored preferences.

## Searchable panes

Keep a nonoptional selection in the host. Give each pane a unique, stable Hashable ID across all groups. Update that same selection for programmatic navigation so Back and Forward track it.

```swift
import SettingsUI
import SwiftUI

struct Preferences: View {
    enum Pane: Hashable { case general, keys }
    @State private var pane = Pane.general

    var body: some View {
        SettingsBrowser(selection: $pane, groups: [
            SettingsPaneGroup("Application", panes: [
                SettingsPane("General", systemImage: "gear", color: .gray,
                             id: .general, keywords: ["Appearance"]),
                SettingsPane("Shortcuts", systemImage: "keyboard", color: .blue, id: .keys)
            ])
        ]) { selected in
            switch selected {
            case .general: Text("General preferences")
            case .keys: Text("Keyboard shortcuts")
            }
        }
        .frame(minWidth: 700, minHeight: 420)
    }
}
```

Search filters the sidebar by group, pane title and keywords. Keep the detail visible even when its row is filtered out. For pane controls built with [FormsUI](https://github.com/gabriel/swift-forms-ui), see [swift-forms-ui](../swift-forms-ui/SKILL.md). Link the separate `FormsUI` product in the target that imports it.

## Custom sidebar

Choose `SettingsSplitView` when the app supplies its own sidebar structure. Change the state to `@State private var pane: Pane? = .general`. The selection is optional and the detail closure reads it directly.

```swift
SettingsSplitView(selection: $pane) {
    Section("Application") {
        SettingsSidebarRow("General", systemImage: "gear", value: Pane.general)
        SettingsSidebarRow("Shortcuts", systemImage: "keyboard", color: .blue, value: Pane.keys)
    }
} detail: {
    switch pane {
    case .general: Text("General preferences")
    case .keys: Text("Keyboard shortcuts")
    case nil: Text("Select a pane")
    }
}
```
