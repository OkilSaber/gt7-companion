import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gt7_companion/l10n/app_localizations.dart';

Set<String> _keys(File f) {
  final map = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
  return map.keys.where((k) => !k.startsWith('@')).toSet();
}

void main() {
  final dir = Directory('lib/l10n');
  final template = File('lib/l10n/app_en.arb');
  final arbs = dir
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('.arb'))
      .toList();

  test('every ARB file has exactly the keys of app_en.arb', () {
    final expected = _keys(template);
    expect(expected, isNotEmpty);
    for (final f in arbs) {
      final keys = _keys(f);
      expect(keys.difference(expected), isEmpty, reason: '${f.path} has extra keys');
      expect(expected.difference(keys), isEmpty, reason: '${f.path} is missing keys');
    }
  });

  test('every ARB file declares a supported locale', () {
    final supported = AppLocalizations.supportedLocales.map((l) => l.toLanguageTag()).toSet();
    expect(arbs, hasLength(supported.length));
    for (final f in arbs) {
      final map = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
      expect(supported, contains(map['@@locale']), reason: f.path);
    }
  });

  test('every template message is documented', () {
    final map = jsonDecode(template.readAsStringSync()) as Map<String, dynamic>;
    for (final key in map.keys.where((k) => !k.startsWith('@'))) {
      final meta = map['@$key'];
      expect(meta, isA<Map<String, dynamic>>(), reason: '@$key missing');
      expect((meta as Map)['description'], isNotEmpty, reason: '@$key description');
    }
  });
}
