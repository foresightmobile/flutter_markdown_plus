# Example

A page that renders Markdown with its own link handler and a few style changes:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';

const String markdownSource = '''
# Release notes

This version adds **tables** and _task lists_. Read the
[announcement](https://flutter.dev) for details.

| Platform | Status |
| :--- | :---: |
| Android | Ready |
| iOS | Ready |

- [x] Write the docs
- [ ] Publish the update

> Back up your data before you upgrade.
''';

void main() => runApp(const ExampleApp());

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      darkTheme: ThemeData(colorSchemeSeed: Colors.indigo, brightness: Brightness.dark),
      home: const ReleaseNotesPage(),
    );
  }
}

class ReleaseNotesPage extends StatelessWidget {
  const ReleaseNotesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Markdown example')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: MarkdownBody(
          data: markdownSource,
          styleSheet: MarkdownStyleSheet.fromTheme(theme).copyWith(
            h1: theme.textTheme.headlineMedium,
            blockSpacing: 12,
          ),
          onTapLink: (String text, String? href, String title) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Tapped $href')));
          },
        ),
      ),
    );
  }
}
```

If your app is built on `material_ui`, import `package:material_ui/material_ui.dart` instead of `package:flutter/material.dart`, and use `MarkdownStyleSheet.fromMaterialUiTheme`.

## More examples

The [demo app](https://github.com/foresightmobile/flutter_markdown_plus/blob/main/example/lib/main.dart) shows custom bullets, heading links, emoji, inline widgets, custom syntax and text alignment. To run it, clone the repository and run `flutter run` in the `example` folder.
