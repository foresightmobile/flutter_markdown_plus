// Copyright 2013 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart' as mui;

import 'markdown_harness.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('flutter_markdown_plus on-device rendering in a material_ui app', () {
    for (final Brightness brightness in Brightness.values) {
      testWidgets('long press opens the material_ui selection toolbar and Copy works in ${brightness.name} mode', (
        WidgetTester tester,
      ) async {
        // A single word, so the long press selects all of it on every platform. A different word per run, so the
        // clipboard check cannot pass on what an earlier run copied.
        final String word = brightness == Brightness.light ? 'Light' : 'Dark';
        await tester.pumpWidget(buildMaterialUiMarkdownApp(data: word, selectable: true, brightness: brightness));
        await tester.pumpAndSettle();

        expect(mui.Theme.of(tester.element(find.byType(Markdown))).brightness, brightness);
        expect(find.byType(mui.SelectableText), findsOneWidget);

        await tester.longPress(find.text(word));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(mui.AdaptiveTextSelectionToolbar), findsOneWidget);
        expect(find.byType(AdaptiveTextSelectionToolbar), findsNothing);

        await tester.tap(find.text('Copy'));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(mui.AdaptiveTextSelectionToolbar), findsNothing);
        final ClipboardData? clipboard = await Clipboard.getData(Clipboard.kTextPlain);
        expect(clipboard?.text, word);
      });
    }
  });
}
