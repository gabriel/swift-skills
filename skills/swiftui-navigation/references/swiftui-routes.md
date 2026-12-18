# Routing across features

For SwiftPM add `.package(url: "https://github.com/gabriel/swiftui-routes", from: "0.3.3")` and link `.product(name: "SwiftUIRoutes", package: "swiftui-routes")` in each importing target.

## Typed and external entry points

Expose the registration function from the feature. Invoke it once in the app's registry initializer before returning the registry. Use a shared value type only where callers need to construct it.

```swift
import SwiftUI
import SwiftUIRoutes

public struct Album: Routable {
    public let id: Int
    public init(id: Int) { self.id = id }
    public var route: Route { Route("/album/\(id)") }
}

@MainActor
public func registerAlbums(in routes: Routes) {
    routes.register(type: Album.self) { album in
        Text("Album \(album.id)")
    }
    routes.register(path: "/album/:id") { route in
        if let text = route.param("id"), let id = Int(text) {
            Text("Album \(id)")
        } else {
            Text("Invalid album")
        }
    }
}
```

- `Routable` requires `Sendable` and a `route` property. In 0.3.3, `path.push(Album(id: 42))` looks up the concrete type. Register the path separately for URL callers. `routes.view(Album(id: 42))` also renders directly in a custom presenter.
- `RoutePath` stores `AnyRoutable` values. Use the push helpers or wrap values for `NavigationLink(value: AnyRoutable(Album(id: 42)))`. Use `.routeSheet(routes: appRoutes, item: $sheet, stacked: true)` for independent navigation within a sheet.
- In 0.3.3, use `Route(string: "/album/42?tab=tracks")` or `Route(url: url)` to parse query items. A raw String passed to push is treated as a path. A custom scheme like `music://album/42` includes the simple host in the path. An HTTPS link uses the path after the domain.
- Exact paths win over patterns, then the first matching pattern wins. Use `register(paths:)` for aliases. Check incoming schemes, hosts, IDs and access before navigating. Query fields can shadow captures such as `id`, so rebuild trusted parameters when necessary.

## Check the resolved version

The [main branch](https://github.com/gabriel/swiftui-routes) adds `canOpen`, `resolver` and `registerFallback` beyond 0.3.3. Where available, check `routes.canOpen(url)` before pushing and use a fallback for unknown routes. A resolver snapshot reflects registrations at capture time. Newer matching rules prioritize registered types and allow path fallback for unregistered routable values. Test exact paths, overlapping patterns and unknown links against the version the app uses.
