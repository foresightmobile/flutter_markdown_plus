## 2.0.2 - 2026-12-27

Documentation only. The package code is the same as 2.0.1.

### Added
- Six guides in the [API reference](https://pub.dev/documentation/flutter_markdown_plus/latest/): [migration](https://pub.dev/documentation/flutter_markdown_plus/latest/topics/Migration-topic.html), [styling](https://pub.dev/documentation/flutter_markdown_plus/latest/topics/Styling-topic.html), [custom builders](https://pub.dev/documentation/flutter_markdown_plus/latest/topics/Builders-topic.html), [images](https://pub.dev/documentation/flutter_markdown_plus/latest/topics/Images-topic.html), [selection and text direction](https://pub.dev/documentation/flutter_markdown_plus/latest/topics/Selection-topic.html), and [troubleshooting](https://pub.dev/documentation/flutter_markdown_plus/latest/topics/Troubleshooting-topic.html).
- Steps for moving from the discontinued `flutter_markdown` package, including the API and default styles that differ.
- A complete example on the pub.dev Example tab.
- A dark mode screenshot.

### Changed
- Rewrote the README. It is shorter and has a table of which version to use with each Flutter version.
- Retook the three existing screenshots to show the current link and checkbox colours.
- Updated the pub.dev description and topics.
- `AUTHORS` lists the original `flutter_markdown` authors again.

### Fixed
- README images and links now work in the API reference as well as on pub.dev and GitHub.
- The recipe and example app demo for scrolling to headings no longer throw a `FormatException` on a malformed link such as `#%FF`.

## 2.0.1

Bug fixes only. There are no public API changes, and the minimum Flutter and Dart versions stay the same.

**Fixes that can change how your app looks:**
* Task-list checkboxes in Material themes are now visible in dark themes. `fromTheme`, `largeFromTheme`, `fromMaterialUiTheme` and `largeFromMaterialUiTheme` colour them with `theme.colorScheme.primary` instead of `theme.primaryColor`, which matches the background in a default dark theme. If your app sets `primaryColor` separately from its colour scheme, its checkboxes will change colour; set `MarkdownStyleSheet.checkbox` to choose your own (PR #221, refs #32)
* Task lists with blank lines between items now show checkboxes instead of plain bullets (PR #221)
* Scrollbars on wide tables and code blocks now sit on the bottom edge of the block at full width. They no longer shift or shrink to clear the screen's safe area. Widgets inside the block still see the original `MediaQuery` (PR #221, refs #30, #44)
* `Markdown(noScroll: true)` now applies `padding` once around the content instead of around every block, so blocks sit closer together than before (PR #221)
* Text after a nested blockquote now keeps the `blockquote` style (PR #221)

**Other fixes:**
* A custom block tag registered through `builders` now affects only the widget it was passed to. Before, it changed how other Markdown widgets in the app laid out the same tag (PR #221)
* Raised the `markdown` constraint to `^7.4.0`, which fixes a line holding only a hyphen deleting the text above it. The text now shows as a heading, as it does on GitHub (PR #222, refs #54)

**Documentation and tests:**
* Added `README.md` recipes for SVGs with `imageBuilder`, inline images with `WidgetSpan`, `blockSpacing` and `TextWidthBasis`. The note on copying right-to-left content from a `SelectionArea` now also covers tables and lists (PR #222)
* `validate.sh` now fails if the Compatibility Floor in `pubspec.yaml`, `example/pubspec.yaml` and the CI workflow's `FLUTTER_FLOOR` don't match (PR #222, refs #170)
* Fixed image stream leaks in `test/link_test.dart` and `test/uri_test.dart` (PR #222)

## 2.0.0

This release adds support for apps built on `package:material_ui` and `package:cupertino_ui`. It is a major version because the minimum Flutter version goes up. No public API is removed or changed, and apps that still use `package:flutter/material.dart` or `package:flutter/cupertino.dart` keep working without code changes.

**Breaking:**
* Raised the Compatibility Floor to Flutter `>=3.47.0` and Dart `^3.13.0`, which `material_ui` and `cupertino_ui` require. Apps on Flutter 3.35 to 3.46 should stay on `flutter_markdown_plus: ^1.2.0`
* The new `material_ui` and `cupertino_ui` dependencies bring in `flutter_localizations` and `intl: ^0.20.2`. An app that constrains `intl` to an older version, such as `^0.19.0`, needs to raise that constraint or stay on 1.2.x

**`package:material_ui` and `package:cupertino_ui` support (PR #219, resolves #144, refs #210):**
* Added `material_ui` (`^1.7.0`) and `cupertino_ui` (`^1.1.3`) as direct dependencies
* Added `MarkdownStyleSheet.fromMaterialUiTheme`, `MarkdownStyleSheet.largeFromMaterialUiTheme` and `MarkdownStyleSheet.fromCupertinoUiTheme`. They produce the same styles as `fromTheme`, `largeFromTheme` and `fromCupertinoTheme`, including the `theme.colorScheme.primary` link colour that 1.2.0 introduced for Material themes (#121)
* The default style sheet now follows the nearest theme above the widget, whichever library it comes from, in light and dark mode. Scrollbars on code blocks and wide tables, selectable text and its selection handles follow the nearest Material theme in the same way
* Fixed the "No MaterialLocalizations found" exception when opening the selection toolbar with `selectable: true` in a `material_ui` app. The default toolbar now comes from the library whose localizations the app provides, and follows the theme when both are present, as in a `material_ui` app that also lists the `flutter_localizations` delegates `flutter gen-l10n` generates

**Migrating:**
* Still on `package:flutter/material.dart` or `package:flutter/cupertino.dart`: no code changes are needed once your app meets the Flutter, Dart and `intl` versions above. `MarkdownStyleSheet.fromTheme(ThemeData)`, `largeFromTheme` and `fromCupertinoTheme` work as before
* Moving to `material_ui` or `cupertino_ui`: replace `fromTheme` with `fromMaterialUiTheme`, `largeFromTheme` with `largeFromMaterialUiTheme`, and `fromCupertinoTheme` with `fromCupertinoUiTheme`. If you don't pass a `styleSheet`, there is nothing to change. This package no longer needs `MaterialUiCompatibilityBridge`

**Thanks to our contributors:**
* [@TheoGermain](https://github.com/TheoGermain) for the `material_ui` and `cupertino_ui` style sheet factories and nearest-theme detection (#150)
* [@joelbrostrom](https://github.com/joelbrostrom) for separate Material and Cupertino theme resolution and the `material_ui` scrollbars, selectable text and selection toolbar (#153)
* [@cdmunoz](https://github.com/cdmunoz) for testing the branch on iOS and Android and against a production `material_ui` theme (#210)

## 1.2.0

* **StrutStyle control (PR #209, resolves #172, #109):** Added `MarkdownStyleSheet.strutStyle` (supporting `StrutStyle.disabled` to opt out of the generated strut and `leadingDistribution` propagation), while keeping blocks containing a `WidgetSpan` exempt from `forceStrutHeight`
* **Multi-block `SelectionArea` copy separators (PR #209, resolves #146):** Added `joinSelectedBlocks` (default `true`): with `selectable: false` under a `SelectionArea`, `MarkdownBody` and `Markdown(noScroll: true)` now keep newline and inline space separators on copy. A scrolling `Markdown` (the default) is unchanged so its `ListView` stays lazy
* **Theme-aware Material link colour (PR #214 & PR #217, fixes #121):** `MarkdownStyleSheet.fromTheme` and `MarkdownStyleSheet.largeFromTheme` now derive the link (`a`) colour from `theme.colorScheme.primary` instead of hardcoded `Colors.blue` for dark-theme legibility. Material 3 links remain non-underlined by default; pass `MarkdownStyleSheet(a: const TextStyle(color: Colors.blue))` to restore the previous blue link colour
* **Block widget wrapping (PR #216, resolves #124):** Added `MarkdownElementBuilder.wrapBlockWidget` to wrap built block widgets without replacing default rendering, plus `AnchorLinkDemo` in `example/`. Behavioural notes: returning `null` from `visitText` now falls back to default text rendering, returning `null` from `visitElementAfterWithContext` for `hr` now draws the default horizontal rule (return `const SizedBox.shrink()` to suppress it), and `SyntaxHighlighter.format` now runs for `pre` blocks even when a builder replaces them
* **Per-paragraph text direction (PR #215, refs #65):** Added `paragraphDirectionBuilder` (`MarkdownParagraphDirectionBuilder`) on `Markdown`, `MarkdownBody`, and `MarkdownBuilder` for per-paragraph `TextDirection` control (pass a stable function reference rather than an inline closure in `build()` to avoid re-parsing on rebuilds)
* **Packaging & docs (PR #214):** Excluded `/example/ios/Flutter/ephemeral/` from `.pubignore` and resolved the remaining `dart doc` warnings

**Thanks to our contributors:**
* [@dkajiwara](https://github.com/dkajiwara) for `MarkdownElementBuilder.wrapBlockWidget` (#147)
* [@st0ck](https://github.com/st0ck) for `paragraphDirectionBuilder` (#148)
* [@csells](https://github.com/csells) and [@AttalliAyoub](https://github.com/AttalliAyoub) for the `SelectionArea` separator delegate design and hardening notes (#146)

## 1.1.1

* Replaced nonexistent `MarkdownRaw` and `MarkdownStyle` references in `README.md` and `CONTRIBUTING.md` with the exported widget and stylesheet API (`Markdown`, `MarkdownBody`, `MarkdownWidget`, `MarkdownStyleSheet`, `MarkdownStyleSheetBaseTheme`) (fixes #212)
* Replaced stale `github.com/flutter/flutter_markdown_plus` links in `lib/src/widget.dart` dartdoc with inline layout and alignment notes (resolves #82)
* Updated `validate.sh` to enforce active `test/all.dart` imports for every `test/*_test.dart` file and run `test/all.dart` in CI, and registered nested span tests in `test/inline_widget_test.dart` (resolves #180)
* Fixed order-dependent `ImageStreamCompleterHandle` teardown leaks in `test/image_test.dart` and corrected the web-only test skip condition (resolves #203)

**Thanks to our contributors:**
* [@vitor-correia](https://github.com/vitor-correia) for wiring `test/all.dart` CI enforcement and registering nested span tests in `test/inline_widget_test.dart` (#185)

## 1.1.0

* Raised the Compatibility Floor — the oldest Flutter version the package declares support for — from Flutter `>=3.27.1` to `>=3.35.0`, with the Dart `sdk` lower bound moving to `^3.9.0`, the Dart version bundled with Flutter 3.35.0. Anyone on Flutter older than 3.35.0 keeps resolving 1.0.12. (#154)
* Updated `.pubignore` so local build output and development-only files no longer ship in the published package. A local `flutter pub publish --dry-run` archive is now about 776 KB, where previously a `build/` directory pushed it to around 16 MB. (#168)
* Inline widgets inside a paragraph are no longer clipped by the forced line height. A text block containing a `WidgetSpan` — from a custom `MarkdownElementBuilder`, or from a `SyntaxHighlighter` returning one — now lets its lines grow to fit the widget, while text-only blocks keep the fixed strut they have had since 1.0.8 (fixes #152)
* Added a `forceStrutHeight` parameter to `MarkdownWidget`, `Markdown`, `MarkdownBody` and `MarkdownBuilder`, defaulting to `true`, to opt out of the forced line height introduced in 1.0.8. Set it to `false` and the generated `StrutStyle` still applies as a minimum line height, but lines are free to grow to their natural height. This restores the pre-1.0.8 layout for apps with a custom `MarkdownStyleSheet` and custom fonts, whose golden heights shrank and whose hard line breaks overlapped after upgrading. Changing the parameter re-parses the Markdown. This is a partial answer to #109, which asked for `StrutStyle` control over the minimum line height: `forceStrutHeight: false` removes the forcing, but the `StrutStyle` itself is not yet configurable
* Preserved nested `TextSpan` children when flattening inline spans so a `WidgetSpan` nested inside styled text (such as bold, italic, or links) still renders (#175, #178)
* Stopped GitHub alert syntax (`> [!NOTE]` and the other alert kinds under `ExtensionSet.gitHubWeb`) from crashing `MarkdownBuilder` with `Bad state` or `RangeError`. Custom block builders registered for `div` receive `visitElementAfterWithContext` for alert containers; built-in alert styling stays open in #59 (#192, #194)
* Added regression coverage for reported crash and builder issues (#59, #62, #63, #64, #72, #93; #158-#161, #166, #169, #199), and fixed the invalid-scheme condition and an image stream leak in `test/image_test.dart` (#190, #198)

**Thanks to our contributors:**
* [@dux-web](https://github.com/dux-web) for detecting `WidgetSpan` recursively so inline widgets can expand their text line (#149)
* [@st0ck](https://github.com/st0ck) for the `forceStrutHeight` opt-out (#152)
* [@arrrrny](https://github.com/arrrrny) ([zuraffa_markdown](https://github.com/arrrrny/zuraffa_markdown)) for identifying the invalid-scheme test bug and image stream leak in `test/image_test.dart` (#190)
* [@boonyongyang](https://github.com/boonyongyang) for adding the inline widgets and `forceStrutHeight` example demo (#204)

## 1.0.12

* Added golden render regression tests for the Markdown widgets, covering text formatting, emphasis, blockquotes, lists, tables, task lists, and code blocks. They render with real fonts and run in the local `flutter test` suite; like the existing image goldens they are platform-specific, and are skipped on CI (whose Flutter `stable` channel is unpinned) to avoid flaky pixel-exact diffs when the toolchain drifts

## 1.0.11

* Overhauled the README: added a feature list, installation instructions, a widget comparison (`Markdown` / `MarkdownBody` / `MarkdownRaw`), and code examples for link handling (`onTapLink`), `MarkdownStyleSheet` styling, and custom element builders — documenting the previously undocumented `onTapLink` and `styleSheet` APIs (resolves #123)
* Added screenshots to the pub.dev listing showcasing rich-text formatting, GitHub Flavored Markdown tables and task lists, and code blocks
* Pointed the `documentation` link at the generated API docs on pub.dev

## 1.0.10

* Added a `contextMenuBuilder` parameter to `Markdown` and `MarkdownBody`, letting callers customise or suppress (pass `null`) the text-selection toolbar shown when `selectable` is enabled. Defaults to the platform-adaptive Flutter selection toolbar, so existing behaviour is unchanged (#134)
* `onSelectionChanged` now reports the full selectable plain text via `TextSpan.toPlainText()`. Previously, paragraphs containing rich/nested inline spans (bold, italic, code, links) reported the top-level `TextSpan.text`, which was `null` for multi-child spans; callers now receive the complete text so `TextSelection.textInside` works as expected (#134)

**Thanks to our contributors:**
* [@momadvisor](https://github.com/momadvisor) for the `contextMenuBuilder` parameter and plain-text selection fix (#134)

## 1.0.9

* Fixed custom inline `builders` (e.g. `a`) duplicating trailing text when the element had multiple children, such as link text containing a `_` or `*` delimiter that the parser splits into separate text nodes (#132)

**Thanks to our contributors:**
* [@Jess-Gabia](https://github.com/Jess-Gabia) for reporting the issue and identifying the fix (#132)
* [@amungi](https://github.com/amungi) for confirming the fix in production

## 1.0.8

* Fixed custom `builders` and `paddingBuilders` for the `hr` tag being ignored
* Fixed bold, italic, and link formatting not rendering inside blockquotes
* Forced a consistent line height within each text block so mixed font weights (e.g. bold) no longer shift line height, while headers and other blocks keep their own height
* Updated the default blockquote styling to be theme-aware (uses `surfaceContainerHighest` with a primary-coloured left border) for better light/dark mode support
* Added a `noScroll` option to the `Markdown` widget to render content in a non-scrolling `Column` for use inside an existing scroll view
* Added an integration test suite (`example/integration_test/`) that runs on a device or emulator, covering link taps, scrolling, task-list checkboxes, text selection, and example app launch
* Added `scripts/integration_test.sh` and a GitHub Actions job that runs the integration tests on an Android emulator
* Migrated linting to `package:flutter_lints`, retaining strict type analysis and required public API documentation
* Updated dependencies: `markdown` to `^7.3.1`, `mockito` to `^5.7.0`, and pinned `leak_tracker_flutter_testing`
* Aligned the example app's Flutter constraint with the package and added a `documentation` link to the pubspec
* Updated the example app's Android Gradle Plugin to 8.6.0 (Flutter's current minimum) and removed an unused Google Cloud Artifact Registry Gradle plugin
* Excluded the locally symlinked `flutter_markdown_plus_latex` package from analysis and publishing

**Thanks to our contributors:**
* [@joelbrostrom](https://github.com/joelbrostrom) for fixing custom builders on the `hr` tag (#131)
* [@vsaase](https://github.com/vsaase) for fixing inline formatting inside blockquotes (#128)
* [@domhel](https://github.com/domhel) for theme-aware blockquote styling (#42)
* [@szuwest](https://github.com/szuwest) for the strong text line-height fix (#130)
* [@senlinjun](https://github.com/senlinjun) for the `noScroll` option (#38)

## 1.0.7

* Improved pub.dev score by making example app source code available in published package
* Updated `.pubignore` to only exclude build artifacts and generated files instead of entire example directory
* Fixed linter warnings by removing unnecessary null default values in `MarkdownStyleSheet`
* Added `CLAUDE.md` documentation for AI-assisted development
* Enhanced README with package history and link to LaTeX support package
* Standardized formatter configuration across project

## 1.0.6

* Fix cursor behavior when using custom builder for anchor tags. The code now only manages `_linkHandlers` when there is no custom builder for anchor tags, preventing conflicts between the default link recognizer and custom builder widgets.
* New properties introduced to `MarkdownStyleSheet`: `tableHeadCellsPadding` and `tableHeadCelssDecoration`.
* Implemented automatic table content clipping to respect rounded borders when `tableBorder` specifies a border radius.

**Thanks to our contributors:**
* [@mark-nicepants](https://github.com/mark-nicepants) for fixing null pointer issues with custom builders
* [@jlandon](https://github.com/jlandon) for adding table header cell customization features
* [@4rthurmonteiro](https://github.com/4rthurmonteiro) for the link builder fix

## 1.0.5

* Minor dependency updates to help with builds

## 1.0.4

* Ignore example directory to resolve publishing issues and reduce package size

## 1.0.3

* Add support for LaTeX rendering in markdown.

## 1.0.2

* Updating check scripts

## 1.0.1+1

* Adds support for `blockquote` for `Markdown` widget.

## 1.0.0+1

* Initial commit of the flutter_markdown_plus plugin as published on https://pub.dev/packages/flutter_markdown_plus

## 0.7.6+2

* Updates README to indicate that this package will be discontinued.

## 0.7.6+1

* Adds horizontal scrolling for table when using `tableColumnWidth: IntrinsicColumnWidth()`.

## 0.7.6

* Adds styleSheet option `tableScrollbarThumbVisibility` for setting the `thumbVisibility` on tables' `ScrollBar`.

## 0.7.5

* Makes table column custom alignment work even when text wraps.
* Updates minimum supported SDK version to Flutter 3.22/Dart 3.4.
* Fixes some memory leaks.

## 0.7.4+3

* Passes a default error builder to image widgets.

## 0.7.4+2

* Fixes pub.dev detection of WebAssembly support.

## 0.7.4+1

* Makes it so that custom blocks are not limited to being a Column or
  SizedBox.

## 0.7.4

* Makes paragraphs in blockquotes soft-wrap like a normal `<blockquote>` instead of hard-wrapping like a `<pre>` block.

## 0.7.3+2

* Resolves an issue where code blocks in markdown were not highlighted during selection.

## 0.7.3+1

* Fixes issue with table column alignments not being respected.
* Updates minimum supported SDK version to Flutter 3.19/Dart 3.3.

## 0.7.3

* Adds horizontal scrolling for table when using `tableColumnWidth: FixedColumnWidth(width)`.

## 0.7.2+1

* Fixes a crash caused by text selection when `selectable` is true and `onSelectionChanged` is null.

## 0.7.2

* Multiple code blocks within a single markdown will now use separate ScrollControllers.

## 0.7.1

* Allows for choosing a custom font feature to create superscript in footnotes when the font does not support the `supr`
  font feature.
    * Use the `superscriptFontFeatureTag` property in `MarkdownStyleSheet`.
    * For example, for the `Roboto` font which doesn't support `supr`, you can set `numr`.

## 0.7.0

* **BREAKING CHANGES**:
    * Replaces parameters at `bulletBuilder` with `MarkdownBulletParameters`.
    * Introduces a new parameter `nestLevel` that exposes the bullet item's nesting level.

## 0.6.23

* Gracefully handle image dimension parsing failures.

## 0.6.22+1

* Removes `_ambiguate` methods from code.

## 0.6.22

* Introduces a new `MarkdownElementBuilder.isBlockElement()` method to specify if custom element
  is a block.

## 0.6.21+1

* Adds `onSelectionChanged` to the constructors of `Markdown` and `MarkdownBody`.

## 0.6.21

* Fixes support for `WidgetSpan` in `Text.rich` elements inside `MarkdownElementBuilder`.

## 0.6.20+1

* Updates minimum supported SDK version to Flutter 3.19.

## 0.6.20

* Adds `textScaler` to `MarkdownStyleSheet`, and deprecates `textScaleFactor`.
    * Clients using `textScaleFactor: someFactor` should replace it with
      `TextScaler.linear(someFactor)` to preserve behavior.
* Removes use of deprecated Flutter framework `textScaleFactor` methods.
* Updates minimum supported SDK version to Flutter 3.16.

## 0.6.19

* Replaces `RichText` with `Text.rich` so the widget can work with `SelectionArea` when `selectable` is set to false.

## 0.6.18+3

* Updates minimum supported SDK version to Flutter 3.10/Dart 3.0.
* Fixes lint warnings.

## 0.6.18+2

* Removes leading whitespace from list items.

## 0.6.18+1

* Fixes a typo in README.

## 0.6.18

* Adds support for `footnote`.

## 0.6.17+4

* Fixes an issue where a code block would overlap its container decoration.

## 0.6.17+3

* Fixes an incorrect note about SDK versions in the 0.6.17+2 CHANGELOG.md entry.

## 0.6.17+2

* Adds pub topics to package metadata.

## 0.6.17+1

* Deletes deprecated splash screen meta-data element.
* Updates README to improve examples of using Markdown.

## 0.6.17

* Introduces a new `MarkdownElementBuilder.visitElementAfterWithContext()` method passing the widget `BuildContext` and
  the parent text's `TextStyle`.

## 0.6.16

* Adds `tableVerticalAlignment` property to allow aligning table cells vertically.

## 0.6.15+1

* Fixes 'The Scrollbar's ScrollController has no ScrollPosition attached' exception when scrolling scrollable code
  blocks.
* Fixes stale ignore: prefer_const_constructors.
* Updates minimum supported SDK version to Flutter 3.10/Dart 3.0.

## 0.6.15

* Fixes unawaited_futures violations.
* Updates minimum Flutter version to 3.3.
* Aligns Dart and Flutter SDK constraints.
* Replace `describeEnum` with the `name` getter.
* Supports custom rendering of tags without children.

## 0.6.14

* Require `markdown: ^7.0.0`

## 0.6.13+1

* Adjusts code to account for nullability change in Flutter SDK.
* Updates the example to specify the import for `DropdownMenu`.

## 0.6.13

* Support changes in the latest `package:markdown`.

## 0.6.12

* Markdown Lists now take into account `fitContent` instead of always expanding to the maximum
  horizontally ([flutter/flutter#108976](https://github.com/flutter/flutter/issues/108976)).

## 0.6.11

* Deprecates and removes use of `TaskListSyntax` as new markdown package supports checkboxes natively.
  Consider using `OrderedListWithCheckBoxSyntax` or `UnorderedListWithCheckBoxSyntax` as a replacement.
* Changes `_buildCheckbox()` to inspect state of checkbox input element by existence of `'checked'` attribute.

## 0.6.10+6

* Removes print logged when not handling hr for alignment.
* Removes print logged when not handling li for alignment.

## 0.6.10+5

* Fixes lint warnings.

## 0.6.10+4

* Updates text theme parameters to avoid deprecation issues.

## 0.6.10+3

* Fixes shrinkWrap not taken into account with single
  child ([flutter/flutter#105299](https://github.com/flutter/flutter/issues/105299)).

## 0.6.10+2

* Migrates from `ui.hash*` to `Object.hash*`.

## 0.6.10+1

* Updates Linux example to remove unneeded library dependencies that
  could cause build failures.
* Updates for non-nullable bindings.

## 0.6.10

* Update `markdown` dependency

## 0.6.9+1

* Remove build status badge from `README.md`

## 0.6.9

* Leading spaces in a paragraph and in list items are now ignored according
  to [GFM #192](https://github.github.com/gfm/#example-192) and [GFM #236](https://github.github.com/gfm/#example-236).

## 0.6.8

* Added option paddingBuilders

## 0.6.7

* Fix `unnecessary_import` lint errors.
* Added option pPadding
* Added options h1Padding - h6Padding

## 0.6.6

* Soft line break

## 0.6.5

* Fix unique Keys for RichText blocks

## 0.6.4

* Fix merging of spans when first span is not a TextSpan

## 0.6.3

* Fixed `onTap`, now the changed hyperlinks are reflected even with keeping the same link name unchanged.

## 0.6.2

* Updated metadata for new source location
* Style changes to conform to flutter/packages analyzer settings

## 0.6.1

* Added builder option bulletBuilder

## 0.6.0

* Null safety release
* Added stylesheet option listBulletPadding
* Fixed blockquote inline styling
* Added onTapText handler for selectable text

## 0.6.0-nullsafety.2

* Dependencies updated for null safety

## 0.6.0-nullsafety.1

* Fix null safety on web
* Image test mocks fixed for null safety

## 0.6.0-nullsafety.0

* Initial null safety migration.

## 0.5.2

* Added `MarkdownListItemCrossAxisAlignment` to allow for intrinsic height
  measurements of lists.

## 0.5.1

* Fix user defined builders

## 0.5.0

* BREAKING CHANGE: `MarkdownTapLinkCallback` now has three parameters, not one, exposing more
  information about a tapped link.
    * Note for upgraders, the old single parameter `href` is now the second parameter to match the specification.
* Android example upgraded
* Test coverage updated to match GitHub Flavoured Markdown and CommonMark
* Handle links with empty descriptions
* Handle empty rows in tables

## 0.4.4

* Fix handling of newline character in blockquote
* Add new example demo
* Use the start attribute in ordered list to set the first number
* Revert changes made in PR #235 (which broke newline handling)

## 0.4.3

* Fix merging of `MarkdownStyleSheets`
* Fix `MarkdownStyleSheet` textScaleFactor to use default value of 1.0, if not provided, instead using the
  textScaleFactor of the nearest MediaQuery

## 0.4.2

* Fix parsing of image caption & alt attributes
* Fix baseline alignment in lists
* Support `LineBreakSyntax`

## 0.4.1

* Downgrade Flutter minimum from 1.17.1 to 1.17.0 for Pub

## 0.4.0

* Updated for Flutter 1.17
* Ignore newlines in paragraphs
* Improve handling of horizontal rules

## 0.3.5

* Fix hardcoded colors and improve Darktheme
* Fix text alignment when formatting is involved

## 0.3.4

* Add support for text paragraphs and blockquotes.

## 0.3.3

* Add the ability to control the scroll position of the `MarkdownWidget`.

## 0.3.2

* Uplift `package:markdown` dependency version to enable deleting HTML unescape URI workaround
* Explictly state that Flutter 1.10.7 is the minimum supported Flutter version in the library `pubspec.yaml`.

## 0.3.1

* Expose `tableColumnWidth`
* Add `MarkdownStyleSheet.fromCupertinoTheme`
* Fix `MarkdownStyleSheet.blockquote`
* Flutter for web support
* Add physic and shrinkWrap to Markdown widget
* Add MarkdownBody.fitContent
* Support select text to copy
* Fix list bullet alignment
* HTML unescape URIs (temporary workaround
  for [dart-lang/markdown #272](https://github.com/dart-lang/markdown/issues/272))
* Rebuilt `example/android` and `example/ios` directories

**Note:** this version has an implicit minimum supported version of Flutter 1.10.7.
See [flutter/flutter_markdown issue #156](https://github.com/flutter/flutter_markdown/issues/156) for more detail.

## 0.3.0

* Support GitHub flavoured Markdown
* Support strikethrough
* Convert TextSpan to use new InlineSpan API

## 0.2.0

* Updated environment sdk constraints to make the package
  Dart 2 compatible. As a result, usage of this version and higher
  requires a Dart 2 SDK.

## 0.1.6

* Updated `markdown` dependency.

## 0.1.5

* Add `mockito` as a dev dependency. Eliminate use of `package:http`, which
  is no longer part of Flutter.

## 0.1.4

* Add `li` style to bullets

## 0.1.3

* Add `path` and `http` as declared dependencies in `pubspec.yaml`

## 0.1.2

* Add support for horizontal rules.
* Fix the `onTap` callback on images nested in hyperlinks

## 0.1.1

* Add support for local file paths in image links. Make sure to set the
  `imageDirectory` property to specify the base directory containing the image
  files.

## 0.1.0

* Roll the dependency on `markdown` to 1.0.0
* Add a test and example for image links
* Fix the `onTap` callback on hyperlinks

## 0.0.9

* First published version
