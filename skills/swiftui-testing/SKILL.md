---
name: swiftui-testing
description: Write and debug SwiftUI snapshot tests with gabriel/swiftui-snapshot-testing. Choose assertRender or assertSnapshot, size the view and manage platform-specific reference images.
---

# SwiftUI snapshot tests

Link `.product(name: "SwiftUISnapshotTesting", package: "swiftui-snapshot-testing")` to the test target. The examples work with [0.1.12](https://github.com/gabriel/swiftui-snapshot-testing/tree/0.1.12) and 0.1.13.

Use `assertRender` for pure SwiftUI content rendered by ImageRenderer. Use `assertSnapshot` for navigation, tabs and native controls that require UIKit on iOS or AppKit on macOS.

```swift
import SwiftUI
import SwiftUISnapshotTesting
import Testing

@Test @MainActor
func card() {
    assertRender(view: Text("Hello").padding(), device: .size(400, 120))
}

@Test @MainActor
func screen() {
    let view = NavigationStack { Text("Hello").navigationTitle("Inbox") }
    assertSnapshot(view: view, device: .size(375, 812))
}
```

**A mismatched device silently skips the assertion.** Both helpers accept `.size(width, height)` on either platform. Use `.iOS(width: 390, height: 844)` or `.macOS(width: 1200, height: 1000)` only on the matching host. These cases size and filter tests. Run the appropriate simulator or Mac destination to exercise that platform. The dimensions shown are also the respective `.any` defaults.

See [snapshot testing](references/snapshot-testing.md) for async state, recording and macOS capture options.
