# Swift Skills

Agent skills for building Apple apps with SwiftUI, AppKit and UIKit.
Start with [swift-skills](./skills/swift-skills/SKILL.md). It checks the latest
`main` for each task and reads only the guides and examples that apply.

## Set up one skill for all your projects

Paste this prompt into your coding agent once.

```text
Set up https://github.com/gabriel/swift-skills as a personal skill.
Install only the skills/swift-skills folder from the latest main, including
its scripts. Preserve any local customizations.

Use it at the start of each Apple UI task to find the latest relevant guides.
Verify the setup by telling me which skills you would use for a macOS Settings
window with grouped controls and which commit you checked.
```

| Agent | Personal skill folder | Invoke directly |
| --- | --- | --- |
| [Codex](https://developers.openai.com/codex/skills/) | `~/.agents/skills/swift-skills/` | `$swift-skills` |
| [Claude Code](https://code.claude.com/docs/en/skills) | `~/.claude/skills/swift-skills/` | `/swift-skills` |

New and updated guides appear on the next invocation without reinstalling.
The [Git helper](./skills/swift-skills/scripts/catalog.sh) keeps a separate cache
outside your project and flags results that may be stale if GitHub is unreachable.

### Point agents at the repo without installing

Paste this into a task, or add it to your project's `AGENTS.md` or `CLAUDE.md` for future tasks.

```text
For Apple UI work, use https://github.com/gabriel/swift-skills.
Start with skills/swift-skills/SKILL.md on the latest main. Read only the
relevant guides and examples from that commit. Say if you can't verify main.
```

### Install the full Claude Code plugin

To make every individual skill available as a command, install the plugin.

```shell
/plugin marketplace add gabriel/swift-skills
/plugin install swift-skills@swift-skills
```

Use `/swift-skills:swift-skills` to look up the current guides from the plugin.

## Skills

### [apple-ui-frameworks](./skills/apple-ui-frameworks/SKILL.md)

Decide which parts of a feature belong in SwiftUI, AppKit or UIKit. Plan a focused conversion and check that it preserves focus, selection, commands and window behavior.

### [macos-windows](./skills/macos-windows/SKILL.md)

Build a native workspace with one split view for both collapsible and permanently hidden sidebars. Place the title and toolbar buttons and let content scroll under the toolbar.

### [macos-menu-bar](./skills/macos-menu-bar/SKILL.md)

Build a [status item](./skills/macos-menu-bar/references/StatusItem.swift) that fits live readings and handles clicks at the screen edge. See how [Hancho's shared panel](./skills/macos-menu-bar/references/hancho.md) combines a native disclosure with tinted Liquid Glass controls in the menu bar and window toolbar.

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
