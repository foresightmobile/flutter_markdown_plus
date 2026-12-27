// Copyright 2013 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:material_ui/material_ui.dart' as mui;

import 'utils.dart';

void main() => defineTests();

void defineTests() {
  group('Scrollable', () {
    testWidgets('code block', (WidgetTester tester) async {
      const String data = "```\nvoid main() {\n  print('Hello World!');\n}\n```";

      await tester.pumpWidget(
        boilerplate(
          const MediaQuery(
            data: MediaQueryData(),
            child: MarkdownBody(data: data),
          ),
        ),
      );

      final Iterable<Widget> widgets = tester.allWidgets;
      final Iterable<SingleChildScrollView> scrollViews = widgets.whereType<SingleChildScrollView>();
      expect(scrollViews, isNotEmpty);
      expect(scrollViews.first.controller, isNotNull);
    });

    testWidgets('two code blocks use different scroll controllers', (WidgetTester tester) async {
      const String data =
          "```\nvoid main() {\n  print('Hello World!');\n}\n```"
          '\n'
          "```\nvoid main() {\n  print('Hello World!');\n}\n```";

      await tester.pumpWidget(
        boilerplate(
          const MediaQuery(
            data: MediaQueryData(),
            child: MarkdownBody(data: data),
          ),
        ),
      );

      final Iterable<Widget> widgets = tester.allWidgets;
      final Iterable<SingleChildScrollView> scrollViews = widgets.whereType<SingleChildScrollView>();
      expect(scrollViews, hasLength(2));
      expect(scrollViews.first.controller, isNotNull);
      expect(scrollViews.last.controller, isNotNull);
      expect(scrollViews.first.controller, isNot(equals(scrollViews.last.controller)));
    });

    // Regression test for #63: a single ScrollController shared by every code
    // block is attached to more than one ScrollPosition as soon as the markdown
    // holds two or more `pre` blocks, so the first horizontal scroll throws
    // "The provided ScrollController is attached to more than one ScrollPosition."
    // Each code block must own its controller and scroll on its own. The bug was
    // reported on macOS and Windows, where the scrollbar is interactive and the
    // assertion runs; the default test platform (android) suppresses it, so the
    // theme platform is set to match.
    testWidgets('multiple code blocks scroll horizontally independently (#63)', (WidgetTester tester) async {
      final String data = '```\n${'a' * 400}\n```\n\n```\n${'b' * 400}\n```';

      await tester.pumpWidget(
        boilerplate(
          Theme(
            data: ThemeData(platform: TargetPlatform.macOS),
            child: MediaQuery(
              data: const MediaQueryData(size: Size(400, 600)),
              child: MarkdownBody(data: data),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);

      final List<SingleChildScrollView> scrollViews = tester.allWidgets.whereType<SingleChildScrollView>().toList();
      expect(scrollViews, hasLength(2));

      // Scroll the first code block horizontally; the reported crash fires here.
      await tester.drag(find.byType(SingleChildScrollView).first, const Offset(-200, 0));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // The second code block must not have moved. This is what makes the two
      // blocks independent rather than merely separately addressed, and it is
      // the only part of this test that would catch a shared controller on
      // TargetPlatform.android, where the Scrollbar assertion is suppressed.
      expect(scrollViews[0].controller!.position.pixels, greaterThan(0.0));
      expect(scrollViews[1].controller!.position.pixels, 0.0);

      await tester.drag(find.byType(SingleChildScrollView).last, const Offset(-150, 0));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(scrollViews[1].controller!.position.pixels, greaterThan(0.0));

      // Each code block owns its own controller.
      expect(scrollViews[0].controller, isNotNull);
      expect(scrollViews[1].controller, isNotNull);
      expect(scrollViews[0].controller, isNot(same(scrollViews[1].controller)));
    });

    testWidgets('controller', (WidgetTester tester) async {
      final ScrollController controller = ScrollController(initialScrollOffset: 209.0);
      addTearDown(controller.dispose);

      await tester.pumpWidget(boilerplate(Markdown(controller: controller, data: '')));

      double realOffset() {
        return tester.state<ScrollableState>(find.byType(Scrollable)).position.pixels;
      }

      expect(controller.offset, equals(209.0));
      expect(realOffset(), equals(controller.offset));
    });

    testWidgets('Scrollable wrapping', (WidgetTester tester) async {
      await tester.pumpWidget(boilerplate(const Markdown(data: '')));

      final List<Widget> widgets = selfAndDescendantWidgetsOf(find.byType(Markdown), tester).toList();
      expectWidgetTypes(widgets.take(2), <Type>[Markdown, ListView]);
      expectWidgetTypes(widgets.reversed.take(2).toList().reversed, <Type>[SliverPadding, SliverList]);
    });

    testWidgets('table with fixed column width', (WidgetTester tester) async {
      const String data =
          '|Header 1|Header 2|Header 3|'
          '\n|-----|-----|-----|'
          '\n|Col 1|Col 2|Col 3|';
      await tester.pumpWidget(
        boilerplate(
          MediaQuery(
            data: const MediaQueryData(),
            child: MarkdownBody(
              data: data,
              styleSheet: MarkdownStyleSheet(tableColumnWidth: const FixedColumnWidth(150)),
            ),
          ),
        ),
      );

      final Iterable<Widget> widgets = tester.allWidgets;
      final Iterable<SingleChildScrollView> scrollViews = widgets.whereType<SingleChildScrollView>();
      expect(scrollViews, isNotEmpty);
      expect(scrollViews.first.controller, isNotNull);
    });

    testWidgets('table with intrinsic column width', (WidgetTester tester) async {
      const String data =
          '|Header 1|Header 2|Header 3|'
          '\n|-----|-----|-----|'
          '\n|Col 1|Col 2|Col 3|';
      await tester.pumpWidget(
        boilerplate(
          MediaQuery(
            data: const MediaQueryData(),
            child: MarkdownBody(
              data: data,
              styleSheet: MarkdownStyleSheet(tableColumnWidth: const IntrinsicColumnWidth()),
            ),
          ),
        ),
      );

      final Iterable<Widget> widgets = tester.allWidgets;
      final Iterable<SingleChildScrollView> scrollViews = widgets.whereType<SingleChildScrollView>();
      expect(scrollViews, isNotEmpty);
      expect(scrollViews.first.controller, isNotNull);
    });

    testWidgets('two tables use different scroll controllers', (WidgetTester tester) async {
      const String data =
          '|Header 1|Header 2|Header 3|'
          '\n|-----|-----|-----|'
          '\n|Col 1|Col 2|Col 3|'
          '\n'
          '\n|Header 1|Header 2|Header 3|'
          '\n|-----|-----|-----|'
          '\n|Col 1|Col 2|Col 3|';

      await tester.pumpWidget(
        boilerplate(
          MediaQuery(
            data: const MediaQueryData(),
            child: MarkdownBody(
              data: data,
              styleSheet: MarkdownStyleSheet(tableColumnWidth: const FixedColumnWidth(150)),
            ),
          ),
        ),
      );

      final Iterable<Widget> widgets = tester.allWidgets;
      final Iterable<SingleChildScrollView> scrollViews = widgets.whereType<SingleChildScrollView>();
      expect(scrollViews, hasLength(2));
      expect(scrollViews.first.controller, isNotNull);
      expect(scrollViews.last.controller, isNotNull);
      expect(scrollViews.first.controller, isNot(equals(scrollViews.last.controller)));
    });

    // Regression test for #63 on the table path. Tables use the same
    // _ScrollControllerBuilder as code blocks, but only the code-block case
    // asserted independent *movement*; the table case stopped at controller
    // identity without exercising horizontal drag movement.
    testWidgets('two tables scroll horizontally independently (#63)', (WidgetTester tester) async {
      const String data =
          '|Header 1|Header 2|Header 3|'
          '\n|-----|-----|-----|'
          '\n|Col 1|Col 2|Col 3|'
          '\n'
          '\n|Header 1|Header 2|Header 3|'
          '\n|-----|-----|-----|'
          '\n|Col 1|Col 2|Col 3|';

      await tester.pumpWidget(
        boilerplate(
          Theme(
            data: ThemeData(platform: TargetPlatform.macOS),
            child: MediaQuery(
              data: const MediaQueryData(size: Size(400, 600)),
              child: Center(
                child: SizedBox(
                  width: 400,
                  child: MarkdownBody(
                    data: data,
                    styleSheet: MarkdownStyleSheet(tableColumnWidth: const FixedColumnWidth(500)),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);

      final List<SingleChildScrollView> scrollViews = tester.allWidgets.whereType<SingleChildScrollView>().toList();
      expect(scrollViews, hasLength(2));
      expect(scrollViews[0].controller, isNotNull);
      expect(scrollViews[1].controller, isNotNull);
      expect(scrollViews[0].controller!.position.maxScrollExtent, greaterThan(0.0));
      expect(scrollViews[1].controller!.position.maxScrollExtent, greaterThan(0.0));

      await tester.drag(find.byType(SingleChildScrollView).first, const Offset(-200, 0));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // The second table must not have moved.
      final double firstPixels = scrollViews[0].controller!.position.pixels;
      expect(firstPixels, greaterThan(0.0));
      expect(scrollViews[1].controller!.position.pixels, 0.0);

      await tester.drag(find.byType(SingleChildScrollView).last, const Offset(-150, 0));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(scrollViews[1].controller!.position.pixels, greaterThan(0.0));
      expect(scrollViews[0].controller!.position.pixels, firstPixels);

      expect(scrollViews[0].controller, isNot(same(scrollViews[1].controller)));
    });

    // Regression test for #63 through the Markdown widget, which wraps its
    // content in an outer ListView. The existing #63 regression tests use
    // MarkdownBody; this covers the code blocks nested inside that outer
    // scrollable.
    testWidgets('code blocks scroll independently inside Markdown with its outer ListView (#63)', (
      WidgetTester tester,
    ) async {
      final String data = '```\n${'a' * 400}\n```\n\n```\n${'b' * 400}\n```';

      await tester.pumpWidget(
        boilerplate(
          Theme(
            data: ThemeData(platform: TargetPlatform.macOS),
            child: MediaQuery(
              data: const MediaQueryData(size: Size(400, 600)),
              child: Markdown(data: data),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);

      // Markdown wraps its content in an outer ListView.
      expect(tester.allWidgets.whereType<ListView>(), isNotEmpty);

      final List<SingleChildScrollView> scrollViews = tester.allWidgets.whereType<SingleChildScrollView>().toList();
      expect(scrollViews, hasLength(2));
      expect(scrollViews[0].controller, isNotNull);
      expect(scrollViews[1].controller, isNotNull);
      expect(scrollViews[0].controller!.position.maxScrollExtent, greaterThan(0.0));
      expect(scrollViews[1].controller!.position.maxScrollExtent, greaterThan(0.0));

      await tester.drag(find.byType(SingleChildScrollView).first, const Offset(-200, 0));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final double firstPixels = scrollViews[0].controller!.position.pixels;
      expect(firstPixels, greaterThan(0.0));
      expect(scrollViews[1].controller!.position.pixels, 0.0);

      await tester.drag(find.byType(SingleChildScrollView).last, const Offset(-150, 0));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(scrollViews[1].controller!.position.pixels, greaterThan(0.0));
      expect(scrollViews[0].controller!.position.pixels, firstPixels);

      expect(scrollViews[0].controller, isNot(same(scrollViews[1].controller)));
    });

    testWidgets('noScroll renders content in a non-scrolling Column', (WidgetTester tester) async {
      const String data = '# A\n\npara one\n\npara two';

      await tester.pumpWidget(boilerplate(const Markdown(data: data, noScroll: true)));

      // No scroll view should be present when noScroll is true.
      expect(find.byType(Scrollable), findsNothing);

      // The content should be laid out in at least one Column.
      expect(find.byType(Column), findsWidgets);

      // The padding goes around the Column once, not around each block.
      final Column column = tester.widget<Column>(
        find.descendant(of: find.byType(Markdown), matching: find.byType(Column)).first,
      );
      expect(column.children, isNotEmpty);
      final Padding padding = tester.widget<Padding>(
        find.ancestor(of: find.byWidget(column), matching: find.byType(Padding)),
      );
      expect(padding.padding, const EdgeInsets.all(16));
    });

    testWidgets('noScroll applies padding once, with the same block spacing as the ListView', (
      WidgetTester tester,
    ) async {
      const String data = 'one\n\ntwo\n\nthree';
      const EdgeInsets padding = EdgeInsets.all(16);

      Future<List<Rect>> pumpAndMeasure({required bool noScroll}) async {
        await tester.pumpWidget(
          boilerplate(
            Align(
              alignment: Alignment.topLeft,
              child: Markdown(data: data, noScroll: noScroll, padding: padding),
            ),
          ),
        );
        return <Rect>[
          for (final String text in <String>['one', 'two', 'three'])
            tester.getRect(find.text(text, findRichText: true).last),
        ];
      }

      final List<Rect> column = await pumpAndMeasure(noScroll: true);
      expect(column[0].top, 16.0);
      expect(column[1].top - column[0].bottom, 8.0);
      expect(column[2].top - column[1].bottom, 8.0);

      final List<Rect> listView = await pumpAndMeasure(noScroll: false);
      expect(column.map((Rect rect) => rect.top), listView.map((Rect rect) => rect.top));
      expect(column.map((Rect rect) => rect.bottom), listView.map((Rect rect) => rect.bottom));
    });

    testWidgets('noScroll applies the padding on all four sides', (WidgetTester tester) async {
      await tester.pumpWidget(
        boilerplate(
          const SingleChildScrollView(
            child: Markdown(data: 'one\n\ntwo', noScroll: true, padding: EdgeInsets.fromLTRB(5, 10, 20, 40)),
          ),
        ),
      );
      final Rect outer = tester.getRect(find.byType(Markdown));
      final Rect inner = tester.getRect(
        find.descendant(of: find.byType(Markdown), matching: find.byType(Column)).first,
      );
      expect(inner.left - outer.left, 5.0);
      expect(inner.top - outer.top, 10.0);
      expect(outer.right - inner.right, 20.0);
      expect(outer.bottom - inner.bottom, 40.0);
    });

    testWidgets('noScroll defaults to false and keeps the scrolling ListView', (WidgetTester tester) async {
      const String data = '# A\n\npara one\n\npara two';

      await tester.pumpWidget(boilerplate(const Markdown(data: data)));

      // With default args the ListView still scrolls.
      expect(find.byType(Scrollable), findsOneWidget);
    });

    // Flutter's scrollbar insets itself by the ambient MediaQuery padding. That
    // drew the bar of a table or code block a home indicator's height above the
    // block's bottom edge.
    group('horizontal scrollbar ignores the screen safe area (#30, #44)', () {
      const EdgeInsets safeArea = EdgeInsets.fromLTRB(47, 59, 47, 34);
      const Map<String, String> blocks = <String, String>{
        'table': '|Header 1|Header 2|\n|-----|-----|\n|Col 1|Col 2|',
        'code block': '```\naaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa\n```',
      };

      Widget app({
        required bool materialUi,
        required TargetPlatform platform,
        required EdgeInsets padding,
        String? data,
        Widget? body,
      }) {
        final Widget content = MediaQuery(
          data: MediaQueryData(size: const Size(300, 600), padding: padding),
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 300,
              child:
                  body ??
                  MarkdownBody(
                    data: data!,
                    styleSheet: MarkdownStyleSheet(tableColumnWidth: const FixedColumnWidth(400)),
                  ),
            ),
          ),
        );
        return boilerplate(
          materialUi
              ? mui.Theme(
                  data: mui.ThemeData(platform: platform),
                  child: content,
                )
              : Theme(
                  data: ThemeData(platform: platform),
                  child: content,
                ),
        );
      }

      // Drags the block sideways so that its scrollbar shows, and returns what
      // the bar paints, relative to the block's scroll view.
      Future<List<Rect>> paintedBar(WidgetTester tester) async {
        final Finder scrollView = find.byType(SingleChildScrollView);
        final TestGesture gesture = await tester.startGesture(tester.getCenter(scrollView));
        await gesture.moveBy(const Offset(-40, 0));
        await tester.pump();
        await gesture.moveBy(const Offset(-10, 0));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));

        final Finder bar = find.byWidgetPredicate(
          (Widget widget) => widget is CustomPaint && widget.foregroundPainter is ScrollbarPainter,
        );
        final ScrollbarPainter painter = tester.widget<CustomPaint>(bar).foregroundPainter! as ScrollbarPainter;
        final _RectRecorder canvas = _RectRecorder();
        painter.paint(canvas, tester.getSize(bar));

        await gesture.up();
        await tester.pumpAndSettle();
        return canvas.rects;
      }

      for (final bool materialUi in <bool>[false, true]) {
        for (final TargetPlatform platform in <TargetPlatform>[TargetPlatform.android, TargetPlatform.iOS]) {
          blocks.forEach((String name, String data) {
            testWidgets('$name, ${materialUi ? 'material_ui' : 'legacy'}, ${platform.name}', (
              WidgetTester tester,
            ) async {
              await tester.pumpWidget(
                app(materialUi: materialUi, platform: platform, padding: EdgeInsets.zero, data: data),
              );
              expect(find.byType(materialUi ? mui.Scrollbar : Scrollbar), findsOneWidget);
              expect(find.byType(materialUi ? Scrollbar : mui.Scrollbar), findsNothing);
              final double height = tester.getSize(find.byType(SingleChildScrollView)).height;
              final List<Rect> withoutInset = await paintedBar(tester);
              expect(withoutInset, isNotEmpty);

              await tester.pumpWidget(const SizedBox());

              // The bottom inset alone, as in the reports.
              await tester.pumpWidget(
                app(materialUi: materialUi, platform: platform, padding: const EdgeInsets.only(bottom: 34), data: data),
              );
              final List<Rect> withBottomInset = await paintedBar(tester);
              expect(withBottomInset, withoutInset);
              // The bar hugs the bottom of the block; iOS leaves a 3px margin.
              expect(height - withBottomInset.last.bottom, inInclusiveRange(0.0, 3.0));

              await tester.pumpWidget(const SizedBox());

              // Landscape phones also have side insets, which shortened the bar.
              await tester.pumpWidget(app(materialUi: materialUi, platform: platform, padding: safeArea, data: data));
              expect(await paintedBar(tester), withoutInset);
            });
          });
        }

        testWidgets('widgets inside a table still see the safe area, ${materialUi ? 'material_ui' : 'legacy'}', (
          WidgetTester tester,
        ) async {
          final _PaddingProbeBuilder probe = _PaddingProbeBuilder();
          await tester.pumpWidget(
            app(
              materialUi: materialUi,
              platform: TargetPlatform.iOS,
              padding: safeArea,
              body: MarkdownBody(
                data: '|A|\n|---|\n|`x`|',
                styleSheet: MarkdownStyleSheet(tableColumnWidth: const FixedColumnWidth(400)),
                builders: <String, MarkdownElementBuilder>{'code': probe},
              ),
            ),
          );
          expect(probe.padding, safeArea);
        });
      }
    });
  });
}

/// Records the bounds of the rectangles a painter draws.
class _RectRecorder extends TestRecordingCanvas {
  List<Rect> get rects => <Rect>[
    for (final RecordedInvocation recorded in invocations)
      if (recorded.invocation.memberName == #drawRect)
        recorded.invocation.positionalArguments.first as Rect
      else if (recorded.invocation.memberName == #drawRRect)
        (recorded.invocation.positionalArguments.first as RRect).outerRect,
  ];
}

/// Records the [MediaQuery] padding seen by a widget inside the content.
class _PaddingProbeBuilder extends MarkdownElementBuilder {
  EdgeInsets? padding;

  @override
  Widget? visitElementAfterWithContext(
    BuildContext context,
    md.Element element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) {
    return Builder(
      builder: (BuildContext context) {
        padding = MediaQuery.paddingOf(context);
        return const SizedBox();
      },
    );
  }
}
