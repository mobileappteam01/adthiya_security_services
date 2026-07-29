# authentication / data / models

## Purpose

Models (DTOs) represent **external shapes** of data: API JSON, cache payloads, and other serialized forms. They protect the domain from transport churn.

## Responsibility

- Declare serializable structures (`fromJson` / `toJson`, and cache mapping when needed).
- Convert to/from domain **entities** (`toEntity`, `fromEntity`).
- Absorb backend naming and schema quirks so entities stay stable.

## Allowed Dependencies

- Dart core / approved serialization utilities
- This feature's `domain/entities/` (for mapping targets only)
- Equatable (optional, for DTO equality in tests)

## Forbidden Dependencies

- Bloc / pages / widgets
- Use cases
- `DioClient` / networking calls
- `LocalStorage` / `SecureStorage` I/O (models are data shapes, not services)
- Business workflows
- Leaking models into presentation or domain method signatures

## Entity vs Model (reminder)

| Model | Entity |
| --- | --- |
| Knows JSON / storage shape | Knows business meaning |
| Lives in `data/models` | Lives in `domain/entities` |
| May change with API | Changes with business rules |

## Notes

No DTO classes are included in this architecture template.
