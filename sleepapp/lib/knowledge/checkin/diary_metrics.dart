import '../../sleep_entry.dart';

/// Kennzahlen aus dem Tagebuch, die ein Check-in zeigen kann.
enum DiaryMetric {
  efficiency(label: 'Schlafeffizienz', higherIsBetter: true),
  sleepLatency(label: 'Einschlafdauer', higherIsBetter: false),
  wakeAfterSleepOnset(label: 'Wach in der Nacht', higherIsBetter: false),
  awakeInBed(label: 'Wach im Bett', higherIsBetter: false),
  sleepDuration(label: 'Schlafdauer', higherIsBetter: true),
  quality(label: 'Schlafqualität', higherIsBetter: true);

  const DiaryMetric({required this.label, required this.higherIsBetter});

  final String label;
  final bool higherIsBetter;

  bool get isMinutes =>
      this != DiaryMetric.efficiency && this != DiaryMetric.quality;
}

/// Wert einer Kennzahl für eine Nacht; null, wenn nicht erfasst.
double? metricValue(DiaryMetric metric, SleepEntry entry, SleepCalculation night) =>
    switch (metric) {
      DiaryMetric.efficiency => night.efficiency.toDouble(),
      DiaryMetric.sleepLatency => night.sleepLatency.toDouble(),
      DiaryMetric.wakeAfterSleepOnset => night.midNightAwake.toDouble(),
      DiaryMetric.awakeInBed => night.awakeInBed.toDouble(),
      DiaryMetric.sleepDuration => night.sleepDuration.toDouble(),
      DiaryMetric.quality => entry.quality?.toDouble(),
    };

/// Zeigt einen Wert so, wie ihn auch das Tagebuch zeigt.
String formatMetric(DiaryMetric metric, double value) => switch (metric) {
  DiaryMetric.efficiency => '${value.round()} %',
  DiaryMetric.quality => '${value.toStringAsFixed(1).replaceAll('.', ',')} von 5',
  _ => formatDuration(value.round()),
};

/// Dieselbe Angabe zum Vorlesen.
String speakMetric(DiaryMetric metric, double value) => switch (metric) {
  DiaryMetric.efficiency => '${value.round()} Prozent',
  DiaryMetric.quality =>
    '${value.toStringAsFixed(1).replaceAll('.', ',')} von 5',
  _ => _spokenMinutes(value.round()),
};

String _spokenMinutes(int minutes) {
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  final h = hours == 1 ? 'eine Stunde' : '$hours Stunden';
  final m = rest == 1 ? 'eine Minute' : '$rest Minuten';
  if (hours == 0) return m;
  if (rest == 0) return h;
  return '$h und $m';
}

class NightValue {
  const NightValue({required this.date, required this.value});

  /// Datum der Nacht (Abend des Zubettgehens), `yyyy-MM-dd`.
  final String date;
  final double value;
}

class MetricComparison {
  const MetricComparison({
    required this.metric,
    required this.nights,
    required this.recentAverage,
    this.baselineAverage,
  });

  final DiaryMetric metric;

  /// Die Nächte des Zeitraums, älteste zuerst; nur erfasste Werte.
  final List<NightValue> nights;
  final double recentAverage;
  final double? baselineAverage;

  /// Veränderung gegenüber der Vergleichswoche, positiv heißt besser.
  double? get improvement {
    final baseline = baselineAverage;
    if (baseline == null) return null;
    final change = recentAverage - baseline;
    return metric.higherIsBetter ? change : -change;
  }

  /// Ob die Veränderung groß genug ist, um sie zu benennen. Kleine
  /// Schwankungen sind bei geschätzten Werten normal.
  // TODO(fachlich): Schwellen für eine „spürbare“ Veränderung prüfen
  // (derzeit 3 Prozentpunkte Effizienz, 5 Minuten und 10 %, 0,3 Punkte Qualität).
  bool get isNotable {
    final change = improvement?.abs();
    final baseline = baselineAverage;
    if (change == null || baseline == null) return false;
    return switch (metric) {
      DiaryMetric.efficiency => change >= 3,
      DiaryMetric.quality => change >= 0.3,
      _ => change >= 5 && change >= baseline.abs() * 0.1,
    };
  }

