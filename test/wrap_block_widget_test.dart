// Copyright 2013 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:markdown/markdown.dart' as md;

import 'utils.dart';

void main() => defineTests();

void defineTests() {
  group('wrapBlockWidget', () {
    testWidgets('wraps the default heading widget and keeps its inline formatting', (WidgetTester tester) async {
      final GlobalKey key = GlobalKey();
      final _RecordingBuilder builder = _RecordingBuilder(wrapWith: key);
      await tester.pumpWidget(
        boilerplate(
          MarkdownBody(
            data: '# **Bold** and [link](https://example.com) header',
            builders: <String, MarkdownElementBuilder>{'h1': builder},
            onTapLink: (String text, String? href, String title) {},
          ),
        ),
      );

      expect(builder.wrappedElements.map((md.Element e) => e.tag), <String>['h1']);

      // The default heading is still rendered, now as a descendant of the wrapper.
      final Finder wrapper = find.byKey(key);
      expect(wrapper, findsOneWidget);
      final Finder richText = find.descendant(of: wrapper, matching: find.byType(RichText));
      expect(richText, findsOneWidget);
      expectTextStrings(<Widget>[tester.widget(richText)], <String>['Bold and link header']);

      // Inline formatting inside the heading survives: bold style and link recognizer.
      final TextSpan span = tester.widget<RichText>(richText).text as TextSpan;
      final List<TextSpan> children = <TextSpan>[];
      span.visitChildren((InlineSpan child) {
        if (child is TextSpan && child.text != null) {
          children.add(child);
        }
        return true;
      });
      expect(children.map((TextSpan s) => s.text), <String>['Bold', ' and ', 'link', ' header']);
      expect(children[0].style?.fontWeight, FontWeight.bold);
      expect(children[2].recognizer, isA<TapGestureRecognizer>());
    });

    testWidgets('keeps the paddingBuilders padding inside the wrapped widget', (WidgetTester tester) async {
      const EdgeInsets padding = EdgeInsets.all(17);
      final GlobalKey key = GlobalKey();
      await tester.pumpWidget(
        boilerplate(
          MarkdownBody(
            data: '# Header',
            builders: <String, MarkdownElementBuilder>{'h1': _RecordingBuilder(wrapWith: key)},
            paddingBuilders: <String, MarkdownPaddingBuilder>{'h1': _FixedPaddingBuilder(padding)},
          ),
        ),
      );

      final Finder padded = find.descendant(
        of: find.byKey(key),
        matching: find.byWidgetPredicate((Widget w) => w is Padding && w.padding == padding),
      );
      expect(padded, findsOneWidget);
    });

    testWidgets('receives the widget returned by visitElementAfterWithContext', (WidgetTester tester) async {
      final GlobalKey key = GlobalKey();
      final _RecordingBuilder builder = _RecordingBuilder(
        wrapWith: key,
        replacement: const ColoredBox(color: Colors.red, child: Text('custom')),
      );
      await tester.pumpWidget(
        boilerplate(MarkdownBody(data: '# Header', builders: <String, MarkdownElementBuilder>{'h1': builder})),
      );

      expect(builder.wrappedChildren, hasLength(1));
      expect(builder.wrappedChildren.single, isA<ColoredBox>());
      expect(find.descendant(of: find.byKey(key), matching: find.text('custom')), findsOneWidget);
      expect(find.text('Header'), findsNothing);
    });

    testWidgets('returning null from wrapBlockWidget keeps the original block widget unchanged', (
      WidgetTester tester,
    ) async {
      final _NullReturningWrapBuilder defaultKeepBuilder = _NullReturningWrapBuilder();
      final _NullReturningWrapBuilder customKeepBuilder = _NullReturningWrapBuilder(
        replacement: const ColoredBox(color: Colors.blue, child: Text('replaced-not-wrapped')),
      );

      await tester.pumpWidget(
        boilerplate(
          MarkdownBody(
            data: '# Default heading\n\nCustom paragraph',
            builders: <String, MarkdownElementBuilder>{'h1': defaultKeepBuilder, 'p': customKeepBuilder},
          ),
        ),
      );

      expect(defaultKeepBuilder.wrappedTags, <String>['h1']);
      expect(customKeepBuilder.wrappedTags, <String>['p']);
      expect(find.text('Default heading'), findsOneWidget);
      expect(find.text('replaced-not-wrapped'), findsOneWidget);
      expect(find.text('Custom paragraph'), findsNothing);
    });

    testWidgets('default MarkdownElementBuilder.wrapBlockWidget returns child unchanged', (WidgetTester tester) async {
      final _NoOpBuilder builder = _NoOpBuilder();
      await tester.pumpWidget(
        boilerplate(MarkdownBody(data: 'Hello **world**', builders: <String, MarkdownElementBuilder>{'p': builder})),
      );

      expect(find.text('Hello world'), findsOneWidget);
    });

    testWidgets('wraps p, h1, blockquote, pre, ul, ol, li, table, and hr without losing child rendering', (
      WidgetTester tester,
    ) async {
      final Map<String, GlobalKey> keys = <String, GlobalKey>{
        'h1': GlobalKey(),
        'p': GlobalKey(),
        'blockquote': GlobalKey(),
        'pre': GlobalKey(),
        'ul': GlobalKey(),
        'ol': GlobalKey(),
        'li': GlobalKey(),
        'table': GlobalKey(),
        'hr': GlobalKey(),
      };
      final Map<String, _TagRecordingBuilder> builders = <String, _TagRecordingBuilder>{
        for (final MapEntry<String, GlobalKey> entry in keys.entries) entry.key: _TagRecordingBuilder(entry.value),
      };

      const String doc = '''
# Heading One

Plain paragraph.

> Quoted text.

```dart
final int x = 1;
```

- Unordered item

1. Ordered item

| Col A | Col B |
| --- | --- |
| Val 1 | Val 2 |

---
''';

      await tester.pumpWidget(boilerplate(MarkdownBody(data: doc, builders: builders)));

      expect(builders['h1']!.wrappedTags, <String>['h1']);
      // Two paragraphs: standalone + inside blockquote.
      expect(builders['p']!.wrappedTags, <String>['p', 'p']);
      expect(builders['blockquote']!.wrappedTags, <String>['blockquote']);
      expect(builders['pre']!.wrappedTags, <String>['pre']);
      expect(builders['ul']!.wrappedTags, <String>['ul']);
      expect(builders['ol']!.wrappedTags, <String>['ol']);
      expect(builders['li']!.wrappedTags, <String>['li', 'li']);
      expect(builders['table']!.wrappedTags, <String>['table']);
      expect(builders['hr']!.wrappedTags, <String>['hr']);

      // Verify specific rendered descendants survived inside each wrapper.
      expect(find.descendant(of: find.byKey(keys['h1']!), matching: find.text('Heading One')), findsOneWidget);
      expect(find.descendant(of: find.byKey(keys['blockquote']!), matching: find.byType(DecoratedBox)), findsOneWidget);
      expect(find.descendant(of: find.byKey(keys['blockquote']!), matching: find.text('Quoted text.')), findsOneWidget);
      expect(find.descendant(of: find.byKey(keys['pre']!), matching: find.byType(Scrollbar)), findsOneWidget);
      expect(find.descendant(of: find.byKey(keys['pre']!), matching: find.text('final int x = 1;')), findsOneWidget);
      expect(find.descendant(of: find.byKey(keys['ul']!), matching: find.text('Unordered item')), findsOneWidget);
      expect(find.descendant(of: find.byKey(keys['ol']!), matching: find.text('Ordered item')), findsOneWidget);
      // List item child wrapped is the bullet + content Row.
      expect(builders['li']!.wrappedChildren.first, isA<Row>());
      expect(find.descendant(of: find.byKey(keys['table']!), matching: find.byType(Table)), findsOneWidget);
      expect(find.descendant(of: find.byKey(keys['table']!), matching: find.text('Val 2')), findsOneWidget);
      // hr wrapped its default Container decoration rather than collapsing to SizedBox.
      expect(builders['hr']!.wrappedChildren.single, isA<Container>());
    });

    testWidgets('visitText returning null falls back to default text rendering on pre, blockquote, and p', (
      WidgetTester tester,
    ) async {
      final _SyntaxHighlighterSpy highlighter = _SyntaxHighlighterSpy();
      final _VisitTextNullBuilder preBuilder = _VisitTextNullBuilder();
      final _VisitTextNullBuilder quoteBuilder = _VisitTextNullBuilder();
      final _VisitTextCustomBuilder pBuilder = _VisitTextCustomBuilder('override');

      await tester.pumpWidget(
        boilerplate(
          MarkdownBody(
            data: 'Paragraph text\n\n> Quote text\n\n```\ncode line\n```',
            syntaxHighlighter: highlighter,
            builders: <String, MarkdownElementBuilder>{'pre': preBuilder, 'blockquote': quoteBuilder, 'p': pBuilder},
          ),
        ),
      );

      expect(preBuilder.visitedTexts, <String>['code line\n']);
      expect(highlighter.formattedInputs, <String>['code line']);
      expect(find.text('code line'), findsOneWidget);
      // Custom visitText returning non-null still takes precedence over default rendering.
      expect(find.text('override'), findsNWidgets(2));
      expect(find.text('Paragraph text'), findsNothing);
      expect(find.text('Quote text'), findsNothing);
    });

    testWidgets('is not called for inline elements', (WidgetTester tester) async {
      final _RecordingBuilder builder = _RecordingBuilder(wrapWith: GlobalKey());
      await tester.pumpWidget(
        boilerplate(
          MarkdownBody(
            data: 'some *emphasis* and **bold** and `code` and [link](https://example.com)',
            builders: <String, MarkdownElementBuilder>{'em': builder, 'strong': builder, 'code': builder, 'a': builder},
          ),
        ),
      );

      expect(builder.wrappedElements, isEmpty);
      expectTextStrings(tester.allWidgets, <String>['some emphasis and bold and code and link']);
    });

    testWidgets('is called for custom block syntaxes', (WidgetTester tester) async {
      final _RecordingBuilder builder = _RecordingBuilder(wrapWith: GlobalKey(), isBlock: true);
      await tester.pumpWidget(
        boilerplate(
          MarkdownBody(
            data: '[!NOTE] note block',
            extensionSet: md.ExtensionSet.none,
            blockSyntaxes: <md.BlockSyntax>[_NoteSyntax()],
            builders: <String, MarkdownElementBuilder>{'note': builder},
          ),
        ),
      );

      expect(builder.wrappedElements.map((md.Element e) => e.tag), <String>['note']);
      expect(find.text('note block'), findsOneWidget);
    });

    testWidgets('works with SelectionArea and preserves multi-block copy separators', (WidgetTester tester) async {
      final GlobalKey h1Key = GlobalKey();
      final GlobalKey pKey = GlobalKey();
      final GlobalKey quoteKey = GlobalKey();
      final GlobalKey preKey = GlobalKey();
      final GlobalKey ulKey = GlobalKey();
      final GlobalKey tableKey = GlobalKey();

      final Map<String, MarkdownElementBuilder> builders = <String, MarkdownElementBuilder>{
        'h1': _TagRecordingBuilder(h1Key),
        'p': _TagRecordingBuilder(pKey),
        'blockquote': _TagRecordingBuilder(quoteKey),
        'pre': _TagRecordingBuilder(preKey),
        'ul': _TagRecordingBuilder(ulKey),
        'table': _TagRecordingBuilder(tableKey),
      };

      const String doc = '''
# Title

First paragraph.

- item one
- item two

> Quoted line.

```
code line 1
code line 2
```

| A | B |
| --- | --- |
| 1 | 2 |''';

      SelectedContent? content;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SelectionArea(
              onSelectionChanged: (SelectedContent? selected) => content = selected,
              child: MarkdownBody(data: doc, builders: builders),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(h1Key), findsOneWidget);
      expect(find.byKey(quoteKey), findsOneWidget);
      expect(find.byKey(preKey), findsOneWidget);
      expect(find.byKey(ulKey), findsOneWidget);
      expect(find.byKey(tableKey), findsOneWidget);

      final SelectableRegionState region = tester.state<SelectableRegionState>(find.byType(SelectableRegion));
      region.selectAll();
      await tester.pump();

      final String? plainText = content?.plainText;
      expect(plainText, isNotNull);
      expect(plainText, contains('Title\n\nFirst paragraph.'));
      expect(plainText, contains('• item one\n\n• item two'));
      expect(plainText, contains('Quoted line.\n\ncode line 1\ncode line 2'));
      expect(plainText, contains('A B\n\n1 2'));
    });

    testWidgets('works with SelectionArea joinSelectedBlocks: false and Markdown(noScroll: true)', (
      WidgetTester tester,
    ) async {
      final GlobalKey h1Key = GlobalKey();
      final GlobalKey pKey = GlobalKey();
      SelectedContent? content;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SelectionArea(
              onSelectionChanged: (SelectedContent? selected) => content = selected,
              child: Markdown(
                noScroll: true,
                joinSelectedBlocks: false,
                data: '# Heading\n\nParagraph.',
                builders: <String, MarkdownElementBuilder>{
                  'h1': _RecordingBuilder(wrapWith: h1Key),
                  'p': _RecordingBuilder(wrapWith: pKey),
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(h1Key), findsOneWidget);
      expect(find.byKey(pKey), findsOneWidget);

      final SelectableRegionState region = tester.state<SelectableRegionState>(find.byType(SelectableRegion));
      region.selectAll();
      await tester.pump();
      expect(content?.plainText, 'HeadingParagraph.');
    });

    testWidgets('works in scrolling Markdown without SelectionArea', (WidgetTester tester) async {
      final GlobalKey h1Key = GlobalKey();
      final GlobalKey pKey = GlobalKey();
      await tester.pumpWidget(
        boilerplate(
          Markdown(
            data: '# Scrollable Title\n\nScrollable Body.',
            builders: <String, MarkdownElementBuilder>{
              'h1': _RecordingBuilder(wrapWith: h1Key),
              'p': _RecordingBuilder(wrapWith: pKey),
            },
          ),
        ),
      );

      expect(find.byKey(h1Key), findsOneWidget);
      expect(find.byKey(pKey), findsOneWidget);
      expect(find.text('Scrollable Title'), findsOneWidget);
      expect(find.text('Scrollable Body.'), findsOneWidget);
    });

    testWidgets('lets anchor links scroll to a heading through a GlobalKey', (WidgetTester tester) async {
      final ScrollController controller = ScrollController();
      addTearDown(() async {
        // Unmount the SingleChildScrollView before disposing controller, and
        // reset TestWidgetsFlutterBinding so Flutter 3.35.0 disposes the
        // TestRestorationManager created by Scrollable.ensureVisible.
        await tester.pumpWidget(const SizedBox.shrink());
        controller.dispose();
        tester.binding.reset();
      });
      final _AnchorBuilder anchors = _AnchorBuilder();
      final String filler = List<String>.filled(30, 'Filler paragraph.').join('\n\n');
      await tester.pumpWidget(
        boilerplate(
          SizedBox(
            width: 400,
            height: 600,
            child: SingleChildScrollView(
              controller: controller,
              child: MarkdownBody(
                data: '[Jump to target](#target)\n\n$filler\n\n## Target\n\n$filler',
                builders: <String, MarkdownElementBuilder>{'h2': anchors},
                onTapLink: (String text, String? href, String title) {
                  final BuildContext? context = anchors.contextFor(href);
                  if (context != null) {
                    Scrollable.ensureVisible(context);
                  }
                },
              ),
            ),
          ),
        ),
      );

      expect(controller.offset, 0.0);
      expect(tester.getTopLeft(find.text('Target')).dy, greaterThan(600));

      _tapLink(tester, 'Jump to target');
      await tester.pumpAndSettle();

      expect(controller.offset, greaterThan(0.0));
      expect(tester.getTopLeft(find.text('Target')).dy, moreOrLessEquals(0.0, epsilon: 1.0));
    });
  });
}

/// Taps the link with the given text by invoking its [TapGestureRecognizer].
void _tapLink(WidgetTester tester, String linkText) {
  for (final RichText richText in tester.widgetList<RichText>(find.byType(RichText))) {
    bool tapped = false;
    richText.text.visitChildren((InlineSpan span) {
      if (span is TextSpan && span.text == linkText && span.recognizer is TapGestureRecognizer) {
        (span.recognizer! as TapGestureRecognizer).onTap!();
        tapped = true;
        return false;
      }
      return true;
    });
    if (tapped) {
      return;
    }
  }
  fail('No link with text "$linkText" found.');
}

/// Records every call to [wrapBlockWidget] and wraps the child in a [KeyedSubtree].
class _RecordingBuilder extends MarkdownElementBuilder {
  _RecordingBuilder({required this.wrapWith, this.replacement, this.isBlock = false});

  final GlobalKey wrapWith;
  final Widget? replacement;
  final bool isBlock;
  final List<md.Element> wrappedElements = <md.Element>[];
  final List<Widget> wrappedChildren = <Widget>[];

  @override
  bool isBlockElement() => isBlock;

  @override
  Widget? visitElementAfterWithContext(
    BuildContext context,
    md.Element element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) {
    return replacement;
  }

  @override
  Widget wrapBlockWidget(BuildContext context, md.Element element, Widget child) {
    wrappedElements.add(element);
    wrappedChildren.add(child);
    return KeyedSubtree(key: wrapWith, child: child);
  }
}

/// Wraps every block with a fresh [KeyedSubtree] keyed on [wrapKey] only for the
/// first call so multiple elements sharing a tag do not trigger duplicate keys.
class _TagRecordingBuilder extends MarkdownElementBuilder {
  _TagRecordingBuilder(this.wrapKey);

  final GlobalKey wrapKey;
  final List<String> wrappedTags = <String>[];
  final List<Widget> wrappedChildren = <Widget>[];

  @override
  Widget? wrapBlockWidget(BuildContext context, md.Element element, Widget child) {
    wrappedTags.add(element.tag);
    wrappedChildren.add(child);
    if (wrappedTags.length == 1) {
      return KeyedSubtree(key: wrapKey, child: child);
    }
    return child;
  }
}

class _NullReturningWrapBuilder extends MarkdownElementBuilder {
  _NullReturningWrapBuilder({this.replacement});

  final Widget? replacement;
  final List<String> wrappedTags = <String>[];

  @override
  Widget? visitElementAfterWithContext(
    BuildContext context,
    md.Element element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) {
    return replacement;
  }

  @override
  Widget? wrapBlockWidget(BuildContext context, md.Element element, Widget child) {
    wrappedTags.add(element.tag);
    return null;
  }
}

class _NoOpBuilder extends MarkdownElementBuilder {}

class _VisitTextNullBuilder extends MarkdownElementBuilder {
  final List<String> visitedTexts = <String>[];

  @override
  Widget? visitText(md.Text text, TextStyle? preferredStyle) {
    visitedTexts.add(text.text);
    return null;
  }
}

class _VisitTextCustomBuilder extends MarkdownElementBuilder {
  _VisitTextCustomBuilder(this.label);

  final String label;

  @override
  Widget? visitText(md.Text text, TextStyle? preferredStyle) => Text(label);
}

class _SyntaxHighlighterSpy extends SyntaxHighlighter {
  final List<String> formattedInputs = <String>[];

  @override
  TextSpan format(String source) {
    formattedInputs.add(source);
    return TextSpan(text: source);
  }
}

/// Gives every heading a [GlobalKey] so `#fragment` links can scroll to it.
class _AnchorBuilder extends MarkdownElementBuilder {
  final Map<String, GlobalKey> _keys = <String, GlobalKey>{};

  BuildContext? contextFor(String? href) {
    if (href == null || !href.startsWith('#')) {
      return null;
    }
    return _keys[href.substring(1)]?.currentContext;
  }

  @override
  Widget wrapBlockWidget(BuildContext context, md.Element element, Widget child) {
    final String anchor = element.textContent.trim().toLowerCase();
    final GlobalKey key = _keys.putIfAbsent(anchor, GlobalKey.new);
    return KeyedSubtree(key: key, child: child);
  }
}

class _FixedPaddingBuilder extends MarkdownPaddingBuilder {
  _FixedPaddingBuilder(this.padding);

  final EdgeInsets padding;

  @override
  EdgeInsets getPadding() => padding;
}

class _NoteSyntax extends md.BlockSyntax {
  @override
  md.Node? parse(md.BlockParser parser) {
    final md.Line line = parser.current;
    parser.advance();
    return md.Element('note', <md.Node>[md.Text(line.content.substring(8))]);
  }

  @override
  RegExp get pattern => RegExp(r'^\[!NOTE] ');
}
