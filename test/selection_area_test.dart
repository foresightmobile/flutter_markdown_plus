// Copyright 2013 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_test/flutter_test.dart';

void main() => defineTests();

Future<String?> _selectAllAndGetPlainText(
  WidgetTester tester,
  Widget child, {
  TextScaler textScaler = TextScaler.noScaling,
}) async {
  SelectedContent? content;
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: MediaQuery(
          data: MediaQueryData(textScaler: textScaler),
          child: SelectionArea(
            key: UniqueKey(),
            onSelectionChanged: (SelectedContent? selected) => content = selected,
            child: child,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();

  final SelectableRegionState region = tester.state<SelectableRegionState>(find.byType(SelectableRegion));
  region.selectAll();
  await tester.pump();
  return content?.plainText;
}

void defineTests() {
  group('SelectionArea multi-block copy (#146)', () {
    testWidgets('preserves blank lines between paragraphs and headings', (WidgetTester tester) async {
      final String? plainText = await _selectAllAndGetPlainText(
        tester,
        const MarkdownBody(data: '# Title\n\nFirst paragraph alpha.\n\nSecond **bold** paragraph bravo.'),
      );

      expect(plainText, 'Title\n\nFirst paragraph alpha.\n\nSecond bold paragraph bravo.');
    });

    testWidgets('joins list items with newlines and separates bullet from item text', (WidgetTester tester) async {
      final String? plainText = await _selectAllAndGetPlainText(
        tester,
        const MarkdownBody(data: '- item one\n- item two\n- item three'),
      );

      expect(plainText, '• item one\n\n• item two\n\n• item three');
    });

    testWidgets('preserves separators across heading, paragraphs, list, blockquote, and code block', (
      WidgetTester tester,
    ) async {
      const String doc = '''
# Title

First paragraph alpha.

- item one
- item two

> A quoted line.

```
code line 1
code line 2
```

Trailing paragraph.''';

      final String? plainText = await _selectAllAndGetPlainText(tester, const MarkdownBody(data: doc));

      expect(plainText, isNotNull);
      expect(plainText, contains('Title\n\nFirst paragraph alpha.'));
      expect(plainText, contains('• item one\n\n• item two'));
      expect(plainText, contains('A quoted line.\n\ncode line 1\ncode line 2'));
      expect(plainText, contains('code line 1\ncode line 2\n\nTrailing paragraph.'));
    });

    testWidgets('preserves table cell and row separators', (WidgetTester tester) async {
      final String? plainText = await _selectAllAndGetPlainText(
        tester,
        const MarkdownBody(data: '| A | B |\n| --- | --- |\n| 1 | 2 |'),
      );

      expect(plainText, 'A B\n\n1 2');
    });

    testWidgets('supports partial cross-paragraph drag selection and copy', (WidgetTester tester) async {
      SelectedContent? content;
      String? clipboardText;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (MethodCall call) async {
        if (call.method == 'Clipboard.setData') {
          clipboardText = (call.arguments as Map<Object?, Object?>)['text'] as String?;
        }
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SelectionArea(
              onSelectionChanged: (SelectedContent? selected) => content = selected,
              child: const MarkdownBody(data: 'First paragraph alpha.\n\nSecond paragraph bravo.'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final Rect firstRect = tester.getRect(find.text('First paragraph alpha.', findRichText: true));
      final Rect secondRect = tester.getRect(find.text('Second paragraph bravo.', findRichText: true));

      final TestGesture gesture = await tester.startGesture(
        Offset(firstRect.center.dx, firstRect.center.dy),
        kind: PointerDeviceKind.mouse,
      );
      addTearDown(gesture.removePointer);
      await tester.pump();
      await gesture.moveTo(Offset(secondRect.center.dx, secondRect.center.dy));
      await gesture.up();
      await tester.pump();

      expect(content, isNotNull);
      expect(content!.plainText, contains('\n\n'));

      final SelectableRegionState region = tester.state<SelectableRegionState>(find.byType(SelectableRegion));
      // ignore: deprecated_member_use
      region.copySelection(SelectionChangedCause.keyboard);
      await tester.pump();
      expect(clipboardText, contains('\n\n'));
    });

    testWidgets('respects large TextScaler without dropping paragraph breaks or misclassifying wrapped lines', (
      WidgetTester tester,
    ) async {
      final String? plainText = await _selectAllAndGetPlainText(
        tester,
        const SingleChildScrollView(
          child: SizedBox(
            width: 240,
            child: MarkdownBody(data: 'Paragraph one with enough words to wrap cleanly.\n\nParagraph two.'),
          ),
        ),
        textScaler: const TextScaler.linear(2.5),
      );

      expect(plainText, 'Paragraph one with enough words to wrap cleanly.\n\nParagraph two.');
    });

    testWidgets('handles empty document cleanly', (WidgetTester tester) async {
      final String? emptyPlainText = await _selectAllAndGetPlainText(tester, const MarkdownBody(data: ''));
      expect(emptyPlainText, anyOf(isNull, isEmpty));
    });

    testWidgets('handles inline whitespace and extra blank lines without double spaces or newlines', (
      WidgetTester tester,
    ) async {
      final String? whitespacePlainText = await _selectAllAndGetPlainText(
        tester,
        const MarkdownBody(data: 'Hello  \nworld\n\n\n\nNext paragraph.'),
      );

      expect(whitespacePlainText, 'Hello\nworld\n\nNext paragraph.');
    });

    for (final bool joinSelectedBlocks in <bool>[true, false]) {
      testWidgets('scrolling Markdown preserves ListView laziness inside SelectionArea (join=$joinSelectedBlocks)', (
        WidgetTester tester,
      ) async {
        final String longDoc = List<String>.generate(400, (int i) => 'Paragraph $i').join('\n\n');
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                height: 600,
                child: SelectionArea(
                  child: Markdown(data: longDoc, joinSelectedBlocks: joinSelectedBlocks),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(RichText).evaluate().length, lessThan(100));
      });
    }

    testWidgets('works with Markdown(noScroll: true)', (WidgetTester tester) async {
      final String? noScrollText = await _selectAllAndGetPlainText(
        tester,
        const Markdown(noScroll: true, data: '# Heading\n\nBody paragraph.'),
      );
      expect(noScrollText, 'Heading\n\nBody paragraph.');
    });

    testWidgets('joinSelectedBlocks: false restores raw SelectionArea concatenation without wrapping', (
      WidgetTester tester,
    ) async {
      final String? plainText = await _selectAllAndGetPlainText(
        tester,
        const MarkdownBody(joinSelectedBlocks: false, data: 'First paragraph.\n\nSecond paragraph.'),
      );

      expect(plainText, 'First paragraph.Second paragraph.');
      // Only SelectionArea's root SelectionContainer + the 2 Text.rich containers exist (no extra wrapper).
      expect(find.byType(SelectionContainer), findsNWidgets(3));
    });

    testWidgets('toggling joinSelectedBlocks to false and updating data on mounted MarkdownBody updates copy output', (
      WidgetTester tester,
    ) async {
      SelectedContent? content;
      bool join = true;
      String markdownData = 'First paragraph.\n\nSecond paragraph.';
      late StateSetter update;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SelectionArea(
              onSelectionChanged: (SelectedContent? selected) => content = selected,
              child: StatefulBuilder(
                builder: (BuildContext context, StateSetter setState) {
                  update = setState;
                  return MarkdownBody(data: markdownData, joinSelectedBlocks: join);
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final SelectableRegionState region = tester.state<SelectableRegionState>(find.byType(SelectableRegion));
      region.selectAll();
      await tester.pump();
      expect(content?.plainText, 'First paragraph.\n\nSecond paragraph.');

      update(() => markdownData = 'Alpha\n\nBeta');
      await tester.pumpAndSettle();
      region.selectAll();
      await tester.pump();
      expect(content?.plainText, 'Alpha\n\nBeta');

      update(() => join = false);
      await tester.pumpAndSettle();
      expect(find.byType(SelectionContainer), findsNWidgets(3));
      region.selectAll();
      await tester.pump();
      expect(content?.plainText, 'AlphaBeta');
    });

    testWidgets('does not wrap or affect selectable: true or non-SelectionArea rendering', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: <Widget>[
                MarkdownBody(data: 'Plain paragraph.'),
                MarkdownBody(data: 'Selectable paragraph.', selectable: true),
              ],
            ),
          ),
        ),
      );

      expect(find.byType(SelectionContainer), findsNothing);
      expect(find.byType(SelectableText), findsOneWidget);
      expect(find.text('Plain paragraph.', findRichText: true), findsOneWidget);
    });
  });
}
