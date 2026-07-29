# authentication / presentation / bloc

## Purpose

Blocs orchestrate **presentation state** for authentication journeys. They are adapters between UI intents and domain use cases.

## Responsibility

- Define `Event` / `State` / `Bloc` (or Cubit) types for auth UI flows.
- Invoke use cases in response to events.
- Map `Result<T>` / `Failure` into explicit UI states.
- Hold ephemeral UI state (loading flags, form messages) that is not business policy.

## Allowed Dependencies

- This feature's `domain/usecases/`
- This feature's `domain/entities/`
- `flutter_bloc`, `equatable` / sealed state patterns
- `core/error` (`Failure`, `Result`)
- Injectable for constructing blocs with use cases

## Forbidden Dependencies

- Dio / `DioClient`
- Hive / `LocalStorage` / `SecureStorage`
- JSON parsing
- `data/models`
- `data/datasources`
- Repository implementations
- Widget trees / `BuildContext` retained inside the bloc
- Embedding multi-step business workflows that belong in use cases

## Responsibility Boundary

| Belongs in Bloc | Belongs in UseCase |
| --- | --- |
| Button submitted → call use case | Credential validation policy |
| Map failure → error message state | Token refresh business rules |
| Loading / success UI states | Session invariants |

## Notes

No Bloc/Event/State implementations are part of this scaffold.
