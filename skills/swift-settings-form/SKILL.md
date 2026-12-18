---
name: swift-settings-form
description: Build grouped macOS form inputs in windows, inspectors and Settings panes with native SwiftUI or SettingsUI from swift-settings-ui. Use for SettingsForm, labeled controls, shared bindings, validation and shortcut keycaps.
---

# macOS forms

## Choose the form

Follow the host app’s existing dependencies. For native SwiftUI use `Form` with `.formStyle(.grouped)`, `Section`, `LabeledContent` and standard controls. Keep navigation, backgrounds and sheet presentation in the host.

## SettingsUI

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

## Share inputs between hosts

Pass bindings from the host to preserve existing keys, defaults and save or cancel behavior. Bind to a draft when changes need confirmation. Disabling a dependent control should preserve its value.

```swift
import SettingsUI
import SwiftUI

struct ExportOptions: View {
    @Binding var resize: Bool
    @Binding var width: Int

    var body: some View {
        SettingsForm {
            Section("Image Size") {
                SettingsToggle("Resize on Export", isOn: $resize)
                SettingsPicker("Width", selection: $width) {
                    Text("800 px").tag(800)
                    Text("1600 px").tag(1600)
                }
                .disabled(!resize)
            }
        }
    }
}
```

- Use a single bounded binding for a slider and numeric field so clamping and rounding agree. Label both controls, preserve accessible names when hiding labels and show units beside the value.
- Put validation and loading feedback near the affected input or in a section footer. For permissions, prevent duplicate requests while pending and refresh status when the app becomes active.
- Preserve searchable selection for large catalogs. Keep previews and scoped resets near their inputs.

## Check the layout

When matching the SettingsUI style by hand, use a subtle group fill with 6–8 point corners and no outline. Give rows 10 points of horizontal padding, at least 9 points above and below, and a minimum height of 42 points. Allow multiline labels and tall controls to expand. Inset a single one-pixel divider between adjacent rows to align with the content, using the primary color at 10% opacity.

Check light and dark appearances, narrow widths, long labels, keyboard focus, and VoiceOver names. Exercise enabled, disabled, loading, empty, and error states where relevant. When two hosts share a form, change values in each and verify synchronization, persistence, and which window presents sheets.
