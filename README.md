# Flutter Markdown Plus
[![pub package](https://img.shields.io/pub/v/flutter_markdown_plus.svg)](https://pub.dartlang.org/packages/flutter_markdown_plus)

## About This Package

`flutter_markdown_plus` is the continuation of the original [`flutter_markdown`](https://pub.dev/packages/flutter_markdown) package that was developed and maintained by Google. As the original package has been discontinued, Foresight Mobile has taken over maintenance of this project to ensure continued support and development for the Flutter community.

The package is **actively maintained**: bug reports are triaged against the current release, community pull requests are reviewed and merged with credit, and fixes and additive features ship regularly as patch releases. See the [changelog](https://pub.dev/packages/flutter_markdown_plus/changelog) and [GitHub releases](https://github.com/foresightmobile/flutter_markdown_plus/releases) for the full history, and [`CONTRIBUTING.md`](CONTRIBUTING.md) if you'd like to help.

### Recent highlights

- **`package:material_ui` & `package:cupertino_ui` support (2.0.0)** — themed Markdown in apps built on `material_ui` and `cupertino_ui`, in light and dark mode, with no compatibility bridge (`#210`, `#144`).
- **Flutter `>=3.47.0` / Dart `^3.13.0` compatibility floor (2.0.0)** — older Flutter SDKs continue resolving `1.2.x` (`>=3.35.0`) or `1.0.12`.
- **`forceStrutHeight` & inline widget sizing (1.1.0)** — paragraphs containing inline `WidgetSpan`s now let their lines expand instead of clipping, and `forceStrutHeight: false` lets text-only blocks grow naturally with custom fonts and hard line breaks (`#152`).
- **GitHub alert syntax crash fix (1.1.0)** — `> [!NOTE]` and other alert kinds under `ExtensionSet.gitHubWeb` no longer crash `MarkdownBuilder`, and custom block builders for `div` are supported (`#59`).
- **`contextMenuBuilder`** — customise or suppress the text-selection toolbar shown when `selectable` is enabled (1.0.10).
- **`noScroll`** — render `Markdown` in a non-scrolling `Column` for embedding inside an existing scroll view (1.0.8).
- **Theme-aware blockquotes** — default blockquote styling now adapts to light and dark themes (1.0.8).
- **Correct inline formatting in blockquotes**, consistent line height across mixed font weights, and custom `builders`/`paddingBuilders` support for the `hr` tag (1.0.8).
- **Integration test suite** running on a real device or emulator, plus a GitHub Actions job on an Android emulator (1.0.8).

For historical context, see the [original flutter_markdown package](https://pub.dev/packages/flutter_markdown).

**LaTeX Support:** For LaTeX rendering support, check out the [`flutter_markdown_plus_latex`](https://pub.dev/packages/flutter_markdown_plus_latex) package.

## Features

- **GitHub Flavored Markdown** by default — headings, bold/italic, strikethrough, blockquotes, lists, and horizontal rules.
- **Tables** with customisable borders, cell alignment, and per-column widths.
- **Task lists** rendered as checkboxes.
- **Fenced and inline code** with independent per-block horizontal scrolling and selection highlighting.
- **Links** with a tap callback, and **images** from the network, local files, or bundled assets.
- **Footnotes** and **emoji** (Unicode or `:shortcode:` syntax).
- **Text selection** with `onSelectionChanged`, a tap handler, and a customisable selection toolbar via `contextMenuBuilder`.
- **Two layout widgets** (plus the abstract `MarkdownWidget` base class): scrollable `Markdown` and inline `MarkdownBody`.
- **Deep styling** through `MarkdownStyleSheet`, plus **custom element and padding builders** for full control over rendering.
- **`noScroll`** mode to embed rendered Markdown inside an existing scroll view.
- Runs on **Android, iOS, web, macOS, Windows, and Linux**.

## Screenshots

| Rich text & formatting | Tables & task lists | Code blocks |
| :---: | :---: | :---: |
| ![Rich text and formatting](screenshots/formatting.png) | ![Tables and task lists](screenshots/tables.png) | ![Code blocks](screenshots/code.png) |

## Installation

Add the package to your project:

```bash
flutter pub add flutter_markdown_plus
```

Then import it where you need it:

```dart
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
```

A markdown renderer for Flutter. It supports the
[original format](https://daringfireball.net/projects/markdown/), but no inline
HTML.

## Overview

The [`flutter_markdown_plus`](https://pub.dev/packages/flutter_markdown_plus) package
renders Markdown, a lightweight markup language, into a Flutter widget
containing a rich text representation.

`flutter_markdown_plus` is built on top of the Dart
[`markdown`](https://pub.dev/packages/markdown) package, which parses
the Markdown into an abstract syntax tree (AST). The nodes of the AST are an
HTML representation of the Markdown data.

## Flutter Isn't an HTML Renderer

While this approach to creating a rich text representation of Markdown source
text in Flutter works well, Flutter isn't an HTML renderer like a web browser.
Markdown was developed by John Gruber in 2004 to allow users to turn readable,
plain text content into rich text HTML. This close association with HTML allows
for the injection of HTML into the Markdown source data. Markdown parsers
generally ignore hand-tuned HTML and pass it through to be included in the
generated HTML. This *trick* has allowed users to perform some customization
or tweaking of the HTML output. A common HTML tweak is to insert HTML line-break
elements **\<br />** in Markdown source to force additional line breaks not
supported by the Markdown syntax. This HTML *trick* doesn't apply to Flutter. The
`flutter_markdown_plus` package doesn't support inline HTML.

## Markdown Specifications and `flutter_markdown_plus` Compliance

There are three seminal documents regarding Markdown syntax; the
[original Markdown syntax documentation](https://daringfireball.net/projects/markdown/syntax) 
specified by John Gruber, the
[CommonMark specification](https://spec.commonmark.org/0.29/), and the
[GitHub Flavored Markdown specification](https://github.github.com/gfm/).

The CommonMark specification brings order to and clarifies the Markdown syntax
cases left ambiguous or unclear in the Gruber document. GitHub Flavored
Markdown (GFM) is a strict superset of CommonMark used by GitHub.

The `markdown` package, and in extension, the `flutter_markdown_plus` package, supports
four levels of Markdown syntax; basic, CommonMark, GitHub Flavored, and GitHub
Web. Basic, CommonMark, and GitHub Flavored adhere to the three Markdown
documents, respectively. GitHub Web adds header ID and emoji support. The
`flutter_markdown_plus` package defaults to GitHub Flavored Markdown.

## Getting Started

Using the Markdown widget is simple, just pass in the source markdown as a
string:

<?code-excerpt "example/lib/readme_excerpts.dart (CreateMarkdown)"?>
```dart
const Markdown(data: markdownSource);
```

If you do not want the padding or scrolling behavior, use the MarkdownBody
instead:

<?code-excerpt "example/lib/readme_excerpts.dart (CreateMarkdownBody)"?>
```dart
const MarkdownBody(data: markdownSource);
```

By default, `Markdown` and `MarkdownBody` use the formatting from the current
Material theme, or you can pass a `MarkdownStyleSheet` via `styleSheet` to
define your own styling (set `styleSheetTheme` to
`MarkdownStyleSheetBaseTheme.cupertino` for Cupertino styling, or `.platform`
to get Cupertino on Apple platforms and Material elsewhere). Both widgets extend
the abstract `MarkdownWidget` base class.

### Choosing a widget

| Widget | Use it when |
| --- | --- |
| `Markdown` | You want a standalone, scrollable view of the content (or set `noScroll: true` to lay out as a `Column`). |
| `MarkdownBody` | You want to embed rendered Markdown inside your own layout; it sizes itself to its content. |
| `MarkdownWidget` | You want to subclass the abstract base widget to build a custom Markdown container. |

To render inside an existing scroll view (for example a `CustomScrollView` or a
`Column` in a `SingleChildScrollView`), use `Markdown` with `noScroll: true` so it
lays out as a non-scrolling `Column` instead of managing its own scrolling.

## Handling Links

Markdown links are not followed automatically — you decide what a tap does.
Provide an `onTapLink` callback and open the URL yourself, for example with the
[`url_launcher`](https://pub.dev/packages/url_launcher) package:

```dart
Markdown(
  data: '[Flutter](https://flutter.dev)',
  onTapLink: (String text, String? href, String title) {
    if (href != null) {
      launchUrl(Uri.parse(href));
    }
  },
);
```

## Styling

Pass a `MarkdownStyleSheet` to restyle any element. The easiest approach is to
start from the current theme and override only what you need with `copyWith`:

```dart
MarkdownBody(
  data: markdownSource,
  styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
    h1: Theme.of(context).textTheme.headlineMedium,
    code: const TextStyle(
      fontFamily: 'monospace',
      backgroundColor: Color(0x11000000),
    ),
    blockquotePadding: const EdgeInsets.all(12),
  ),
);
```

### Spacing between blocks

`blockSpacing` sets the gap between blocks, including the gap under a heading
and between list items. It defaults to 8. To control the spacing yourself, set it
to 0 and add padding where you want it with `h1Padding`, `pPadding` and the other
padding properties:

```dart
MarkdownBody(
  data: markdownSource,
  styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
    blockSpacing: 0,
    pPadding: const EdgeInsets.only(bottom: 12),
  ),
);
```

### Text width

Text takes its `textWidthBasis` from the surrounding `DefaultTextStyle`. To make
wrapped text only as wide as its longest line, as in a chat bubble:

```dart
DefaultTextStyle.merge(
  textWidthBasis: TextWidthBasis.longestLine,
  child: MarkdownBody(data: markdownSource),
);
```

## Using with `package:material_ui` and `package:cupertino_ui`

The package works in apps built on
[`package:material_ui`](https://pub.dev/packages/material_ui) and
[`package:cupertino_ui`](https://pub.dev/packages/cupertino_ui), as well as in
apps that still use `package:flutter/material.dart` and
`package:flutter/cupertino.dart`. You don't need `MaterialUiCompatibilityBridge`.

The default style sheet (when you don't pass `styleSheet`) picks up the app
theme automatically, in light and dark mode. It reads the nearest `Theme` (or
`CupertinoTheme`), whichever library that theme comes from.

To start from a `material_ui` or `cupertino_ui` theme and override styles, use
the corresponding factory:

```dart
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:material_ui/material_ui.dart';

MarkdownBody(
  data: markdownSource,
  styleSheet: MarkdownStyleSheet.fromMaterialUiTheme(Theme.of(context)).copyWith(
    blockquotePadding: const EdgeInsets.all(12),
  ),
);
```

| `flutter/material.dart` / `flutter/cupertino.dart` | `material_ui` / `cupertino_ui` |
| --- | --- |
| `MarkdownStyleSheet.fromTheme` | `MarkdownStyleSheet.fromMaterialUiTheme` |
| `MarkdownStyleSheet.largeFromTheme` | `MarkdownStyleSheet.largeFromMaterialUiTheme` |
| `MarkdownStyleSheet.fromCupertinoTheme` | `MarkdownStyleSheet.fromCupertinoUiTheme` |

The widgets the package builds itself follow the same theme. Under a
`material_ui` theme, selectable text and its selection handles come from
`material_ui`, as do the scrollbars on code blocks and wide tables.

The default selection toolbar opens in the app's overlay, so it follows the
app's own theme and also needs that library's localizations. A `material_ui`
`MaterialApp` gets the `material_ui` toolbar, even if it lists the
`flutter_localizations` delegates too. A `material_ui` `Theme` nested in an app
that only has the `flutter/material.dart` localizations gets the
`flutter/material.dart` toolbar.

`flutter_markdown_plus` 2.0.0 requires Flutter 3.47.0 / Dart 3.13.0 or later.
Projects on older Flutter versions keep resolving `1.2.x` (`>=3.35.0`).

## Custom Rendering

For full control over how a specific tag renders, supply a
`MarkdownElementBuilder` through the `builders` map, and fine-tune spacing with
`paddingBuilders`. This lets you swap in your own widgets for elements such as
`code`, `a`, or custom tags. See the [`example/`](example/) app for working
custom-builder demos.

Returning a widget from `visitElementAfterWithContext` replaces the element's
default rendering. To keep it and only wrap it, override `wrapBlockWidget`
instead; it receives the fully built block. For example, to register heading
contexts by slug so `#fragment` links can scroll to them (safely handling
duplicate headings and rebuilds):

```dart
class HeadingAnchorBuilder extends MarkdownElementBuilder {
  final List<_HeadingAnchorState> _anchors = <_HeadingAnchorState>[];

  static String slugify(String text) =>
      text.trim().toLowerCase().replaceAll(' ', '-');

  BuildContext? contextFor(String? href) {
    if (href == null || !href.startsWith('#')) return null;
    final String slug;
    try {
      slug = Uri.decodeComponent(href.substring(1));
    } on ArgumentError {
      return null;
    }
    for (final _HeadingAnchorState anchor in _anchors) {
      if (anchor.widget.slug == slug && anchor.mounted) return anchor.context;
    }
    return null;
  }

  @override
  Widget wrapBlockWidget(BuildContext context, md.Element element, Widget child) {
    return _HeadingAnchor(
      registry: this,
      slug: slugify(element.textContent),
      child: child,
    );
  }
}

class _HeadingAnchor extends StatefulWidget {
  const _HeadingAnchor({
    required this.registry,
    required this.slug,
    required this.child,
  });

  final HeadingAnchorBuilder registry;
  final String slug;
  final Widget child;

  @override
  State<_HeadingAnchor> createState() => _HeadingAnchorState();
}

class _HeadingAnchorState extends State<_HeadingAnchor> {
  @override
  void initState() {
    super.initState();
    widget.registry._anchors.add(this);
  }

  @override
  void dispose() {
    widget.registry._anchors.remove(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
```

Then resolve the fragment in `onTapLink` and call `Scrollable.ensureVisible` on
`anchors.contextFor(href)`. All target headings must be laid out for this, so
use `MarkdownBody` (or `Markdown(noScroll: true)`) inside a
`SingleChildScrollView`; the anchor link demo in [`example/`](example/) shows
the complete version.

## Selection

By default, Markdown is not selectable. A caller may use the following ways to
customize the selection behavior of Markdown:

* Set `selectable` to true, and use `onTapText` and `onSelectionChanged` to
  handle tapping and selecting events.
* Set `selectable` to false, and wrap Markdown with [`SelectionArea`](https://api.flutter.dev/flutter/material/SelectionArea-class.html) or [`SelectionRegion`](https://api.flutter.dev/flutter/widgets/SelectableRegion-class.html).

**Known limitation:** Flutter's `SelectionArea` orders the pieces of a line from
left to right, even in a right-to-left layout. When you copy right-to-left
content, anything laid out as several pieces on one line comes out in the wrong
order:

* Tables: the cells in each row are reversed.
* Lists: the bullet or number comes after the item text.
* Paragraphs split by an inline image: the text after the image comes first.

Right-to-left paragraphs without inline images copy in the correct order.

## Per-Paragraph Direction

`paragraphDirectionBuilder` optionally chooses a direction from each assembled
prose paragraph's spans. It works with `Markdown` and `MarkdownBody`, including
selectable text, tight/loose lists, and blockquotes. Supply your application's
language-direction policy; the package does not guess a language or add a BiDi
algorithm:

```dart
TextDirection? _paragraphDirection(InlineSpan span) =>
    directionForVisibleText(span.toPlainText(includeSemanticsLabels: false));

MarkdownBody(
  data: markdown,
  fitContent: false, // Allow start alignment across the available width.
  paragraphDirectionBuilder: _paragraphDirection,
)
```

Pass a stable callback (such as a top-level/static function or a stored field):
`didUpdateWidget` compares `paragraphDirectionBuilder` by identity, so passing
a new inline closure in `build()` re-parses the Markdown and clears any active
text selection on every rebuild.

Here `directionForVisibleText` is an application-supplied function returning
`TextDirection?`. Return `null` to inherit the surrounding direction. Omitting
the callback preserves existing behavior. The renderer keeps the assembled
spans, formatting, and link recognizers unchanged. Non-text widgets (such as
images) are excluded from the callback's text; inline `WidgetSpan`s appear as
U+FFFC (`\uFFFC`), and text segments around them share one paragraph direction.
Headings, fenced code, tables, and list markers are not changed by this option.
See [Selection](#selection) for a limitation when copying right-to-left content.

## Emoji Support

Emoji glyphs can be included in the formatted text displayed by the Markdown
widget by either inserting the emoji glyph directly or using the inline emoji
tag syntax in the source Markdown document.

Markdown documents using UTF-8 encoding can insert emojis, symbols, and other
Unicode characters directly in the source document. Emoji glyphs inserted
directly in the Markdown source data are treated as text and preserved in the
formatted output of the Markdown widget. For example, in the following Markdown
widget constructor, a text string with a smiley face emoji is passed in as the
source Markdown data.

<?code-excerpt "example/lib/readme_excerpts.dart (CreateMarkdownWithEmoji)"?>
```dart
Markdown(
  controller: controller,
  selectable: true,
  data: 'Insert emoji here😀 ',
);
```

The resulting Markdown widget will contain a single line of text with the
emoji preserved in the formatted text output.

The second method for including emoji glyphs is to provide the Markdown
widget with a syntax extension for inline emoji tags. The Markdown
package includes a syntax extension for emojis, EmojiSyntax. The default
extension set used by the Markdown widget is the GitHub flavored extension
set. This pre-defined extension set approximates the GitHub supported
Markdown tags, providing syntax handlers for fenced code blocks, tables,
auto-links, and strike-through. To include the inline emoji tag syntax
while maintaining the default GitHub flavored Markdown behavior, define
an extension set that combines EmojiSyntax with ExtensionSet.gitHubFlavored.

<?code-excerpt "example/lib/readme_excerpts.dart (CreateMarkdownWithEmojiExtension)"?>
```dart
import 'package:markdown/markdown.dart' as md;
// ···
  Markdown(
    controller: controller,
    selectable: true,
    data: 'Insert emoji :smiley: here',
    extensionSet: md.ExtensionSet(
      md.ExtensionSet.gitHubFlavored.blockSyntaxes,
      <md.InlineSyntax>[
        md.EmojiSyntax(),
        ...md.ExtensionSet.gitHubFlavored.inlineSyntaxes
      ],
    ),
  );
```

## Image Support

The `Img` tag only supports the following image locations:

* From the network: Use a URL prefixed by either `http://` or `https://`.

* From local files on the device: Use an absolute path to the file, for example by
  concatenating the file name with the path returned by a known storage location,
  such as those provided by the [`path_provider`](https://pub.dartlang.org/packages/path_provider)
  plugin.

* From image locations referring to bundled assets: Use an asset name prefixed by `resource:`.
  like `resource:assets/image.png`.

### SVG and other custom images

The default image widgets don't render SVGs. Use `imageBuilder` to return your own
widget, for example with the [`flutter_svg`](https://pub.dev/packages/flutter_svg)
package:

```dart
MarkdownBody(
  data: markdownSource,
  imageBuilder: (Uri uri, String? title, String? alt) {
    if (uri.path.toLowerCase().endsWith('.svg')) {
      return SvgPicture.network(uri.toString(), semanticsLabel: alt);
    }
    return Image.network(uri.toString(), semanticLabel: alt);
  },
);
```

`imageBuilder` replaces the default loading for every image, so also handle local
files and `resource:` assets there if your Markdown uses them.

### Images inside a line of text

By default, an image is laid out as a separate piece, so the text around it can
drop to a new line. To make a small image flow with the text, register a
builder for `img` that returns a `WidgetSpan` inside `Text.rich`:

```dart
import 'package:markdown/markdown.dart' as md;

class InlineImageBuilder extends MarkdownElementBuilder {
  @override
  Widget? visitElementAfterWithContext(
    BuildContext context,
    md.Element element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) {
    return Text.rich(
      WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: Image.network(
          element.attributes['src']!,
          height: 20,
          semanticLabel: element.attributes['alt'],
        ),
      ),
    );
  }
}

MarkdownBody(
  data: markdownSource,
  builders: <String, MarkdownElementBuilder>{'img': InlineImageBuilder()},
);
```

An `img` builder replaces `imageBuilder` and the default image handling, so an
image inside a link no longer calls `onTapLink`.

## Verifying Markdown Behavior

Verifying Markdown behavior in other applications can often be useful to track
down or identify unexpected output from the `flutter_markdown_plus` package. Two
valuable resources are the
[Dart Markdown Live Editor](https://dart-lang.github.io/markdown/) and the
[Markdown Live Preview](https://markdownlivepreview.com/). These two resources
are dynamic, online Markdown viewers.

## Markdown Resources

Here are some additional Markdown syntax resources:

- [Markdown Guide](https://www.markdownguide.org/)
- [CommonMark Markdown Reference](https://commonmark.org/help/)
- [GitHub Guides - Mastering Markdown](https://guides.github.com/features/mastering-markdown/#GitHub-flavored-markdown)
  - [Download PDF cheatsheet version](https://guides.github.com/pdfs/markdown-cheatsheet-online.pdf)

## Maintainers

This package is proudly maintained by [Gareth Reese](https://github.com/gazreese) and [Marko Radisavljevic](https://github.com/Prototypev1) for [Foresight Mobile](https://foresightmobile.com/) ([GitHub](https://github.com/foresightmobile/))
