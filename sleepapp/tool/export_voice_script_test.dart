// Schritt 1 für Ellis Aufnahmen: schreibt alle festen Sätze nach
// build/voice_script.json. Läuft als Flutter-Test, weil die Kursinhalte
// Flutter-Typen nutzen:
//
//   ..\bin\flutter.bat test tool\export_voice_script_test.dart
//
// Schritt 2 ist tool/generate_voice.dart.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:schlaf_tracker/knowledge/voice/voice_script.dart';

/// Nur ein Modul: --dart-define=MODULE=m3-how-sleep-works
const _module = String.fromEnvironment('MODULE');

void main() {
  test('Sätze für die Aufnahmen exportieren', () {
    final script = voiceScript(moduleId: _module.isEmpty ? null : _module);
    final file = File('build/voice_script.json')
      ..createSync(recursive: true)
      ..writeAsStringSync(
        const JsonEncoder.withIndent('  ').convert({
          'segments': script,
        }),
      );
    final characters = script.fold<int>(0, (sum, text) => sum + text.length);
    // ignore: avoid_print
    print(
      '${script.length} Sätze und Bausteine, $characters Zeichen → ${file.path}',
    );
  });
}
