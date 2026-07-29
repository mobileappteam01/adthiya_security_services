# authentication / domain / repositories

## Purpose

Domain repositories are **ports**: abstract contracts that describe authentication data operations the business needs, without prescribing HTTP, Hive, or Keychain details.

## Responsibility

- Declare capability interfaces used by use cases.
- Use entities (and primitives) in method signatures.
- Return `Future<Result<T>>` (or domain streams) so failures are explicit values, not thrown transport errors.

## Allowed Dependencies

- This feature's `domain/entities/`
- `core/error` (`Result`, `Failure`)
- Dart core / `meta` annotations if needed

## Forbidden Dependencies

- `data/models`
- `data/datasources`
- `*RepositoryImpl`
- Dio / `DioClient`
- Hive / `LocalStorage` / `SecureStorage`
- Bloc / pages / widgets
- JSON parsing

## Design Rules

- Prefer narrow interfaces (Interface Segregation).
- Name methods after business actions (`signIn`, `signOut`, `getCurrentSession`), not HTTP verbs alone.
- Never expose DTOs through these contracts.

## Notes

No repository interfaces are created in this scaffold phase.
