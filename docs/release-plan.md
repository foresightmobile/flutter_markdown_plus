# Release plan and issue dispositions

This document records what has been decided, in what order, and what "done" looks like for each
release item. Everything here is a decision or a measurement; where the two differ it says which.

- **Status:** updated **27 Dec 2026**.
  - **Shipped:** `flutter_markdown_plus 1.1.0` (`v1.1.0`, `6a230d9`, `#165` closed; including `#190` / `PR #198`, `#158–#161` / `PR #199`, `#162/#163` / `PR #197`, `#175` / `PR #178`, `#176` / `PR #204`, `#181` / `PR #205`, and `#179` / `PR #200`), `flutter_markdown_plus 1.1.1` (`v1.1.1`, `7efa828`, PR `#208` + PR `#213`), `flutter_markdown_plus 1.2.0` (`v1.2.0`, `823b8cf`, PRs `#209`, `#214`–`#218`), `flutter_markdown_plus 2.0.0` (`v2.0.0`, `e21e6a0`, PRs `#219` and `#220`), and `flutter_markdown_plus_latex` `1.1.0` (`v1.1.0`, `3586dfb`, `#17` closed), `1.2.0` (`v1.2.0`, `b7a543f`, PRs `#24`, `#26` and `#27`) and `1.2.1` (`v1.2.1`, `f069a0c`, PR `#28`, which allows Core `2.0.0`), all published on pub.dev.
  - **Landed for `2.0.1` (release PR `release/2.0.1`):** PR `#221` (rendering and builder fixes, including `#32`, `#30` and `#44`) and PR `#222` (`markdown ^7.4.0` for `#54`, the Compatibility Floor check for `#170`, test leak fixes and README recipes).
  - **Closed:** `#121` (PR `#214`), `#82`, `#180`, `#203`, `#212` (PR `#208`), `#172`, `#109`, `#146`, `#124`, `#147`, `#148` (`1.2.0`), `#144`, `#150`, `#153`, `#210` (`2.0.0`), 12 verified `1.0.x`/`1.1.0` fixed issues (§3.2, alongside `#62` and `#72` closed 30 Nov), superseded PR `#145`, and most of §3.3 (27 Dec 2026).
  - **Remaining:** once `2.0.1` is live, replies and closures for `#32`, `#30`, `#44`, `#54` and `#170`; the §3.3 items still open (`#20`, `#41`, `#69`, `#80`, `#83`, `#89`, `#111`, `#118`, `#120`); and §4 labelling.
- **Scope:** release train, issue closures, what to adopt from the community fork, and the
  `material_ui` migration.
- **Standalone plan:** this file is the public action list and stands alone.

---

## 1. Release train

