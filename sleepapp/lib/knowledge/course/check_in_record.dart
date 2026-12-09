/// Ergebnis eines abgeschlossenen Check-ins. Bleibt lokal im Kurszustand,
/// ist im Kursverlauf einsehbar und kommt nur auf ausdrücklichen Wunsch in
/// den PDF-Bericht.
class CheckInRecord {
  const CheckInRecord({
    required this.definitionId,
    required this.at,
    required this.userStarted,
    this.stepId,
    this.answers = const {},
    this.metrics = const {},
    this.baselineMetrics = const {},
    this.tipIds = const [],
    this.warnings = const [],
    this.adjustment,
    this.targetBefore,
    this.targetAfter,
  });

  /// Welcher Check-in, etwa `first-look`, `welcome-back` oder `manual`.
  final String definitionId;

  /// Der Kursschritt, den der Check-in abgeschlossen hat, falls einer.
  final String? stepId;
  final DateTime at;

  /// Selbst gestartet; zählt nicht zur Grenze von einem angebotenen
  /// Check-in in drei Tagen.
  final bool userStarted;

  /// Antworten je Frage-Id (Ids der gewählten Optionen).
  final Map<String, List<String>> answers;

  /// Durchschnitte der letzten Nächte je Kennzahl (Name aus `DiaryMetric`).
  final Map<String, double> metrics;

  /// Durchschnitte der Vergleichswoche, soweit vorhanden.
  final Map<String, double> baselineMetrics;
  final List<String> tipIds;

  /// Namen aus `CheckInWarning`.
  final List<String> warnings;

  /// Vorschlag zum Schlaffenster (Name aus `AdjustmentKind`), falls einer
  /// gemacht wurde.
  final String? adjustment;

  /// Bettzeit-Ziel vor und nach der Entscheidung im Check-in.
  final int? targetBefore;
  final int? targetAfter;

  bool get changedTarget =>
      targetBefore != null && targetAfter != null && targetBefore != targetAfter;

  Map<String, Object?> toJson() => {
    'definitionId': definitionId,
    'stepId': stepId,
    'at': at.toIso8601String(),
    'userStarted': userStarted,
    'answers': answers,
    'metrics': metrics,
    'baselineMetrics': baselineMetrics,
    'tipIds': tipIds,
    'warnings': warnings,
    'adjustment': adjustment,
    'targetBefore': targetBefore,
    'targetAfter': targetAfter,
  };

  /// Liefert null für unbrauchbare Einträge, statt den ganzen Kursstand
  /// scheitern zu lassen.
  static CheckInRecord? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final id = json['definitionId'];
    final at = json['at'] is String ? DateTime.tryParse(json['at'] as String) : null;
    if (id is! String || at == null) return null;
    return CheckInRecord(
      definitionId: id,
      stepId: json['stepId'] is String ? json['stepId'] as String : null,
      at: at,
      userStarted: json['userStarted'] == true,
      answers: {
        if (json['answers'] case final Map<String, dynamic> answers)
          for (final entry in answers.entries)
            if (entry.value is List)
              entry.key: [
                for (final value in entry.value as List)
                  if (value is String) value,
              ],
      },
      metrics: _numbers(json['metrics']),
      baselineMetrics: _numbers(json['baselineMetrics']),
      tipIds: _strings(json['tipIds']),
      warnings: _strings(json['warnings']),
      adjustment: json['adjustment'] is String ? json['adjustment'] as String : null,
      targetBefore: json['targetBefore'] is num ? (json['targetBefore'] as num).toInt() : null,
      targetAfter: json['targetAfter'] is num ? (json['targetAfter'] as num).toInt() : null,
    );
  }

  static Map<String, double> _numbers(Object? json) => {
    if (json case final Map<String, dynamic> map)
      for (final entry in map.entries)
        if (entry.value is num) entry.key: (entry.value as num).toDouble(),
  };

  static List<String> _strings(Object? json) => [
    if (json is List)
      for (final value in json)
        if (value is String) value,
  ];
}
