# flutter_markdown_plus

[![pub package](https://img.shields.io/pub/v/flutter_markdown_plus.svg)](https://pub.dev/packages/flutter_markdown_plus)
[![pub points](https://img.shields.io/pub/points/flutter_markdown_plus)](https://pub.dev/packages/flutter_markdown_plus/score)
[![CI](https://github.com/foresightmobile/flutter_markdown_plus/actions/workflows/flutter.yaml/badge.svg?branch=main)](https://github.com/foresightmobile/flutter_markdown_plus/actions/workflows/flutter.yaml)

Renders Markdown as Flutter widgets, with GitHub Flavored Markdown, theming and custom builders. It continues Google's discontinued [`flutter_markdown`](https://pub.dev/packages/flutter_markdown) and keeps the same widget names.

| Dark mode | Rich text and lists |
| :---: | :---: |
| ![Markdown in a dark theme with a link, a table, checkboxes and a code block](https://raw.githubusercontent.com/foresightmobile/flutter_markdown_plus/main/screenshots/dark_mode.png) | ![Bold, italic and struck-through text, a link, a blockquote and lists](https://raw.githubusercontent.com/foresightmobile/flutter_markdown_plus/main/screenshots/formatting.png) |
| **Tables and task lists** | **Code blocks** |
| ![A table with aligned columns above a task list](https://raw.githubusercontent.com/foresightmobile/flutter_markdown_plus/main/screenshots/tables.png) | ![Inline code and a fenced code block](https://raw.githubusercontent.com/foresightmobile/flutter_markdown_plus/main/screenshots/code.png) |

## Install

```bash
flutter pub add flutter_markdown_plus
```

## Quick start

```dart
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:material_ui/material_ui.dart'; // Or package:flutter/material.dart.

const String markdownSource = '''
# Hello

This is **Markdown** with a [link](https://flutter.dev).

- [x] Task lists
- [ ] Tables, code blocks and images
''';

void main() {
  runApp(
    MaterialApp(
      home: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: MarkdownBody(
              data: markdownSource,
              onTapLink: (String text, String? href, String title) {
                debugPrint('Tapped $href');
              },
            ),
          ),
        ),
      ),
    ),
  );
}
```

## Which version do I need?

| Your Flutter version | Use | Dart |
| --- | --- | --- |
| 3.47 or later | `^2.0.2` | `^3.13.0` |
| 3.35 to 3.46 | `^1.2.0` | `^3.9.0` |
| 3.27.1 to 3.34 | `^1.0.12` | `^3.4.0` |

`flutter pub add` picks the right one for your SDK.

## Migrating from `flutter_markdown`

1. Run `flutter pub remove flutter_markdown`, then `flutter pub add flutter_markdown_plus`.
2. Change the import to `package:flutter_markdown_plus/flutter_markdown_plus.dart`.

Most apps need no other changes. `sizedImageBuilder` isn't available here, a few builder callbacks behave differently, and some default styles have changed. The [migration guide](https://pub.dev/documentation/flutter_markdown_plus/latest/topics/Migration-topic.html) covers these, and the move from 1.x to 2.0.

## Features

- GitHub Flavored Markdown: tables, task lists, strikethrough, autolinks, footnotes and fenced code blocks
- Links with a tap callback
- Images from the network, assets, files and data URIs
- Light and dark mode styles from your app's theme
- Style sheets for text, spacing, tables, code blocks and blockquotes
- Text selection, with `SelectionArea` or per block
- Right-to-left text, with an optional direction for each paragraph
- Custom widgets for any element, custom syntax, and a hook for syntax highlighting
- Works with `material_ui`, `cupertino_ui`, `flutter/material.dart` and `flutter/cupertino.dart`
- Android, iOS, web, macOS, Windows and Linux

### Not supported

- HTML inside Markdown
- SVG images, unless you render them with [`imageBuilder`](https://pub.dev/documentation/flutter_markdown_plus/latest/topics/Images-topic.html)
- Opening links automatically: you decide what a tap does
- LaTeX, which the [`flutter_markdown_plus_latex`](https://pub.dev/packages/flutter_markdown_plus_latex) package adds

## `Markdown` or `MarkdownBody`?

| Widget | Use it for |
| --- | --- |
| `Markdown` | A scrolling page of Markdown. It builds long documents lazily. |
| `MarkdownBody` | Markdown inside your own layout or scroll view. It sizes itself to its content. |

`Markdown(noScroll: true)` is like `MarkdownBody` with padding.

## Common tasks

### Open links

Add [`url_launcher`](https://pub.dev/packages/url_launcher) and open the URL in `onTapLink`:

```dart
MarkdownBody(
  data: markdownSource,
  onTapLink: (String text, String? href, String title) {
    final Uri? uri = href == null ? null : Uri.tryParse(href);
    if (uri != null) {
      launchUrl(uri);
    }
  },
)
```

To scroll to a heading from a `#link`, see [Custom builders](https://pub.dev/documentation/flutter_markdown_plus/latest/topics/Builders-topic.html).

### Change the style

Set only what you want to change. The rest comes from your theme.

```dart
MarkdownBody(
  data: markdownSource,
  styleSheet: MarkdownStyleSheet(
    h1: const TextStyle(fontSize: 28, fontWeight: FontWeight.w600),
    blockSpacing: 12,
  ),
)
```

More in [Styling and themes](https://pub.dev/documentation/flutter_markdown_plus/latest/topics/Styling-topic.html).

### Start from a `material_ui` theme

```dart
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:material_ui/material_ui.dart';

Widget buildMarkdown(BuildContext context, String markdownSource) {
  return MarkdownBody(
    data: markdownSource,
    styleSheet: MarkdownStyleSheet.fromMaterialUiTheme(Theme.of(context)).copyWith(
      blockquotePadding: const EdgeInsets.all(12),
    ),
  );
}
```

With `flutter/material.dart`, use `MarkdownStyleSheet.fromTheme`. There are matching factories for Cupertino themes.

### Let people select and copy text

```dart
SelectionArea(
  child: SingleChildScrollView(
    child: MarkdownBody(data: markdownSource),
  ),
)
```

For the selection toolbar and right-to-left text, see [Selection and text direction](https://pub.dev/documentation/flutter_markdown_plus/latest/topics/Selection-topic.html).

### Add emoji shortcodes or your own syntax

```dart
import 'package:markdown/markdown.dart' as md;

Widget buildMarkdown() {
  return MarkdownBody(
    data: 'Hello :smiley:',
    inlineSyntaxes: <md.InlineSyntax>[md.EmojiSyntax()],
  );
}
```

`inlineSyntaxes` adds to the default syntax. A custom `extensionSet` replaces it, so tables and task lists stop working unless you include them. See [Custom builders and syntax](https://pub.dev/documentation/flutter_markdown_plus/latest/topics/Builders-topic.html).

## Guides

- [Migration guide](https://pub.dev/documentation/flutter_markdown_plus/latest/topics/Migration-topic.html)
- [Styling and themes](https://pub.dev/documentation/flutter_markdown_plus/latest/topics/Styling-topic.html)
- [Custom builders and syntax](https://pub.dev/documentation/flutter_markdown_plus/latest/topics/Builders-topic.html)
- [Images and assets](https://pub.dev/documentation/flutter_markdown_plus/latest/topics/Images-topic.html)
- [Selection and text direction](https://pub.dev/documentation/flutter_markdown_plus/latest/topics/Selection-topic.html)
- [Troubleshooting](https://pub.dev/documentation/flutter_markdown_plus/latest/topics/Troubleshooting-topic.html)

The [example app](https://github.com/foresightmobile/flutter_markdown_plus/tree/main/example) has a demo for most features.

## Help and contributing

Report bugs and request features in the [issue tracker](https://github.com/foresightmobile/flutter_markdown_plus/issues). Pull requests are welcome: see [CONTRIBUTING.md](https://github.com/foresightmobile/flutter_markdown_plus/blob/main/CONTRIBUTING.md). Every release is described in the [changelog](https://github.com/foresightmobile/flutter_markdown_plus/blob/main/CHANGELOG.md).

## Maintainers and credits

Maintained by [Foresight Mobile](https://foresightmobile.com/): [Gareth Reese](https://github.com/gazreese) and [Marko Radisavljevic](https://github.com/Prototypev1).

This package continues [`flutter_markdown`](https://pub.dev/packages/flutter_markdown), originally written by the Flutter team at Google. Thank you to everyone who has [contributed](https://github.com/foresightmobile/flutter_markdown_plus/graphs/contributors).
