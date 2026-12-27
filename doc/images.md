# Images and assets

## Where images can come from

| Source | Example |
| --- | --- |
| Network | `![Logo](https://example.com/logo.png)` |
| Asset | `![Logo](resource:assets/logo.png)` |
| Local file | `![Photo](/path/to/photo.png)` or `![Photo](file:///path/to/photo.png)` |
| Data URI | `![Dot](data:image/png;base64,iVBORw0KGgo...)` |

Declare assets in your `pubspec.yaml` as usual. For local files, use an absolute path, for example one based on a folder from [`path_provider`](https://pub.dev/packages/path_provider). Local files don't work on the web, where a path without a scheme loads relative to the page.

An image that fails to load leaves an empty space.

## Image size

Add `#widthxheight` to the URL to set the size in logical pixels:

```markdown
![Logo](https://example.com/logo.png#120x40)
```

## Relative paths

Set `imageDirectory` to the folder that relative paths start from. It can be a URL or a local path, and needs a trailing slash:

```dart
const MarkdownBody(
  data: '![Diagram](images/diagram.png)',
  imageDirectory: 'https://example.com/docs/',
)
```

This loads `https://example.com/docs/images/diagram.png`. `http`, `https`, `data` and `resource` URIs ignore `imageDirectory`. Don't combine it with absolute paths or `file:` URIs: the result differs between the web and other platforms.

## Custom image widgets

`imageBuilder` replaces the built-in loading for every image. Use it for caching, placeholders or a tap to zoom:

```dart
MarkdownBody(
  data: markdownSource,
  imageBuilder: (Uri uri, String? title, String? alt) {
    if (uri.scheme == 'resource') {
      return Image.asset(uri.path, semanticLabel: alt);
    }
    return Image.network(
      uri.toString(),
      semanticLabel: alt,
      loadingBuilder: (BuildContext context, Widget child, ImageChunkEvent? progress) {
        return progress == null ? child : const CircularProgressIndicator();
      },
    );
  },
)
```

Your builder has to handle every kind of source your Markdown uses. It doesn't receive the size from the URL, and `imageDirectory` isn't applied.

If you used `sizedImageBuilder` in `flutter_markdown`, see the [migration guide](https://pub.dev/documentation/flutter_markdown_plus/latest/topics/Migration-topic.html).

## SVG

The built-in image widget doesn't render SVG files. Return a widget from [`flutter_svg`](https://pub.dev/packages/flutter_svg) instead:

```dart
MarkdownBody(
  data: markdownSource,
  imageBuilder: (Uri uri, String? title, String? alt) {
    if (uri.path.toLowerCase().endsWith('.svg')) {
      return SvgPicture.network(uri.toString(), semanticsLabel: alt);
    }
    return Image.network(uri.toString(), semanticLabel: alt);
  },
)
```

Badge services such as shields.io serve SVG from URLs that don't end in `.svg`, so check the host for those.

## Images inside a line of text

An image is laid out as a separate piece, so the text around it can drop to a new line. To make a small image flow with the text, register a builder for `img` that returns a `WidgetSpan` inside `Text.rich`:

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
```

```dart
MarkdownBody(
  data: markdownSource,
  builders: <String, MarkdownElementBuilder>{'img': InlineImageBuilder()},
)
```

An `img` builder replaces `imageBuilder` and the built-in image handling. Images inside a link no longer call `onTapLink`.