  /// Relative Veränderung, um die auffälligste Kennzahl zu finden.
  double get relativeChange {
    final change = improvement;
    final baseline = baselineAverage;
    if (change == null || baseline == null || baseline == 0) return 0;
    return (change / baseline).abs();
  }
}

class DiaryComparison {
  const DiaryComparison({
    required this.recentNights,
    required this.baselineNights,
    required this.metrics,
  });

  final int recentNights;
  final int baselineNights;
  final Map<DiaryMetric, MetricComparison> metrics;

  bool get hasBaseline => baselineNights > 0;
}

/// So viele Nächte braucht ein Zeitraum, damit Elli Durchschnitte nennt.
// TODO(fachlich): Mindestzahl prüfen; einzelne Schätzungen schwanken stark.
const int minimumNightsForComparison = 3;

/// Der Zeitraum eines Check-ins: die Nächte der letzten 7 Abende vor [now].
const int recentWindowNights = 7;

/// Vergleicht die Nächte der letzten Woche mit einer Vergleichswoche.
///
/// Als Vergleich dient bis zum Schlaffenster die Zeit vor der letzten Woche:
/// höchstens die 7 frühesten eingetragenen Nächte, wenn es mindestens
/// [minimumNightsForComparison] davon gibt. So sieht man im Verlauf, was
/// sich seit dem Start des Tagebuchs verändert hat.
///
/// Mit gestartetem Schlaffenster gilt die in M5 gespeicherte Ausgangswoche
/// ([baselineFrom] bis [baselineTo]).
DiaryComparison compareToBaseline(
  List<SleepEntry> entries,
  DateTime now, {
  String? baselineFrom,
  String? baselineTo,
  UtcOffsetRule offsetRule = deviceUtcOffset,
}) {
  final today = DateTime(now.year, now.month, now.day);
  final windowStart = _key(today.subtract(const Duration(days: recentWindowNights)));
  final sorted = [...entries]..sort((a, b) => a.date.compareTo(b.date));
  // Nächte der Ausgangswoche zählen nicht zugleich als „letzte Woche“.
  final recent = [
    for (final entry in sorted)
      if (entry.date.compareTo(windowStart) >= 0 &&
          (baselineTo == null || entry.date.compareTo(baselineTo) > 0))
        entry,
  ];
  final earlier = baselineFrom != null && baselineTo != null
      ? [
          for (final entry in sorted)
            if (entry.date.compareTo(baselineFrom) >= 0 &&
                entry.date.compareTo(baselineTo) <= 0)
              entry,
        ]
      : [
          for (final entry in sorted)
            if (entry.date.compareTo(windowStart) < 0) entry,
        ].take(7).toList();
  final baseline =
      earlier.length >= minimumNightsForComparison ? earlier : <SleepEntry>[];

  final metrics = <DiaryMetric, MetricComparison>{};
  if (recent.length >= minimumNightsForComparison) {
    for (final metric in DiaryMetric.values) {
      final nights = _values(metric, recent, offsetRule);
      if (nights.length < minimumNightsForComparison) continue;
      final baselineValues = _values(metric, baseline, offsetRule);
      metrics[metric] = MetricComparison(
        metric: metric,
        nights: nights,
        recentAverage: _average(nights),
        baselineAverage: baselineValues.length >= minimumNightsForComparison
            ? _average(baselineValues)
            : null,
      );
    }
  }
  return DiaryComparison(
    recentNights: recent.length,
    baselineNights: baseline.length,
    metrics: metrics,
  );
}

