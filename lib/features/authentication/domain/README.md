# authentication / domain

## Purpose

The **domain** layer is the stable business core of authentication. It defines what the product means by identity, session, and auth operations — independent of Flutter, HTTP, or storage engines.

## Responsibility

- Define entities (business objects).
- Define repository contracts (ports).
- Define use cases (application business actions).
- Speak exclusively in domain types and `Result` / `Failure`.

## Allowed Dependencies

- Dart core libraries
- `core/error` (`Failure`, `Result`, related domain-safe types)
- Other **domain** contracts only when a justified cross-feature domain dependency exists

## Forbidden Dependencies

- Flutter UI (`material.dart`, widgets, `BuildContext`)
- `flutter_bloc`
- Dio / `DioClient`
- Hive / `LocalStorage` / `SecureStorage` (directly)
- JSON parsing / models
- Data sources
- Repository implementations
- Pages / widgets

## Subfolders

| Folder | Role |
| --- | --- |
| `entities/` | Business objects |
| `repositories/` | Abstract ports |
| `usecases/` | Single-purpose business operations |

## Notes

If a type needs Flutter or Dio, it does **not** belong in domain.
