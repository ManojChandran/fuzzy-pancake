# Security & Code Quality Review

- **Date:** 2026-12-11
- **Scope:** whole repository (Flutter app in `lib/`, Android config, `pubspec.yaml`, tests, `.kiro/` steering)
- **Commit reviewed:** `c302942` ("updated tabs"), plus one untracked file (`.kiro/steering/agents/secu-vulner-review.md`)
- **Method:** code reading, dependency and advisory lookups, git history for dating, and two checks run against the code (one SDK source lookup, one throwaway widget test for finding #9, since deleted).
- **Result:** 17 findings. Critical 0, High 0, Medium 6, Low 11.

Findings are in chronological order, dated by the commit that first introduced the code (git times are +0530). Findings from the same commit are ordered by file and line.

## Checked and clean

- No hardcoded keys or tokens (pattern scan of `lib/`, `test/`, `android/app/src`, `ios/Runner`).
- The Gemini API key is kept in `flutter_secure_storage`.
- The SDK sends the key in an `x-goog-api-key` header, not in the URL (`google_generative_ai-0.4.7/lib/src/client.dart:50`), so exception text cannot contain it.
- No `print`, `debugPrint` or other logging in `lib/main.dart`.
- No cleartext `http://` use in the app code or manifest.
- Android backup is off (`allowBackup="false"`).
- Input lengths are capped (task title 100, chat reply 500).
- `.gitignore` covers `local.properties`, `key.properties` and `*.jks`.
- Advisories: `google_generative_ai`, `flutter_secure_storage`, `shared_preferences` and `intl` have none. `http` has GHSA-4rgh-jx4f-qfcq, which affects versions before 0.13.3 only. Installed is 1.6.0, so it does not apply.

## Findings

### 2026-12-10 13:13 — first push (`d62c113`)

**#1 · `android/app/build.gradle.kts:37`**
`[Security | Medium]` The release build is signed with the debug key. Anyone can re-sign the app, and the Play Store rejects it. Create a release keystore and read it from `key.properties` (already gitignored).

**#2 · `android/app/build.gradle.kts:24`**
`[Best Practice | Low]` `applicationId` is still the placeholder `com.example.hello_world`. Changing it later creates a different app identity, so set it before the first release.

**#3 · `.idea/**`, `*.iml`**
`[Best Practice | Low]` IDE files are tracked in the repo. `.idea/libraries/Dart_SDK.xml` contains an absolute local path that includes the user name. Run `git rm -r --cached .idea *.iml` and ignore them. The old copy stays in git history.

**#4 · `pubspec.yaml` (`google_generative_ai`)**
`[Security (dependency) | Medium]` The package is no longer developed. The last release was April 2025 and it has been superseded by `firebase_ai`. Future vulnerabilities and API changes will not be fixed, and it has already caused one breakage (retired model names). There are no published advisories today. Plan a migration.

**#5 · `lib/main.dart:509`**
`[Best Practice | Low]` `'Unexpected error: $e'` shows raw exception text to the user. Show a friendly message and keep the detail for debug logs.

**#6 · `lib/main.dart:722`**
`[Best Practice | Medium]` Error messages are saved as AI comments. They are persisted, counted as comments, and sent back to Gemini on the next turn as if the AI had said them. Keep errors as a temporary banner with a Retry action and never add them to the conversation.

**#7 · `lib/main.dart:524, 557-558, 598-601`**
`[Security | Low]` User-controlled text (task title, description, next action) is placed directly inside the system prompts (prompt injection). A title containing a control token such as `[CLARIFIED]` can lead the AI to echo it, which fast-forwards a stage and breaks the rule that only the AI changes stage. Impact is limited to the user's own data. Delimit user text as data and strip `[...]` tokens from it.

**#8 · `lib/main.dart:1029, 1076`**
`[Best Practice | Medium]` A stage completes when the AI reply merely contains `[CLARIFIED]` or `[ORGANIZED]`. A reply such as "I won't add [CLARIFIED] yet" would complete the stage. Use structured (JSON) output, or accept the token only on its own final line.

**#9 · `lib/main.dart:679` (completion handlers near `:1182-1190`)**
`[Best Practice | Medium]` `_done = widget.isComplete('')` is always false. Verified with a throwaway widget test: a finished Reflect session reopens with its reply box active. By code reading, a new answer of Delegate or Eliminate would then move an Engage task back to Reflect and mark it done. Derive "done" from the task's state, make finished sessions read-only, and let stages only move forward.

**#10 · `lib/main.dart:1329`**
`[Best Practice | Low]` Saving the API key has no try/catch. If the keystore write fails, the button stays on "Saving..." with no message.

**#11 · `lib/main.dart:1807`**
`[Best Practice | Low]` Swipe-delete is immediate with no undo, and it also removes the task's AI history. Add an Undo snackbar.

**#12 · `lib/main.dart:1015, 1059`**
`[Best Practice | Low]` `_extractToken` is duplicated, and the whole app is one 2,157-line file, which goes against `structure.md`. Share the helper and split the file by the structure in the steering doc.

### 2026-12-10 14:35 — updated storage (`c3a2887`)

**#13 · `TaskStore` in `lib/main.dart`**
`[Security | Low]` Tasks and full AI conversations are stored as plain JSON in `shared_preferences`. Reading them needs a rooted or debuggable device (confirmed with `run-as` on the debug build). A copy of unreadable data is also kept indefinitely under `tasks_v1_corrupt`. If the content is sensitive, encrypt the JSON with a key held in secure storage, delete the corrupt copy after a set time, and tell users that task text is sent to Google.

**#14 · `lib/main.dart:1509, 1520`**
`[Best Practice | Low]` `TaskStore.save` is not awaited and has no error handling, so a failed write is lost silently. It also rewrites everything on every `setState`, including when a card is only expanded. Catch errors and debounce writes.

### 2026-12-10 22:24 — updated tabs (`c302942`)

**#15 · task list and AI history**
`[Best Practice | Low]` With the 10-task cap removed, the saved list can grow without limit. Each AI call also resends the entire conversation, with no cap on turns. Cap the number of turns, trim history, and set a sensible task limit.

**#16 · `test/`**
`[Best Practice | Medium]` There are no tests for Clarify or Organize completion, API-key handling, or the stage regression in #9. `GeminiService` is entirely static, so it cannot be replaced with a fake. Make it injectable and add those tests.

### 2026-12-11 19:23 — untracked

**#17 · `.kiro/steering/agents/secu-vulner-review.md`**
`[Best Practice | Low]` The file has no front matter, so by default it is included in every request, and the reviewer persona shapes every answer. Add `inclusion: manual` and call it only with `#secu-vulner-review`. Consider a severity summary at the top, because strict time ordering makes triage harder. Ask the agent to verify a finding before reporting it, so look-alike advisories such as the `http` one are not raised as issues.

## Minor

- `cupertino_icons` is declared but never used in `lib/`.
- `intl` is pinned at `^0.19.0`; 0.20.3 is available.

## Not covered

- iOS and macOS (for example keychain entitlements for secure storage). Only Android was built and run.
- No exploitation was attempted. Findings other than #5 and #9 come from reading the code.
