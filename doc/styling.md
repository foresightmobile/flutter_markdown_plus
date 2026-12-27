# Styling and themes

Without a `styleSheet`, `Markdown` and `MarkdownBody` take their text styles and colours from the nearest theme, in light and dark mode. Pass a [`MarkdownStyleSheet`](https://pub.dev/documentation/flutter_markdown_plus/latest/flutter_markdown_plus/MarkdownStyleSheet-class.html) to change them.

The examples that call `fromTheme` are for apps that import `package:flutter/material.dart`. In an app built on `material_ui`, which `flutter create` now uses, call [`fromMaterialUiTheme`](https://pub.dev/documentation/flutter_markdown_plus/latest/flutter_markdown_plus/MarkdownStyleSheet/MarkdownStyleSheet.fromMaterialUiTheme.html) instead.

## Override some styles

The widget merges your style sheet with the default one, so you only need to set what you want to change:

```dart
MarkdownBody(
  data: markdownSource,
  styleSheet: MarkdownStyleSheet(
    h1: const TextStyle(fontSize: 28, fontWeight: FontWeight.w600),
    blockSpacing: 12,
  ),
)
```

When a value depends on the theme, start from `fromTheme` and use `copyWith`:

```dart
MarkdownBody(
  data: markdownSource,
  styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
    h1: Theme.of(context).textTheme.headlineMedium,
    blockquotePadding: const EdgeInsets.all(12),
  ),
)
```

`MarkdownStyleSheet.largeFromTheme` is the same with larger headings. `MarkdownStyleSheet.fromCupertinoTheme` starts from a Cupertino theme.

To pick the default styles without building a sheet, set `styleSheetTheme`. `MarkdownStyleSheetBaseTheme.cupertino` uses the Cupertino theme, and `.platform` uses Cupertino on iOS and macOS and Material elsewhere.

## Spacing between blocks

`blockSpacing` is the gap between blocks, including the gap under a heading and between list items. The default is 8. For different gaps around different elements, set it to 0 and use the padding properties:

```dart
MarkdownBody(
  data: markdownSource,
  styleSheet: MarkdownStyleSheet(
    blockSpacing: 0,
    h2Padding: const EdgeInsets.only(top: 16, bottom: 4),
    pPadding: const EdgeInsets.only(bottom: 12),
  ),
)
```

`h1Padding` to `h6Padding` and `pPadding` cover headings and paragraphs. For images and horizontal rules, use [`paddingBuilders`](https://pub.dev/documentation/flutter_markdown_plus/latest/flutter_markdown_plus/MarkdownWidget/paddingBuilders.html).

## Code blocks

`code` styles both inline code and fenced code blocks. `codeblockDecoration` and `codeblockPadding` style the box around a fenced block. The default box uses the theme's card colour, which can match the page background in Material 3. Set a colour to make the block stand out:

```dart
Widget buildMarkdown(BuildContext context, String markdownSource) {
  final ColorScheme colors = Theme.of(context).colorScheme;
  return MarkdownBody(
    data: markdownSource,
    styleSheet: MarkdownStyleSheet(
      code: TextStyle(backgroundColor: colors.surfaceContainerHigh),
      codeblockPadding: const EdgeInsets.all(12),
      codeblockDecoration: BoxDecoration(
        color: colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(6),
      ),
    ),
  );
}
```

To colour the code itself, see [syntax highlighting](https://pub.dev/documentation/flutter_markdown_plus/latest/topics/Builders-topic.html).

## Tables

Columns share the available width by default. For wide tables, size columns to their content and let the table scroll sideways:

```dart
MarkdownBody(
  data: markdownSource,
  styleSheet: MarkdownStyleSheet(
    tableColumnWidth: const IntrinsicColumnWidth(),
    tableBorder: TableBorder.all(color: Theme.of(context).dividerColor),
    tableCellsPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    tableHeadCellsDecoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
    ),
  ),
)
```

`FixedColumnWidth` also makes the table scroll. Set `tableScrollbarThumbVisibility: true` to keep the scrollbar visible.

## Text width

Text takes its `textWidthBasis` from the surrounding `DefaultTextStyle`. To make wrapped text only as wide as its longest line, as in a chat bubble:

```dart
DefaultTextStyle.merge(
  textWidthBasis: TextWidthBasis.longestLine,
  child: MarkdownBody(data: markdownSource),
)
```

## Line height

Every line in a block has the same height by default, so bold text or a different font doesn't shift the lines. If a custom font looks clipped or its lines overlap, let lines grow:

```dart
MarkdownBody(
  data: markdownSource,
  forceStrutHeight: false,
)
```

For full control, set `strutStyle` on the style sheet. It replaces the generated strut for every block, headings included:

```dart
MarkdownBody(
  data: markdownSource,
  styleSheet: MarkdownStyleSheet(
    strutStyle: const StrutStyle(height: 1.6),
  ),
)
```

`StrutStyle.disabled` turns the strut off.

## Text size

Text follows the user's system text size. To use a different scale, set `textScaler`. Ignoring the system setting makes text harder to read for people who rely on it.

```dart
MarkdownBody(
  data: markdownSource,
  styleSheet: MarkdownStyleSheet(
    textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 2),
  ),
)
```

## Dark mode

The default styles follow the theme's brightness:

- Links use `colorScheme.primary` (since 1.2.0).
- Task-list checkboxes use `colorScheme.primary` (since 2.0.1).
- Blockquotes use `colorScheme.surfaceContainerHighest` with a bar in `colorScheme.primary`.

If you set your own colours, read them from `Theme.of(context)` so that they change with the theme.

## `material_ui` and `cupertino_ui`

Apps built on [`material_ui`](https://pub.dev/packages/material_ui) or [`cupertino_ui`](https://pub.dev/packages/cupertino_ui) get themed Markdown without extra setup. The default style sheet reads the nearest theme, whichever library it comes from. You don't need `MaterialUiCompatibilityBridge`.

To start from a `material_ui` theme and change some styles, use `fromMaterialUiTheme`:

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

| `flutter/material.dart` or `flutter/cupertino.dart` | `material_ui` or `cupertino_ui` |
| --- | --- |
| `MarkdownStyleSheet.fromTheme` | `MarkdownStyleSheet.fromMaterialUiTheme` |
| `MarkdownStyleSheet.largeFromTheme` | `MarkdownStyleSheet.largeFromMaterialUiTheme` |
| `MarkdownStyleSheet.fromCupertinoTheme` | `MarkdownStyleSheet.fromCupertinoUiTheme` |

Under a `material_ui` theme, selectable text, selection handles and the scrollbars on code blocks and wide tables also come from `material_ui`. The selection toolbar needs that library's localizations, which [Selection and text direction](https://pub.dev/documentation/flutter_markdown_plus/latest/topics/Selection-topic.html) explains.
