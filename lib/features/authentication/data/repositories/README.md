# authentication / data / repositories

## Purpose

Repository **implementations** adapt one or more data sources to the domain repository **ports**. This is the composition point of the data layer.

## Responsibility

- Implement interfaces from `domain/repositories/`.
- Coordinate remote / local / secure data sources.
- Map `Model` → `Entity`.
- Catch infrastructure failures and convert them with `ExceptionMapper` into `Failure` / `Result`.
- Enforce caching or token persistence policies that are infrastructural (not UI policies).

## Allowed Dependencies

- This feature's `domain/repositories/` (contracts to implement)
- This feature's `domain/entities/`
- This feature's `data/datasources/`
- This feature's `data/models/`
- `core/error` (`ExceptionMapper`, `Result`, `Failure`)
- Injectable (`@LazySingleton(as: AuthRepository)` pattern)

## Forbidden Dependencies

- Bloc / pages / widgets
- Use cases (use cases depend on repositories; reverse is forbidden)
- Returning or throwing `DioException` to callers
- Exposing models through the domain contract
- UI navigation or `BuildContext`

## Contract Reminder

```text
Domain:  AuthRepository  (abstract)
Data:    AuthRepositoryImpl implements AuthRepository
```

## Notes

No `*RepositoryImpl` classes are created in this template phase.
