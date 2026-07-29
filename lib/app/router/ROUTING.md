# Enterprise Routing Infrastructure

This document describes the navigation architecture for Adithya Security Services.

Implementation lives under `lib/app/router/`. Feature screens are **not** created here — only the scalable routing skeleton.

---

## Why GoRouter

| Criterion | Rationale |
| --- | --- |
| **Declarative routes** | Route table is data, easy to review and generate from conventions. |
| **Deep linking** | First-class URL / path matching on mobile, web, and desktop. |
| **Redirect pipeline** | Global and per-route redirects map cleanly to auth/splash guards. |
| **Named routes** | `goNamed` / `pushNamed` avoid brittle path literals in UI code. |
| **Shell / nested nav** | `ShellRoute` / `StatefulShellRoute` support authenticated chrome without rewriting the app. |
| **Flutter team direction** | Aligns with current Flutter navigation guidance and ecosystem tooling. |

Alternatives (`Navigator 1.0` only, `auto_route`, etc.) were deferred to keep the stack lean and DI-friendly. GoRouter integrates with GetIt by registering a single `AppRouter` / `GoRouter` at the composition root.

---

## Structure

```text
lib/app/router/
├── app_router.dart          # GoRouter composition root
├── app_routes.dart          # Path constants
├── app_route_names.dart     # Name constants
├── route_guards/
│   ├── auth_guard.dart      # Auth redirect port + deferred impl
│   └── splash_guard.dart    # Startup redirect port + deferred impl
├── observers/
│   └── app_route_observer.dart
└── ROUTING.md               # This document
```

### Constants

- **`AppRoutes`** — path strings (`/login`, `/dashboard`, …).
- **`AppRouteNames`** — logical names (`login`, `dashboard`, …).

No feature may hard-code route strings. Always import these constants.

---

## Route Guards

Guards are **ports** resolved through DI. They return either:

- a **redirect location** (`String`), or
- `null` to allow the current navigation.

### Pipeline order (`AppRouter`)

1. **`SplashGuard`** — cold start / hydration.
2. **`AuthGuard`** — session protection.

### `AuthGuard`

- Declares `redirect` and `isPublicRoute`.
- `DeferredAuthGuard` currently allows all navigation (`null`).
- Future: read session via domain use cases / `SecureStorage`, redirect unauthenticated users away from private routes, and bounce authenticated users off `/login`.

### `SplashGuard`

- Declares `redirect` and `isBootstrapping`.
- `DeferredSplashGuard` currently allows all navigation.
- Future: hold users on splash until remote config / local session restore completes, then send them to login or the main shell.

Guards must not embed UI or feature widgets. They decide **where** to go, not **what** to render.

---

## Nested Navigation

Current table is **flat** (architecture-only). Nested navigation will be introduced when authenticated chrome exists:

```text
/                     → splash (outside shell)
/login                → auth (outside shell)
/app                  → ShellRoute (bottom nav / drawer)
  /app/dashboard
  /app/guards
  /app/reports
  ...
```

Until then, top-level paths remain stable deep-link targets; a migration can remap paths behind redirects if the shell prefix is adopted.

---

## Deep Linking Strategy

1. **Paths are the contract** — `AppRoutes` values are the public deep-link surface.
2. **Names are the in-app API** — features call `context.goNamed(AppRouteNames.dashboard)`.
3. **Guards run on deep links** — an incoming `/reports` still passes splash → auth redirects.
4. **Unimplemented builders** — navigating to a route without a page throws `UnimplementedError` deliberately, so incomplete features cannot silently show blank UI.
5. **Platform wiring** (Android App Links / iOS Universal Links / web URL strategy) is deferred to a later infrastructure task; GoRouter already consumes the path once the OS delivers it.

Query parameters and path parameters should be documented per feature when those routes gain real pages (e.g. `/reports/:reportId`).

---

## Future ShellRoute Strategy

When the main app chrome is ready:

1. Introduce a `ShellRoute` (or `StatefulShellRoute.indexedStack`) whose `builder` hosts the scaffold (nav bar, drawer).
2. Move authenticated feature routes under the shell as children.
3. Keep splash + login **outside** the shell.
4. Use `AuthGuard` to ensure shell routes are unreachable without a session.
5. Prefer `StatefulShellRoute` if bottom navigation must preserve per-tab stacks.

Do **not** put business logic in the shell builder — only layout and navigation chrome.

---

## Feature-Based Routing

Routing stays in `app/router` as the **composition root**, while features own pages:

| Layer | Owns |
| --- | --- |
| `app/router` | Paths, names, guards, observers, global `GoRouter` |
| `features/*/presentation/pages` | Page widgets |
| `features/*/presentation/bloc` | State for those pages |

### Evolution path

1. Feature implements `SomePage`.
2. Replace the matching `_unimplemented(...)` builder in `AppRouter` with the real page (or a thin adapter).
3. Optionally extract per-feature `List<RouteBase> featureRoutes()` factories that `AppRouter` concatenates — keeps the composition root thin as the app grows.
4. Features still must not register a second `GoRouter` instance.

Cross-feature navigation goes through **names/paths**, never through importing another feature’s page widget solely to push it (prefer route names to reduce coupling).

---

## Dependency Injection

| Type | Binding |
| --- | --- |
| `AuthGuard` | `DeferredAuthGuard` |
| `SplashGuard` | `DeferredSplashGuard` |
| `AppRouteObserver` | `@lazySingleton` |
| `AppRouter` | `@lazySingleton` (exposes `.router`) |

`bootstrap` resolves `AppRouter` after `configureDependencies()` and passes `routerConfig` into `App`.

---

## Explicit Non-Goals (this phase)

- No login / dashboard / feature pages
- No authentication business logic
- No analytics SDK wiring
- No ShellRoute implementation yet
- No widgets beyond what Flutter / GoRouter require for configuration
