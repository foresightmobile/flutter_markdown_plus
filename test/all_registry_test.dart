// Copyright 2013 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards the aggregated suite against drift.
///
/// `validate.sh` checks that every `test/**/*_test.dart` file is imported in
/// `test/all.dart` and runs `test/all.dart` in CI. This test also runs in the
/// ordinary `flutter test` run and fails if any top-level `*_test.dart` is
/// absent from `all.dart`.
void main() => defineTests();

void defineTests() {
  test('every test file is registered in test/all.dart', () {
    final String aggregator = File('test/all.dart').readAsStringSync();

    final List<String> testFiles =
        Directory('test')
            .listSync()
            .whereType<File>()
            .map((File f) => f.uri.pathSegments.last)
            .where((String name) => name.endsWith('_test.dart'))
            .where((String name) => name != 'all_registry_test.dart')
            .toList()
          ..sort();

    final List<String> unregistered = testFiles.where((String name) => !aggregator.contains(name)).toList();

    expect(
      unregistered,
      isEmpty,
      reason:
          'These test files exist but are not registered in test/all.dart, '
          'which CONTRIBUTING.md asks for. Add an import and a defineTests() '
          'call for each:\n  ${unregistered.join('\n  ')}',
    );
  });
}
