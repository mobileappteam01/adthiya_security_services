# Adithya Security Services

Enterprise Flutter application for Adithya Security Services.

This repository currently contains the **project foundation only**. Business features are not implemented yet.

## Architecture

| Concern | Decision |
| --- | --- |
| Overall structure | Clean Architecture |
| Module organization | Feature First |
| State management | `flutter_bloc` |
| Data access | Repository Pattern |
| Dependency injection | GetIt + Injectable |
| Navigation | GoRouter |
| Networking | Dio |
| Local storage | Hive |
| Secure storage | `flutter_secure_storage` |
| Design principles | SOLID |
| Style guide | Effective Dart |

## Project structure

```text
lib/
  app/                 # App bootstrap, root widget, router, theme, flavors
  core/                # Cross-cutting infrastructure (api, di, network, storage, …)
  shared/              # Reusable widgets, models, extensions
  features/            # Feature modules (empty until feature work begins)
    authentication/
    dashboard/
    guards/
    reports/
    notifications/
    profile/
    settings/
assets/
  images/
  icons/
  animations/
  fonts/
```

### Layer responsibilities

- **`app/`** — Application composition root: bootstrap, `App` widget, routing, theming, flavors.
- **`core/`** — Shared infrastructure used by all features (DI, networking, errors, storage, utilities).
- **`shared/`** — UI/domain building blocks reused across features (no feature-specific logic).
- **`features/`** — Isolated feature modules following Clean Architecture (presentation / domain / data).

### Routing

Enterprise GoRouter infrastructure lives in `lib/app/router/`.

- Path / name constants: `AppRoutes`, `AppRouteNames`
- Guards (extension points only): `AuthGuard`, `SplashGuard`
- Observer hooks: `AppRouteObserver`
- Full design notes: [`lib/app/router/ROUTING.md`](lib/app/router/ROUTING.md)

Feature pages are not implemented yet; route builders intentionally throw `UnimplementedError`.

### Design system

Material 3 theme tokens and shared UI primitives:

- Theme: [`lib/app/theme/`](lib/app/theme/) — see [`DESIGN_SYSTEM.md`](lib/app/theme/DESIGN_SYSTEM.md)
- Shared widgets: [`lib/shared/widgets/`](lib/shared/widgets/)

Light theme only for now; dark mode is an explicit extension point.

### Environment

Flavor / config infrastructure lives in [`lib/app/config/`](lib/app/config/).

- Flavors: Development, Staging, Production
- Docs: [`ENVIRONMENT.md`](lib/app/config/ENVIRONMENT.md)

Default local flavor is Development. Pass `bootstrap(flavor: AppFlavor.staging)` (or future `--dart-define`) to switch.

## Getting started

```bash
flutter pub get
flutter analyze
flutter run
```

## Conventions

- Prefer package imports (`package:adithya_security_services/...`).
- Keep features isolated; depend inward toward domain/core.
- Do not place business logic in `app/` or `main.dart`.
- Strict analyzer rules are enforced via `analysis_options.yaml`.

## Status

Foundation scaffold complete. Feature implementation is intentionally deferred.
