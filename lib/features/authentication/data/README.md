# authentication / data

## Purpose

The **data** layer is the feature's infrastructure adapter boundary. It translates between the outside world (HTTP, secure storage, local cache) and the pure **domain** layer.

## Responsibility

- Implement domain repository contracts.
- Own DTOs / models and serialization.
- Own remote and local data sources.
- Map infrastructure exceptions to domain `Failure` values (via `ExceptionMapper`).
- Map `Model` ↔ `Entity`.

## Allowed Dependencies

- This feature's `domain/` (entities, repository abstractions)
- `core/network` (`DioClient`, interceptors as already wired)
- `core/storage` (`LocalStorage`, `SecureStorage`, `HiveBoxes`)
- `core/error` (`ExceptionMapper`, exceptions, failures, `Result`)
- `core/di` (Injectable annotations / registration)
- Dart / Flutter SDK packages required for serialization infrastructure only (as approved)

## Forbidden Dependencies

- This feature's `presentation/` (Bloc, pages, widgets)
- Other features' `presentation/` or `data/` layers
- Direct UI packages usage for screens (`Material` page widgets, etc.)
- Business rules that belong in use cases / entities
- Throwing raw `DioException` across the repository boundary

## Subfolders

| Folder | Role |
| --- | --- |
| `datasources/` | I/O adapters (remote / local) |
| `models/` | Transport and persistence DTOs |
| `repositories/` | `*RepositoryImpl` adapters |

## Notes

No implementations are present in this template. Add code here only when authentication behavior is intentionally scheduled for delivery.
