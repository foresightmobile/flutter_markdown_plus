# Migration guide

## From `flutter_markdown`

Google has discontinued `flutter_markdown`. This package continues it, with the same widget and class names.

1. Swap the dependency:

   ```bash
   flutter pub remove flutter_markdown
   flutter pub add flutter_markdown_plus
   ```

2. Replace the import everywhere you use it:

   ```dart
   // Before
   // import 'package:flutter_markdown/flutter_markdown.dart';

   // After
   import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
   ```

`flutter pub add` picks the newest version your Flutter SDK supports. To choose one yourself:

| Your Flutter version | Use | Dart |
| --- | --- | --- |
| 3.47 or later | `^2.0.2` | `^3.13.0` |
| 3.35 to 3.46 | `^1.2.0` | `^3.9.0` |
| 3.27.1 to 3.34 | `^1.0.12` | `^3.4.0` |

### Code you may need to change

**`sizedImageBuilder`** came out in `flutter_markdown` 0.7.7 and isn't available here. Use `imageBuilder`, which receives the image's URI, title and alt text as separate arguments:

```dart
MarkdownBody(
  data: markdownSource,
  // Before: sizedImageBuilder: (config) => Image.network(config.uri.toString()),
  imageBuilder: (Uri uri, String? title, String? alt) {
    return Image.network(uri.toString(), semanticLabel: alt);
  },
)
```

`imageBuilder` doesn't receive the width and height from an image written as `![logo](logo.png#40x40)`. The built-in image widget still applies them when you don't set an `imageBuilder`.

**`imageBuilder` arguments.** `flutter_markdown` 0.7.7 passed the alt text as `title` and the title as `alt`. Here they arrive in the documented order: `uri`, `title`, `alt`. If you swapped them to work around that, swap them back.

**`visitText` returning `null`.** The text now renders with its default style. In `flutter_markdown` it disappeared. Return `const SizedBox.shrink()` to hide it.

**Builders for `hr`.** `flutter_markdown` ignored them. They now run, so check any you have registered.

### What looks different

The default styles have changed since `flutter_markdown` 0.7.7:

| Element | `flutter_markdown` | `flutter_markdown_plus` 2.x | To restore |
| --- | --- | --- | --- |
| Links | `Colors.blue` | `colorScheme.primary` | `a: const TextStyle(color: Colors.blue)` |
| Blockquotes | Light blue box | `surfaceContainerHighest` with a bar in `colorScheme.primary` | `blockquoteDecoration` and `blockquotePadding` |
| Checkboxes | `theme.primaryColor` | `colorScheme.primary` | `checkbox` |
| Line height | Grows with each line's content | Fixed within a block | `forceStrutHeight: false` on the widget |

The first three apply to Material themes. Pass the overrides in a [`MarkdownStyleSheet`](https://pub.dev/documentation/flutter_markdown_plus/latest/flutter_markdown_plus/MarkdownStyleSheet-class.html):

```dart
MarkdownBody(
  data: markdownSource,
  styleSheet: MarkdownStyleSheet(
    a: const TextStyle(color: Colors.blue),
  ),
)
```

If you have golden tests, expect to regenerate them.

## From 1.x to 2.0

2.0 adds support for apps built on [`material_ui`](https://pub.dev/packages/material_ui) and [`cupertino_ui`](https://pub.dev/packages/cupertino_ui). No public API was removed or changed. The major version is for the higher minimum versions:

| | 1.2.x | 2.x |
| --- | --- | --- |
| Flutter | `>=3.35.0` | `>=3.47.0` |
| Dart | `^3.9.0` | `^3.13.0` |
| `intl` | not used | `^0.20.2` |

1. Upgrade to Flutter 3.47 or later.
2. If your `pubspec.yaml` pins `intl` below 0.20.2, raise it to `^0.20.2`.
3. Set `flutter_markdown_plus: ^2.0.2` and run `flutter pub get`.

If you can't upgrade Flutter yet, stay on `^1.2.0`.

### If you use `flutter/material.dart` or `flutter/cupertino.dart`

You don't need to change any code. `MarkdownStyleSheet.fromTheme`, `largeFromTheme` and `fromCupertinoTheme` work as before.

### If you are moving to `material_ui` or `cupertino_ui`

If you don't pass a `styleSheet`, there is nothing to change. The default styles follow the nearest theme, whichever library it comes from. You don't need `MaterialUiCompatibilityBridge` for this package.

If you build a style sheet from a theme, use the matching factory:

| `flutter/material.dart` or `flutter/cupertino.dart` | `material_ui` or `cupertino_ui` |
| --- | --- |
| `MarkdownStyleSheet.fromTheme` | `MarkdownStyleSheet.fromMaterialUiTheme` |
| `MarkdownStyleSheet.largeFromTheme` | `MarkdownStyleSheet.largeFromMaterialUiTheme` |
| `MarkdownStyleSheet.fromCupertinoTheme` | `MarkdownStyleSheet.fromCupertinoUiTheme` |

See [Styling and themes](https://pub.dev/documentation/flutter_markdown_plus/latest/topics/Styling-topic.html) for an example.

### Changes in 2.0.1

- Checkboxes in Material themes use `colorScheme.primary`. They used `theme.primaryColor` before, which matches the background in a default dark theme.
- `Markdown(noScroll: true)` applies `padding` once around the content. It used to pad every block, so blocks now sit closer together.

The [changelog](https://pub.dev/packages/flutter_markdown_plus/changelog) lists every change.
