// Copyright 2013 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' as mui;

void main() => defineTests();

// Keep this case in its own file. Without a legacy theme, the legacy `Theme.of` returns a static fallback whose platform
// is fixed the first time it is used, so an Android test that runs earlier in the same process makes the legacy toolbar
// use its Android branch here and hides the missing `CupertinoLocalizations`. In `all.dart` that has already happened,
// and only the toolbar type checks can fail.
void defineTests() {
  testWidgets(
    'material_ui MaterialApp with only the legacy Material localizations opens the material_ui context menu',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const mui.MaterialApp(
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[DefaultMaterialLocalizations.delegate],
          home: mui.Scaffold(body: MarkdownBody(data: 'word', selectable: true)),
        ),
      );
      await tester.longPress(find.byType(EditableText));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(mui.AdaptiveTextSelectionToolbar), findsOneWidget);
      expect(find.byType(AdaptiveTextSelectionToolbar), findsNothing);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );
}
