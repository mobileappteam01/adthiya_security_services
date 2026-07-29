# authentication / domain / entities

## Purpose

Entities model authentication **business concepts** (session, credentials policy outcomes, authenticated principal, etc.) without transport or UI concerns.

## Responsibility

- Capture identity and invariants of the auth domain.
- Provide meaningful equality / identity where needed.
- Remain framework-agnostic and serialisation-agnostic.

## Allowed Dependencies

- Dart core
- Equatable (optional, for value equality)
- Other domain entities in this feature

## Forbidden Dependencies

- JSON (`fromJson` / `toJson`)
- Freezed/json_serializable annotations used as transport DTOs (those belong in models)
- Dio, Hive, secure storage
- Flutter widgets / Bloc
- Data models

## Entity vs Model

Entities answer: “What is this in the business?”  
Models answer: “How is this represented on the wire or disk?”

## Notes

No entity classes are included in this architecture template.
