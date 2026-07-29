# Authentication Feature — Enterprise Guidelines

This document defines the **mandatory standard** for the `authentication` feature and is the reference template for every other feature in Adithya Security Services.

No feature may deviate from these rules without an explicit architecture review.

---

## 1. Naming Convention

| Artifact | Pattern | Example |
| --- | --- | --- |
| Feature folder | `snake_case` | `authentication` |
| Entity | `PascalCase` noun | `AuthSession`, `UserCredentials` |
| Model (DTO) | `{Entity}Model` | `AuthSessionModel` |
| Domain repository (port) | `{Capability}Repository` | `AuthRepository` |
| Data repository (adapter) | `{Capability}RepositoryImpl` | `AuthRepositoryImpl` |
| Remote data source | `{Capability}RemoteDataSource` | `AuthRemoteDataSource` |
| Local data source | `{Capability}LocalDataSource` | `AuthLocalDataSource` |
| Use case | `{Verb}{Noun}` or `{Verb}{Noun}UseCase` | `SignIn`, `SignOutUseCase` |
| Bloc | `{Feature}Bloc` / `{Feature}Event` / `{Feature}State` | `AuthBloc`, `AuthEvent`, `AuthState` |
| Page | `{Name}Page` | `SignInPage` |
| Feature widget | `{Name}Widget` or descriptive UI name | `BiometricPromptWidget` |
| File names | `snake_case.dart` matching the primary type | `auth_repository.dart` |

### Additional naming rules

- Prefer **intention-revealing** names over technical noise (`GetCurrentSession` over `AuthHelper`).
- Do **not** abbreviate domain terms unless the abbreviation is ubiquitous (`Auth` is acceptable; `UsrMgr` is not).
- Test files mirror production names with `_test.dart` suffix.

---

## 2. Folder Responsibilities

```text
authentication/
├── data/                  # Infrastructure adapters for this feature
│   ├── datasources/       # Remote / local I/O
│   ├── models/            # DTOs, JSON, Hive type mapping
│   └── repositories/      # Repository implementations
├── domain/                # Pure business layer (no Flutter / Dio / Hive)
│   ├── entities/          # Business objects
│   ├── repositories/      # Abstract contracts (ports)
│   └── usecases/          # Application-specific business operations
├── presentation/          # UI + state orchestration
│   ├── bloc/              # Events, states, blocs
│   ├── pages/             # Route-level screens
│   └── widgets/           # Feature-scoped reusable UI
└── FEATURE_GUIDELINES.md  # This standard
```

Each subfolder has its own `README.md` describing purpose, responsibility, and dependency boundaries. Those files are normative.

---

## 3. Data Flow

Unidirectional flow. Dependencies point **inward** toward `domain`.

```text
┌─────────────────────────────────────────────────────────────┐
│ Presentation (Bloc / Pages / Widgets)                       │
│   • Dispatches events                                       │
│   • Invokes UseCases only                                   │
│   • Renders state                                           │
└───────────────────────────┬─────────────────────────────────┘
                            │ depends on
                            ▼
┌─────────────────────────────────────────────────────────────┐
│ Domain (Entities / Repository contracts / UseCases)         │
│   • Defines business rules                                  │
│   • Returns Result<T> / Failure                             │
│   • Knows nothing about Dio, Hive, JSON, Flutter widgets    │
└───────────────────────────┬─────────────────────────────────┘
                            │ implemented by
                            ▼
┌─────────────────────────────────────────────────────────────┐
│ Data (Models / DataSources / RepositoryImpl)                │
│   • Talks to DioClient, LocalStorage, SecureStorage         │
│   • Maps Model ↔ Entity                                     │
│   • Maps exceptions → Failure via ExceptionMapper           │
└─────────────────────────────────────────────────────────────┘
```

### Request path (example)

1. UI dispatches a Bloc event.
2. Bloc calls a UseCase.
3. UseCase calls a domain `Repository` abstraction.
4. `RepositoryImpl` coordinates data sources.
5. Data source uses `DioClient` / `LocalStorage` / `SecureStorage`.
6. Errors become `Failure` via `ExceptionMapper`.
7. UseCase returns `Result<T>` to Bloc.
8. Bloc emits a new state; UI rebuilds.

### Hard rule

Presentation **never** skips UseCases to call repositories or data sources directly (except rare, documented read-only queries approved by architecture review).

---

## 4. Dependency Rules

### Allowed by layer

| Layer | May depend on |
| --- | --- |
| **domain** | Dart core, shared domain types, `core/error` (`Failure`, `Result`) |
| **data** | domain (this feature), `core/network`, `core/storage`, `core/error`, `core/di` bindings it needs |
| **presentation** | domain use cases + entities, Flutter, `flutter_bloc`, shared widgets |

### Forbidden by layer

| Layer | Must not depend on |
| --- | --- |
| **domain** | Flutter, Dio, Hive, `FlutterSecureStorage`, JSON, models, data sources, other features' data/presentation |
| **data** | Bloc, pages, widgets, other features' presentation |
| **presentation** | Dio, Hive, JSON parsing, models, data sources, repository implementations |

### Cross-feature rule

- Prefer depending on **another feature's domain** (entities / repository ports / use cases) only when unavoidable.
- Never import another feature's `data` or `presentation` layers.
- Shared UI/models belong in `lib/shared/`, shared infrastructure in `lib/core/`.

