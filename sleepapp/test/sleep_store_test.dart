import 'package:flutter_test/flutter_test.dart';
import 'package:schlaf_tracker/sleep_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('lädt bestehendes Ziel ohne Erhöhungs-Sperrdatum weiter', () async {
    SharedPreferences.setMockInitialValues({'sleepBedTargetMinutes': 390});

    final stored = await SleepStore().load();

    expect(stored.bedTargetMinutes, 390);
    expect(stored.bedTargetLastIncreaseDate, isNull);
  });

  test('speichert Ziel und Datum der letzten Erhöhung gemeinsam', () async {
    final store = SleepStore();
    await store.saveBedTarget(375, lastIncreaseDate: '2026-12-08');

    final stored = await store.load();

    expect(stored.bedTargetMinutes, 375);
    expect(stored.bedTargetLastIncreaseDate, '2026-12-08');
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

  test('löscht Schlafdaten, erhält aber den Anzeigemodus', () async {
    SharedPreferences.setMockInitialValues({
      'sleepEntries': '[]',
      'sleepBedTargetMinutes': 390,
      'sleepBedTargetState': '{"minutes":390,"lastIncreaseDate":"2026-12-08"}',
      'sleepThemeMode': 'dark',
    });

    await SleepStore().clearSleepData();

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('sleepEntries'), isNull);
    expect(preferences.getInt('sleepBedTargetMinutes'), isNull);
    expect(preferences.getString('sleepBedTargetState'), isNull);
    expect(preferences.getString('sleepThemeMode'), 'dark');
    final stored = await SleepStore().load();
    expect(stored.entries, isEmpty);
    expect(stored.bedTargetMinutes, 360);
  });
}