/// Wählt 2–3 Kennzahlen: immer die Schlafeffizienz, dann die mit der
/// größten Veränderung. Ohne Vergleichswoche entscheidet, welche Nächte man
/// in M1 als typisch gewählt hat.
List<MetricComparison> selectMetrics(
  DiaryComparison comparison, {
  Iterable<String> nightTypes = const [],
  int count = 3,
}) {
  final available = comparison.metrics;
  final picked = <DiaryMetric>[
    if (available.containsKey(DiaryMetric.efficiency)) DiaryMetric.efficiency,
  ];
  // Schlafdauer gehört zur Effizienz und wird im Satz dazu genannt.
  final candidates = [
    DiaryMetric.sleepLatency,
    DiaryMetric.wakeAfterSleepOnset,
    DiaryMetric.awakeInBed,
    DiaryMetric.quality,
  ].where(available.containsKey).toList();
  if (comparison.hasBaseline) {
    candidates.sort(
      (a, b) => available[b]!.relativeChange.compareTo(available[a]!.relativeChange),
    );
  } else {
    final types = nightTypes.toSet();
    int relevance(DiaryMetric metric) => switch (metric) {
      DiaryMetric.sleepLatency when types.contains('falling-asleep') => 0,
      DiaryMetric.wakeAfterSleepOnset
          when types.contains('staying-asleep') || types.contains('early-waking') =>
        0,
      DiaryMetric.quality => 2,
      _ => 1,
    };
    candidates.sort((a, b) => relevance(a).compareTo(relevance(b)));
  }
  for (final metric in candidates) {
    if (picked.length >= count) break;
    picked.add(metric);
  }
  return [for (final metric in picked) available[metric]!];
}

/// Ein Satz zur Kennzahl: Fortschritte konkret benennen, Rückschläge
/// einordnen, ohne zu dramatisieren.
({String text, String spoken}) describeMetric(MetricComparison comparison) {
  final metric = comparison.metric;
  final recent = comparison.recentAverage;
  final baseline = comparison.baselineAverage;
  final label = metric.label;
  final now = formatMetric(metric, recent);
  final nowSpoken = speakMetric(metric, recent);
  if (baseline == null) {
    return (
      text: '$label im Schnitt der letzten Nächte: $now.',
      spoken: '$label im Schnitt der letzten Nächte: $nowSpoken.',
    );
  }
  final before = formatMetric(metric, baseline);
  final beforeSpoken = speakMetric(metric, baseline);
  if (!comparison.isNotable) {
    return (
      text: '$label: $now, ungefähr wie zu Beginn ($before).',
      spoken: '$label: $nowSpoken, ungefähr wie zu Beginn.',
    );
  }
  final better = (comparison.improvement ?? 0) > 0;
  final direction = (recent > baseline) ? 'gestiegen' : 'gesunken';
  if (better) {
    return (
      text: '$label ist von $before auf $now $direction. Das ist ein echter Schritt.',
      spoken:
          '$label ist von $beforeSpoken auf $nowSpoken $direction. Das ist ein echter Schritt.',
    );
  }
  return (
    text:
        '$label ist von $before auf $now $direction. Solche Schwankungen gehören dazu, gerade in den ersten Wochen.',
    spoken:
        '$label ist von $beforeSpoken auf $nowSpoken $direction. Solche Schwankungen gehören dazu, gerade in den ersten Wochen.',
  );
}

List<NightValue> _values(
  DiaryMetric metric,
  List<SleepEntry> entries,
  UtcOffsetRule offsetRule,
) => [
  for (final entry in entries)
    if (metricValue(metric, entry, calculateSleep(entry, offsetRule: offsetRule))
        case final double value)
      NightValue(date: entry.date, value: value),
];

double _average(List<NightValue> values) =>
    values.map((night) => night.value).reduce((a, b) => a + b) / values.length;

String _key(DateTime day) =>
    '${day.year.toString().padLeft(4, '0')}-'
    '${day.month.toString().padLeft(2, '0')}-'
    '${day.day.toString().padLeft(2, '0')}';