### Package import rule

Always use package imports:

```dart
import 'package:adithya_security_services/features/authentication/domain/...';
```

Relative `lib/` imports are forbidden by project lint rules.

---

## 5. SOLID Rules

| Principle | How it applies here |
| --- | --- |
| **S — Single Responsibility** | One use case = one business action. One bloc = one UI flow/state machine. One data source = one transport concern (remote *or* local). |
| **O — Open/Closed** | Extend via new use cases / adapters; avoid modifying stable domain contracts for every feature tweak. |
| **L — Liskov Substitution** | Any `AuthRepository` implementation must honor the contract (including `Result` / `Failure` semantics). |
| **I — Interface Segregation** | Prefer narrow repository ports over a “god” repository. Split when clients need disjoint capabilities. |
| **D — Dependency Inversion** | Domain defines repository abstractions. Data implements them. Presentation depends on use cases, not concrete repos. |

Wiring of implementations happens in **GetIt + Injectable** (`core/di`), never inside widgets.

---

## 6. Repository Pattern

### Domain repository (port)

- Declared under `domain/repositories/`.
- Pure Dart abstract interface.
- Methods return `Future<Result<T>>` (or streams of domain types) — **never** throw transport exceptions across the boundary.
- Speaks in **entities**, never models.

### Data repository (adapter)

- Declared under `data/repositories/` as `*RepositoryImpl`.
- Implements the domain port.
- Orchestrates remote/local data sources.
- Converts `Model` → `Entity`.
- Catches infrastructure errors and maps them with `ExceptionMapper` into `Failure` / `FailureResult`.

### Rules

- Features never call `Dio`, `DioClient`, Hive, or secure storage from presentation.
- Features never expose `DioException` or raw `Exception` from repositories.
- No repository implementation belongs in `domain/`.

---

## 7. Bloc Responsibilities

### A Bloc MAY

- Hold presentation state for a user journey.
- Accept UI events and validate **UI-level** input (empty fields, toggle flags).
- Call one or more use cases.
- Map `Result<T>` / `Failure` into states the UI can render.
- Coordinate navigation **signals** (states/effects), not business rules.

### A Bloc MUST NOT

- Call `DioClient`, `LocalStorage`, `SecureStorage`, or Hive.
- Parse JSON or know about DTOs/models.
- Contain business policies that belong in use cases/entities.
- Import `data/` types.
- Perform multi-step domain workflows inline when a use case should own them.

### Event / State guidelines

- Events are past-tense or imperative intents (`SignInSubmitted`).
- States are explicit and exhaustive (`AuthInitial`, `AuthLoading`, `AuthAuthenticated`, `AuthFailure`).
- Prefer immutable states (`Equatable` / sealed classes).

---

## 8. Entity vs Model

| | **Entity** (`domain/entities`) | **Model** (`data/models`) |
| --- | --- | --- |
| Purpose | Business meaning | Transport / persistence shape |
| Knows JSON? | No | Yes (`fromJson` / `toJson`) |
| Knows Hive adapters? | No | Yes, if needed |
| Framework coupling | None | May use serialization annotations |
| Equality | Business identity | Often structural / DTO equality |
| Conversion | N/A | `toEntity()` / `fromEntity()` |

### Rules

- Domain and presentation consume **entities**.
- Models never leak into Bloc, pages, widgets, or use cases.
- Mapping is confined to the data layer (models and/or repository impl).

---

## 9. UseCase Responsibilities

### A UseCase MUST

- Express a single application business action.
- Depend on domain repository abstractions (and other use cases only when composition is justified).
- Return `Result<T>` (or a clear domain outcome type).
- Enforce business rules that are not pure UI concerns.

### A UseCase MUST NOT

- Import Flutter widgets or BuildContext.
- Touch Dio, Hive, secure storage, or models.
- Know about Bloc events/states.
- Become a dumping ground for unrelated operations (split instead).

### Typical shape (when implemented later)

```text
SignIn
  └─ call(params) → Future<Result<AuthSession>>
       └─ authRepository.signIn(...)
```

---

## 10. Alignment With Core Infrastructure

This feature must reuse existing core capabilities; it must not reinvent them.

| Need | Use |
| --- | --- |
| HTTP | `DioClient` (via data sources only) |
| Tokens | `SecureStorage` (via data sources / repository impl only) |
| Cache | `LocalStorage` + `HiveBoxes` (via data sources only) |
| Errors | `ExceptionMapper`, `Failure`, `Result<T>` |
| DI | GetIt + Injectable registrations in `core/di` / feature modules |

---

## 11. Definition of Done for Future Implementation

A future authentication implementation is complete only when:

1. Domain contracts and entities exist without Flutter/Dio/Hive imports.
2. Use cases orchestrate repositories and return `Result<T>`.
3. Data layer maps models and errors correctly.
4. Presentation depends solely on use cases + entities.
5. No forbidden dependency appears in `flutter analyze` / architecture review.
6. Feature DI registrations are Injectable-based and test-friendly.

---

## 12. What This Template Explicitly Excludes

The following are **intentionally absent** from this scaffold:

- Login / registration screens
- API endpoints and DTOs
- Repository implementations
- Bloc / Event / State classes
- Widgets and pages
- Placeholder UI

This folder set is an **architecture contract**, not a partial feature build.
