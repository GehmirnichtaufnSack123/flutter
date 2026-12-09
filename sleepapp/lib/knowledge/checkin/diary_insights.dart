import '../../sleep_entry.dart';

/// Erholung nach kürzeren und nach längeren Nächten, aus den eigenen
/// Einträgen. Zeigt, wie viel eine kurze Nacht den Tag tatsächlich
/// beeinflusst – oft weniger, als man nachts befürchtet.
class RestComparison {
  const RestComparison({
    required this.shortNights,
    required this.longNights,
    required this.shortSleepMinutes,
    required this.longSleepMinutes,
    required this.shortRest,
    required this.longRest,
  });

  final int shortNights;
  final int longNights;
  final int shortSleepMinutes;
  final int longSleepMinutes;

  /// Durchschnittliche Erholung, 1 bis 5.
  final double shortRest;
  final double longRest;
}

/// So viele Nächte mit Angabe zur Erholung braucht der Vergleich.
// TODO(fachlich): Mindestzahl und Aufteilung (kürzere Hälfte nach
// Schlafdauer) prüfen. Die Erholung im Tagebuch bezieht sich auf den Tag
// nach der Nacht.
const int restComparisonMinimumNights = 6;

/// Wie viele der neuesten Nächte in den Vergleich eingehen.
const int restComparisonWindow = 28;

RestComparison? compareRestAfterShortNights(List<SleepEntry> entries) {
  final rated = [
    for (final entry in [...entries]..sort((a, b) => b.date.compareTo(a.date)))
      if (entry.restedness != null) entry,
  ].take(restComparisonWindow).toList();
  if (rated.length < restComparisonMinimumNights) return null;
  final bySleep = [
    for (final entry in rated) (entry: entry, sleep: calculateSleep(entry).sleepDuration),
  ]..sort((a, b) => a.sleep.compareTo(b.sleep));
  final half = bySleep.length ~/ 2;
  final short = bySleep.take(half).toList();
  final long = bySleep.skip(half).toList();
  double rest(List<({SleepEntry entry, int sleep})> nights) =>
      nights.map((night) => night.entry.restedness!).reduce((a, b) => a + b) /
      nights.length;
  int sleep(List<({SleepEntry entry, int sleep})> nights) =>
      (nights.map((night) => night.sleep).reduce((a, b) => a + b) / nights.length)
          .round();
  return RestComparison(
    shortNights: short.length,
    longNights: long.length,
    shortSleepMinutes: sleep(short),
    longSleepMinutes: sleep(long),
    shortRest: rest(short),
    longRest: rest(long),
  );
}

/// Eine Woche im eigenen Verlauf.
class WeekSummary {
  const WeekSummary({
    required this.from,
    required this.nights,
    required this.efficiency,
    required this.sleepMinutes,
  });

  /// Erste Nacht der Woche, `yyyy-MM-dd`.
  final String from;
  final int nights;
  final int efficiency;
  final int sleepMinutes;
}

/// Wochen ab der ersten eingetragenen Nacht; Wochen mit weniger als drei
/// Nächten fehlen, weil einzelne Schätzungen stark schwanken. Höchstens die
/// letzten [maxWeeks] Wochen, älteste zuerst.
// TODO(fachlich): Mindestzahl an Nächten je Woche prüfen.
List<WeekSummary> weeklyTimeline(List<SleepEntry> entries, {int maxWeeks = 12}) {
  if (entries.isEmpty) return const [];
  final sorted = [...entries]..sort((a, b) => a.date.compareTo(b.date));
  final first = DateTime.parse(sorted.first.date);
  final weeks = <int, List<SleepEntry>>{};
  for (final entry in sorted) {
    final index = DateTime.parse(entry.date).difference(first).inDays ~/ 7;
    (weeks[index] ??= []).add(entry);
  }
  final result = <WeekSummary>[];
  for (final MapEntry(key: index, value: nights) in weeks.entries) {
    if (nights.length < 3) continue;
    final calculations = nights.map(calculateSleep).toList();
    int average(int Function(SleepCalculation) value) =>
        (calculations.map(value).reduce((a, b) => a + b) / calculations.length)
            .round();
    final start = first.add(Duration(days: index * 7));
    result.add(
      WeekSummary(
        from: '${start.year}-${start.month.toString().padLeft(2, '0')}-'
            '${start.day.toString().padLeft(2, '0')}',
        nights: nights.length,
        efficiency: average((night) => night.efficiency),
        sleepMinutes: average((night) => night.sleepDuration),
      ),
    );
  }
  return result.length > maxWeeks
      ? result.sublist(result.length - maxWeeks)
      : result;
}
