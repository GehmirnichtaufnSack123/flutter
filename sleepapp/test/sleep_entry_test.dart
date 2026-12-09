import 'package:flutter_test/flutter_test.dart';
import 'package:schlaf_tracker/sleep_entry.dart';

SleepEntry night({
  String date = '2026-12-01',
  String bed = '23:00',
  String? lightsOut,
  int latency = 30,
  int awakenings = 0,
  int waso = 0,
  String wake = '07:00',
  String? outOfBed,
  int? target = 360,
}) => SleepEntry(
  id: 1,
  date: date,
  bedTime: bed,
  lightsOutTime: lightsOut ?? bed,
  sleepLatencyMinutes: latency,
  awakeningCount: awakenings,
  wakeAfterSleepOnsetMinutes: waso,
  finalWakeTime: wake,
  outOfBedTime: outOfBed ?? wake,
  quality: 3,
  restedness: 3,
  bedTargetAtEntry: target,
);

/// Sommerzeitregel für Europe/Berlin, unabhängig von der Zeitzone des
/// Testrechners: Sommerzeit von 02:00 (Ortszeit) am letzten Sonntag im März
/// bis 03:00 (Ortszeit) am letzten Sonntag im Oktober.
Duration berlinOffset(DateTime wall) {
  DateTime lastSunday(int year, int month) {
    var day = DateTime.utc(year, month + 1, 0);
    while (day.weekday != DateTime.sunday) {
      day = day.subtract(const Duration(days: 1));
    }
    return day;
  }

  final start = lastSunday(wall.year, 3).add(const Duration(hours: 2));
  final end = lastSunday(wall.year, 10).add(const Duration(hours: 3));
  final summer = !wall.isBefore(start) && wall.isBefore(end);
  return Duration(hours: summer ? 2 : 1);
}

