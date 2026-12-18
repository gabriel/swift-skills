# Reliable snapshot comparisons

## Async state

Drive the model explicitly. A single image render may never run a view's lifecycle task. Use deterministic data and distinct names for each state.

```swift
@Test @MainActor
func inbox() async throws {
    let model = InboxModel()
    let view = InboxView(model: model)
    assertRender(view: view, device: .any, named: "empty")
    await model.load()
    assertRender(view: view, device: .any, named: "loaded")
}
```

If the operation returns before an observable update, wait for a specific condition with `let ready = try await expression(timeout: 2) { model.loaded }` then `try #require(ready)` before capturing.

## Recording

- Match the reference OS, simulator, appearance, fonts and dimensions. iOS filenames include device and OS information.
- Inspect the suite's recording policy first. For example, this repository's `.snapshots(record: .failed)` can overwrite a failed reference. Review the original and actual images before keeping any change.
- On 0.1.13, omit the assertion's `record:` to inherit configuration. Use `SNAPSHOT_TESTING_RECORD=never swift test` for comparisons when no explicit policy overrides it. For intentional updates, scope recording to the relevant test, review the PNG diff and rerun in comparison mode. Explicit `record: false` maps to recording missing images in this version.
- On macOS, 0.1.13 adds `backingScale:` (default 2) to hosted captures. Use `try snapshotImage(view: view, size: size)` and `assertSnapshot(image: image)` when inspecting the same bitmap before comparing it.
