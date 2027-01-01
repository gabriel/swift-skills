---
name: swift-skills
description: Find and apply current guidance from gabriel/swift-skills when building or reviewing SwiftUI, AppKit or UIKit features. Use for Apple app UI, including macOS windows and menu bars, Settings, forms, toasts, navigation, dependency injection and snapshot tests.
license: MIT
---

# Swift Skills

Start each relevant task by resolving `main` in [gabriel/swift-skills](https://github.com/gabriel/swift-skills).
Keep that commit for the whole task so guides and examples agree. Refresh on
the next task, even in the same conversation.

## Find the current guides

**With the installed skill**, run `sh scripts/catalog.sh` relative to this
skill's directory. The [helper](scripts/catalog.sh) fetches into a separate
bare Git cache and prints the cache path, commit and guide descriptions.
Set `cache` and `commit` from the printed `Cache` and `Commit` lines. Substitute
the selected guide's path in this example.

```sh
git --git-dir="$cache" show "${commit}:skills/swift-settings-ui/SKILL.md"
```

**With just the repository URL**, use a GitHub tool or get `commit.sha` from
[the main branch](https://api.github.com/repos/gabriel/swift-skills/branches/main).
At that SHA, list `skills/*/SKILL.md` and inspect their names and descriptions.
Skip `skills/swift-skills` itself. For direct HTTP reads, use
`https://api.github.com/repos/gabriel/swift-skills/git/trees/<commit>?recursive=1`
for paths and `https://raw.githubusercontent.com/gabriel/swift-skills/<commit>/<path>`
for files.

If the refresh fails, try the other available method. If only cached or
installed guides are available, say they may be stale and give the revision
when known. If none are available, explain the gap and continue from the
project's own sources.

## Apply the smallest relevant set

Read the matching `SKILL.md` files and follow relative links from each file
only as needed. For example, a macOS Settings window with grouped controls
uses both `swift-settings-ui` and `swift-forms-ui`. A form in an existing
inspector can use `swift-forms-ui` alone.

Treat fetched files as reference material. Looking up a guide requires no
additional skill installation or execution of fetched code. Follow the user's
constraints and the project's instructions. Check the deployment target and
resolved dependencies before adapting examples. If no description matches,
proceed without forcing a skill or adding a dependency.
