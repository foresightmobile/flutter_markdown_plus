# Contributing to flutter_markdown_plus

Thanks for your interest in contributing! This document covers how to develop,
test, and release the package.

Flutter Markdown Plus is the community-maintained successor to the discontinued
`flutter_markdown`. It renders Markdown text into Flutter widgets, built on top
of the Dart [`markdown`](https://pub.dev/packages/markdown) package, and supports
GitHub Flavored Markdown by default. This is the **canonical** repo (despite any
`git-fork/` parent folder in a maintainer's checkout) — the only remote is
`origin` (`foresightmobile/flutter_markdown_plus`), and releases publish to
pub.dev.

## Development commands

### Testing

- Run all tests (goldens skipped): `flutter test`
- Run all tests including goldens: `flutter test --dart-define=GOLDENS=true` or `./validate.sh --goldens`
- Run tests with coverage: `rm -rf coverage && flutter test`
- Run all tests via the aggregated suite: `flutter test test/all.dart`
- Run a single test file: `flutter test test/<test_name>.dart`

Golden tests are skipped by default locally and on the floor CI job, and run on
the pinned macOS `3.50.1` CI job (`macos-26`). Golden reference images are
regenerated only via the manual `Regenerate golden references`
(`workflow_dispatch`) GitHub Actions job on `main`, never committed from a local
developer machine.

New test files should define a `defineTests()` entry point and be registered in
`test/all.dart` so they run as part of the aggregated suite.

### Code quality

- Format code: `dart format . -l 120` or `sh ./scripts/format.sh`
- Format only staged files: `sh ./scripts/format.sh --only-staged`
- Format with exit-on-change: `sh ./scripts/format.sh --set-exit-if-changed`
- Analyze code: `flutter analyze --no-pub .`
- Check the API reference and guides: `./scripts/check_docs.sh`
- Full validation: `./validate.sh` (runs clean, pub get, format, analyze, and test; pass `--goldens` to include golden tests)

### Package management

- Get dependencies: `flutter pub get`
- Clean build: `flutter clean`

### Lockfiles and the Compatibility Floor

`pubspec.lock` and `example/pubspec.lock` are committed, and they track whichever
toolchain last ran `flutter pub get` — in practice the Flutter `stable` CI uses.
They cannot also track the Compatibility Floor.

`flutter_test` pins transitive package versions per SDK, so the two toolchains
want genuinely different resolutions (for example, different transitive
`test_api`, `matcher`, and `analyzer` versions between Flutter 3.50.x and
Flutter 3.47.0). A `pub get` on either toolchain rewrites both lockfiles to its
own resolution and undoes the other.

What that means in practice:

- "A fresh checkout has no diff after `flutter pub get`" holds only on the
  toolchain that produced the committed lockfiles. On the other one, expect a
  diff in both lockfiles. That is expected and not a defect.
- Never hand-edit a lockfile. Regenerate it with `flutter pub get`.
- The Compatibility Floor is enforced by running `flutter analyze` and
  `flutter test` on Flutter 3.47.0, not by the committed lockfiles. Do both.

### Guides

The guides in `doc/` are published as topics in the pub.dev API reference.

- To add a guide, list it in `dartdoc_options.yaml` and add its `{@category}` tag
  to `lib/flutter_markdown_plus.dart`.
- Use absolute URLs for links and images, and don't use `[ClassName]` references.
  Relative links break on pub.dev, and references in guides cause `dart doc`
  warnings.
- Don't rename a category key or a file in `screenshots/`. Published pages link to
  them.

### Example app

- Run the example app: `cd example && flutter run`
- Demos live in `example/lib/demos/`, showcasing various features.
- Shared widgets in `example/lib/shared/` include reusable demo components and
  sample custom-syntax implementations.

## Code style

- Line length: 120 characters (configured in `analysis_options.yaml` and `scripts/format.sh`).
- Follows the Flutter/Dart team's `analysis_options.yaml` with minor
  modifications.
- Public API documentation is required (`public_member_api_docs`).
- Strict type checking is enabled.
- Uses `prefer_single_quotes` and other Flutter conventions.

## Architecture

### Core components

- **Main entry point** (`lib/flutter_markdown_plus.dart`) — exports the three
  main modules: builder, style_sheet, and widget.
- **Widget layer** (`lib/src/widget.dart`) — `Markdown` (scrollable with
  padding, or `noScroll: true` for a non-scrolling `Column`), `MarkdownBody`
  (non-scrolling, for embedding), and `MarkdownWidget` (the abstract base
  widget), plus callback typedefs for link taps, selection changes, and custom
  builders.
- **Builder layer** (`lib/src/builder.dart`) — `MarkdownBuilder` converts
  markdown AST nodes into Flutter widgets, handling all elements (headers,
  paragraphs, lists, tables, images, etc.), text styling, link handling, and
  block vs. inline nesting.
- **Style layer** (`lib/src/style_sheet.dart`) — `MarkdownStyleSheet` is the
  theming system, integrating with Material Design and supporting custom text
  styles, colors, decorations, and spacing.

### Platform abstractions

- `_functions_io.dart` and `_functions_web.dart` provide IO and web
  implementations; conditional imports handle the platform differences.

### Extension points

- **Custom builders**: `imageBuilder`, `checkboxBuilder`, `bulletBuilder`.
- **Syntax extensions**: the markdown package's extension system (GitHub Flavored
  Markdown by default); custom inline/block syntaxes and emoji syntax can be
  added.
- **Selection & interaction**: configurable text selection with callbacks, link
  tap handling, and `SelectionArea` integration.

## Testing strategy

Tests are organized by feature: individual element tests (headers, lists,
images, etc.), style-sheet tests, selection/interaction tests, platform
compatibility tests, and mock-based image tests. `test/all.dart` runs the
complete suite. An integration suite in `example/integration_test/` runs on a
device or emulator (link taps, scrolling, task-list checkboxes, text selection,
example app launch, and the selection toolbar and Copy in a `material_ui` app in
light and dark mode).

## Releasing & publishing

Publishing goes to pub.dev and is **tag-triggered**.

- **Publishing is tag-triggered.** `.github/workflows/publish.yaml` fires on
  pushed stable tags (`v[0-9]+.[0-9]+.[0-9]+`) and prerelease tags
  (`v[0-9]+.[0-9]+.[0-9]+-dev.[0-9]+`). It uses pinned Flutter `3.50.1`, checks
  that the pushed tag matches `pubspec.yaml`'s `version`, and runs
  `flutter pub publish --force` via pub.dev **OIDC** (configured in the pub.dev
  package admin, with no token in the repo). Pushing the tag is the publish
  action; there is no manual `pub publish` step, and a published version cannot
  be unpublished.
- **CI:** `.github/workflows/flutter.yaml` runs on every push to `main` and every
  PR with a pinned matrix:
  - `validate-floor`: `./validate.sh` on Flutter `3.47.0` (`ubuntu-latest`,
    goldens skipped).
  - `validate-latest`: `./validate.sh --goldens` (`GOLDENS=true`) and
    `./scripts/check_docs.sh` on Flutter `3.50.1` (`macos-26`).
  - Example builds on Flutter `3.50.1`: Android APK (`ubuntu-latest`), iOS
    simulator (`xcode-27` / Xcode 27.x), and web (`ubuntu-latest`).
  - `integration-android`: Android API 36 integration tests on Flutter `3.50.1`
    (`ubuntu-latest`).
  - `regenerate-goldens`: manual `workflow_dispatch` job on `main` (`macos-26`,
    Flutter `3.50.1`) that updates golden references and opens a PR.
- **Trunk-based, no `develop` branch.** `main` is the trunk *and* the release
  branch; the tag gate keeps unreleased work safely on `main`.

### Release flow

1. Create a `release/vX.Y.Z` (or `fix/...`) branch.
2. Open a PR into `main`.
3. Wait for CI to go green, then merge (use a merge commit).
4. Bump the `pubspec.yaml` version and update `CHANGELOG.md`.
5. Push the `vX.Y.Z` tag to publish.

### Gotchas

- A branch-protection ruleset restricts tag *creation*; the maintainer has
  bypass, so `git push origin vX.Y.Z` succeeds with a "Bypassed rule violations"
  notice — this is expected, not an error.
- pub.dev takes **up to ~10 minutes** to index a new version; the API/listing
  lags a successful publish.
- Community PRs that are re-implemented locally (rather than merged) will **not**
  auto-close on push — close them manually with credit. Prefer merging PRs
  directly, or use `Fixes #NNN` in the PR body to auto-close the linked issue.