| Release | Contents | Gate |
| --- | --- | --- |
| **1.1.0** | **Shipped (10 Dec 2026)** (`v1.1.0`, `6a230d9`, `#165` closed; `flutter_markdown_plus_latex 1.1.0`, `v1.1.0`, `3586dfb`, `#17` closed). Landed `#190` (`PR #198`), `#158–#161` (`PR #199`), `#162/#163` (`PR #197`), `#175` (`PR #178`), `#176` (`PR #204`), `#181` (`PR #205`), and `#179` (`PR #200`). | **Shipped; `1.1.0` merge freeze lifted.** |
| **1.1.1** | **Shipped (27 Dec 2026)** (`v1.1.1`, `7efa828`, PR `#208` + PR `#213`). Strictly patch-safe fixes: `#82`, `#180`/`#185`, `#203`, and `#212` (plus issue closures in §3). No link-colour change (`#121` landed in `1.2.0`). | Patch-level: no API change, no floor change. |
| **1.2.0** | **Shipped (27 Dec 2026)** (`v1.2.0`, `823b8cf`, release PR `#218`). Additive features on the `>=3.35.0` floor: PR `#209` (`#172`/`#109` `StrutStyle` control + `#146` `SelectionArea` separators), PR `#214` & PR `#217` (`#121` dark-theme link colour `theme.colorScheme.primary` + `formatting.png` regeneration), PR `#216` (`#124` / `#147` `wrapBlockWidget`), and PR `#215` (`#148` / `#65` `paragraphDirectionBuilder`). LaTeX `1.2.0` (`v1.2.0`, `b7a543f`; `#14` and `#12` via PRs `#24` and `#26`) shipped the same day. | Minor: additive API allowed. Floor unchanged (`>=3.35.0`). |
| **2.0.0** | **Shipped (27 Dec 2026)** (`v2.0.0`, `e21e6a0`, release PR `#220`). PR `#219`, the dual-support additive `material_ui` / `cupertino_ui` migration tracked in `#210` (building on `#150` + `#153`, superseding `#145`, preserving `fromTheme(ThemeData)` until `3.0.0`). LaTeX `1.2.1` (`v1.2.1`, `f069a0c`) followed, allowing Core `2.0.0`. | Major: raises Compatibility Floor to `flutter: ">=3.47.0"` / `sdk: ^3.13.0` (`1.2.x` remains on `>=3.35.0`). |
| **2.0.1** | **Landed on `main`, ready for release (release PR `release/2.0.1`).** PR `#221`: dark-theme checkbox colour (`#32`), checkboxes in task lists with blank lines, table and code block scrollbar position (`#30`, `#44`), `noScroll` padding, block builders kept to their own widget, and quote style after a nested quote. PR `#222`: `markdown ^7.4.0` (`#54`), the Compatibility Floor check (`#170`), test leak fixes and README recipes. | Patch-level: bug fixes only, no public API change, no floor change. |

**Rules that govern all of them:**
- The example's `flutter:` floor must not exceed the declared Compatibility Floor. A patch or minor release on `1.x` must not raise the floor.

---

## 2. Recommended order of work

1. **`1.1.0` — Shipped (10 Dec 2026).** Merge freeze lifted; `1.1.1`, `1.2.0`, and `2.0.0` are unblocked. `#190` (`PR #198`) is already landed and closed.
2. **`1.1.1` — Shipped (27 Dec 2026) (`v1.1.1`, `7efa828`, PR `#208` + PR `#213`).** Patch-safe fixes (`#82`, `#180`/`#185`, `#203`, `#212`) with no API or floor changes.
3. **`1.2.0` — Shipped (27 Dec 2026) (`v1.2.0`, `823b8cf`, release PR `#218`).** Additive features on the `>=3.35.0` floor (contents in §1). LaTeX `1.2.0` shipped the same day, and `#11`, `#12` and `#14` on that repository are closed.
4. **Close the §3.3 items still open and label the §4 items** (`a11y`, `feature`). Most of §3.3 was closed on 27 Dec 2026; the ones left are listed under "Remaining" above.
5. **`2.0.0` — Shipped (27 Dec 2026) (`v2.0.0`, `e21e6a0`, release PR `#220`).** `#144`, `#150`, `#153` and `#210` are closed. LaTeX `1.2.1` allows Core `2.0.0`, so apps can use both packages together.
6. **Release `2.0.1` (landed on `main` in PRs `#221` and `#222`; release PR `release/2.0.1`).** Tag `v2.0.1`, confirm it is live on pub.dev, then reply on and close `#32`, `#30`, `#44`, `#54` and `#170`.

---

## 3. Issue dispositions to action

### 3.1 Fixed and closed — two items, both small

**#82 — API documentation points at a non-existent GitHub issue.** *Landed in PR `#208`, shipped in `1.1.1` (closed).*
Two stale dartdoc links in `lib/src/widget.dart` previously pointed at `github.com/flutter/flutter_markdown_plus/issues/311` and `issues/169`.
*Verified:* both links were replaced with inline layout and alignment notes; no `github.com/flutter/` link remains anywhere in `lib/`, and `dart doc` passes with 0 warnings.

