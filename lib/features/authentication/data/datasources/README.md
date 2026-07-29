# authentication / data / datasources

## Purpose

Data sources isolate **how** data is fetched or persisted from **what** the domain needs. They are the lowest-level feature adapters over core networking and storage.

## Responsibility

- Perform remote calls through `DioClient` (never raw `Dio`).
- Read/write cache through `LocalStorage`.
- Read/write secrets through `SecureStorage`.
- Return models / primitives to repository implementations.
- Throw typed `AppException`s (or allow mapping at repository boundary) — never leak transport types upward unchecked.

## Allowed Dependencies

- `core/network` (`DioClient`, `NetworkInfo` if needed)
- `core/storage` (`LocalStorage`, `SecureStorage`, `HiveBoxes`)
- `core/error` (typed exceptions)
- This feature's `data/models/`
- Injectable / GetIt for construction

## Forbidden Dependencies

- Domain use cases
- Domain repository abstractions (repositories depend on data sources, not the reverse)
- Bloc / pages / widgets
- Raw `Dio` instance usage in feature code
- Direct `Hive` / `FlutterSecureStorage` APIs
- JSON parsing scattered outside models (prefer model factories)

## Typical Split (when implemented)

| Type | Example responsibility |
| --- | --- |
| Remote | Sign-in API, token refresh endpoint |
| Local | Cached profile snapshot, flags |
| Secure | Access / refresh token persistence via `SecureStorage` |

## Notes

Do not create authentication API classes in this scaffold phase.
