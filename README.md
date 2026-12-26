# Swift Skills

A Claude Code plugin for building Apple apps. Choose between SwiftUI, AppKit and UIKit, then find examples for settings, forms, toasts, navigation, components, dependency injection and snapshot testing.

## Install

```shell
/plugin marketplace add gabriel/swift-skills
/plugin install swift-skills@swift-skills
```

## Skills

### [apple-ui-frameworks](./skills/apple-ui-frameworks/SKILL.md)

Decide which parts of a feature belong in SwiftUI, AppKit or UIKit. Plan a focused conversion and check that it preserves focus, selection, commands and window behavior.

### [swift-settings-ui](./skills/swift-settings-ui/SKILL.md)

Build macOS Settings windows with searchable panes, history or a custom sidebar.

### [swift-forms-ui](./skills/swift-forms-ui/SKILL.md)

Build grouped forms for iPhone, iPad and Mac with [FormsUI](https://github.com/gabriel/swift-forms-ui) or native SwiftUI. Use full-row disclosures and share bindings across windows, inspectors and Settings panes.

### [swift-toast](./skills/swift-toast/SKILL.md)

Show and dismiss window-scoped ToastUI messages and report asynchronous errors.

### [swiftui-navigation](./skills/swiftui-navigation/SKILL.md)

Navigation and routing patterns using [SwiftUI Routes](https://github.com/gabriel/swiftui-routes) — dual routing (URL-based deep linking + type-safe navigation), multi-package route registration, push/pop API.

### [swiftui-components](./skills/swiftui-components/SKILL.md)

SwiftUI source patterns and utilities

- **ScrollViewport** (internal source pattern) — Captures viewport geometry before ScrollView takes control, so descendants can size relative to the container
- **HipsterLorem** — Deterministic lorem ipsum generator with seeded RNG for stable previews and snapshot tests

### [swiftui-dependencies](./skills/swiftui-dependencies/SKILL.md)

Dependency injection patterns with a decision matrix for choosing between four approaches:

- **Point-Free** (swift-dependencies) — Type-safe DI with `@Dependency` and `withDependencies` testing
- **FactoryKit** — Container-based DI with scopes, contexts, and `@Injected`
- **Microapps** — Zero-dependency struct-based injection with function types
- **Swift Service** — Concurrency-first DI with compiler-enforced Sendable/MainActor boundaries

### [swiftui-testing](./skills/swiftui-testing/SKILL.md)

SwiftUI snapshot testing with `assertRender` (pure SwiftUI, fast) and `assertSnapshot` (UIKit or AppKit hosting), device simulation, and async test patterns.

## Swift Library

This repo also ships a Swift package (`SwiftUIPatterns`) with public HipsterLorem utilities. [ScrollViewport](./Sources/ScrollViewport.swift) is internal to the module.

```swift
.package(url: "https://github.com/gabriel/swift-skills", branch: "main")
```

## License

MIT