**#121 — Dark theme support.** *Landed in PR `#214` & PR `#217`, shipped in `1.2.0` (closed).*
Most colours already derived from `ThemeData`, leaving one hardcoded link colour (`Colors.blue`) in
`lib/src/style_sheet.dart` (`fromTheme` and `largeFromTheme`) that `test/style_sheet_test.dart`
previously pinned.
*Verified:* link colour now derives from `theme.colorScheme.primary`; `test/dark_theme_link_test.dart`
and `test/style_sheet_test.dart` assert that light and dark `ThemeData` link colours follow
`theme.colorScheme.primary`, the old `Colors.blue` pin is gone, and `formatting.png` golden was
regenerated on `macos-26` CI (PR `#217`).

Both are honest "fixed in flutter_markdown_plus" moments with our own tests behind them.

### 3.2 Closed as already fixed — 14 items, no code

All 14 verified `1.0.x` / `1.1.0` already-fixed issues (`#62` and `#72` closed 30 Nov 2026; the remaining 12 closed with verified version/PR evidence) are **closed**:

| # | Issue | Status | Verified evidence |
| --- | --- | --- | --- |
| #27 | Already fixed in `1.1.0` | **Closed** | Fixed in `1.1.0`. |
| #46 | Custom builder for `'hr'` not invoked | **Closed** | Fixed in `1.0.x` (`1.0.8`). |
| #47 | Already fixed in `0.6.21+1` / `1.0.10` | **Closed** | Fixed in `0.6.21+1` / `1.0.10`. |
| #48 | Allow aligning table cell content | **Closed** | `MarkdownStyleSheet` align fields + `builder.dart` `_textAlignForBlockTag`, tests in `test/text_alignment_test.dart`. |
| #49 | Already fixed in `1.0.10` | **Closed** | Fixed in `1.0.10`. |
| #57 | Duplicate of `#46` | **Closed** | Duplicate of `#46` (`1.0.8`). |
| #58 | Inline code blocks break selectable text | **Closed** | Fixed in `1.0.x`. |
| #62 | `onSelectionChanged` nullable, `!` without null check | **Closed** (30 Nov 2026) | Fixed in `1.0.x`. |
| #71 | Already fixed in `0.6.21+1` / `1.0.10` | **Closed** | Fixed in `0.6.21+1` / `1.0.10`. |
| #72 | Assertion for footnotes with latest `markdown` | **Closed** (30 Nov 2026) | Fixed and runtime-verified in `1.0.x`. |
| #73 | Duplicate of `#48` | **Closed** | Duplicate of `#48`. |
| #81 | `MarkdownBody.shrinkWrap` with single child | **Closed** | Fixed in `1.0.x`. |
| #95 | Already fixed in `1.0.8` | **Closed** | Fixed in `1.0.8`. |
| #99 | `MarkdownBody` ignores `textAligment` | **Closed** | Property is on `MarkdownStyleSheet` (`textAlign`, `h1Align`…`h6Align`, `tableHeadAlign`), consumed in `builder.dart`. |

### 3.3 Close as won't-fix — with our own reasoning

We agree with these calls. The reason written on each issue must be **ours**, phrased as a design
decision of this package — not a reference to anyone else's triage.

Won't fix, design:

| # | Issue | Reason to write |
| --- | --- | --- |
| #29 | SVGs not rendered | SVG support means an SVG dependency this package has never carried. `imageBuilder` is the extension point. |
| #66 | Custom builder for `'a'` breaks inline layout | `MarkdownElementBuilder` on `'a'` replaces the element. Return `Text.rich(WidgetSpan(...))` to keep the widget inside the paragraph. |
| #68 | Change default `MarkdownStyleSheet` down the tree | `MarkdownStyleSheet` is passed per widget on purpose. An inherited lookup would make it ambiguous which sheet applies. |
| #78 | Give access to children | Would freeze the internal widget tree as public API. `MarkdownBuilder` is the extension point. |
| #88 | Limit/restrict markdown functionality | The grammar is `package:markdown`'s. Restricting it would mean owning a wrapper layer. |
| #98 | Let `MarkdownWidget` implement `Text` | A widget masquerading as a `Text` span breaks the `RichText` contract it relies on. |

Won't fix, spec or framework behaviour:

