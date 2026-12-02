import 'package:flutter_test/flutter_test.dart';
import 'package:schlaf_tracker/sleep_entry.dart';

void main() {
  SleepEntry entry({
    String date = '2026-12-01',
    String bedTime = '23:00',
    String sleepTime = '23:30',
    String wakeTime = '07:00',
    List<int> awakePeriods = const [],
    int target = 360,
  }) => SleepEntry(
    id: 1,
    date: date,
    bedTime: bedTime,
    sleepTime: sleepTime,
    wakeTime: wakeTime,
    awakePeriods: awakePeriods,
    comment: '',
    bedTargetAtEntry: target,
  );

  test('berechnet Schlafdauer und Effizienz über Mitternacht', () {
    final calculation = entry(awakePeriods: [15, 10]).calculation;

    expect(calculation.timeInBed, 480);
    expect(calculation.sleepLatency, 30);
    expect(calculation.midNightAwake, 25);
    expect(calculation.sleepDuration, 425);
    expect(calculation.efficiency, 89);
  });

  test('erkennt Bettzeit erst oberhalb der Toleranz als überschritten', () {
    expect(entry(wakeTime: '05:15').bedTargetExceeded, isFalse);
    expect(entry(wakeTime: '05:16').bedTargetExceeded, isTrue);
  });

  test('migriert gespeicherte Wachphasen mit Start- und Endzeit', () {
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

    expect(migrated.awakePeriods, [15, 15]);
    expect(migrated.bedTargetAtEntry, minimumBedTargetMinutes);
  });

  test('erhöht das Bettzeit-Ziel nur bei Effizienz über 85 Prozent', () {
    final highEfficiency = List.generate(
      7,
      (_) => entry(sleepTime: '23:00', wakeTime: '06:30'),
    );
    final thresholdEfficiency = List.generate(
      7,
      (_) => entry(sleepTime: '23:30', wakeTime: '07:00', awakePeriods: [42]),
    );
    final sixHighEfficiencyNights = highEfficiency.take(6).toList();

    expect(canIncreaseBedTarget(highEfficiency), isTrue);
    expect(canIncreaseBedTarget(thresholdEfficiency), isFalse);
    expect(canIncreaseBedTarget(sixHighEfficiencyNights), isFalse);
    expect(canIncreaseBedTarget([]), isFalse);
  });

  test('erfordert nach jeder Erhöhung sieben neue Nächte', () {
    final sevenNewNights = List.generate(
      7,
      (index) => entry(
        date: '2026-12-${(index + 2).toString().padLeft(2, '0')}',
        sleepTime: '23:00',
        wakeTime: '06:30',
      ),
    );
    final sixNewNights = sevenNewNights.take(6).toList();
    final sevenNightsForNextIncrease = List.generate(
      7,
      (index) => entry(
        date: '2026-12-${(index + 9).toString().padLeft(2, '0')}',
        sleepTime: '23:00',
        wakeTime: '06:30',
      ),
    );

    expect(
      canIncreaseBedTarget(sevenNewNights, afterDate: '2026-12-01'),
      isTrue,
    );
    expect(
      canIncreaseBedTarget(sixNewNights, afterDate: '2026-12-01'),
      isFalse,
    );
    expect(
      canIncreaseBedTarget(sevenNewNights, afterDate: '2026-12-08'),
      isFalse,
    );
    expect(
      canIncreaseBedTarget(sevenNightsForNextIncrease, afterDate: '2026-12-08'),
      isTrue,
    );
  });
}
