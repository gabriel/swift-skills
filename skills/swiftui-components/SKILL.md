---
name: swiftui-components
description: Size SwiftUI carousels and lazy content with the ScrollViewport pattern, or generate deterministic preview and snapshot text with SwiftUIPatterns.HipsterLorem.
---

# SwiftUI components

## ScrollViewport

[ScrollViewport.swift](https://github.com/gabriel/swift-skills/blob/main/Sources/ScrollViewport.swift) is a source pattern internal to SwiftUIPatterns. Use it in the same module or adapt the implementation in the app. Importing the package alone exposes neither the wrapper nor the environment key.

The wrapper creates its own scroll view. Choose its axis directly and read the measurement in a descendant so the environment override is in scope.

```swift
import SwiftUI

struct Carousel: View {
    var body: some View {
        ScrollViewport(.horizontal, showsIndicators: false) {
            Cards()
        }
    }
}

private struct Cards: View {
    @Environment(\.viewport) private var viewport

    var body: some View {
        LazyHStack {
            ForEach(1...10, id: \.self) { index in
                Text("Card \(index)")
                    .frame(width: viewport.size.width * 0.8)
            }
        }
    }
}
```

Nested wrappers keep the outermost measurement. See [scroll viewport](references/scroll-viewport.md) for safe areas and nested axes.

## HipsterLorem

Use the public generator for repeatable text in previews and snapshots. The repository has no 1.0.0 tag. For SwiftPM use `.package(url: "https://github.com/gabriel/swift-skills", branch: "main")` or pin a known revision. Link `.product(name: "SwiftUIPatterns", package: "swift-skills")`.

```swift
import SwiftUI
import SwiftUIPatterns

let headline = HipsterLorem.words(5, seed: 1)
let bodyCopy = HipsterLorem.approximately(1400, seed: 4)
let previewText = Text.hipsterLoremParagraphs(2, seed: 5)
```

See [HipsterLorem](references/hipster-lorem.md) for sentence, paragraph and test examples.