| # | Issue | Reason to write |
| --- | --- | --- |
| #51 | Image at end always on new line | By default an image is laid out as its own piece after the text. An `img` builder that returns `Text.rich(WidgetSpan(...))` keeps it in the line; the README shows how. |
| #85 | `maxScrollExtent` is not a fixed value | Not a defect — it is undefined until layout has run. |
| #86 | Rich text breaks mid-sentence; unicode not shown | Line breaking is `Text` + `TextDirection`. The unicode half is font selection. |
| #20 | Inline syntax for underlined text | Already supported — `MarkdownElementBuilder` is the extension point. Point at the README pattern. |
| #80 | Inline syntax for coloured text | Same as #20. |
| #91 | Custom widget for h1, h2 etc. | Already supported — register a builder for `'h1'`..`'h6'`. |

Unreproducible, close as stale with an invitation to reopen:

| # | Issue | Reason to write |
| --- | --- | --- |
| #36 | Can not jump to selection | Ambiguous with no reproduction. Close as stale; reopen with a sample. |

Corrected 27 Dec 2026. These eleven were listed above with reasons that did not hold up when tested on
`2.0.0`. Do not reuse the old reasons in a closing comment:

| # | Issue | What we measured | Action |
| --- | --- | --- | --- |
| #30, #44 | Table scrollbar drawn too high | Reproduced. Flutter's scrollbar adds the bottom `MediaQuery` padding, so with a 34px inset the bar sits 34px too high, wherever the table is on screen. It can be fixed in this package. | Fixed in PR `#221`. Close once `2.0.1` is live. |
| #69 | `'@'` link label assumed `:mailto` | Not a CommonMark rule. `package:markdown` turns the `@` text inside the link label into an email link, still in 7.4.0. GitHub opens the web link. | Keep open; fix here and report upstream. |
| #83 | Code lines in header not rendered properly | Reproduced: inline code is 11.9px in a 24px heading. | Keep open; scale code to the parent size. |
| #41 | Use `Link` to render links | A custom `a` builder that returns `Text.rich(WidgetSpan(...))` stays inside the paragraph, so inline layout does not rule this out. `Link` itself has not been tested in a browser. | Keep open; design a link hook with #60 and #118. |
| #118 | Add `onLongPressURL` | `contextMenuBuilder` is not the hook for this. It covers selected text and does not report a link. | Keep open; design with #41. |
| #87 | Parse markdown inside custom `blockSyntax` | Already works: bold and link text inside a custom block are parsed when the syntax returns `UnparsedContent` in a paragraph and its builder's `isBlockElement` returns true. | Closed as already possible. |
| #107 | Remove padding under headings | The gap is `blockSpacing` (8px by default, none at 0), not `h1Padding`. | Closed as already possible; per-element spacing is #125. |
| #101 | Text as root element | The input is valid, and GitHub shows the text. We drop it because the package does not render HTML blocks. | Closed as won't fix for now, with that reason. |
| #74 | Wrap only the end of long text after inline code | Not a line-breaking limit. A custom builder that returns an ordinary widget splits the paragraph; one that returns `Text.rich(WidgetSpan(...))` has stayed in it since `1.1.0`. | Closed as already possible. |
| #102 | `TextWidthBasis` support | Already works through `DefaultTextStyle.merge`: a paragraph is 342px wide with `longestLine` and 400px without. The README shows how. | Closed as already possible. |

Documentation, close after the docs exist (do not close blind):

| # | Issue | Action first |
| --- | --- | --- |
| #89 | Example of use in `showDialog` | Two-line README example, then close. |
| #111 | Document URL parameters in links | README line, then close. |
| #120 | Better documentation on images | Fold into one docs pass, then close. |
| #77 | Restructure examples to avoid value types | Won't fix — rewriting examples for style is churn with no user benefit. |

---

## 4. Keep open — items we do not agree should close

Give each open item a label (`a11y`, `feature`) so they stop looking abandoned.
The reasoning must be ours.

