# authentication / presentation / widgets

## Purpose

Feature-scoped widgets encapsulate reusable authentication UI fragments (forms sections, banners, biometric prompts, etc.) that are not global enough for `shared/widgets`.

## Responsibility

- Render UI from props / Bloc state builders.
- Emit user intents via callbacks or by adding Bloc events.
- Keep styling and composition local to authentication UX.

## Allowed Dependencies

- `flutter` widgets
- `flutter_bloc` (for `BlocBuilder` / `BlocListener` when justified)
- This feature's `presentation/bloc/` states/events
- `shared/widgets` and `core/widgets` (once introduced)
- Domain entities only when already exposed through presentation state

## Forbidden Dependencies

- Dio / `DioClient`
- Hive / `LocalStorage` / `SecureStorage`
- JSON parsing
- Models / data sources / repository implementations
- Direct use case invocation (route through Bloc)
- Hidden side effects (network/storage) inside `build`

## Design Guidance

- Prefer dumb/presentational widgets; push decisions to Bloc.
- If a widget becomes useful across features, promote it to `lib/shared/widgets/`.

## Notes

No widget implementations are included in this architecture template.
