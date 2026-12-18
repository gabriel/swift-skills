---
name: swiftui-navigation
description: Implement SwiftUI Routes (swift-routes, gabriel/swiftui-routes) navigation with a Routes registry, RoutePath, deep links, sheets and feature-owned destinations.
---

# SwiftUI Routes

Use the `SwiftUIRoutes` product from [swiftui-routes](https://github.com/gabriel/swiftui-routes/tree/0.3.3). The examples target 0.3.3. Keep one registry for the feature graph on the main actor and independent path state for each stack or window.

```swift
import SwiftUI
import SwiftUIRoutes

@MainActor
private let appRoutes: Routes = {
    let routes = Routes()
    routes.register(path: "/item/:id") { route in
        if let id = route.param("id") {
            Text("Item \(id)")
        }
    }
    return routes
}()

struct ItemRoot: View {
    @State private var path = RoutePath()
    @State private var sheet: (any Routable)?

    var body: some View {
        NavigationStack(path: $path) {
            ItemList()
                .routesDestination(routes: appRoutes, path: $path)
        }
        .routeSheet(routes: appRoutes, item: $sheet)
        .onOpenURL { url in
            guard url.scheme == "catalog", url.host == "item",
                  let id = Int(url.path.dropFirst()), id > 0 else { return }
            let item = Route("/item/\(id)")
            if Route(url: url).param("presentation") == "sheet" {
                sheet = item
            } else {
                sheet = nil
                path.push(item)
            }
        }
    }
}

private struct ItemList: View {
    @Environment(\.routePath) private var path

    var body: some View {
        Button("Item 42") { path.push(path: "/item/42", params: ["tab": "details"]) }
    }
}
```

Attach the destination to a stable child inside the stack, outside lazy rows. The modifier supplies a binding to descendants, including pushed views. Use `path.pop()` there to go back. A missing modifier leaves a constant, ineffective binding. Use `RouteStack(routes: appRoutes) { ItemList() }` if the caller needs no access to path state.

The example accepts `catalog://item/42?presentation=sheet` and builds a path from the validated ID. For typed values, cross-package registration and differences between releases, read [the routing reference](references/swiftui-routes.md).
