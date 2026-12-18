---
name: swift-toast
description: Add window-scoped macOS notifications with gabriel/swift-toast (ToastUI). Use for ToastCenter queues, toastHost placement, async error reporting and dismissal.
---

# ToastUI

Use [swift-toast 0.1.1](https://github.com/gabriel/swift-toast/tree/0.1.1) with Xcode 26+ and macOS 15+. Link `.product(name: "ToastUI", package: "swift-toast")`.

Own one main-actor `ToastCenter` in each window's root view. Attach one host to the full content area and pass that center to child views or operation handlers. Capture the originating center before starting async work so switching windows cannot redirect feedback.

```swift
import SwiftUI
import ToastUI

struct SaveWorkspace: View {
    let save: @MainActor () async throws -> Void
    @State private var toasts = ToastCenter()

    var body: some View {
        Button("Save") {
            Task { [toasts] in
                do {
                    try await save()
                    toasts.show("Saved")
                } catch {
                    toasts.report(error)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .toastHost(toasts)
    }
}
```

- Use a separate center and host inside a sheet for feedback that belongs above that sheet.
- `show(_:severity:)` defaults to `.info` and accepts `.warning` or `.error`. It trims whitespace, ignores blank messages and coalesces pending duplicates with the same text and severity.
- `report(_:)` ignores `CancellationError` and shows other localized descriptions as errors. Supply a user-facing message instead when the underlying description contains private details.
- The oldest pending toast stays visible until dismissed. For programmatic dismissal, call `toasts.dismiss(toast.id)` with the intended entry from `pending`. Test queue order and duplicate handling on the main actor without waiting for a timer.
