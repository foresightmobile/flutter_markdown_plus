// Copyright 2013 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:markdown/markdown.dart' as md;

import 'utils.dart';

class _TallSyntax extends md.InlineSyntax {
  _TallSyntax() : super('TALL');

  @override
  bool onMatch(md.InlineParser parser, Match match) {
    parser.addNode(md.Element.text('tall', ''));
    return true;
  }
}

class _TallBuilder extends MarkdownElementBuilder {
  @override
  Widget visitElementAfterWithContext(
    BuildContext context,
    md.Element element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) {
    return const Text.rich(
      WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: SizedBox(key: ValueKey<String>('tall'), width: 24, height: 80),
      ),
    );
  }
}

void main() => defineTests();

void defineTests() {
  group('MarkdownStyleSheet.strutStyle and leadingDistribution (#172, #109)', () {
    testWidgets('preserves 1.1.0 default strut behavior when strutStyle is omitted', (WidgetTester tester) async {
      const TextStyle pStyle = TextStyle(fontSize: 17, height: 1.6, leadingDistribution: TextLeadingDistribution.even);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DefaultTextHeightBehavior(
              textHeightBehavior: const TextHeightBehavior(
                applyHeightToFirstAscent: false,
                applyHeightToLastDescent: false,
              ),
              child: MarkdownBody(
                data: 'Hello',
                styleSheet: MarkdownStyleSheet(p: pStyle),
              ),
            ),
          ),
        ),
      );

      final Text text = tester.widget<Text>(find.byType(Text));
      expect(text.strutStyle, isNotNull);
      expect(text.strutStyle!.forceStrutHeight, isTrue);
      expect(text.strutStyle!.leadingDistribution, isNull);
    });

    testWidgets('propagates leadingDistribution onto StrutStyle when forceStrutHeight is false', (
      WidgetTester tester,
    ) async {
      const TextStyle pStyle = TextStyle(fontSize: 17, height: 1.6, leadingDistribution: TextLeadingDistribution.even);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MarkdownBody(
              data: 'Hello',
              forceStrutHeight: false,
              styleSheet: MarkdownStyleSheet(p: pStyle),
            ),
          ),
        ),
      );

      final Text text = tester.widget<Text>(find.byType(Text));
      expect(text.strutStyle, isNotNull);
      expect(text.strutStyle!.forceStrutHeight, isFalse);
      expect(text.strutStyle!.leadingDistribution, TextLeadingDistribution.even);
    });

    testWidgets(
      'StrutStyle.disabled matches plain Text.rich height and baseline under DefaultTextHeightBehavior (#172 repro)',
      (WidgetTester tester) async {
        const TextStyle pStyle = TextStyle(
          fontSize: 17,
          height: 1.6,
          leadingDistribution: TextLeadingDistribution.even,
        );
        const TextHeightBehavior heightBehavior = TextHeightBehavior(
          applyHeightToFirstAscent: false,
          applyHeightToLastDescent: false,
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: DefaultTextHeightBehavior(
                textHeightBehavior: heightBehavior,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text.rich(
                      TextSpan(text: 'Hello', style: pStyle),
                      key: ValueKey<String>('plain'),
                    ),
                    MarkdownBody(
                      key: const ValueKey<String>('default_md'),
                      data: 'Hello',
                      styleSheet: MarkdownStyleSheet(p: pStyle),
                    ),
                    MarkdownBody(
                      key: const ValueKey<String>('disabled_md'),
                      data: 'Hello',
                      styleSheet: MarkdownStyleSheet(p: pStyle, strutStyle: StrutStyle.disabled),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        final Size plainSize = tester.getSize(find.byKey(const ValueKey<String>('plain')));
        final Size defaultMdSize = tester.getSize(find.byKey(const ValueKey<String>('default_md')));
        final Size disabledMdSize = tester.getSize(find.byKey(const ValueKey<String>('disabled_md')));

        // Default forced strut keeps the full 1.6 * 17 ~= 27.2 line height, ignoring DefaultTextHeightBehavior.
        expect(defaultMdSize.height, greaterThan(plainSize.height + 4.0));

        // Opting out with StrutStyle.disabled removes the strut so height matches plain Text.rich.
        final Text disabledText = tester.widget<Text>(
          find.descendant(of: find.byKey(const ValueKey<String>('disabled_md')), matching: find.byType(Text)),
        );
        expect(disabledText.strutStyle, isNull);
        expect(disabledMdSize.height, closeTo(plainSize.height, 0.01));

        // Baseline must also match plain Text.rich rather than the forced-strut offset.
        final RenderBox plainBox = tester.renderObject<RenderBox>(find.byKey(const ValueKey<String>('plain')));
        final RenderBox defaultBox = tester.renderObject<RenderBox>(find.byKey(const ValueKey<String>('default_md')));
        final RenderBox disabledBox = tester.renderObject<RenderBox>(find.byKey(const ValueKey<String>('disabled_md')));

        final double plainBaseline = plainBox.getDryBaseline(const BoxConstraints(), TextBaseline.alphabetic)!;
        final double defaultBaseline = defaultBox.getDryBaseline(const BoxConstraints(), TextBaseline.alphabetic)!;
        final double disabledBaseline = disabledBox.getDryBaseline(const BoxConstraints(), TextBaseline.alphabetic)!;

        expect(defaultBaseline, greaterThan(plainBaseline + 1.5));
        expect(disabledBaseline, closeTo(plainBaseline, 0.01));
      },
    );

    testWidgets('StrutStyle.disabled matches SelectableText.rich height under DefaultTextStyle textHeightBehavior', (
      WidgetTester tester,
    ) async {
      const TextStyle pStyle = TextStyle(fontSize: 17, height: 1.6, leadingDistribution: TextLeadingDistribution.even);
      const TextHeightBehavior heightBehavior = TextHeightBehavior(
        applyHeightToFirstAscent: false,
        applyHeightToLastDescent: false,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DefaultTextStyle.merge(
              textHeightBehavior: heightBehavior,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const SelectableText.rich(
                    TextSpan(text: 'Hello', style: pStyle),
                    strutStyle: StrutStyle.disabled,
                    key: ValueKey<String>('plain_selectable'),
                  ),
                  MarkdownBody(
                    key: const ValueKey<String>('disabled_selectable_md'),
                    data: 'Hello',
                    selectable: true,
                    styleSheet: MarkdownStyleSheet(p: pStyle, strutStyle: StrutStyle.disabled),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      final Size plainSelectableSize = tester.getSize(find.byKey(const ValueKey<String>('plain_selectable')));
      final Size disabledSelectableMdSize = tester.getSize(
        find.byKey(const ValueKey<String>('disabled_selectable_md')),
      );
      final SelectableText disabledSelectableText = tester.widget<SelectableText>(
        find.descendant(
          of: find.byKey(const ValueKey<String>('disabled_selectable_md')),
          matching: find.byType(SelectableText),
        ),
      );
      expect(disabledSelectableText.strutStyle, equals(StrutStyle.disabled));
      expect(disabledSelectableMdSize.height, closeTo(plainSelectableSize.height, 0.01));
    });

    testWidgets('custom StrutStyle in MarkdownStyleSheet overrides generated strut (#109)', (
      WidgetTester tester,
    ) async {
      const StrutStyle customStrut = StrutStyle(
        fontSize: 22,
        height: 1.8,
        leading: 0.2,
        leadingDistribution: TextLeadingDistribution.even,
        forceStrutHeight: true,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MarkdownBody(
              data: 'Hello\n\n# Heading',
              styleSheet: MarkdownStyleSheet(strutStyle: customStrut),
            ),
          ),
        ),
      );

      final List<Text> texts = tester.widgetList<Text>(find.byType(Text)).toList();
      expect(texts, hasLength(2));
      for (final Text t in texts) {
        expect(t.strutStyle, equals(customStrut));
      }
    });

    testWidgets('custom StrutStyle with forceStrutHeight: true never clips inline WidgetSpan (#149)', (
      WidgetTester tester,
    ) async {
      const StrutStyle forcedCustom = StrutStyle(
        fontFamily: 'Roboto',
        fontSize: 12,
        height: 1.5,
        leadingDistribution: TextLeadingDistribution.even,
        forceStrutHeight: true,
      );

      for (final bool selectable in <bool>[false, true]) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: MarkdownBody(
                key: ValueKey<bool>(selectable),
                data: 'Before TALL after',
                selectable: selectable,
                styleSheet: MarkdownStyleSheet(p: const TextStyle(fontSize: 12, height: 1.5), strutStyle: forcedCustom),
                inlineSyntaxes: <md.InlineSyntax>[_TallSyntax()],
                builders: <String, MarkdownElementBuilder>{'tall': _TallBuilder()},
              ),
            ),
          ),
        );

        final Finder paragraph = find.byWidgetPredicate(
          (Widget w) => selectable
              ? w is SelectableText && (w.textSpan?.toPlainText() ?? '').startsWith('Before')
              : w is Text && (w.textSpan?.toPlainText() ?? '').startsWith('Before'),
        );
        expect(paragraph, findsOneWidget);
        final StrutStyle applied = selectable
            ? tester.widget<SelectableText>(paragraph).strutStyle!
            : tester.widget<Text>(paragraph).strutStyle!;
        expect(applied.forceStrutHeight, isFalse);
        expect(applied.fontFamily, 'Roboto');
        expect(applied.fontSize, 12);
        expect(applied.height, 1.5);
        expect(applied.leadingDistribution, TextLeadingDistribution.even);
        expect(tester.getSize(paragraph).height, greaterThanOrEqualTo(80));
      }
    });

    test('MarkdownStyleSheet equality, hashCode, copyWith, and merge handle strutStyle', () {
      const StrutStyle strutA = StrutStyle(fontSize: 16, height: 1.4);
      const StrutStyle strutB = StrutStyle(fontSize: 18, height: 1.6);

      final MarkdownStyleSheet a1 = MarkdownStyleSheet(strutStyle: strutA);
      final MarkdownStyleSheet a2 = MarkdownStyleSheet(strutStyle: strutA);
      final MarkdownStyleSheet b = MarkdownStyleSheet(strutStyle: strutB);
      final MarkdownStyleSheet disabled = MarkdownStyleSheet(strutStyle: StrutStyle.disabled);
      final MarkdownStyleSheet none = MarkdownStyleSheet();

      expect(a1, equals(a2));
      expect(a1.hashCode, equals(a2.hashCode));
      expect(a1, isNot(equals(b)));
      expect(a1.hashCode, isNot(equals(b.hashCode)));
      expect(disabled, isNot(equals(none)));

      expect(none.copyWith(strutStyle: strutA).strutStyle, equals(strutA));
      expect(a1.copyWith(p: const TextStyle(fontSize: 14)).strutStyle, equals(strutA));

      final ThemeData theme = ThemeData.light().copyWith(textTheme: textTheme);
      final MarkdownStyleSheet mergedDisabled = MarkdownStyleSheet.fromTheme(theme).merge(disabled);
      expect(mergedDisabled.strutStyle, equals(StrutStyle.disabled));
      final MarkdownStyleSheet mergedKeep = mergedDisabled.merge(MarkdownStyleSheet());
      expect(mergedKeep.strutStyle, equals(StrutStyle.disabled));
    });

    testWidgets('updating strutStyle on mounted MarkdownBody re-parses without losing state', (
      WidgetTester tester,
    ) async {
      StrutStyle? activeStrut;
      late StateSetter update;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                update = setState;
                return MarkdownBody(
                  key: const ValueKey<String>('md'),
                  data: 'Hello',
                  styleSheet: MarkdownStyleSheet(
                    p: const TextStyle(fontSize: 17, height: 1.6),
                    strutStyle: activeStrut,
                  ),
                );
              },
            ),
          ),
        ),
      );

      final State<StatefulWidget> initialState = tester.state(find.byKey(const ValueKey<String>('md')));
      expect(tester.widget<Text>(find.byType(Text)).strutStyle, isNotNull);

      update(() => activeStrut = StrutStyle.disabled);
      await tester.pump();
      expect(tester.state(find.byKey(const ValueKey<String>('md'))), same(initialState));
      expect(tester.widget<Text>(find.byType(Text)).strutStyle, isNull);

      const StrutStyle custom = StrutStyle(fontSize: 20, height: 1.5);
      update(() => activeStrut = custom);
      await tester.pump();
      expect(tester.widget<Text>(find.byType(Text)).strutStyle, equals(custom));
    });
  });
}