| # | Issue | Why it stays open | Suggested next step |
| --- | --- | --- | --- |
| #56 | Screenreader: ignore bullet points and icons | Real accessibility request. The ask is an **opt-out** (`excludeFromSemantics` / custom `semanticsLabel` on the marker), not unconditional suppression. The counter-argument ("markers are real text nodes") answers a different question. | Label `a11y`. Design a documented opt-out. |
| #75 | Markdown not properly rendered in Safari | Closed 27 Dec 2026. The cause was a regex lookbehind in `markdown` 7.0.0, fixed in 7.0.1. We checked that in the source, not in Safari. | None. Reopen if someone reports it on a current version. |
| #110 | Checkboxes aren't checkable | The premise (the source string is immutable) is right and the conclusion does not follow. The renderer need not hold state — an `onTapTaskList`-style callback with consumer-supplied state is a normal pattern. | Label `feature`. Decide yes/no as a feature, not as "not a bug". |
| #65 | Support RTL | "Works via ambient `Directionality`" and "we chose not to do dedicated RTL" are different answers, and the first may not match the reporter's experience. `1.2.0` (PR `#215`, adopting `#148`) added optional `paragraphDirectionBuilder` for per-paragraph RTL/LTR control; automatic detection without a callback remains unaddressed. | `paragraphDirectionBuilder` was shared in `#65` on 27 Dec 2026. Wait for replies on whether automatic bidi detection is still wanted (`feature` label if kept open). Do not close with someone else's wording. |

---

## 5. Adoption map — what a community fork has already done, per ticket

A community fork of this package (`zuraffa_markdown` on pub.dev) shipped work and published a triage
of our backlog. Reviewed **10 Dec 2026** (through `master` `4bfd78a`; pub.dev still at `7.6.2`) against
its code, not its README. This section exists so nobody re-derives work that is already done: it says,
ticket by ticket, whether there is something to take.

Position: **thank, do not compete, adopt selectively.**

### 5.1 Its complete code inventory

Beyond package renaming and `dart format` reflow (its initial diff is 67 files, ~90% reflow), its
merged PRs on `master` through `4bfd78a` are:

| Its PR | Commit | What |
| --- | --- | --- |
| #1 | `c84ef6a` | `material_ui` / `cupertino_ui` support, package rename to 7.6.1 |
| #2 | `dc31ee9` | `fix: SDK MaterialApp apps keep their own theme` (7.6.2 — fixes a bug its own #1 introduced) |
| #91 | `2f2555d` | `fix: correct invalid-scheme image test condition and skip leaky test on Linux` |
| #90 | `46eea9a` | `doc/issue-triage.md` updated (docs only; no code) |
| #93 | `4bfd78a` | `.zread/wiki/` generated wiki pages (docs only; no code) |
| #94 | `931b9a2` | Regenerated 3 golden PNGs (`code.png`, `formatting.png`, `tables.png`) for Flutter 3.50.0 (binary PNGs) |
| #95 | `1478c74` | Base-green repair (`f017fd5` example AGP/Gradle/Kotlin + `pubspec.yaml` sort; `cd81110` in `lib/src/widget.dart` + `test/context_menu_builder_test.dart` + `test/image_test.dart`; `beeb256` / `923561c` in `test/image_test.dart`) |

