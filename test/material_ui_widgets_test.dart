// Copyright 2013 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart' as cui;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:material_ui/material_ui.dart' as mui;

void main() => defineTests();

// A distinctive primary colour, so that values taken from a default theme stand out.
const Color _primary = Color(0xFFFF8800);
const Color _lightPrimary = Color(0xFF00695C);
const Color _legacyPrimary = Color(0xFF1E88E5);

const String _data = '''
Hello **world** and [example](https://example.com)

- [x] done
- [ ] todo

```
code that is long enough to need a horizontal scrollbar code that is long enough to need a horizontal scrollbar
```
''';

Widget _materialUiApp(Widget home, {Brightness brightness = Brightness.dark}) => mui.MaterialApp(
  theme: mui.ThemeData(colorScheme: const mui.ColorScheme.light(primary: _lightPrimary)),
  darkTheme: mui.ThemeData(colorScheme: const mui.ColorScheme.dark(primary: _primary)),
  themeMode: brightness == Brightness.dark ? mui.ThemeMode.dark : mui.ThemeMode.light,
  home: mui.Scaffold(body: home),
);

Widget _legacyApp(Widget home, {Brightness brightness = Brightness.dark}) => MaterialApp(
  theme: ThemeData(colorScheme: const ColorScheme.light(primary: _lightPrimary)),
  darkTheme: ThemeData(colorScheme: const ColorScheme.dark(primary: _primary)),
  themeMode: brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light,
  home: Scaffold(body: home),
);

EditableText _firstEditableText(WidgetTester tester) => tester.widget<EditableText>(find.byType(EditableText).first);

Color? _scrollbarThumbColor(WidgetTester tester) {
  for (final CustomPaint paint in tester.widgetList<CustomPaint>(find.byType(CustomPaint))) {
    final CustomPainter? painter = paint.foregroundPainter;
    if (painter is ScrollbarPainter) {
      return painter.color;
    }
  }
  return null;
}

Color? _findLinkColor(WidgetTester tester, String linkText) {
  final Iterable<InlineSpan> rootSpans = <InlineSpan>[
    ...tester.widgetList<RichText>(find.byType(RichText)).map((RichText w) => w.text),
    ...tester.widgetList<SelectableText>(find.byType(SelectableText)).map((SelectableText w) => w.textSpan).nonNulls,
    ...tester
        .widgetList<mui.SelectableText>(find.byType(mui.SelectableText))
        .map((mui.SelectableText w) => w.textSpan)
        .nonNulls,
  ];
  for (final InlineSpan rootSpan in rootSpans) {
    Color? found;
    rootSpan.visitChildren((InlineSpan span) {
      if (span is TextSpan && span.text == linkText) {
        found = span.style?.color;
        return false;
      }
      return true;
    });
    if (found != null) {
      return found;
    }
  }
  return null;
}

Future<void> _openContextMenu(WidgetTester tester) async {
  await tester.longPress(find.byType(EditableText).first);
  await tester.pumpAndSettle();
}

class _WrapHeadingBuilder extends MarkdownElementBuilder {
  _WrapHeadingBuilder(this.wrapperKey);

  final Key wrapperKey;

  @override
  Widget? wrapBlockWidget(BuildContext context, md.Element element, Widget child) {
    return Container(key: wrapperKey, child: child);
  }
}

