import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:schlaf_tracker/sleep_entry.dart';
import 'package:schlaf_tracker/sleep_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Bettzeit-Ziel aus einer früheren Version', () {
    test('liest das einfache Format', () async {
      SharedPreferences.setMockInitialValues({'sleepBedTargetMinutes': 390});

      final stored = await SleepStore().load();

      expect(stored.legacyBedTargetMinutes, 390);
    });

    test('liest das Format mit Datum der letzten Erhöhung', () async {
      SharedPreferences.setMockInitialValues({
        'sleepBedTargetState': '{"minutes":375,"lastIncreaseDate":"2026-12-08"}',
      });

      final stored = await SleepStore().load();

      expect(stored.legacyBedTargetMinutes, 375);
    });

    test('nie unter 5 Stunden', () async {
      SharedPreferences.setMockInitialValues({'sleepBedTargetMinutes': 200});

      final stored = await SleepStore().load();

      expect(stored.legacyBedTargetMinutes, 300);
    });

    test('ein unlesbares Ziel macht das Tagebuch nicht unlesbar', () async {
      SharedPreferences.setMockInitialValues({
        'sleepBedTargetState': 'kein json',
      });

      final stored = await SleepStore().load();

      expect(stored.legacyBedTargetMinutes, isNull);
      expect(stored.entries, isEmpty);
    });
  });

  group('Tagebuch-Format', () {
    const v1Entries =
        '[{"id":1,"date":"2026-01-01","bedTime":"23:00",'
        '"sleepTime":"23:20","wakeTime":"07:00","awakePeriods":[10],'
        '"comment":"alt","bedTargetAtEntry":360}]';

    test('liest alte Einträge und stellt sie um', () async {
      SharedPreferences.setMockInitialValues({'sleepEntries': v1Entries});

      final stored = await SleepStore().load();

      final entry = stored.entries.single;
      expect(entry.isLegacy, isTrue);
      expect(entry.sleepLatencyMinutes, 20);
      expect(entry.wakeAfterSleepOnsetMinutes, 10);
      expect(entry.calculation.efficiency, 94);
      expect(entry.comment, 'alt');
    });

    test('speichert mit Schema-Version und entfernt erst dann das alte Format', () async {
      SharedPreferences.setMockInitialValues({'sleepEntries': v1Entries});
      final store = SleepStore();
      final loaded = await store.load();
      final preferences = await SharedPreferences.getInstance();
      expect(preferences.getString('sleepEntries'), isNotNull);

      await store.saveEntries(loaded.entries);

      final saved =
          jsonDecode(preferences.getString('sleepDiary')!)
              as Map<String, dynamic>;
      expect(saved['schemaVersion'], sleepDiarySchemaVersion);
      expect(saved['entries'], hasLength(1));
      expect(preferences.getString('sleepEntries'), isNull);
      final reloaded = await store.load();
      expect(reloaded.entries.single.isLegacy, isTrue);
      expect(reloaded.entries.single.calculation.efficiency, 94);
    });

    test('bevorzugt das neue Format, wenn beide vorhanden sind', () async {
      SharedPreferences.setMockInitialValues({
        'sleepEntries': v1Entries,
        'sleepDiary': jsonEncode({'schemaVersion': 2, 'entries': <Object>[]}),
      });

      expect((await SleepStore().load()).entries, isEmpty);
    });

    test('meldet Daten einer neueren App-Version statt sie zu überschreiben', () async {
      SharedPreferences.setMockInitialValues({
        'sleepDiary': jsonEncode({'schemaVersion': 3, 'entries': <Object>[]}),
      });

      await expectLater(SleepStore().load(), throwsFormatException);
    });
  });

  test('speichert und lädt den gewählten Anzeigemodus', () async {
    final store = SleepStore();

    await store.saveThemeMode('dark');

    expect(await store.loadThemeMode(), 'dark');
  });

  test('weist unbekannte Anzeigemodi zurück', () async {
    final store = SleepStore();

    await expectLater(store.saveThemeMode('system'), throwsArgumentError);
  });

  // Das frühere Ziel ist nur noch ein Vorschlag für Modul 5. Ein
  // beschädigter Wert wird übergangen, aber nicht überschrieben.
  test('übergeht ein beschädigtes früheres Ziel, ohne es zu ersetzen', () async {
    SharedPreferences.setMockInitialValues({
      'sleepBedTargetState': '{"minutes":"viel"}',
    });

    final stored = await SleepStore().load();

    expect(stored.legacyBedTargetMinutes, isNull);
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('sleepBedTargetState'), '{"minutes":"viel"}');
  });

  test('löscht Schlafdaten, erhält aber den Anzeigemodus', () async {
    SharedPreferences.setMockInitialValues({
      'sleepEntries': '[]',
      'sleepDiary': '{"schemaVersion":2,"entries":[]}',
      'sleepBedTargetMinutes': 390,
      'sleepBedTargetState': '{"minutes":390,"lastIncreaseDate":"2026-12-08"}',
      'sleepThemeMode': 'dark',
    });

    await SleepStore().clearSleepData();

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('sleepEntries'), isNull);
    expect(preferences.getString('sleepDiary'), isNull);
    expect(preferences.getInt('sleepBedTargetMinutes'), isNull);
    expect(preferences.getString('sleepBedTargetState'), isNull);
    expect(preferences.getString('sleepThemeMode'), 'dark');
    final stored = await SleepStore().load();
    expect(stored.entries, isEmpty);
    expect(stored.legacyBedTargetMinutes, isNull);
  });
}
