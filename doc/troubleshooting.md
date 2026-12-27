# Troubleshooting

## Tables, task lists or code blocks show as plain text

You are probably passing your own `extensionSet`. It replaces the default GitHub Flavored Markdown set, so anything it leaves out stops working. Add your syntax through `inlineSyntaxes` or `blockSyntaxes` instead, which keep the defaults:

```dart
MarkdownBody(
  data: markdownSource,
  inlineSyntaxes: <md.InlineSyntax>[md.EmojiSyntax()],
)
```

See [Extension sets](https://pub.dev/documentation/flutter_markdown_plus/latest/topics/Builders-topic.html) for the other option.

If you use the default set, check the source. A table needs a delimiter row such as `| --- | --- |` under the header, with the same number of columns.

## `pub get` fails with an `intl` conflict

Version 2.x depends on `material_ui` and `cupertino_ui`, which need `intl ^0.20.2`. If your `pubspec.yaml` has an older constraint such as `intl: ^0.19.0`, raise it:

```yaml
dependencies:
  intl: ^0.20.2
```

If another package holds `intl` back, run `flutter pub deps` to find it and upgrade that package. Until then, use `flutter_markdown_plus: ^1.2.0`, which doesn't depend on `intl`.

## `pub` installs an older version than the one on pub.dev

`pub` picks the newest version that supports your Flutter SDK:

| Your Flutter version | Newest version you can use |
| --- | --- |
| 3.47 or later | 2.x |
| 3.35 to 3.46 | 1.2.0 |
| 3.27.1 to 3.34 | 1.0.12 |

Check yours with `flutter --version`, then run `flutter upgrade` and `flutter pub upgrade --major-versions flutter_markdown_plus`.

## Text in a custom font is clipped or overlaps

Lines in a block have a fixed height, based on the block's text style. Fonts with tall glyphs may not fit. Let the lines grow:

```dart
MarkdownBody(
  data: markdownSource,
  forceStrutHeight: false,
)
```

You can also set `strutStyle` in the style sheet. See [Line height](https://pub.dev/documentation/flutter_markdown_plus/latest/topics/Styling-topic.html).

## Rebuilds are slow, or the selection disappears

The widget parses the Markdown again when `data`, `styleSheet`, `paragraphDirectionBuilder`, `forceStrutHeight` or `joinSelectedBlocks` changes, or when the theme does. Parsing clears the selection.

The usual cause is an inline closure for `paragraphDirectionBuilder`, because each build creates a new one. Use a top-level function, a static method or a stored field:

```dart
TextDirection? paragraphDirection(InlineSpan span) => TextDirection.rtl;

Widget buildMarkdown(String markdownSource) {
  return MarkdownBody(
    data: markdownSource,
    paragraphDirectionBuilder: paragraphDirection,
  );
}
```

A style sheet built in `build` is fine as long as its values are equal each time. For long documents, use the scrolling `Markdown` widget, which only builds the blocks near the visible area.

## A changed option has no effect

Changing `selectable`, `builders`, `imageBuilder`, `extensionSet` or another option that isn't in the list above doesn't rebuild the content on its own. Give the widget a key that changes with the option:

```dart
Widget buildMarkdown(String markdownSource, {required bool selectable}) {
  return MarkdownBody(
    key: ValueKey<bool>(selectable),
    data: markdownSource,
    selectable: selectable,
  );
}
```

## "Vertical viewport was given unbounded height"

`Markdown` scrolls, so it needs a bounded height. Inside a `ListView`, a `Column` or another scroll view, use `MarkdownBody`:

```dart
ListView(
  children: <Widget>[
    const Text('Release notes'),
    MarkdownBody(data: markdownSource),
  ],
)
```

`Markdown(noScroll: true)` also works, and keeps the widget's `padding`. `shrinkWrap: true` avoids the error too, but it lays out every block and leaves a second scroll view inside the first.

In a `Column` with a fixed height, wrap `Markdown` in `Expanded` to let it scroll in the space that is left.

## Tapping a link does nothing

Links aren't opened for you. Set `onTapLink` and open the URL, for example with [`url_launcher`](https://pub.dev/packages/url_launcher):

```dart
MarkdownBody(
  data: '[Flutter](https://flutter.dev)',
  onTapLink: (String text, String? href, String title) {
    final Uri? uri = href == null ? null : Uri.tryParse(href);
    if (uri != null) {
      launchUrl(uri);
    }
  },
)
```

If the Markdown comes from users, check `uri.scheme` before you open it.

## HTML tags show up in the text, or go missing

The package doesn't render HTML. Inline tags such as `<br>` and `<b>` appear as text, and blocks such as `<div>` are left out. For a line break, end the line with two spaces or a backslash.

## An SVG image doesn't show

The built-in image widget can't render SVG. See [SVG](https://pub.dev/documentation/flutter_markdown_plus/latest/topics/Images-topic.html) for an `imageBuilder` that does.

## Something else

Search the [issues](https://github.com/foresightmobile/flutter_markdown_plus/issues) or open a new one. Include the Markdown source, your Flutter version and the version of this package from `pubspec.lock`.
