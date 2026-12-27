# Custom builders and syntax

This guide covers three ways to change how Markdown renders:

- Small callbacks for bullets, checkboxes and images.
- A `MarkdownElementBuilder` for any other element.
- Syntax extensions that teach the parser something new.

The [example app](https://github.com/foresightmobile/flutter_markdown_plus/tree/main/example) has a working demo of most of these.

## Bullets and checkboxes

`bulletBuilder` replaces list bullets and numbers. `checkboxBuilder` replaces task-list checkboxes.

```dart
MarkdownBody(
  data: markdownSource,
  bulletBuilder: (MarkdownBulletParameters parameters) {
    return switch (parameters.style) {
      BulletStyle.orderedList => Text('${parameters.index + 1})'),
      BulletStyle.unorderedList => Text(parameters.nestLevel.isEven ? '•' : '◦'),
    };
  },
  checkboxBuilder: (bool checked) {
    return Icon(checked ? Icons.check_circle : Icons.circle_outlined, size: 16);
  },
)
```

`index` starts at 0, and `nestLevel` is 0 for a top-level list. Checkboxes are display only. To let people tick them, return a tappable widget and update your Markdown source.

For images, see [Images and assets](https://pub.dev/documentation/flutter_markdown_plus/latest/topics/Images-topic.html).

## Replace an element

Extend [`MarkdownElementBuilder`](https://pub.dev/documentation/flutter_markdown_plus/latest/flutter_markdown_plus/MarkdownElementBuilder-class.html) and register it for an HTML tag name such as `code`, `a` or `h1`. Return a widget from `visitElementAfterWithContext` to replace the element, or `null` to keep the default.

```dart
import 'package:markdown/markdown.dart' as md;

class KeyCapBuilder extends MarkdownElementBuilder {
  @override
  Widget? visitElementAfterWithContext(
    BuildContext context,
    md.Element element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).dividerColor),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(element.textContent, style: preferredStyle),
    );
  }
}
```

```dart
MarkdownBody(
  data: 'Press `Esc` to close.',
  builders: <String, MarkdownElementBuilder>{'code': KeyCapBuilder()},
)
```

A returned widget is laid out as a separate piece, so nearby text can wrap around it as a block. To keep it in the line of text, return `Text.rich` with a `WidgetSpan`.

A builder for `a` replaces the default link handling, so `onTapLink` isn't called. A builder for `table` can't replace the table. Use `wrapBlockWidget` to wrap it.

Add [`markdown`](https://pub.dev/packages/markdown) to your own `pubspec.yaml` if you import it:

```bash
flutter pub add markdown
```

## Wrap a block and keep its default look

Override `wrapBlockWidget` to put something around a block without rebuilding it. It receives the finished widget. This builder adds a "Copy" button to fenced code blocks:

```dart
import 'package:flutter/services.dart';
import 'package:markdown/markdown.dart' as md;

class CopyCodeBuilder extends MarkdownElementBuilder {
  @override
  Widget wrapBlockWidget(BuildContext context, md.Element element, Widget child) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        child,
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () => Clipboard.setData(ClipboardData(text: element.textContent)),
            child: const Text('Copy'),
          ),
        ),
      ],
    );
  }
}
```

```dart
MarkdownBody(
  data: markdownSource,
  builders: <String, MarkdownElementBuilder>{'pre': CopyCodeBuilder()},
)
```

Wrap `table` for whole tables. Wrappers for `thead`, `tbody` and `tr` are ignored.

## Scroll to headings from anchor links

Tapping a link such as `[Setup](#setup)` calls `onTapLink` with `#setup`. To scroll there, wrap each heading in a widget that records its context:

```dart
import 'package:markdown/markdown.dart' as md;

class HeadingAnchorBuilder extends MarkdownElementBuilder {
  final List<_HeadingAnchorState> _anchors = <_HeadingAnchorState>[];

  static String slugify(String text) => text.trim().toLowerCase().replaceAll(' ', '-');

  /// Returns the first heading that matches [href], or null.
  BuildContext? contextFor(String? href) {
    if (href == null || !href.startsWith('#')) {
      return null;
    }
    final String slug;
    try {
      slug = Uri.decodeComponent(href.substring(1));
    } on ArgumentError {
      return null; // A broken escape, such as "#100%".
    } on FormatException {
      return null; // Valid escapes that aren't UTF-8, such as "#%FF".
    }
    for (final _HeadingAnchorState anchor in _anchors) {
      if (anchor.widget.slug == slug && anchor.mounted) {
        return anchor.context;
      }
    }
    return null;
  }

  @override
  Widget wrapBlockWidget(BuildContext context, md.Element element, Widget child) {
    return _HeadingAnchor(registry: this, slug: slugify(element.textContent), child: child);
  }
}

class _HeadingAnchor extends StatefulWidget {
  const _HeadingAnchor({required this.registry, required this.slug, required this.child});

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

Keep one `HeadingAnchorBuilder` in your `State`, and use it for every heading level you link to:

```dart
class AnchorPage extends StatefulWidget {
  const AnchorPage({super.key, required this.markdownSource});

  final String markdownSource;

  @override
  State<AnchorPage> createState() => _AnchorPageState();
}

class _AnchorPageState extends State<AnchorPage> {
  final HeadingAnchorBuilder _anchors = HeadingAnchorBuilder();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: MarkdownBody(
        data: widget.markdownSource,
        builders: <String, MarkdownElementBuilder>{'h1': _anchors, 'h2': _anchors, 'h3': _anchors},
        onTapLink: (String text, String? href, String title) {
          final BuildContext? target = _anchors.contextFor(href);
          if (target != null) {
            Scrollable.ensureVisible(target, duration: const Duration(milliseconds: 300));
          }
        },
      ),
    );
  }
}
```

Every heading has to be laid out for this to work, so use `MarkdownBody` in a `SingleChildScrollView`. The scrolling `Markdown` widget only builds the blocks near the visible area.

## Syntax highlighting

The package doesn't include a highlighter. Implement [`SyntaxHighlighter`](https://pub.dev/documentation/flutter_markdown_plus/latest/flutter_markdown_plus/SyntaxHighlighter-class.html) to colour fenced code blocks yourself or to connect a highlighting package:

```dart
class KeywordHighlighter extends SyntaxHighlighter {
  static final RegExp _keywords = RegExp(r'\b(class|const|final|return|void)\b');

  @override
  TextSpan format(String source) {
    final List<TextSpan> spans = <TextSpan>[];
    source.splitMapJoin(
      _keywords,
      onMatch: (Match match) {
        spans.add(TextSpan(text: match[0], style: const TextStyle(color: Colors.purple)));
        return '';
      },
      onNonMatch: (String text) {
        spans.add(TextSpan(text: text));
        return '';
      },
    );
    return TextSpan(style: const TextStyle(fontFamily: 'monospace'), children: spans);
  }
}
```

```dart
MarkdownBody(
  data: markdownSource,
  syntaxHighlighter: KeywordHighlighter(),
)
```

The span you return is used as is, so set the font and size there. `format` only receives the code. To read the language, register a builder for `code` and check `element.attributes['class']`, which is `language-dart` for a block that starts with ` ```dart `.

## Add new syntax

Use `inlineSyntaxes` and `blockSyntaxes` to add to the default GitHub Flavored Markdown syntax. For example, to support emoji shortcodes such as `:smiley:`:

```dart
import 'package:markdown/markdown.dart' as md;

Widget buildMarkdown() {
  return MarkdownBody(
    data: 'Hello :smiley:',
    inlineSyntaxes: <md.InlineSyntax>[md.EmojiSyntax()],
  );
}
```

Emoji characters typed directly into the Markdown, such as 😀, need no extra syntax.

For your own syntax, create an element in an `InlineSyntax` and draw it with a builder. This one renders `==text==` as highlighted text:

```dart
import 'package:markdown/markdown.dart' as md;

class HighlightSyntax extends md.InlineSyntax {
  HighlightSyntax() : super(r'==([^=]+)==');

  @override
  bool onMatch(md.InlineParser parser, Match match) {
    parser.addNode(md.Element.text('mark', match[1]!));
    return true;
  }
}

class HighlightBuilder extends MarkdownElementBuilder {
  @override
  Widget? visitElementAfterWithContext(
    BuildContext context,
    md.Element element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) {
    final TextStyle style = parentStyle ?? const TextStyle();
    return Text.rich(
      TextSpan(
        text: element.textContent,
        style: style.copyWith(backgroundColor: Colors.yellow, color: Colors.black),
      ),
    );
  }
}
```

```dart
MarkdownBody(
  data: 'This is ==important==.',
  inlineSyntaxes: <md.InlineSyntax>[HighlightSyntax()],
  builders: <String, MarkdownElementBuilder>{'mark': HighlightBuilder()},
)
```

If your syntax creates a block, return `true` from `isBlockElement` in its builder.

## Extension sets

`extensionSet` chooses the whole set of syntax. The default is `ExtensionSet.gitHubFlavored`.

> [!WARNING]
> A custom `ExtensionSet` replaces the default one. Tables, fenced code blocks, task lists, strikethrough and autolinks stop working unless your set includes them.

To add syntax, prefer `inlineSyntaxes` and `blockSyntaxes`, which keep the defaults. If you need a set, spread the default syntaxes into it:

```dart
MarkdownBody(
  data: markdownSource,
  extensionSet: md.ExtensionSet(
    md.ExtensionSet.gitHubFlavored.blockSyntaxes,
    <md.InlineSyntax>[
      md.EmojiSyntax(),
      ...md.ExtensionSet.gitHubFlavored.inlineSyntaxes,
    ],
  ),
)
```

`ExtensionSet.gitHubWeb` adds emoji shortcodes and alerts such as `> [!NOTE]`. Alerts have no built-in styling. Their tag is `div`, so you can add your own with a block builder:

```dart
import 'package:markdown/markdown.dart' as md;

class AlertBuilder extends MarkdownElementBuilder {
  @override
  bool isBlockElement() => true;

  @override
  Widget wrapBlockWidget(BuildContext context, md.Element element, Widget child) {
    return Container(
      padding: const EdgeInsets.all(12),
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: child,
    );
  }
}
```

```dart
MarkdownBody(
  data: '> [!NOTE]\n> Back up your data first.',
  extensionSet: md.ExtensionSet.gitHubWeb,
  builders: <String, MarkdownElementBuilder>{'div': AlertBuilder()},
)
```

The class on the element tells you the kind of alert, for example `markdown-alert markdown-alert-note`.

## Line breaks

A single line break in Markdown is a space, as the specification requires. Set `softLineBreak: true` to keep line breaks as they were typed, which suits chat messages:

```dart
const MarkdownBody(
  data: 'First line\nSecond line',
  softLineBreak: true,
)
```

## LaTeX

[`flutter_markdown_plus_latex`](https://pub.dev/packages/flutter_markdown_plus_latex) adds builders and syntax for LaTeX formulas.
