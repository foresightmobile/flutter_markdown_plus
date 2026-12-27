# Selection and text direction

Markdown text isn't selectable by default. There are two ways to change that:

| | `selectable: true` | `SelectionArea` |
| --- | --- | --- |
| Select across several blocks | No, one block at a time | Yes |
| Selection callback | `onSelectionChanged` on the widget | `onSelectionChanged` on `SelectionArea` |
| Tap callback for text | `onTapText` | None |
| Toolbar | `contextMenuBuilder` on the widget | `contextMenuBuilder` on `SelectionArea` |

Use one or the other. With `SelectionArea`, leave `selectable` set to `false`.

## `SelectionArea`

```dart
SelectionArea(
  child: SingleChildScrollView(
    child: MarkdownBody(data: markdownSource),
  ),
)
```

Copied text keeps the line breaks between blocks and the space between a bullet and its text. Set `joinSelectedBlocks: false` to turn that off.

This works for `MarkdownBody` and `Markdown(noScroll: true)`. The scrolling `Markdown` widget builds its blocks lazily, so text copied from it has no separators between blocks. Use `MarkdownBody` in a `SingleChildScrollView`, as above, if you need them.

## `selectable`

```dart
MarkdownBody(
  data: markdownSource,
  selectable: true,
  onSelectionChanged: (String? text, TextSelection selection, SelectionChangedCause? cause) {
    if (text != null && selection.isValid) {
      debugPrint(selection.textInside(text));
    }
  },
)
```

`text` is the full text of the block that contains the selection.

### Selection toolbar

`contextMenuBuilder` changes the toolbar shown when `selectable` is `true`. Pass `null` to turn it off. This example adds a "Quote" button:

```dart
MarkdownBody(
  data: markdownSource,
  selectable: true,
  contextMenuBuilder: (BuildContext context, EditableTextState state) {
    return AdaptiveTextSelectionToolbar.buttonItems(
      anchors: state.contextMenuAnchors,
      buttonItems: <ContextMenuButtonItem>[
        ...state.contextMenuButtonItems,
        ContextMenuButtonItem(
          label: 'Quote',
          onPressed: () {
            final TextEditingValue value = state.textEditingValue;
            debugPrint('> ${value.selection.textInside(value.text)}');
            state.hideToolbar();
          },
        ),
      ],
    );
  },
)
```

### Toolbar and localizations in `material_ui` apps

The default toolbar needs localizations from the library it comes from, so the widget picks the library to match your app:

- In an app built on `material_ui`, you get the `material_ui` toolbar.
- If your app provides localizations for both libraries, the nearest theme decides. This happens when a `material_ui` app lists the `flutter_localizations` delegates that `flutter gen-l10n` generates.
- If a `material_ui` theme is nested in an app that only has the `flutter/material.dart` localizations, you get the `flutter/material.dart` toolbar.

## Right-to-left text

Markdown uses the direction of the surrounding `Directionality`. In an app with a right-to-left locale, that is already right to left. To set it yourself:

```dart
Directionality(
  textDirection: TextDirection.rtl,
  child: MarkdownBody(data: markdownSource),
)
```

### Mixed directions

If a document mixes languages, `paragraphDirectionBuilder` chooses the direction of each paragraph. The package doesn't guess the language, so you supply the rule. This one uses `Bidi` from [`intl`](https://pub.dev/packages/intl):

```dart
import 'package:intl/intl.dart' show Bidi;

TextDirection? paragraphDirection(InlineSpan span) {
  final String text = span.toPlainText(includeSemanticsLabels: false);
  return Bidi.detectRtlDirectionality(text) ? TextDirection.rtl : TextDirection.ltr;
}
```

```dart
MarkdownBody(
  data: markdownSource,
  fitContent: false,
  paragraphDirectionBuilder: paragraphDirection,
)
```

- Pass a top-level function, a static method or a stored field. An inline closure is a new object on every build, so the widget parses the Markdown again and clears the selection each time.
- Set `fitContent: false` on `MarkdownBody` so that short right-to-left paragraphs align to the right edge.
- Return `null` to keep the surrounding direction.
- The builder runs for paragraphs, including those in lists and blockquotes. Headings, fenced code, tables and list markers keep the surrounding direction.
- Images are left out of the text your function receives. Inline `WidgetSpan`s appear as `\uFFFC`.

### Copying right-to-left text

Flutter's `SelectionArea` orders the pieces of a line from left to right, even in a right-to-left layout. Anything laid out as several pieces on one line is copied in the wrong order:

- Tables: the cells in each row are reversed.
- Lists: the bullet or number comes after the item text.
- Paragraphs split by an inline image: the text after the image comes first.

Right-to-left paragraphs without inline images copy in the correct order.
