---
inclusion: always
---

# Project Structure

## Directory Layout

```
fuzzy-pancake/
├── lib/
│   └── main.dart          # Single entry point; all app code lives here for now
├── test/
│   └── widget_test.dart   # Widget tests
├── android/               # Android platform shell (do not edit manually)
├── ios/                   # iOS platform shell (do not edit manually)
├── macos/                 # macOS platform shell (do not edit manually)
├── web/                   # Web platform shell (do not edit manually)
├── windows/               # Windows platform shell (do not edit manually)
├── linux/                 # Linux platform shell (do not edit manually)
├── .kiro/
│   └── steering/          # Kiro steering files
├── pubspec.yaml           # Dependencies and app metadata
└── analysis_options.yaml  # Lint configuration
```

## Code Organisation

Currently all Dart code is in `lib/main.dart`. As the app grows, split into:

```
lib/
├── main.dart              # runApp() only
├── app.dart               # MyApp widget and theme
├── models/
│   └── task.dart          # Task data class
├── pages/
│   └── todo_page.dart     # TodoPage StatefulWidget
└── widgets/               # Reusable smaller widgets
```

## Naming Conventions

- Files: `snake_case.dart`
- Classes: `PascalCase`
- Variables and functions: `camelCase`
- Private members: prefix with `_`
- Constants: `camelCase` (Dart convention, not SCREAMING_SNAKE)

## Widget Conventions

- Prefer `const` constructors wherever possible
- Pass object references (not indices) into callbacks to avoid stale-index bugs
- Keep `build()` methods focused — extract sub-widgets when a method exceeds ~50 lines
- Always call `dispose()` on every `TextEditingController` and `AnimationController`

## Model Conventions

- Data classes are immutable where possible (`final` fields)
- Computed display values belong as getters on the model (e.g. `formattedDate`)
- Do not put UI or Flutter imports in model files
