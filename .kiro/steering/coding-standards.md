---
inclusion: fileMatch
fileMatchPattern: ["lib/**/*.dart", "test/**/*.dart"]
---

# Coding Standards — Clean Code

General clean-code rules for this project. Flutter-specific rules (widgets, state, controllers, colours, formatting) live in `flutter-conventions.md`; naming case and the target folder layout live in `structure.md`. This file does not repeat them.

## How to apply

- New code and any code you change must meet this standard.
- Existing code that predates it is brought in line gradually. Leave the code you touch cleaner than you found it, but do not rewrite unrelated code in the same change.
- Keep formatting-only changes (`dart format`) in their own commit, separate from behaviour changes, so reviews show only the real change.

## Limits at a glance

| Thing | Guideline | Hard limit |
|---|---|---|
| Function / method | about 20 lines | 30 lines |
| `build()` or widget helper | about 30 lines | 50 lines (matches `flutter-conventions.md`) |
| Positional parameters | 3 or fewer | 4; use named parameters beyond that |
| Nesting of `if`/`for`/`try` | 2 levels | 3 levels |
| Widget tree depth in one method | about 6 levels | extract a widget past 8 |
| Class | about 200 lines, one reason to change | 300 lines |
| File | one main type, about 300 lines | 400 lines |

When a limit is exceeded, extract. Do not add a comment to justify the length.

## Naming

- Name for intent. A reader should know what a thing is or does without opening it: `hasTodaySlot`, `parseReflectOutcome`, `maxTodayTasks`.
- Classes and fields are nouns, functions are verbs (`moveToToday`, `loadTasks`).
- Booleans read as a yes/no question: `isDone`, `hasTarget`, `canMove`. Never `flag`, `status` or `check`.
- Put units and meaning in the name: `scheduledMinutes`, `targetHasTime`.
- Avoid vague names: `data`, `info`, `temp`, `helper`, `manager`, `util`, `_call`, `process`. If you cannot name it precisely, it is probably doing too much.
- No abbreviations except well-known ones (`id`, `url`, `json`).
- One word per concept. If the code says "task" do not also say "item" or "todo" for the same thing.

## Functions

- Do one thing, at one level of abstraction. A function that both decides and renders, or both parses and saves, should be two functions.
- Use guard clauses and return early instead of deep nesting:

  ```dart
  void moveToToday(Task task) {
    if (task.inToday) return;
    if (!hasTodaySlot) {
      notify('Today is full.');
      return;
    }
    task.inToday = true;
  }
  ```

- No flag arguments (`save(task, true)`). Write two functions or use an enum.
- A getter answers a question and has no side effects. A method that changes something is named as an action.
- Prefer pure functions for logic (input in, result out, no I/O, no `BuildContext`). They are easy to test, like `parseReflectOutcome`.
- No hidden side effects. If calling something also saves, notifies or navigates, the name or the type must say so.

## Classes and layers

Each layer has one job. Dependencies point downwards only: pages → services → models.

| Layer | Holds | Must not contain |
|---|---|---|
| **models** | Data and the rules about that data (valid stage changes, capacity, JSON) | Flutter imports, `IconData`, `Color`, I/O |
| **services** | I/O: local storage, network calls, prompts | Widgets, `BuildContext` |
| **pages / widgets** | Layout, user input, navigation | Business rules, parsing, direct state changes that skip the model |

- Business rules live in the model or a service, not in widgets. A widget calls `task.markClarified(description)`; it does not set `task.stage` itself.
- A state change that must follow rules (for example stages only move forward) goes through one method that enforces them. Do not scatter assignments.
- UI details such as an icon or colour for a model value belong in a UI-side extension or mapper, not on the model.
- Split a class when you can describe it only with "and" (for example "stores the key and calls the API and holds the prompts").
- Prefer a small widget class over a `_buildX()` method when the piece has its own inputs or state, or is reused. A `_buildX()` helper is fine for a short, one-off layout.
- Depend on abstractions at the edges. Network, storage and the clock are passed in (constructor or parameter) so tests can replace them. Avoid static singletons for I/O.

## No duplication, no magic

- Name every number and string that carries meaning: `const maxTodayTasks = 10;`, not a bare `10`.
- Values that two places must agree on are defined once. This includes the AI reply tokens (`[CLARIFIED]`, `[TARGET]` and so on). The prompt text, the parser and the display cleaner must all use the same constants.
- Follow the rule of three. Copy a small block once if you must, and extract it the third time. Do not build an abstraction for something used once.
- Repeated styling goes into the theme or a shared widget, not copy-pasted decoration.

## State and data

- Data classes are immutable where practical (`final` fields); see `structure.md`. If an object has to change, change it through methods that keep it valid.
- Make illegal states hard to represent: use an `enum` instead of strings, a nullable type only when "absent" is meaningful, and a named type instead of a loose `Map`.
- Never use text from a user or an AI model to control program flow by plain substring matching. Match a defined token in a defined position, or use structured (JSON) output, and validate it.

## Error handling

- Do not swallow errors. Catch the specific exception you can handle, and let the rest surface.
- Services throw domain exceptions (for example `GeminiException`). The UI turns them into a short, friendly message. Raw exception text (`'$e'`) is never shown to the user; details go to a debug log.
- An error is not data. Never store an error message in the chat history, a task field or saved JSON.
- Every `await` on I/O is inside `try`/`catch`, or its failure is handled by the caller. A future that is intentionally not awaited is wrapped in `unawaited(...)` and has its own `catchError`.
- Validate at the boundary: user input, saved data on load and AI replies are checked before they reach the model. Fail to a safe default, never crash on bad input.
- Check preconditions with early returns. Use `assert` only for programmer mistakes, never for user or network conditions.

## Comments

- Code explains what; a comment explains why (a rule, a trade-off, a workaround).
- Delete commented-out code. Version control remembers it.
- Add `///` documentation to public types and functions whose behaviour is not obvious from the name, and to any rule that is hard to see from the code.
- A comment that disagrees with the code is a bug. Update or remove comments in the same change that makes them wrong.
- `TODO` needs an owner or a reason. No bare `TODO`.

## Tests

- Test behaviour, not implementation. A test fails only when behaviour a user or caller relies on changes.
- One idea per test, named as a sentence: `'a target in the past is not accepted'`.
- Structure each test as arrange, act, assert, with no logic (loops, `if`) inside the test body.
- Every bug fix gets a test that fails before the fix and passes after it. Check that it can fail.
- Cover the edges: empty, maximum, invalid, missing fields, and failure of a dependency, not only the happy path.
- Logic in a widget that is hard to test is a sign it belongs in the model or a service.
- Tests are code too: same naming and duplication rules apply. Shared setup goes into helpers.

## Housekeeping

- No unused code, imports, parameters, dependencies or files. Remove dead code when you find it.
- `flutter analyze` reports zero issues and `flutter test` passes before a change is considered done.
- One logical change per commit, with a message that says why.
- When you cannot meet a rule here, say so in the change description and explain the trade-off instead of silently breaking it.

## Quick checklist before finishing a change

1. Can I name every new function and class precisely, without "and"?
2. Is anything over the limits above?
3. Does a widget now contain a business rule that belongs in a model or service?
4. Is any number, string or token written in more than one place?
5. What happens on failure, empty input or bad data?
6. Is there a test for the new behaviour and for the edge case?
7. Is any comment now out of date, and any code now unused?