void main() {
  group('Berechnung', () {
    test('Bettzeit, Schlafdauer und Effizienz über Mitternacht', () {
      final calculation = night(
        bed: '23:00',
        lightsOut: '23:15',
        latency: 30,
        awakenings: 2,
        waso: 25,
        wake: '06:45',
        outOfBed: '07:00',
      ).calculation;

      // Bettzeit 23:00–07:00, Schlafgelegenheit 23:15–06:45 = 450 Minuten.
      expect(calculation.timeInBed, 480);
      expect(calculation.sleepDuration, 450 - 30 - 25);
      expect(calculation.efficiency, 82);
      expect(calculation.beforeLightsOut, 15);
      expect(calculation.afterFinalWake, 15);
      expect(calculation.awakeInBed, 480 - 395);
    });

    test('Zubettgehen nach Mitternacht gehört zum Folgemorgen', () {
      final calculation = night(
        bed: '00:30',
        lightsOut: '00:45',
        latency: 15,
        wake: '07:30',
        outOfBed: '08:00',
      ).calculation;

      expect(calculation.timeInBed, 450);
      expect(calculation.sleepDuration, 405 - 15);
    });

    test('Zubettgehen am Nachmittag zählt zum Abend des Datums', () {
      final calculation = night(bed: '13:00', latency: 0, wake: '21:00')
          .calculation;

      expect(calculation.timeInBed, 8 * 60);
    });

    test('Nacht der Umstellung auf Sommerzeit ist eine Stunde kürzer', () {
      // Letzter Sonntag im März 2026 ist der 29. März.
      final calculation = calculateSleep(
        night(date: '2026-03-28', latency: 0),
        offsetRule: berlinOffset,
      );

      expect(calculation.timeInBed, 7 * 60);
      expect(calculation.sleepDuration, 7 * 60);
      expect(calculation.efficiency, 100);
    });

    test('Nacht der Umstellung auf Winterzeit ist eine Stunde länger', () {
      // Letzter Sonntag im Oktober 2026 ist der 25. Oktober.
      final calculation = calculateSleep(
        night(date: '2026-10-24', latency: 60),
        offsetRule: berlinOffset,
      );

      expect(calculation.timeInBed, 9 * 60);
      expect(calculation.sleepDuration, 8 * 60);
      expect(calculation.efficiency, 89);
    });

    test('Schlafdauer wird nie negativ', () {
      final calculation = night(
        bed: '23:00',
        latency: 200,
        awakenings: 1,
        waso: 400,
        wake: '01:00',
      ).calculation;

      expect(calculation.sleepDuration, 0);
      expect(calculation.efficiency, 0);
    });
  });

  group('Prüfung', () {
    test('stimmiger Eintrag hat keine Hinweise', () {
      expect(
        validateSleepEntry(
          night(lightsOut: '23:20', awakenings: 1, waso: 20, outOfBed: '07:10'),
        ),
        isEmpty,
      );
    });

    test('erkennt „Licht aus“ vor dem Zubettgehen', () {
      expect(
        validateSleepEntry(night(bed: '23:00', lightsOut: '22:50')),
        contains('„Licht aus“ liegt vor dem Zubettgehen.'),
      );
    });

    test('erkennt Aufstehen vor dem Aufwachen', () {
      expect(
        validateSleepEntry(night(wake: '07:00', outOfBed: '06:50')),
        contains('Die Aufstehzeit liegt vor der Aufwachzeit.'),
      );
    });

    test('erkennt Schätzungen, die länger sind als die Nacht', () {
      final problems = validateSleepEntry(
        night(bed: '23:00', latency: 300, awakenings: 1, waso: 200),
      );

      expect(problems.single, startsWith('Einschlafdauer und Wachzeit'));
    });

    test('erkennt Wachzeit ohne Wachphase', () {
      expect(
        validateSleepEntry(night(awakenings: 0, waso: 20)),
        contains(
          'Du hast nächtliche Wachzeit angegeben, aber keine Wachphase.',
        ),
      );
    });
  });

  group('Nachtragen', () {
    test('erlaubt neue Einträge nur für die letzten drei Nächte', () {
      final today = DateTime(2026, 12, 9, 8, 30);

      expect(isNightOpenForNewEntry(DateTime(2026, 12, 8), today), isTrue);
      expect(isNightOpenForNewEntry(DateTime(2026, 12, 6), today), isTrue);
      expect(isNightOpenForNewEntry(DateTime(2026, 12, 5), today), isFalse);
      expect(isNightOpenForNewEntry(DateTime(2026, 12, 9), today), isFalse);
    });

    test('gilt auch über einen Monatswechsel', () {
      final today = DateTime(2027, 1, 2);

      expect(isNightOpenForNewEntry(DateTime(2026, 12, 30), today), isTrue);
      expect(isNightOpenForNewEntry(DateTime(2026, 12, 29), today), isFalse);
    });
  });

  group('Speicherformat und Umstellung', () {
    test('Einträge aus Version 1 behalten Bettzeit, Schlaf und Effizienz', () {
      final migrated = SleepEntry.fromJson({
        'id': 2,
        'date': '2026-12-01',
        'bedTime': '23:00',
        'sleepTime': '23:30',
        'wakeTime': '07:00',
        'awakePeriods': [15, 10],
        'comment': 'alt',
        'bedTargetAtEntry': 420,
      });

      expect(migrated.lightsOutTime, '23:00');
      expect(migrated.sleepLatencyMinutes, 30);
      expect(migrated.awakeningCount, 2);
      expect(migrated.wakeAfterSleepOnsetMinutes, 25);
      expect(migrated.finalWakeTime, '07:00');
      expect(migrated.outOfBedTime, '07:00');
      expect(migrated.quality, isNull);
      expect(migrated.restedness, isNull);
      expect(migrated.comment, 'alt');
      expect(migrated.bedTargetAtEntry, 420);
      expect(migrated.isLegacy, isTrue);
      expect(migrated.notRecorded, {
        DiaryField.lightsOut,
        DiaryField.outOfBed,
        DiaryField.quality,
        DiaryField.restedness,
      });
      // Werte wie in Version 1 berechnet.
      expect(migrated.calculation.timeInBed, 480);
      expect(migrated.calculation.sleepDuration, 425);
      expect(migrated.calculation.efficiency, 89);
    });

    test('Wachphasen mit Start- und Endzeit werden zu Anzahl und Summe', () {
      final migrated = SleepEntry.fromJson({
        'id': 2,
        'date': '2026-12-01',
        'bedTime': '22:30',
        'sleepTime': '22:45',
        'wakeTime': '06:30',
        'awakePeriods': [
          {'start': '00:10', 'end': '00:25'},
          {'start': '02:50', 'end': '03:05'},
        ],
      });

      expect(migrated.awakeningCount, 2);
      expect(migrated.wakeAfterSleepOnsetMinutes, 30);
      expect(migrated.bedTargetAtEntry, isNull);
    });

    test('Einschlafuhrzeit nach Mitternacht wird zur Einschlafdauer', () {
      final migrated = SleepEntry.fromV1Json({
        'date': '2026-12-01',
        'bedTime': '23:40',
        'sleepTime': '00:25',
        'wakeTime': '07:00',
      });

      expect(migrated.sleepLatencyMinutes, 45);
    });

    test('Version 2 übersteht Speichern und Laden unverändert', () {
      const entry = SleepEntry(
        id: 7,
        date: '2026-12-02',
        bedTime: '22:45',
        lightsOutTime: '23:10',
        sleepLatencyMinutes: 20,
        awakeningCount: 3,
        wakeAfterSleepOnsetMinutes: 40,
        finalWakeTime: '06:20',
        outOfBedTime: '06:50',
        quality: 2,
        restedness: 4,
        napMinutes: 25,
        caffeineAfter14: true,
        alcoholEvening: false,
        comment: 'Notiz',
        bedTargetAtEntry: 405,
      );

      final restored = SleepEntry.fromJson(entry.toJson());

      expect(restored.toJson(), entry.toJson());
      expect(restored.isLegacy, isFalse);
    });

    test('übernommene Einträge bleiben nach dem Speichern markiert', () {
      final migrated = SleepEntry.fromV1Json({
        'date': '2026-12-01',
        'bedTime': '23:00',
        'sleepTime': '23:20',
        'wakeTime': '07:00',
      });

      final restored = SleepEntry.fromJson(migrated.toJson());

      expect(restored.notRecorded, migrated.notRecorded);
    });

    test('lehnt ungültige Uhrzeiten und Datumsangaben ab', () {
      final valid = night().toJson();

      expect(
        () => SleepEntry.fromJson({...valid, 'bedTime': '25:00'}),
        throwsFormatException,
      );
      expect(
        () => SleepEntry.fromJson({...valid, 'date': 'kein Datum'}),
        throwsFormatException,
      );
      expect(
        () => SleepEntry.fromJson({...valid, 'sleepLatencyMinutes': -5}),
        throwsFormatException,
      );
      expect(
        () => SleepEntry.fromJson({
          'date': '2026-12-01',
          'bedTime': '23:00',
          'sleepTime': 'später',
          'wakeTime': '07:00',
        }),
        throwsFormatException,
      );
    });

    test('ignoriert Bewertungen außerhalb von 1 bis 5', () {
      final restored = SleepEntry.fromJson({
        ...night().toJson(),
        'quality': 9,
        'restedness': 0,
      });

      expect(restored.quality, isNull);
      expect(restored.restedness, isNull);
    });
  });

  group('Beschreibung', () {
    test('zeigt fehlende Angaben alter Einträge als „nicht erfasst“', () {
      final migrated = SleepEntry.fromV1Json({
        'date': '2026-12-01',
        'bedTime': '23:00',
        'sleepTime': '23:20',
        'wakeTime': '07:00',
      });
      final lines = {
        for (final line in describeSleepEntry(migrated)) line.label: line.value,
      };

      expect(lines['Licht aus'], notRecordedLabel);
      expect(lines['Aufgestanden'], notRecordedLabel);
      expect(lines['Schlafqualität'], notRecordedLabel);
      expect(lines['Ins Bett gegangen'], '23:00');
      expect(lines.containsKey('Nickerchen'), isFalse);
    });

    test('zeigt optionale Angaben nur, wenn sie erfasst wurden', () {
      final entry = SleepEntry.fromJson({
        ...night().toJson(),
        'napMinutes': 0,
        'caffeineAfter14': true,
      });
      final lines = {
        for (final line in describeSleepEntry(entry)) line.label: line.value,
      };

      expect(lines['Nickerchen'], 'keins');
      expect(lines['Koffein nach 14 Uhr'], 'ja');
      expect(lines.containsKey('Alkohol am Abend'), isFalse);
    });
  });

  group('Bettzeit-Ziel', () {
    test('Bettzeit gilt erst oberhalb der Toleranz als überschritten', () {
      expect(night(wake: '05:15').bedTargetExceeded, isFalse);
      expect(night(wake: '05:16').bedTargetExceeded, isTrue);
      expect(night(target: null, wake: '11:00').bedTargetExceeded, isFalse);
    });

    test('rundet auf 15 Minuten, zwischen fünf und zehn Stunden', () {
      expect(normalizeBedTargetMinutes(331), 330);
      expect(normalizeBedTargetMinutes(418), 420);
      expect(normalizeBedTargetMinutes(200), minimumBedTargetMinutes);
      expect(normalizeBedTargetMinutes(610), maximumBedTargetMinutes);
    });
  });
}
