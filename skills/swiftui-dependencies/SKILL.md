---
name: swiftui-dependencies
description: Choose and implement dependency injection for SwiftUI features, including initializer injection, Point-Free Dependencies, FactoryKit and Swift Service. Use for service lifetimes, preview overrides and test isolation.
---

# SwiftUI dependency injection

Start with the project's existing composition root and resolved package versions. Check the selected release's manifest for toolchain and deployment requirements. For a new feature, choose based on who creates each dependency and how tests replace it.

| Approach | Use when | Isolation |
|---|---|---|
| [Initializer injection](references/microapps.md) | A feature can accept a small set of functions or protocols | Pass fresh values to each model. Expose a public initializer across modules. |
| [Point-Free Dependencies](references/point-free-dependencies.md) | Features access clients through DependencyValues | Construct the model inside `withDependencies` to capture overrides. |
| [FactoryKit](references/factory.md) | Container registrations need different cache lifetimes | Use an isolated container per test. `onTest` selects a context shared by tests. |
| [Swift Service](references/swift-service.md) | A registry distinguishes Sendable and main-actor services | Bind a fresh `ServiceEnv` to the task before resolving services. |

Keep UI state on the main actor. For an observable model, exclude dependency property wrappers from observation with `@ObservationIgnored`. Own the model at a stable view boundary so body recomputation does not recreate it.
