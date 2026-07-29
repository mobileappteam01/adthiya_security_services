# authentication / presentation / pages

## Purpose

Pages are **route-level** UI entry points for authentication (e.g. future sign-in, unlock, or session restore screens). Each page composes widgets and wires Bloc access.

## Responsibility

- Provide scaffolded screens bound to routes (when GoRouter is configured).
- Obtain blocs via `BlocProvider` / context (DI-friendly construction).
- Delegate visual structure to `widgets/` where reuse or clarity demands it.
- Remain free of networking, storage, and JSON logic.

## Allowed Dependencies

- `flutter` / Material or Cupertino widgets
- `flutter_bloc`
- This feature's `presentation/bloc/`
- This feature's `presentation/widgets/`
- `shared/widgets`
- Domain entities only as needed for display mapping already prepared by state

## Forbidden Dependencies

- Dio / `DioClient`
- Hive / `LocalStorage` / `SecureStorage`
- JSON parsing / models
- Data sources
- Repository implementations
- Use cases called directly from widgets/pages when a Bloc owns the flow (prefer Bloc)
- Business rules beyond trivial UI validation (empty field checks)

## Notes

**No login screen or placeholder page is created in this template.** Pages will be added only when authentication UI delivery is scheduled.