Everything else is docs (its triage index, README, CHANGELOG). Its 40 "planned" tickets have **no
code, no branches and no PRs** — only restated symptoms. Branches it has named `feature/*` are **our own history** carried over by the fork (they exist on this repo's remote too); they are not its work.

Notes on PR #95 (`10 Dec 2026` audit):
- **`cd81110` (`lib/src/widget.dart`):** adds `context.findAncestorWidgetOfExactType<sdk_material.Theme>() != null` to pick `AdaptiveTextSelectionToolbar`. This has a nested-theme bug (it matches an outer SDK `Theme` past a closer `material_ui.Theme`) already avoided by our PR `#153` (`usesMaterialUiLocalizations` + nearest-ancestor lookup). Added as a required test case in `#210`; nothing to adopt.
- **`923561c` (`test/image_test.dart`):** silences `LeakTesting.settings.withIgnored` file-wide for `ImageStreamCompleterHandle` and `Image` instead of fixing the leak. Our `#203` fix in PR `#208` (`1.1.1`) unmounts the widget tree and clears `imageCache` + `clearLiveImages()` cleanly without suppressing leak tracking — **do not adopt `923561c`**.

### 5.2 Already landed — `#190` (`PR #198`)

**[Completed in `1.1.0`]** [#190](https://github.com/foresightmobile/flutter_markdown_plus/issues/190)
(`test/image_test.dart` invalid-scheme condition and Linux leak) landed in `PR #198` and is closed.
Follow-up leak-tracker hardening (`#203`) landed in PR `#208` (`1.1.1`).

### 5.3 Studied for `2.0.0` — do not merge

**Ticket #144 / PRs #150 and #153 (`material_ui`), tracked in `#210` and landed in PR `#219` (`2.0.0`).** Its #1 and #2 are the same problem space, and its #95 (`cd81110`) touches `AdaptiveTextSelectionToolbar` in `lib/src/widget.dart`.

| Take as an idea | Where | Note |
| --- | --- | --- |
| Discriminating theme families by **ancestor widget** rather than `Theme.of` (whose fallback always returns something, so it cannot tell you which family is present) | its `lib/src/_functions_io.dart` / `_functions_web.dart` | Re-implemented cleanly in `#153` via `usesMaterialUiLocalizations` + nearest-ancestor lookup. |
| A style-sheet factory family where two theme sources feed one shared mapping | its `lib/src/style_sheet.dart` | Additive, cannot break callers. `#150` uses `_fromMaterialValues` / `_fromCupertinoValues`. |
| The *shape* of its theme-family test | its `test/theme_family_test.dart` (55 lines) | Covered and expanded in `#153` + `#210` test matrix. |

Its #2 is a useful **negative** example: its own `material_ui` change silently dropped the SDK theme
under an SDK `MaterialApp`, and it needed a second release to fix. Likewise, its #95 (`cd81110`)
`findAncestorWidgetOfExactType<sdk_material.Theme>() != null` check has a nested-theme bug already
avoided by our PR `#153` — added as a required nested-theme test case in `#210`.

### 5.4 Tickets where there is nothing to take

Checked, so nobody looks twice:

| Our ticket | Its disposition | Anything to take? |
| --- | --- | --- |
| #46, #48, #58, #62, #72, #81, #99 | "fixed" | No — those fixes were **ours**, already in our code before it forked. All closed in §3.2. |
| #82 | "fixed" | No — it is **not** fixed in `zuraffa_markdown` (`4bfd78a` still has `github.com/flutter/` links). Fixed in our PR `#208` (`1.1.1`). |
| #61 | "fixed" | No — it changed nothing on the blamed code path. |
| #60, #121 | "fixed" | No — `#121` was still hardcoded to `Colors.blue` in `4bfd78a`. Fixed in our `1.2.0` release (PR `#214` + PR `#217`). |
| #146 | "planned" | No — the "~45-line fix" it cites is **ours**; landed in PR `#209` (`1.2.0`). |
| #63, #64, #152 | "planned" (two of them P0) | No — we already fixed and closed all three. |
| The other 40 "planned" | planned | No code exists. |
| The 35 "declined" | declined | Nothing to take; see §3.3 and §4 for our own calls. |

### 5.5 Do not take

- **Its dependency set and SDK floor in a `1.x` release** — `material_ui` / `cupertino_ui` need
  `flutter >=3.47.0` and `sdk ^3.13.0`, which would drop consumers on older Flutter versions and break
  the Compatibility Floor rule in §8. We made both changes in `2.0.0` instead, for the reasons in §6.
- **Its version numbering** (1.0.12 → 7.6.2) — fleet alignment with its other packages, not our history.
- **Its goldens** — regenerate under our own toolchain; our suite is platform-specific and pinned to
  the local Flutter.
- **Its README claims.** It states "The public API is unchanged: every class, constructor, named
  parameter and default value keeps its name, type and meaning." That is **false** for two factories,
  whose parameter type changed. Verify any such claim against code before repeating it.

### 5.6 Standing rules

- **Do not merge from its history.** It reformats every file to a different page width, so any
  cherry-pick produces enormous misleading diffs. Re-derive as small targeted patches against our tree.
- **Do not mirror its comment pattern** onto our tracker or theirs. Answer our issues in our own
  words. Visible activity and clear dispositions are the response.
- **Credit where we adopt.** If we take §5.2, say so in the commit message. That is normal open-source
  hygiene and costs nothing.

---

## 6. The `material_ui` migration — the real long-lead item

This is not about the fork. It is about the SDK.

`package:flutter/material.dart` is **deprecated** after `v3.47.0-0.0.pre`, with the message pointing
at `package:material_ui/material_ui.dart`. `cupertino.dart` is the same for `package:cupertino_ui`.
Verified in Flutter 3.50.1 at `packages/flutter/lib/material.dart:17-21`.

All five of our `lib/src/*.dart` files imported `package:flutter/material.dart` in `1.2.0`. The migration
was tracked in `#210` (closed) and **shipped in `2.0.0`** through PR `#219`, following the approved
**dual-support additive architecture**:

1. **Dependency shape.** Add `material_ui` and `cupertino_ui` as direct dependencies in `2.0.0`.
   Dart/pub does not support conditional package imports on third-party packages, and a companion-package
   split would break `fromTheme(ThemeData)` and zero-config theming for existing users.
2. **Floor.** Raise the Compatibility Floor to `flutter: ">=3.47.0"` and `sdk: ^3.13.0` (updating
   `example/pubspec.yaml` and CI floor checks to match), and ship as **`2.0.0`** while keeping
   `1.2.x` on `>=3.35.0` for older Flutter SDKs.
3. **API.** Keep `MarkdownStyleSheet.fromTheme(ThemeData)`, `largeFromTheme`, and
   `fromCupertinoTheme` intact so legacy `package:flutter/material.dart` apps keep working identically.
   Add `fromMaterialUiTheme`, `largeFromMaterialUiTheme`, and `fromCupertinoUiTheme` (building on
   PRs `#150` and `#153`, superseding closed PR `#145`) with nearest-ancestor theme and localizations
   lookup.
4. **Deprecation path.** Keep internal legacy SDK imports suppressed behind scoped ignores in `2.0.0`
   so `material_ui` consumers see zero warnings, and defer removing legacy `flutter/material.dart`
   support to `3.0.0`.

**Testing & companion packages (`#210`):** the widget tests in PR `#219` cover light + dark themes in both
`MaterialApp` families, `IntrinsicColumnWidth` and `Markdown` `ListView` scrollbars, `sup` with
`mui.SelectableText`, `SelectionArea` under `mui.MaterialApp`, desktop/iOS/Android context menus,
and **nested mixed themes** (`material_ui.Theme` inside an SDK `MaterialApp` and vice versa).
The `flutter_markdown_plus` constraint on `flutter_markdown_plus_latex` was widened to
`>=1.1.0 <3.0.0` in LaTeX `1.2.1`.

---

## 7. Verification bar

Anything closing an issue as fixed needs one of:

- a regression test that fails before the change and passes after (sabotage the fix and watch it go
  red — a guard that has never failed proves nothing), or
- for a docs-only change, a check that the old broken thing is gone.

Anything closing as won't-fix needs the reason written on the issue in our own words.

Do not close an issue on the strength of someone else's claim. Verify against our code first.

---

## 8. Do not do

- Do not raise the Compatibility Floor in a `1.x` patch or minor release.
- Do not reopen `#145` (superseded by `#210`), and do not merge `#150` or `#153`: both landed through PR `#219`.
- Do not `git add -A`. Stage explicit paths; keep local-only files out of tracked commits.
- Do not comment on external repos to argue about dispositions. Keep the response on our tracker.
- Do not adopt a change because it exists elsewhere. Adopt it because it is tested here.
