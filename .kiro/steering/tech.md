---
inclusion: always
---

# Tech Stack

## Runtime & Language

- **Flutter** 3.41.1 (stable channel)
- **Dart** 3.11.0
- SDK constraint: `^3.11.0`

## Dependencies

| Package | Version | Purpose |
|---|---|---|
| `flutter` | SDK | UI framework |
| `cupertino_icons` | ^1.0.8 | iOS-style icons |
| `intl` | ^0.19.0 | Date/time formatting |

## Dev Dependencies

| Package | Version | Purpose |
|---|---|---|
| `flutter_test` | SDK | Widget and unit testing |
| `flutter_lints` | ^6.0.0 | Lint rules |

## Target Platforms

Primary: **Android**, **iOS**
Secondary: macOS, Web (Chrome), Windows, Linux

## State Management

Plain Flutter `StatefulWidget` with `setState`. No external state management library. Keep this approach unless state complexity grows significantly.

## Styling

- Material Design 3 (`useMaterial3: true`)
- Seed color: `Colors.deepPurple`
- Use `Theme.of(context).colorScheme` for all colors — never hardcode color values

## Tools

- **flutter analyze** — run before every commit; zero issues required
- **flutter test** — widget tests live in `test/`
- **flutter pub outdated** — check for dependency updates periodically

## Known Deprecations to Avoid

- Do not use `Color.withOpacity()` — use `.withValues(alpha: x)` instead
- Do not concatenate strings with `+` when interpolation is possible
