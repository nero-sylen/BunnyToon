import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  const List<String> pluginPaths = <String>[
    'assets/plugins/fizzo.js',
    'assets/plugins/wattpad.js',
    'assets/plugins/noveltoon.js',
  ];

  const List<String> requiredMethods = <String>[
    'getMeta',
    'getHome',
    'getCatalog',
    'getSearch',
    'getDetail',
    'getChapter',
  ];

  group('Kontrak Plugin QuickJS', () {
    for (final String path in pluginPaths) {
      test('$path ada dan memenuhi kontrak BunnyPlugin', () {
        final File file = File(path);
        expect(file.existsSync(), isTrue, reason: 'File $path tidak ditemukan');

        final String source = file.readAsStringSync();
        expect(
          source.contains('globalThis.BunnyPlugin'),
          isTrue,
          reason: '$path wajib mengekspor globalThis.BunnyPlugin',
        );

        for (final String method in requiredMethods) {
          expect(
            source.contains('$method:'),
            isTrue,
            reason: '$path wajib mengimplementasikan method $method',
          );
        }
      });
    }
  });
}