void defineTests() {
  group('material_ui app', () {
    for (final Brightness brightness in Brightness.values) {
      final Color expectedPrimary = brightness == Brightness.dark ? _primary : _lightPrimary;

      testWidgets('default style sheet follows ${brightness.name} material_ui theme', (WidgetTester tester) async {
        await tester.pumpWidget(
          _materialUiApp(const MarkdownBody(data: _data, selectable: true), brightness: brightness),
        );
        final mui.ThemeData theme = mui.Theme.of(tester.element(find.byType(MarkdownBody)));
        expect(theme.brightness, brightness);

        expect(_firstEditableText(tester).style.color, theme.textTheme.bodyMedium!.color);
        expect(_findLinkColor(tester, 'example'), expectedPrimary);

        // Task-list checkboxes are widgets-layer icons coloured by the style sheet.
        final List<Icon> icons = tester.widgetList<Icon>(find.byType(Icon)).toList();
        expect(icons.map((Icon icon) => icon.icon), <IconData>[Icons.check_box, Icons.check_box_outline_blank]);
        expect(icons.map((Icon icon) => icon.color), everyElement(theme.primaryColor));
      });

      testWidgets('explicit fromMaterialUiTheme & largeFromMaterialUiTheme follow ${brightness.name} theme', (
        WidgetTester tester,
      ) async {
        await tester.pumpWidget(
          _materialUiApp(
            Builder(
              builder: (BuildContext context) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  MarkdownBody(
                    data: '> quote\n\n[standard](https://example.com)',
                    styleSheet: MarkdownStyleSheet.fromMaterialUiTheme(mui.Theme.of(context)),
                  ),
                  MarkdownBody(
                    data: '# Big\n\n[large](https://example.com)',
                    styleSheet: MarkdownStyleSheet.largeFromMaterialUiTheme(mui.Theme.of(context)),
                  ),
                ],
              ),
            ),
            brightness: brightness,
          ),
        );
        final mui.ThemeData theme = mui.Theme.of(tester.element(find.byType(MarkdownBody).first));

        final DecoratedBox quote = tester.widget(
          find.descendant(of: find.byType(MarkdownBody).first, matching: find.byType(DecoratedBox)).first,
        );
        final BoxDecoration decoration = quote.decoration as BoxDecoration;
        expect(decoration.color, theme.colorScheme.surfaceContainerHighest);
        expect((decoration.border! as Border).left.color, expectedPrimary);
        expect(
          tester.widget<RichText>(find.byType(RichText).first).text.style!.color,
          theme.textTheme.bodyMedium!.color,
        );
        expect(_findLinkColor(tester, 'standard'), expectedPrimary);
        expect(_findLinkColor(tester, 'large'), expectedPrimary);
      });

      testWidgets('code block & wide table scrollbars use material_ui in ${brightness.name} mode', (
        WidgetTester tester,
      ) async {
        await tester.pumpWidget(_legacyApp(const MarkdownBody(data: _data), brightness: brightness));
        final Color? legacyThumb = _scrollbarThumbColor(tester);

        await tester.pumpWidget(_materialUiApp(const MarkdownBody(data: _data), brightness: brightness));
        expect(find.byType(mui.Scrollbar), findsOneWidget);
        expect(find.byType(Scrollbar), findsNothing);
        expect(legacyThumb, isNotNull);
        expect(_scrollbarThumbColor(tester), legacyThumb);

        for (final TableColumnWidth width in <TableColumnWidth>[
          const FixedColumnWidth(180),
          const IntrinsicColumnWidth(),
        ]) {
          await tester.pumpWidget(
            _materialUiApp(
              Markdown(
                data: '|col1|col2|col3|\n|-|-|-|\n|wide cell 1|wide cell 2|wide cell 3|',
                styleSheet: MarkdownStyleSheet(tableColumnWidth: width),
              ),
              brightness: brightness,
            ),
          );
          expect(find.byType(mui.Scrollbar), findsOneWidget);
          expect(find.byType(Scrollbar), findsNothing);
        }
      });
    }

    testWidgets('selectable text uses material_ui and its theme', (WidgetTester tester) async {
      await tester.pumpWidget(_materialUiApp(const MarkdownBody(data: _data, selectable: true)));

      expect(find.byType(mui.SelectableText), findsWidgets);
      expect(find.byType(SelectableText), findsNothing);

      final EditableText editable = _firstEditableText(tester);
      expect(editable.cursorColor, _primary);
      expect(editable.selectionColor, _primary.withValues(alpha: 0.4));
      // The selection handles come from material_ui, so they are painted with its theme.
      expect(editable.selectionControls, same(mui.materialTextSelectionHandleControls));
    });

    testWidgets('Markdown ListView allows independent horizontal drag on wide code block under material_ui', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_materialUiApp(const Markdown(data: _data)));

      final Scrollable horizontalScrollable = tester.widget<Scrollable>(
        find.descendant(of: find.byType(mui.Scrollbar), matching: find.byType(Scrollable)),
      );
      expect(horizontalScrollable.axisDirection, AxisDirection.right);

      final ScrollableState state = tester.state<ScrollableState>(
        find.descendant(of: find.byType(mui.Scrollbar), matching: find.byType(Scrollable)),
      );
      expect(state.position.maxScrollExtent, greaterThan(0));
      await tester.drag(find.byType(mui.Scrollbar), const Offset(-100, 0));
      await tester.pumpAndSettle();
      expect(state.position.pixels, greaterThan(0));
    });

    testWidgets(
      'context menu opens without missing localizations',
      (WidgetTester tester) async {
        await tester.pumpWidget(_materialUiApp(const MarkdownBody(data: _data, selectable: true)));
        await _openContextMenu(tester);

        expect(tester.takeException(), isNull);
        expect(find.byType(mui.AdaptiveTextSelectionToolbar), findsOneWidget);
        expect(find.byType(AdaptiveTextSelectionToolbar), findsNothing);
      },
      variant: const TargetPlatformVariant(<TargetPlatform>{
        TargetPlatform.android,
        TargetPlatform.iOS,
        TargetPlatform.macOS,
        TargetPlatform.linux,
      }),
    );

    testWidgets('selectable footnote superscript preserves sups FontFeature and link recognizer under material_ui', (
      WidgetTester tester,
    ) async {
      String? tappedHref;
      await tester.pumpWidget(
        _materialUiApp(
          MarkdownBody(
            data: 'Foo[^a]\n\n[^a]: Bar',
            selectable: true,
            onTapLink: (String text, String? href, String title) => tappedHref = href,
          ),
        ),
      );

      final Iterable<mui.SelectableText> selectables = tester.widgetList<mui.SelectableText>(
        find.byType(mui.SelectableText),
      );
      expect(selectables, isNotEmpty);
      final TextSpan rootSpan = selectables.first.textSpan!;
      expect(rootSpan.toPlainText(), 'Foo1');

      final TextSpan supSpan = rootSpan.children![1] as TextSpan;
      expect(supSpan.style?.fontFeatures?.any((FontFeature f) => f.feature == 'sups'), isTrue);
      expect(supSpan.recognizer, isNotNull);
      // Verify the recognizer stays wired.
      (supSpan.recognizer! as dynamic).onTap();
      expect(tappedHref, '#fn-a');
    });

    testWidgets('1.2.0 features interact cleanly with standalone material_ui MaterialApp', (WidgetTester tester) async {
      SelectedContent? selectedContent;
      const Key headingKey = ValueKey<String>('wrapped-h1');

      await tester.pumpWidget(
        _materialUiApp(
          mui.SelectionArea(
            onSelectionChanged: (SelectedContent? content) => selectedContent = content,
            child: MarkdownBody(
              data: '# Heading\n\nFirst paragraph.\n\nSecond paragraph.',
              builders: <String, MarkdownElementBuilder>{'h1': _WrapHeadingBuilder(headingKey)},
              paragraphDirectionBuilder: (InlineSpan span) =>
                  span.toPlainText().contains('Second') ? TextDirection.rtl : TextDirection.ltr,
              fitContent: false,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // wrapBlockWidget
      expect(find.byKey(headingKey), findsOneWidget);

      // paragraphDirectionBuilder (non-selectable)
      final Wrap secondWrap = tester.widget<Wrap>(
        find.ancestor(of: find.text('Second paragraph.', findRichText: true), matching: find.byType(Wrap)),
      );
      final Directionality secondDir = tester.widget<Directionality>(
        find.ancestor(of: find.byWidget(secondWrap), matching: find.byType(Directionality)).first,
      );
      expect(secondDir.textDirection, TextDirection.rtl);

      // SelectionArea multi-block copy separators
      final SelectableRegionState region = tester.state<SelectableRegionState>(find.byType(SelectableRegion));
      region.selectAll();
      await tester.pump();
      expect(selectedContent?.plainText, 'Heading\n\nFirst paragraph.\n\nSecond paragraph.');

      // strutStyle + paragraphDirectionBuilder with selectable: true (mui.SelectableText)
      const StrutStyle customStrut = StrutStyle(fontSize: 22, forceStrutHeight: false);
      await tester.pumpWidget(
        _materialUiApp(
          Builder(
            builder: (BuildContext context) => MarkdownBody(
              data: 'First LTR.\n\nSecond RTL.',
              selectable: true,
              fitContent: false,
              styleSheet: MarkdownStyleSheet.fromMaterialUiTheme(mui.Theme.of(context))
                  .copyWith(strutStyle: customStrut),
              paragraphDirectionBuilder: (InlineSpan span) =>
                  span.toPlainText().contains('RTL') ? TextDirection.rtl : TextDirection.ltr,
            ),
          ),
        ),
      );

      final List<mui.SelectableText> texts = tester
          .widgetList<mui.SelectableText>(find.byType(mui.SelectableText))
          .toList();
      expect(texts, hasLength(2));
      expect(texts[0].strutStyle, customStrut);
      expect(texts[1].strutStyle, customStrut);

      final Directionality rtlDir = tester.widget<Directionality>(
        find.ancestor(of: find.byWidget(texts[1]), matching: find.byType(Directionality)).first,
      );
      expect(rtlDir.textDirection, TextDirection.rtl);

      // StrutStyle.disabled propagates to mui.SelectableText
      await tester.pumpWidget(
        _materialUiApp(
          Builder(
            builder: (BuildContext context) => MarkdownBody(
              data: 'Disabled strut.',
              selectable: true,
              styleSheet: MarkdownStyleSheet.fromMaterialUiTheme(mui.Theme.of(context))
                  .copyWith(strutStyle: StrutStyle.disabled),
            ),
          ),
        ),
      );
      expect(tester.widget<mui.SelectableText>(find.byType(mui.SelectableText)).strutStyle, StrutStyle.disabled);
    });
  });

  group('legacy app & nested mixed themes', () {
    for (final Brightness brightness in Brightness.values) {
      testWidgets('keeps legacy widgets in ${brightness.name} mode', (WidgetTester tester) async {
        await tester.pumpWidget(_legacyApp(const MarkdownBody(data: _data, selectable: true), brightness: brightness));

        expect(find.byType(SelectableText), findsWidgets);
        expect(find.byType(mui.SelectableText), findsNothing);
        expect(find.byType(Scrollbar), findsOneWidget);
        expect(find.byType(mui.Scrollbar), findsNothing);

        final ThemeData theme = Theme.of(tester.element(find.byType(MarkdownBody)));
        expect(_firstEditableText(tester).style.color, theme.textTheme.bodyMedium!.color);
        expect(_firstEditableText(tester).selectionControls, same(materialTextSelectionHandleControls));

        await _openContextMenu(tester);
        expect(tester.takeException(), isNull);
        expect(find.byType(AdaptiveTextSelectionToolbar), findsOneWidget);
        expect(find.byType(mui.AdaptiveTextSelectionToolbar), findsNothing);
      });
    }

    testWidgets('legacy MaterialApp with nested material_ui Theme picks mui.Theme and keeps legacy context menu', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _legacyApp(
          mui.Theme(
            data: mui.ThemeData(colorScheme: const mui.ColorScheme.dark(primary: _primary)),
            child: const MarkdownBody(data: _data, selectable: true),
          ),
        ),
      );

      expect(find.byType(mui.SelectableText), findsWidgets);
      expect(find.byType(SelectableText), findsNothing);
      expect(find.byType(mui.Scrollbar), findsOneWidget);
      expect(_firstEditableText(tester).cursorColor, _primary);

      // Only the legacy localizations exist, so the toolbar must stay legacy.
      await _openContextMenu(tester);
      expect(tester.takeException(), isNull);
      expect(find.byType(AdaptiveTextSelectionToolbar), findsOneWidget);
      expect(find.byType(mui.AdaptiveTextSelectionToolbar), findsNothing);
    });

    testWidgets('material_ui MaterialApp with nested legacy Theme picks legacy Theme and keeps mui context menu', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _materialUiApp(
          Theme(
            data: ThemeData(colorScheme: const ColorScheme.dark(primary: _legacyPrimary)),
            child: const MarkdownBody(data: _data, selectable: true),
          ),
        ),
      );

      expect(find.byType(SelectableText), findsWidgets);
      expect(find.byType(mui.SelectableText), findsNothing);
      expect(find.byType(Scrollbar), findsOneWidget);
      expect(_firstEditableText(tester).selectionControls, same(materialTextSelectionHandleControls));
      expect(_findLinkColor(tester, 'example'), _legacyPrimary);

      // Only material_ui localizations exist, so the toolbar must stay material_ui.
      await _openContextMenu(tester);
      expect(tester.takeException(), isNull);
      expect(find.byType(mui.AdaptiveTextSelectionToolbar), findsOneWidget);
      expect(find.byType(AdaptiveTextSelectionToolbar), findsNothing);
    });
  });

  group('cupertino_ui and legacy CupertinoApp', () {
    for (final Brightness brightness in Brightness.values) {
      final Color expectedLink = brightness == Brightness.dark
          ? CupertinoColors.link.darkColor
          : CupertinoColors.link.color;

      testWidgets('cui.CupertinoApp ${brightness.name} with .cupertino (and .platform on Apple OS)', (
        WidgetTester tester,
      ) async {
        Widget app({required bool selectable, required MarkdownStyleSheetBaseTheme baseTheme}) => cui.CupertinoApp(
          theme: cui.CupertinoThemeData(brightness: brightness, primaryColor: _primary),
          home: cui.CupertinoPageScaffold(
            child: MarkdownBody(
              key: ValueKey<String>('$selectable-${baseTheme.name}'),
              data: '[link](https://flutter.dev)\n\n- [x] done',
              selectable: selectable,
              styleSheetTheme: baseTheme,
            ),
          ),
        );

        final List<MarkdownStyleSheetBaseTheme> baseThemes = <MarkdownStyleSheetBaseTheme>[
          MarkdownStyleSheetBaseTheme.cupertino,
          if (Platform.isIOS || Platform.isMacOS) MarkdownStyleSheetBaseTheme.platform,
        ];
        for (final MarkdownStyleSheetBaseTheme baseTheme in baseThemes) {
          await tester.pumpWidget(app(selectable: false, baseTheme: baseTheme));
          expect(_findLinkColor(tester, 'link')!.toARGB32(), expectedLink.toARGB32());
          expect(tester.widget<Icon>(find.byType(Icon)).color!.toARGB32(), _primary.toARGB32());
        }

        await tester.pumpWidget(app(selectable: true, baseTheme: MarkdownStyleSheetBaseTheme.cupertino));
        expect(find.byType(mui.SelectableText), findsWidgets);
        expect(_firstEditableText(tester).cursorColor.toARGB32(), _primary.toARGB32());

        await _openContextMenu(tester);
        expect(tester.takeException(), isNull);
        expect(find.byType(mui.AdaptiveTextSelectionToolbar), findsOneWidget);
      }, variant: const TargetPlatformVariant(<TargetPlatform>{TargetPlatform.iOS, TargetPlatform.macOS}));

      testWidgets('legacy CupertinoApp ${brightness.name} keeps legacy widgets', (WidgetTester tester) async {
        await tester.pumpWidget(
          CupertinoApp(
            theme: CupertinoThemeData(brightness: brightness, primaryColor: _legacyPrimary),
            home: const CupertinoPageScaffold(
              child: MarkdownBody(
                data: '[link](https://flutter.dev)\n\n- [x] done',
                selectable: true,
                styleSheetTheme: MarkdownStyleSheetBaseTheme.cupertino,
              ),
            ),
          ),
        );

        expect(find.byType(SelectableText), findsWidgets);
        expect(find.byType(mui.SelectableText), findsNothing);
        expect(_findLinkColor(tester, 'link')!.toARGB32(), expectedLink.toARGB32());
        expect(tester.widget<Icon>(find.byType(Icon)).color!.toARGB32(), _legacyPrimary.toARGB32());

        await _openContextMenu(tester);
        expect(tester.takeException(), isNull);
        expect(find.byType(AdaptiveTextSelectionToolbar), findsOneWidget);
      }, variant: const TargetPlatformVariant(<TargetPlatform>{TargetPlatform.iOS, TargetPlatform.macOS}));
    }

    testWidgets('cui.CupertinoApp .platform follows host OS (Cupertino on Apple, Material elsewhere)', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const cui.CupertinoApp(
          theme: cui.CupertinoThemeData(brightness: Brightness.dark, primaryColor: _primary),
          home: cui.CupertinoPageScaffold(
            child: MarkdownBody(
              data: '[link](https://flutter.dev)\n\n> quote',
              styleSheetTheme: MarkdownStyleSheetBaseTheme.platform,
            ),
          ),
        ),
      );

      final Color linkColor = _findLinkColor(tester, 'link')!;
      if (Platform.isIOS || Platform.isMacOS) {
        expect(linkColor.toARGB32(), CupertinoColors.link.darkColor.toARGB32());
      } else {
        final mui.ThemeData derivedMaterial = mui.Theme.of(tester.element(find.byType(MarkdownBody)));
        expect(linkColor.toARGB32(), derivedMaterial.colorScheme.primary.toARGB32());
      }
    });
  });
}
