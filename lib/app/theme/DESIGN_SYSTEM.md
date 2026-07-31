# Design System

Enterprise design system for **Adithya Security Services**.

Tokens live under `lib/app/theme/`. Reusable UI primitives live under `lib/shared/widgets/`. Feature modules must consume these layers — they must not invent parallel styles.

---

## Color system

### Principles

- **Single source of truth:** all raw [Color] values live in `AppColors`.
- **Material 3 mapping:** `AppTheme.light()` builds a [ColorScheme] from those tokens.
- **Semantic extras:** success / warning / info are exposed via `ThemeExtension<AppSemanticColors>` because Material’s built-in scheme does not cover them fully.
- **Consumption rule:** features read `Theme.of(context).colorScheme` or `Theme.of(context).extension<AppSemanticColors>()`. Never hard-code hex colors in feature widgets.

### Roles

| Role | Intent |
| --- | --- |
| Primary (navy) | Brand actions, key chrome |
| Secondary (teal) | Supporting emphasis |
| Tertiary (steel) | Rare accent / badges |
| Surface / background | Page and card canvases |
| Error / success / warning / info | Status communication |

### Anti-patterns

- `Color(0xFF...)` inside features
- `Colors.blue` / `Colors.grey` for brand UI
- Copy-pasting opacity overlays without tokens

---

## Typography

`AppTextTheme` defines the Material 3 type scale (display → label).

### Rules

- Use `Theme.of(context).textTheme.titleMedium` (etc.).
- Do **not** write `TextStyle(fontSize: …)` in features.
- Prefer semantic roles (`titleLarge`, `bodyMedium`) over one-off sizes.
- `AppTextTheme.fontFamily` is the font extension point. Keep `null` until brand fonts are added under `assets/fonts/` and registered in `pubspec.yaml`.

---

## Spacing

`AppSpacing` scale (dp):

| Token | Value |
| --- | --- |
| `xxs` | 4 |
| `xs` | 8 |
| `sm` | 12 |
| `md` | 16 |
| `mdPlus` | 20 |
| `lg` | 24 |
| `xl` | 32 |
| `xxl` | 40 |

Use these for padding, margins, and `SizedBox` gaps. If a layout needs a value outside the scale, add a named token after design review — do not invent silent magic numbers.

---

## Radius

`AppRadius` tokens: `xs` 4, `sm` 8, `md` 12, `lg` 16, `xl` 24, `full` 999.

Prefer `AppRadius.mdAll` (etc.) over `BorderRadius.circular(n)` with raw numbers.

---

## Component philosophy

Shared widgets are **product primitives**, not feature screens:

| Widget | Role |
| --- | --- |
| `AppScaffold` | Consistent page chrome |
| `PrimaryButton` / `SecondaryButton` | Standard actions |
| `AppTextField` | Form input with label/hint/error/prefix/suffix/loading |
| `AppLoader` | Loading affordance |
| `AppCard` | Interactive/grouped surface |
| `EmptyView` / `ErrorView` | Async empty/error states |

### Design rules for components

1. **Token-driven** — colors, type, spacing, radius, dimensions come from theme files.
2. **Composable** — accept slots (`icon`, `prefix`, `actions`) rather than feature enums.
3. **Stateless by default** — state belongs in Bloc / form controllers.
4. **No domain knowledge** — no auth, reports, or API types inside shared widgets.

---

## When to create reusable widgets

Create or extend a shared widget when **all** are true:

- Used (or clearly will be used) in **2+ features**
- Visual/behavior rules should stay **globally consistent**
- API can stay **domain-agnostic**
- It encodes a **design decision** (not a one-off layout hack)

Examples: buttons, text fields, empty/error states, loaders, scaffolds.

---

## When NOT to create reusable widgets

Do **not** promote to `shared/widgets` when:

- It is specific to one feature journey (e.g. “Guard shift card”)
- It embeds business rules or entity types
- It is a full screen / route page
- Premature abstraction would force awkward parameters

Keep those under `features/<feature>/presentation/widgets/`. Promote later if duplication appears.

---

## Future dark mode strategy

1. Define dark counterparts in `AppColors` (or a dedicated `AppColorsDark` section).
2. Implement `AppTheme.dark()` with a dark [ColorScheme] + `AppSemanticColors.dark`.
3. Mirror typography ink via `AppTextTheme.dark()`.
4. Set `MaterialApp.darkTheme` and choose `ThemeMode.system` or user preference (stored via `LocalStorage`).
5. Audit shared widgets — they already read from `Theme`; avoid new hardcoded light-only assumptions.
6. Keep light as default until QA signs off on contrast (WCAG) for security-critical screens.

`AppTheme.dark()` currently throws `UnimplementedError` on purpose so dark mode cannot ship half-configured.

---

## Future design token strategy

Long-term direction:

1. **Token layers:** primitive (raw hex) → semantic (primary, danger) → component (button.bg).
2. **Single JSON/YAML source** (optional) generating Dart token classes to sync with Figma.
3. **Density / locale** variants (compact spacing, larger type) as `ThemeExtension`s.
4. **Flavor overlays** (`app/flavors`) may remap semantic tokens per white-label without forking widgets.
5. **Motion tokens** (durations/curves) can join `app/theme` when motion guidelines land.

Until generation exists, hand-maintained Dart tokens in `lib/app/theme/` are the contract.

---

## File map

```text
lib/app/theme/
  app_colors.dart
  app_semantic_colors.dart
  app_text_theme.dart
  app_spacing.dart
  app_radius.dart
  app_dimensions.dart
  app_theme.dart
  DESIGN_SYSTEM.md

lib/shared/widgets/
  app_scaffold.dart
  app_loader.dart
  app_card.dart
  primary_button.dart
  secondary_button.dart
  app_text_field.dart
  empty_view.dart
  error_view.dart
```
