// Copyright 2013 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_test/flutter_test.dart';

double _contrastRatio(Color foreground, Color background) {
  final double l1 = foreground.computeLuminance();
  final double l2 = background.computeLuminance();
  final double lighter = math.max(l1, l2);
  final double darker = math.min(l1, l2);
  return (lighter + 0.05) / (darker + 0.05);
}

Color? _findLinkSpanColor(WidgetTester tester, String linkText) {
  final Iterable<Text> textWidgets = tester.widgetList<Text>(find.byType(Text));
  for (final Text textWidget in textWidgets) {
    final InlineSpan? rootSpan = textWidget.textSpan;
    if (rootSpan == null) {
      continue;
    }
    Color? foundColor;
    rootSpan.visitChildren((InlineSpan span) {
      if (span is TextSpan && span.text == linkText) {
        foundColor = span.style?.color;
        return false;
      }
      return true;
    });
    if (foundColor != null) {
      return foundColor;
    }
  }
  return null;
}

ThemeData _withTypography(ThemeData theme) {
  final TextTheme geometry = Typography.material2021().englishLike;
  final TextTheme colors = theme.brightness == Brightness.dark
      ? Typography.material2021().white
      : Typography.material2021().black;
  return theme.copyWith(textTheme: geometry.merge(colors).merge(theme.textTheme));
}

void main() => defineTests();

void defineTests() {
  group('Theme link colour (#121)', () {
    testWidgets('fromTheme and largeFromTheme use colorScheme.primary in light theme', (WidgetTester tester) async {
      final ThemeData defaultLight = _withTypography(ThemeData.light());
      final ThemeData seededLight = _withTypography(
        ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00695C)), useMaterial3: true),
      );

      for (final ThemeData theme in <ThemeData>[defaultLight, seededLight]) {
        final MarkdownStyleSheet standard = MarkdownStyleSheet.fromTheme(theme);
        final MarkdownStyleSheet large = MarkdownStyleSheet.largeFromTheme(theme);

        expect(standard.a?.color, theme.colorScheme.primary);
        expect(large.a?.color, theme.colorScheme.primary);
        expect(standard.a?.color, isNot(Colors.blue));
        expect(large.a?.color, isNot(Colors.blue));
      }
    });

    testWidgets('fromTheme and largeFromTheme use colorScheme.primary in dark theme with legible contrast', (
      WidgetTester tester,
    ) async {
      final ThemeData lightTheme = _withTypography(ThemeData.light());
      final ThemeData defaultDark = _withTypography(ThemeData.dark());
      final ThemeData seededDark = _withTypography(
        ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2962FF), brightness: Brightness.dark),
          useMaterial3: true,
        ),
      );
      final ThemeData customDark = _withTypography(
        ThemeData(
          brightness: Brightness.dark,
          colorScheme: const ColorScheme.dark(primary: Color(0xFF80CBC4), surface: Color(0xFF121212)),
        ),
      );

      for (final ThemeData theme in <ThemeData>[defaultDark, seededDark, customDark]) {
        final MarkdownStyleSheet standard = MarkdownStyleSheet.fromTheme(theme);
        final MarkdownStyleSheet large = MarkdownStyleSheet.largeFromTheme(theme);

        expect(standard.a?.color, theme.colorScheme.primary);
        expect(large.a?.color, theme.colorScheme.primary);
        expect(standard.a?.color, isNot(Colors.blue));
        expect(large.a?.color, isNot(Colors.blue));
        expect(standard.a?.color, isNot(lightTheme.colorScheme.primary));
        expect(_contrastRatio(standard.a!.color!, theme.colorScheme.surface), greaterThanOrEqualTo(4.5));
      }
    });

    testWidgets('rendered link TextSpan uses colorScheme.primary in light theme', (WidgetTester tester) async {
      addTearDown(() async {
        await tester.pumpWidget(const SizedBox.shrink());
      });

      final ThemeData seededLight = ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00695C)),
        useMaterial3: true,
      );

      for (final ThemeData theme in <ThemeData>[ThemeData.light(), seededLight]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: const Scaffold(body: MarkdownBody(data: 'Visit [example](https://example.com)')),
          ),
        );
        await tester.pumpAndSettle();
        expect(_findLinkSpanColor(tester, 'example'), theme.colorScheme.primary);

        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Scaffold(
              body: Builder(
                builder: (BuildContext context) {
                  return Markdown(
                    data: 'Visit [large link](https://example.com)',
                    styleSheet: MarkdownStyleSheet.largeFromTheme(Theme.of(context)),
                  );
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(_findLinkSpanColor(tester, 'large link'), theme.colorScheme.primary);
      }
    });

    testWidgets('rendered link TextSpan uses colorScheme.primary in dark theme', (WidgetTester tester) async {
      addTearDown(() async {
        await tester.pumpWidget(const SizedBox.shrink());
      });

      final ThemeData seededDark = ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2962FF), brightness: Brightness.dark),
        useMaterial3: true,
      );
      final ThemeData customDark = ThemeData(
        brightness: Brightness.dark,
        colorScheme: const ColorScheme.dark(primary: Color(0xFFFFB74D), surface: Color(0xFF121212)),
      );

      for (final ThemeData darkTheme in <ThemeData>[ThemeData.dark(), seededDark, customDark]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData.light(),
            darkTheme: darkTheme,
            themeMode: ThemeMode.dark,
            home: const Scaffold(body: MarkdownBody(data: 'Visit [dark link](https://example.com)')),
          ),
        );
        await tester.pumpAndSettle();
        final Color? renderedColor = _findLinkSpanColor(tester, 'dark link');
        expect(renderedColor, darkTheme.colorScheme.primary);
        expect(renderedColor, isNot(Colors.blue));
        expect(_contrastRatio(renderedColor!, darkTheme.colorScheme.surface), greaterThanOrEqualTo(4.5));

        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData.light(),
            darkTheme: darkTheme,
            themeMode: ThemeMode.dark,
            home: Scaffold(
              body: Builder(
                builder: (BuildContext context) {
                  return Markdown(
                    data: 'Visit [dark large link](https://example.com)',
                    styleSheet: MarkdownStyleSheet.largeFromTheme(Theme.of(context)),
                  );
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final Color? renderedLargeColor = _findLinkSpanColor(tester, 'dark large link');
        expect(renderedLargeColor, darkTheme.colorScheme.primary);
        expect(renderedLargeColor, isNot(Colors.blue));
      }
    });

    testWidgets('fromCupertinoTheme preserves CupertinoColors.link for light and dark', (WidgetTester tester) async {
      const CupertinoThemeData lightCupertino = CupertinoThemeData(brightness: Brightness.light);
      const CupertinoThemeData darkCupertino = CupertinoThemeData(brightness: Brightness.dark);

      expect(MarkdownStyleSheet.fromCupertinoTheme(lightCupertino).a?.color, CupertinoColors.link.color);
      expect(MarkdownStyleSheet.fromCupertinoTheme(darkCupertino).a?.color, CupertinoColors.link.darkColor);
    });
  });
}
