import '../sleep_entry.dart';

const int sleepWindowDiaryNights = 7;
const int sleepWindowDiaryMinimumNights = 7;

/// Start of the Schlaffenster for an average sleep time. Uses the shared bed
/// target rounding: 15-minute steps, between 5 and 10 hours.
int sleepWindowStartFor(int sleepMinutes) =>
    normalizeBedTargetMinutes(sleepMinutes);

/// Averages of the latest [sleepWindowDiaryNights] nights, or null when the
/// diary holds fewer than [sleepWindowDiaryMinimumNights] usable nights.
class SleepWindowDiary {
  const SleepWindowDiary({
    required this.nights,
    required this.averageBedMinutes,
    required this.averageSleepMinutes,
  });

  final int nights;
  final int averageBedMinutes;
  final int averageSleepMinutes;

  static SleepWindowDiary? fromEntries(List<SleepEntry> entries) {
    final newestFirst = [...entries]..sort((a, b) => b.date.compareTo(a.date));
    final nights = <SleepCalculation>[];
    for (final entry in newestFirst) {
      final calculation = _usableCalculation(entry);
      if (calculation == null) continue;
      nights.add(calculation);
      if (nights.length == sleepWindowDiaryNights) break;
    }
    if (nights.length < sleepWindowDiaryMinimumNights) return null;

    final bedTotal = nights.fold<int>(
      0,
      (total, night) => total + night.timeInBed,
    );
    final sleepTotal = nights.fold<int>(
      0,
      (total, night) => total + night.sleepDuration,
    );
    return SleepWindowDiary(
      nights: nights.length,
      averageBedMinutes: (bedTotal / nights.length).round(),
      averageSleepMinutes: (sleepTotal / nights.length).round(),
    );
  }
}

/// Nights with malformed stored times make [SleepEntry.calculation] throw.
/// They are skipped so that one bad record cannot break the course.
SleepCalculation? _usableCalculation(SleepEntry entry) {
  try {
    final calculation = entry.calculation;
    return calculation.timeInBed > 0 ? calculation : null;
  } on FormatException {
    return null;
  }
}
