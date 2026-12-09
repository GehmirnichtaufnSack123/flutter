import 'package:flutter_test/flutter_test.dart';
import 'package:schlaf_tracker/knowledge/sleep_window_diary.dart';
import 'package:schlaf_tracker/sleep_entry.dart';

SleepEntry _night(
  String date, {
  required String bed,
  required int latency,
  required String wake,
  int waso = 0,
}) {
  return SleepEntry(
    id: 1,
    date: date,
    bedTime: bed,
    lightsOutTime: bed,
    sleepLatencyMinutes: latency,
    awakeningCount: waso > 0 ? 1 : 0,
    wakeAfterSleepOnsetMinutes: waso,
    finalWakeTime: wake,
    outOfBedTime: wake,
  );
}

// Averages over these nights: 460 minutes in bed, 440 minutes asleep.
List<SleepEntry> _sevenValidNights() => [
  _night('2024-05-03', bed: '23:00', latency: 30, wake: '07:00'),
  _night('2024-05-02', bed: '23:00', latency: 0, wake: '06:00'),
  _night('2024-05-01', bed: '00:00', latency: 0, wake: '08:00', waso: 30),
  _night('2024-04-30', bed: '23:00', latency: 20, wake: '06:40'),
  _night('2024-04-29', bed: '23:00', latency: 20, wake: '06:40'),
  _night('2024-04-28', bed: '23:00', latency: 20, wake: '06:40'),
  _night('2024-04-27', bed: '23:00', latency: 20, wake: '06:40'),
];

void main() {
  test('mittelt Bettzeit und Schlaf über die Nächte', () {
    final diary = SleepWindowDiary.fromEntries(_sevenValidNights());

    expect(diary, isNotNull);
    expect(diary!.nights, 7);
    expect(diary.averageBedMinutes, 460);
    expect(diary.averageSleepMinutes, 440);
  });

  test('liefert erst ab sieben nutzbaren Nächten ein Ergebnis', () {
    final entries = [
      _night('2024-05-08', bed: '07:00', latency: 0, wake: '07:00'),
      ..._sevenValidNights().take(6),
    ];

    expect(SleepWindowDiary.fromEntries(entries), isNull);
  });

  test('nutzt die sieben neuesten Nächte, unabhängig von der Reihenfolge', () {
    final entries = [
      _night('2024-04-30', bed: '06:00', latency: 0, wake: '07:00'),
      for (final date in [
        '2024-05-01',
        '2024-05-02',
        '2024-05-03',
        '2024-05-04',
        '2024-05-05',
        '2024-05-06',
        '2024-05-07',
      ])
        _night(date, bed: '23:00', latency: 0, wake: '07:00'),
    ];

    final diary = SleepWindowDiary.fromEntries(entries);

    expect(diary!.nights, 7);
    expect(diary.averageBedMinutes, 480);
    expect(diary.averageSleepMinutes, 480);
  });

  test('überspringt Nächte mit ungültiger Uhrzeit', () {
    final entries = [
      _night('2024-05-04', bed: '25:99', latency: 0, wake: '07:00'),
      ..._sevenValidNights(),
    ];

    final diary = SleepWindowDiary.fromEntries(entries);

    expect(diary!.nights, 7);
    expect(diary.averageBedMinutes, 460);
    expect(diary.averageSleepMinutes, 440);
  });

  test('Startwert ist die Schlafzeit, gerundet auf 15 Minuten, mindestens 5 Stunden', () {
    expect(sleepWindowStartFor(412), 405);
    expect(sleepWindowStartFor(418), 420);
    expect(sleepWindowStartFor(250), 300);
  });
}
