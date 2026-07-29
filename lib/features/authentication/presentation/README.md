# authentication / presentation

## Purpose

The **presentation** layer turns domain outcomes into user-visible behavior: state, screens, and feature widgets. It is intentionally thin over use cases.

## Responsibility

- Own Bloc/Cubit state machines for auth UI flows.
- Own pages (route entrypoints) and feature-specific widgets.
- Translate user intents → events → use case calls → renderable states.
- Remain ignorant of transport and persistence details.

## Allowed Dependencies

- This feature's `domain/usecases/`
- This feature's `domain/entities/`
- `flutter` / `flutter_bloc`
- `core/error` (`Failure`, `Result`) for mapping into UI state
- `shared/widgets` for reusable UI building blocks
- GoRouter navigation hooks (when app routing is introduced)

## Forbidden Dependencies

- Dio / `DioClient`
- Hive / `LocalStorage` / `SecureStorage` (directly)
- JSON parsing / `data/models`
- `data/datasources`
- `data/repositories` (`*RepositoryImpl`)
- Domain repository ports used **instead of** use cases (default rule)

## Subfolders

| Folder | Role |
| --- | --- |
| `bloc/` | Events, states, blocs |
| `pages/` | Full screens / routes |
| `widgets/` | Feature-scoped UI pieces |

## Notes

No screens, blocs, or widgets are created in this template.
