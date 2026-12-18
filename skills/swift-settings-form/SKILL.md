---
name: swift-settings-form
description: Build standalone or pane-level macOS preference forms with SettingsUI from swift-settings-ui. Use for SettingsForm sections, descriptive rows, toggles, pickers and shortcut keycaps.
---

# Settings forms

Use the `SettingsUI` product from [swift-settings-ui 0.1.8](https://github.com/gabriel/swift-settings-ui/tree/0.1.8) on macOS 15+ with Swift 6. A form can be the entire content of a Settings scene or a detail view. It needs no sidebar or navigation state.

```swift
import SettingsUI
import SwiftUI

struct GeneralPreferences: View {
    @AppStorage("showHints") private var showHints = true
    @AppStorage("theme") private var theme = "system"

    var body: some View {
        SettingsForm {
            Section("Appearance") {
                SettingsPicker("Theme", selection: $theme) {
                    Text("System").tag("system")
                    Text("Dark").tag("dark")
                }
                SettingsToggle("Show hints", subtitle: "Include keyboard shortcuts.", isOn: $showHints)
            }
            Section {
                SettingsRow("Search") {
                    SettingsShortcut(["⌘", "F"], accessibilityLabel: "Command F")
                }
                SettingsRow("Theme", subtitle: "Restore the system appearance.") {
                    Button("Reset") { theme = "system" }
                }
            } header: {
                Text("Commands")
            } footer: {
                Text("Shortcuts apply in the active window.")
            }
        }
    }
}
```

- Bind to the app's existing preferences model when available. Match each picker tag to the selection type and include the persisted value among the choices.
- Place rows directly inside SwiftUI `Section`. The form supplies scrolling, separators and padding between sibling rows. A wrapping stack groups its children into one row. Native controls such as `Toggle` also work.
- Use `SettingsRow` for a trailing value, control or action. Row, toggle and picker accept an optional `subtitle:` immediately after the title.
- `SettingsShortcut` displays keycaps. Supply a localized spoken label and handle shortcut registration or editing in the app.
