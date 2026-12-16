---
inclusion: always
---

# Project Structure

## Directory Layout

```
fuzzy-pancake/
├── lib/
│   ├── main.dart          # runApp() only
│   ├── app.dart           # MyApp widget (theme + home page)
│   ├── models/            # Pure Dart: Task, TaskBoard, stages, outcomes. No Flutter imports
│   ├── services/          # I/O and AI: task_store, api_key_store, chat_model, ai_coach, ai_protocol, prompts
│   ├── theme/             # app_colors, app_theme, shared input styles
│   ├── ui/                # Icons and colours for model values (stage_style)
│   ├── pages/             # Screens: todo_page, ai_chat_page, ai_stage_pages, api_key_page
│   └── widgets/           # Reusable pieces: task_card, chat_bubble, add_task_bar, ...
├── test/                  # Unit and widget tests, one file per area
├── documents/             # Review documents written by the review agent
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

Dependencies point down only. `pages` use widgets, services and models. `widgets` use `ui`, `theme` and models. `services` use models. `models` import nothing from the other layers.

- **models**: data and the rules about that data (valid stage changes, Today capacity, JSON). No Flutter imports.
- **services**: talk to the outside world (storage, secure storage, the AI) and own the AI reply format. No widgets, no `BuildContext`.
- **pages**: one screen each. They wire services and models to widgets.
- **widgets**: small, reusable, and take their data and callbacks as parameters. They never import a page.
- **tests**: mirror the areas above. Fake the AI with a `ChatModel`, so no test needs the network.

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
