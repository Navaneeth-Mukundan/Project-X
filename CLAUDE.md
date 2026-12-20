# Project X

**Always commit at the end of every task without asking. Check the changes first, then make several grouped commits (not one big commit): related files together, unrelated files separately. Format each message as `[Type] Short description`, where Type is Feature, Update, Bug, Docs, Test, Chore, Assets and so on. Never mention Claude or any AI in commit messages (no Co-Authored-By line).**

Flutter app that explains Indian stocks. Talks only to our own backend.

**Code rules (full text: APP_PLAN.md section 13):**
1. Only `lib/core/network/api_client.dart` touches dio. Everything else calls `ApiClient` and gets `T` or one `AppException`.
2. Reuse: if code or UI appears twice, make it a shared widget or helper. Look in `lib/core/widgets/` first.
3. Everything visual lives in `lib/core/theme/`. No hex colors, font sizes or raw padding numbers in `lib/features/` (`test/code_rules_test.dart` enforces it).
4. Realtime goes through `SocketService` (Socket.IO). Controllers listen; screens never touch the socket. HTTP stays the source of truth.

## Before any task
Read `docs/APP_PLAN.md` and `docs/API_CONTRACT.md` first. They are the source of truth for scope, build order, screens, data shapes and copy rules. Sample data lives in `docs/mock/`.

## Rules
- **State management: `provider`.** One `ChangeNotifier` controller per screen, created in the screen with `ChangeNotifierProvider`. Shared services (ApiClient, cache, repositories) are provided once at the app root in `lib/core/app_providers.dart`. Use `context.watch` in `build` and `context.read` in callbacks. Do not add Riverpod or another state library.
- **Follow the design tokens.** Colors, text styles, spacing, radii and motion come from `lib/core/theme/` (`XColors`, `XText`, `XSpace`, `XRadius`, `XMotion`) and are specified in APP_PLAN.md section 7. Never hard-code hex colors, font sizes or radii in widgets. Build screens from the kit in `lib/core/widgets/`; add to the kit instead of styling one-offs.
- Every number is a `Metric` (value, source, asOf). Never show a bare number.
- Copy explains, never advises: no "buy", "sell", "target", "should", "recommend".
- Never crash, never blank: if fresh data fails, show the last good data with its time.

## Commands
- Run tests: `flutter test`
- Lint: `flutter analyze`
- After changing a freezed model: `dart run build_runner build --delete-conflicting-outputs`
