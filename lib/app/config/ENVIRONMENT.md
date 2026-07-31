# Environment Infrastructure

Configuration for **Development**, **Staging**, and **Production** lives under `lib/app/config/`.

---

## Responsibilities

| Type | Responsibility |
| --- | --- |
| `AppFlavor` | Which deployment variant is running (`development` / `staging` / `production`) |
| `AppFlavorResolver` | How the flavor is chosen (bootstrap override → future `--dart-define` → default) |
| `AppConfig` | Immutable non-secret settings for that flavor (URLs, timeouts, flags) |
| `AppEnvironment` | Process-wide accessor initialized once in bootstrap |

### What belongs here

- Public API base URLs
- Timeouts
- Feature flags that are safe to ship in the binary (`enableLogging`, `enableCrashReporting`)
- Display app name per flavor

### What does **not** belong here

- API keys, client secrets, certificates, passwords
- Per-user tokens (use `SecureStorage`)
- Business rules / feature workflows

---

## Flavor vs Config

```text
AppFlavor          →  WHO / WHICH variant (enum)
AppConfig          →  WHAT settings that variant uses (immutable value object)
AppEnvironment     →  WHEN/WHERE those values are exposed at runtime
AppFlavorResolver  →  HOW the flavor is selected at startup
```

Examples:

- Flavor: `staging`
- Config: `baseUrl = https://staging-api...`, `enableCrashReporting = true`

Changing a URL does not require a new flavor — only a new config mapping for an existing flavor. Adding a white-label brand might later introduce additional flavors or flavor overlays.

---

## Bootstrap sequence

```text
WidgetsFlutterBinding.ensureInitialized()
  → AppEnvironment.initialize(flavor: optionalOverride)
  → Hive.initFlutter()
  → configureDependencies()   // ConfigModule registers AppConfig / AppFlavor
  → runApp(...)
```

After initialization, prefer:

```dart
getIt<AppConfig>()
// or
AppEnvironment.config
```

Do **not** scatter `if (kReleaseMode)` / string compares for environment decisions when `AppConfig` already encodes the intent.

---

## Why secrets should not live in Flutter

1. **The app binary is public.** IPA/APK contents can be extracted; `--dart-define` values and Dart constants are still recoverable.
2. **Git history leaks.** Secrets committed “temporarily” remain forever.
3. **Rotation is painful.** Mobile releases lag behind credential rotation.
4. **Least privilege.** Backends should mint short-lived tokens after authentication; the client stores them in secure storage, not in source.

Put secrets in:

- CI/CD secret managers (GitHub Actions, Codemagic, Bitrise, etc.)
- Backend environment config
- Mobile secure storage for *user* session material only

---

## Future migration to `--dart-define`

Extension points already exist:

- `AppFlavorResolver.dartDefineKey` (`FLAVOR`)
- Commented `String.fromEnvironment` block inside `AppFlavorResolver.resolve`

Target usage:

```bash
flutter run --dart-define=FLAVOR=staging
flutter build apk --dart-define=FLAVOR=production
```

Migration steps:

1. Uncomment / enable `fromEnvironment` parsing in `AppFlavorResolver`.
2. Keep bootstrap `flavor:` override for tests.
3. Add CI jobs that pass the define explicitly (never rely on developer machine defaults for release).
4. Optionally add Android `productFlavors` / iOS schemes that map to the same `FLAVOR` values for store builds.

Do **not** put secrets in dart-defines. Use defines only for non-sensitive selectors (flavor name, log level, feature flags that are OK in the binary).

---

## CI/CD strategy

| Pipeline | Flavor | Notes |
| --- | --- | --- |
| PR / local | `development` | Default; logging on; crash reporting off |
| Nightly / QA | `staging` | Points at staging API; crash reporting on |
| Release tag | `production` | Logging off; crash reporting on; signed artifacts |

Recommended checks:

- `flutter analyze` + tests on every PR (development config)
- Staging deploy smoke tests against staging `baseUrl`
- Production builds only from protected branches / tags
- Fail the job if `FLAVOR=production` but signing / store credentials missing

Artifact naming should include the flavor (`app-staging.apk`, `app-production.aab`).

---

## Production release strategy

1. **Freeze config** — confirm production `baseUrl` and flags in `AppConfig.forFlavor`.
2. **Build** with production flavor (future: `--dart-define=FLAVOR=production` + store signing).
3. **Verify** that `enableLogging == false` and crash reporting is enabled.
4. **Promote** through staging validation before production store submission.
5. **Monitor** crash / performance dashboards (wired later; flag already present).
6. **Rollback** via previous store version; config changes that are unsafe must ship as a new build (binary-bound).

Never toggle production endpoints from a remote JSON file without authentication and integrity controls — prefer compile-time / release-train config for base URLs in regulated security apps.

---

## File map

```text
lib/app/config/
  app_flavor.dart
  app_config.dart
  app_environment.dart
  ENVIRONMENT.md

lib/core/di/modules/
  config_module.dart      # registers AppConfig (flavor via AppConfig.flavor)
```

`AppFlavor` is an enum and is not registered in GetIt directly — use `getIt<AppConfig>().flavor` or `AppEnvironment.flavor`.
