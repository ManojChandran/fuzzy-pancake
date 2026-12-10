---
inclusion: fileMatch
fileMatchPattern: ["lib/**/*.dart", "test/**/*.dart"]
---

# Flutter Coding Conventions

## Dart Style

- Always run `flutter analyze` before committing — zero warnings or errors required
- Use string interpolation (`'$value'`, `'${expr}'`) instead of `+` concatenation
- Use `const` constructors and `const` literals wherever the value is compile-time constant
- Prefer `final` for local variables that are not reassigned
- Use single underscores for unused lambda parameters: `(_, _) =>` not `(_, __) =>`

## Widgets

- Every custom widget must have a `const` constructor with a `super.key` parameter
- Keep `build()` focused — extract a named widget class or method when it grows beyond ~50 lines
- Never put business logic inside `build()` — move it to methods or the state class
- Use `StatelessWidget` by default; switch to `StatefulWidget` only when local mutable state is needed

## State

- State management uses plain `StatefulWidget` + `setState` — do not introduce Provider, Riverpod, Bloc, etc. without discussion
- Never call `setState` after `dispose` — guard async callbacks with `mounted` checks:
  ```dart
  if (!mounted) return;
  setState(() { ... });
  ```
- Pass object references into callbacks, not list indices, to avoid stale-index bugs when items are deleted concurrently

## Controllers & Resources

- Declare every `TextEditingController`, `AnimationController`, and `ScrollController` as a field
- Dispose all controllers in `dispose()` — never rely on garbage collection
- Always call `super.dispose()` last in `dispose()`

## Input Validation

- Trim whitespace from all user text input before using it: `.text.trim()`
- Reject empty strings after trimming
- Cap text field length with `maxLength` to prevent layout overflow and memory waste

## Error Handling

- Show user-visible errors via `ScaffoldMessenger.of(context).showSnackBar()` — never `print()` in production paths
- Guard against stale `BuildContext` after async gaps with `mounted` checks

## Colors & Theming

- Source all colors from `Theme.of(context).colorScheme` — never hardcode hex or named colors
- Use `.withValues(alpha: x)` for opacity — `withOpacity()` is deprecated

## Formatting

- Run `dart format .` to auto-format before committing
- Max line length: 80 characters (enforced by `dart format`)

## Testing

- Widget tests live in `test/`
- Each new feature or bug fix should have a corresponding widget test
- Use `flutter_test` — no additional test libraries without discussion
