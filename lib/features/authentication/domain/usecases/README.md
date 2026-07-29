# authentication / domain / usecases

## Purpose

Use cases encapsulate **one application-specific business action** each. They are the only domain entry points that presentation (Bloc) should call.

## Responsibility

- Orchestrate repository ports (and, sparingly, other use cases).
- Enforce business rules that are not pure UI validation.
- Return `Result<T>` so callers handle success/failure without try/catch for domain flow.
- Keep workflows testable without Flutter.

## Allowed Dependencies

- This feature's `domain/repositories/` (abstractions)
- This feature's `domain/entities/`
- `core/error` (`Result`, `Failure`)
- Injectable for registration when implemented
- Other use cases only for deliberate composition

## Forbidden Dependencies

- Flutter widgets / `BuildContext`
- Bloc events/states as inputs (map in presentation instead)
- Dio / Hive / secure storage
- Models / data sources / repository implementations
- Navigation services embedded as business logic (prefer presenting outcomes)

## Shape (future)

```text
class SignIn {
  Future<Result<AuthSession>> call(SignInParams params);
}
```

One class → one verb. If a use case grows multiple unrelated reasons to change, split it.

## Notes

No use case classes are included in this architecture template.
