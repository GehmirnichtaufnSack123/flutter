const int minimumBedTargetMinutes = 300;
const int maximumBedTargetMinutes = 600;
const int bedTargetIncreaseEfficiency = 90;
const int bedTargetStepMinutes = 15;
const int bedOverrunToleranceMinutes = 15;

/// Version des gespeicherten Tagebuch-Formats. Version 1 kannte nur
/// Zubettgehen, Einschlafuhrzeit, Aufwachen und eine Liste von Wachphasen.
const int sleepDiarySchemaVersion = 2;

/// Neue Nächte lassen sich bis so viele Nächte rückwirkend eintragen.
/// Vorhandene Einträge bleiben unabhängig davon bearbeitbar.
const int diaryBackfillNights = 3;

const int maximumEstimateMinutes = 600;
const int maximumAwakenings = 30;

// Derselbe Text wird im Erststart, in den Einstellungen, im CBT-I-Blatt und im Arzt-PDF gezeigt.
const String sleepSafetyNotice =
    'Ein kürzeres Bettzeit-Ziel kann am Anfang müder machen. '
    'Sprich vorher mit deiner Ärztin oder deinem Arzt, wenn du '
    'starke Tagesschläfrigkeit spürst oder an eine Schlafapnoe '
    'denkst. Bei bipolarer Störung mit Manie oder Hypomanie und '
    'bei schlecht eingestellter Epilepsie kläre vorher mit '
    'deiner Ärztin oder deinem Arzt, ob eine Verkürzung der '
    'Bettzeit passt. SleepAI setzt das Bettzeit-Ziel nie unter '
    'fünf Stunden. Wenn du sehr müde bist, fahre nicht Auto.';

/// Felder, die ein Eintrag nicht enthält, weil er aus dem alten Format
/// übernommen wurde. Sie werden als „nicht erfasst“ angezeigt.
enum DiaryField { lightsOut, outOfBed, quality, restedness }

/// Ein Eintrag im Schlaftagebuch, angelehnt an die Kernfragen des
/// Consensus Sleep Diary (Carney et al. 2012, doi:10.5665/sleep.1642).
///
/// [date] ist der Abend, an dem die Nacht beginnt („Nacht vom 8. auf den 9.“).
/// Uhrzeiten sind `HH:mm` im 24-Stunden-Format. Einschlafdauer und Wachzeit
/// sind Schätzungen in Minuten; nachts auf die Uhr zu schauen ist nicht nötig.
class SleepEntry {
  const SleepEntry({
    required this.id,
    required this.date,
    required this.bedTime,
    required this.lightsOutTime,
    required this.sleepLatencyMinutes,
    required this.awakeningCount,
    required this.wakeAfterSleepOnsetMinutes,
    required this.finalWakeTime,
    required this.outOfBedTime,
    this.quality,
    this.restedness,
    this.napMinutes,
    this.caffeineAfter14,
    this.alcoholEvening,
    this.comment = '',
    this.bedTargetAtEntry,
    this.notRecorded = const {},
  });

  final int id;
  final String date;

  /// Zubettgehen.
  final String bedTime;

  /// Licht aus beziehungsweise der Zeitpunkt, ab dem geschlafen werden sollte.
  final String lightsOutTime;

  /// Geschätzte Einschlafdauer nach „Licht aus“.
  final int sleepLatencyMinutes;

  /// Anzahl nächtlicher Wachphasen (ohne das endgültige Aufwachen).
  final int awakeningCount;

  /// Geschätzte Gesamtdauer der nächtlichen Wachphasen.
  final int wakeAfterSleepOnsetMinutes;

  /// Endgültiges Aufwachen.
  final String finalWakeTime;

  /// Bett verlassen.
  final String outOfBedTime;

  /// Schlafqualität, 1 (sehr schlecht) bis 5 (sehr gut).
  final int? quality;

  /// Erholung und Befinden am Tag, 1 (gar nicht erholt) bis 5 (sehr erholt).
  final int? restedness;

  /// Gesamtdauer der Nickerchen am Vortag, null wenn nicht angegeben.
  final int? napMinutes;
  final bool? caffeineAfter14;
  final bool? alcoholEvening;
  final String comment;
  final int? bedTargetAtEntry;
  final Set<DiaryField> notRecorded;

  SleepCalculation get calculation => calculateSleep(this);

  bool isRecorded(DiaryField field) => !notRecorded.contains(field);

  /// True, wenn der Eintrag aus dem alten Format übernommen wurde.
  bool get isLegacy => notRecorded.isNotEmpty;

  bool get bedTargetExceeded {
    final target = bedTargetAtEntry;
    return target != null &&
        calculation.timeInBed > target + bedOverrunToleranceMinutes;
  }

  SleepEntry copyWith({String? comment}) => SleepEntry(
    id: id,
    date: date,
    bedTime: bedTime,
    lightsOutTime: lightsOutTime,
    sleepLatencyMinutes: sleepLatencyMinutes,
    awakeningCount: awakeningCount,
    wakeAfterSleepOnsetMinutes: wakeAfterSleepOnsetMinutes,
    finalWakeTime: finalWakeTime,
    outOfBedTime: outOfBedTime,
    quality: quality,
    restedness: restedness,
    napMinutes: napMinutes,
    caffeineAfter14: caffeineAfter14,
    alcoholEvening: alcoholEvening,
    comment: comment ?? this.comment,
    bedTargetAtEntry: bedTargetAtEntry,
    notRecorded: notRecorded,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'date': date,
    'bedTime': bedTime,
    'lightsOutTime': lightsOutTime,
    'sleepLatencyMinutes': sleepLatencyMinutes,
    'awakeningCount': awakeningCount,
    'wakeAfterSleepOnsetMinutes': wakeAfterSleepOnsetMinutes,
    'finalWakeTime': finalWakeTime,
    'outOfBedTime': outOfBedTime,
    'quality': quality,
    'restedness': restedness,
    'napMinutes': napMinutes,
    'caffeineAfter14': caffeineAfter14,
    'alcoholEvening': alcoholEvening,
    'comment': comment,
    'bedTargetAtEntry': bedTargetAtEntry,
    'notRecorded': [for (final field in notRecorded) field.name],
  };

  /// Liest einen Eintrag im aktuellen Format oder, falls die Felder des
  /// alten Formats vorliegen, einen Eintrag aus Version 1.
  factory SleepEntry.fromJson(Map<String, Object?> json) {
    if (!json.containsKey('lightsOutTime') && json.containsKey('sleepTime')) {
      return SleepEntry.fromV1Json(json);
    }
    final date = _requireDate(json['date']);
    final times = [
      for (final key in [
        'bedTime',
        'lightsOutTime',
        'finalWakeTime',
        'outOfBedTime',
      ])
        _requireTime(json[key], key),
    ];
    final notRecorded = <DiaryField>{};
    final rawNotRecorded = json['notRecorded'];
    if (rawNotRecorded is List) {
      for (final name in rawNotRecorded) {
        for (final field in DiaryField.values) {
          if (field.name == name) notRecorded.add(field);
        }
      }
    }
    return SleepEntry(
      id: _idFrom(json['id'], date),
      date: date,
      bedTime: times[0],
      lightsOutTime: times[1],
      sleepLatencyMinutes: _requireMinutes(
        json['sleepLatencyMinutes'],
        'sleepLatencyMinutes',
      ),
      awakeningCount: _requireMinutes(json['awakeningCount'], 'awakeningCount'),
      wakeAfterSleepOnsetMinutes: _requireMinutes(
        json['wakeAfterSleepOnsetMinutes'],
        'wakeAfterSleepOnsetMinutes',
      ),
      finalWakeTime: times[2],
      outOfBedTime: times[3],
      quality: _rating(json['quality']),
      restedness: _rating(json['restedness']),
      napMinutes: _optionalMinutes(json['napMinutes']),
      caffeineAfter14: json['caffeineAfter14'] is bool
          ? json['caffeineAfter14']! as bool
          : null,
      alcoholEvening: json['alcoholEvening'] is bool
          ? json['alcoholEvening']! as bool
          : null,
      comment: json['comment'] is String ? json['comment']! as String : '',
      bedTargetAtEntry: json['bedTargetAtEntry'] is num
          ? (json['bedTargetAtEntry']! as num).toInt()
          : null,
      notRecorded: notRecorded,
    );
  }

  /// Übernimmt einen Eintrag aus Version 1.
  ///
  /// „Licht aus“ war dort nicht erfasst und wird gleich dem Zubettgehen
  /// gesetzt; die Einschlafdauer ergibt sich aus der alten Einschlafuhrzeit.
  /// Die Aufstehzeit war nicht erfasst und wird gleich der Aufwachzeit
  /// gesetzt. Dadurch bleiben Bettzeit, Schlafdauer und Schlafeffizienz alter
  /// Einträge unverändert.
  factory SleepEntry.fromV1Json(Map<String, Object?> json) {
    final date = _requireDate(json['date']);
    final bedTime = _requireTime(json['bedTime'], 'bedTime');
    final sleepTime = _requireTime(json['sleepTime'], 'sleepTime');
    final wakeTime = _requireTime(json['wakeTime'], 'wakeTime');
    final rawAwakePeriods = json['awakePeriods'];
    final awakePeriods = rawAwakePeriods is List
        ? rawAwakePeriods
              .map(_awakePeriodMinutes)
              .where((minutes) => minutes > 0)
              .toList()
        : <int>[];
    return SleepEntry(
      id: _idFrom(json['id'], date),
      date: date,
      bedTime: bedTime,
      lightsOutTime: bedTime,
      sleepLatencyMinutes: _clockMinutesBetween(
        _timeToMinutes(bedTime),
        _timeToMinutes(sleepTime),
      ),
      awakeningCount: awakePeriods.length,
      wakeAfterSleepOnsetMinutes: awakePeriods.fold<int>(
        0,
        (total, minutes) => total + minutes,
      ),
      finalWakeTime: wakeTime,
      outOfBedTime: wakeTime,
      comment: json['comment'] is String ? json['comment']! as String : '',
      bedTargetAtEntry: json['bedTargetAtEntry'] is num
          ? (json['bedTargetAtEntry']! as num).toInt()
          : null,
      notRecorded: const {
        DiaryField.lightsOut,
        DiaryField.outOfBed,
        DiaryField.quality,
        DiaryField.restedness,
      },
    );
  }
}

class SleepCalculation {
  const SleepCalculation({
    required this.timeInBed,
    required this.sleepDuration,
    required this.sleepLatency,
    required this.midNightAwake,
    required this.beforeLightsOut,
    required this.afterFinalWake,
    required this.efficiency,
  });

  /// Bettzeit: Aufstehzeit minus Zubettgehzeit.
  final int timeInBed;

  /// Schlafdauer: (Aufwachzeit − Licht aus) − Einschlafdauer − Wachzeit.
  final int sleepDuration;

  /// Geschätzte Einschlafdauer nach „Licht aus“.
  final int sleepLatency;

  /// Geschätzte Wachzeit in der Nacht.
  final int midNightAwake;

  /// Zeit im Bett vor „Licht aus“, etwa zum Lesen.
  final int beforeLightsOut;

  /// Zeit im Bett zwischen endgültigem Aufwachen und Aufstehen.
  final int afterFinalWake;

  /// Schlafeffizienz in Prozent: Schlafdauer / Bettzeit.
  final int efficiency;

  /// Gesamte Zeit, die man wach im Bett lag.
  int get awakeInBed => timeInBed - sleepDuration;
}

/// Liefert den Abstand eines lokalen Uhrzeit-Zeitpunkts zu UTC. Die
/// Standardregel nutzt die Zeitzone des Geräts; Tests geben eine feste
/// Regel vor, damit Sommerzeit-Fälle auf jedem Rechner gleich laufen.
typedef UtcOffsetRule = Duration Function(DateTime wallTime);

Duration deviceUtcOffset(DateTime wallTime) => DateTime(
  wallTime.year,
  wallTime.month,
  wallTime.day,
  wallTime.hour,
  wallTime.minute,
).timeZoneOffset;

/// Die vier Uhrzeiten einer Nacht als echte Zeitpunkte (UTC).
///
/// Zubettgehen ab 12 Uhr gehört zum Abend von [SleepEntry.date], früher zum
/// folgenden Morgen. Jede weitere Uhrzeit ist das erste Vorkommen nach der
/// vorherigen. Weil die Zeitpunkte über die Zeitzonenregel umgerechnet
/// werden, ist eine Nacht mit Zeitumstellung eine Stunde kürzer oder länger.
({DateTime bed, DateTime lightsOut, DateTime finalWake, DateTime outOfBed})
nightInstants(SleepEntry entry, {UtcOffsetRule offsetRule = deviceUtcOffset}) {
  final day = DateTime.parse(entry.date);
  final bed = _timeToMinutes(entry.bedTime);
  final bedWall = bed < 12 * 60 ? bed + 24 * 60 : bed;
  final lightsOutWall = _nextWallMinutes(
    bedWall,
    _timeToMinutes(entry.lightsOutTime),
  );
  final finalWakeWall = _nextWallMinutes(
    lightsOutWall,
    _timeToMinutes(entry.finalWakeTime),
  );
  final outOfBedWall = _nextWallMinutes(
    finalWakeWall,
    _timeToMinutes(entry.outOfBedTime),
  );
  DateTime instant(int wallMinutes) {
    final wall = DateTime.utc(
      day.year,
      day.month,
      day.day,
    ).add(Duration(minutes: wallMinutes));
    return wall.subtract(offsetRule(wall));
  }

  return (
    bed: instant(bedWall),
    lightsOut: instant(lightsOutWall),
    finalWake: instant(finalWakeWall),
    outOfBed: instant(outOfBedWall),
  );
}

SleepCalculation calculateSleep(
  SleepEntry entry, {
  UtcOffsetRule offsetRule = deviceUtcOffset,
}) {
  final night = nightInstants(entry, offsetRule: offsetRule);
  int minutes(DateTime from, DateTime to) {
    final difference = to.difference(from).inMinutes;
    return difference < 0 ? 0 : difference;
  }

  final timeInBed = minutes(night.bed, night.outOfBed);
  final opportunity = minutes(night.lightsOut, night.finalWake);
  final awake = entry.sleepLatencyMinutes + entry.wakeAfterSleepOnsetMinutes;
  final sleepDuration = opportunity > awake ? opportunity - awake : 0;
  final efficiency = timeInBed > 0
      ? (sleepDuration / timeInBed * 100).round().clamp(0, 100).toInt()
      : 0;

  return SleepCalculation(
    timeInBed: timeInBed,
    sleepDuration: sleepDuration,
    sleepLatency: entry.sleepLatencyMinutes,
    midNightAwake: entry.wakeAfterSleepOnsetMinutes,
    beforeLightsOut: minutes(night.bed, night.lightsOut),
    afterFinalWake: minutes(night.finalWake, night.outOfBed),
    efficiency: efficiency,
  );
}

/// Prüft einen Eintrag auf Widersprüche und liefert verständliche Hinweise.
/// Eine leere Liste bedeutet: Der Eintrag ist stimmig.
///
/// Weil jede Uhrzeit als nächstes Vorkommen nach der vorherigen gelesen wird,
/// zeigt sich „Aufstehen vor dem Aufwachen“ als Abstand von über zwölf Stunden.
List<String> validateSleepEntry(SleepEntry entry) {
  final problems = <String>[];
  final night = nightInstants(entry);
  Duration gap(DateTime from, DateTime to) => to.difference(from);
  const implausible = Duration(hours: 12);

  if (gap(night.bed, night.lightsOut) > implausible) {
    problems.add('„Licht aus“ liegt vor dem Zubettgehen.');
  }
  if (gap(night.finalWake, night.outOfBed) > implausible) {
    problems.add('Die Aufstehzeit liegt vor der Aufwachzeit.');
  }
  if (gap(night.bed, night.outOfBed) > const Duration(hours: 20)) {
    problems.add('Die Zeit im Bett ist länger als 20 Stunden.');
  }
  final opportunity = gap(night.lightsOut, night.finalWake).inMinutes;
  if (entry.sleepLatencyMinutes + entry.wakeAfterSleepOnsetMinutes >
      opportunity) {
    problems.add(
      'Einschlafdauer und Wachzeit sind zusammen länger als die Zeit von '
      '„Licht aus“ bis zum Aufwachen.',
    );
  }
  if (entry.awakeningCount == 0 && entry.wakeAfterSleepOnsetMinutes > 0) {
    problems.add(
      'Du hast nächtliche Wachzeit angegeben, aber keine Wachphase.',
    );
  }
  for (final value in [
    entry.sleepLatencyMinutes,
    entry.wakeAfterSleepOnsetMinutes,
  ]) {
    if (value < 0 || value > maximumEstimateMinutes) {
      problems.add('Minutenangaben liegen zwischen 0 und 600.');
      break;
    }
  }
  if (entry.awakeningCount < 0 || entry.awakeningCount > maximumAwakenings) {
    problems.add('Die Anzahl der Wachphasen liegt zwischen 0 und 30.');
  }
  return problems;
}

/// Nächte, die neu eingetragen werden dürfen: die letzten
/// [diaryBackfillNights] Nächte vor [today] (gestern ist die jüngste).
bool isNightOpenForNewEntry(DateTime night, DateTime today) {
  final day = DateTime(night.year, night.month, night.day);
  final latest = DateTime(today.year, today.month, today.day - 1);
  final earliest = DateTime(
    today.year,
    today.month,
    today.day - diaryBackfillNights,
  );
  return !day.isAfter(latest) && !day.isBefore(earliest);
}

const String notRecordedLabel = 'nicht erfasst';

/// Beschriftete Zeilen für Detailansicht und Bericht. Werte, die ein aus
/// dem alten Format übernommener Eintrag nicht enthält, heißen „nicht erfasst“.
List<({String label, String value})> describeSleepEntry(SleepEntry entry) {
  final calculation = entry.calculation;
  String recorded(DiaryField field, String value) =>
      entry.isRecorded(field) ? value : notRecordedLabel;
  String rating(int? value) => value == null ? notRecordedLabel : '$value von 5';
  String yesNo(bool? value) => value == null
      ? notRecordedLabel
      : value
      ? 'ja'
      : 'nein';

  return [
    (label: 'Ins Bett gegangen', value: entry.bedTime),
    (
      label: 'Licht aus',
      value: recorded(DiaryField.lightsOut, entry.lightsOutTime),
    ),
    (
      label: 'Bis zum Einschlafen',
      value: formatDuration(entry.sleepLatencyMinutes),
    ),
    (
      label: 'Nachts wach',
      value: entry.awakeningCount == 0
          ? 'gar nicht'
          : '${entry.awakeningCount}-mal, zusammen '
                '${formatDuration(entry.wakeAfterSleepOnsetMinutes)}',
    ),
    (label: 'Endgültig aufgewacht', value: entry.finalWakeTime),
    (
      label: 'Aufgestanden',
      value: recorded(DiaryField.outOfBed, entry.outOfBedTime),
    ),
    (label: 'Zeit im Bett', value: formatDuration(calculation.timeInBed)),
    (
      label: 'Geschätzte Schlafdauer',
      value: formatDuration(calculation.sleepDuration),
    ),
    (label: 'Schlafeffizienz', value: '${calculation.efficiency} %'),
    (label: 'Schlafqualität', value: rating(entry.quality)),
    (label: 'Erholung', value: rating(entry.restedness)),
    if (entry.napMinutes != null)
      (
        label: 'Nickerchen',
        value: entry.napMinutes == 0
            ? 'keins'
            : formatDuration(entry.napMinutes!),
      ),
    if (entry.caffeineAfter14 != null)
      (label: 'Koffein nach 14 Uhr', value: yesNo(entry.caffeineAfter14)),
    if (entry.alcoholEvening != null)
      (label: 'Alkohol am Abend', value: yesNo(entry.alcoholEvening)),
    (label: 'Bettzeit-Ziel damals', value: bedTargetLabel(entry.bedTargetAtEntry)),
  ];
}

String formatDuration(int minutes) {
  final hours = minutes ~/ 60;
  final remainingMinutes = minutes % 60;
  if (hours == 0) return '$remainingMinutes Min';
  if (remainingMinutes == 0) return '$hours Std';
  return '$hours Std $remainingMinutes Min';
}

String formatBedTarget(int minutes) {
  final hours = minutes ~/ 60;
  final remainingMinutes = minutes % 60;
  if (remainingMinutes == 0) return '$hours Std';
  return '$hours Std $remainingMinutes Min';
}

int normalizeBedTargetMinutes(int minutes) {
  final clamped = minutes.clamp(
    minimumBedTargetMinutes,
    maximumBedTargetMinutes,
  );
  return (clamped / bedTargetStepMinutes).round() * bedTargetStepMinutes;
}

String bedTargetLabel(int? minutes) =>
    minutes == null ? 'noch kein Ziel' : formatBedTarget(minutes);

/// Prüft eine gespeicherte oder eingegebene Uhrzeit im Format `HH:mm`.
bool isValidClockTime(String time) {
  try {
    _timeToMinutes(time);
    return true;
  } on FormatException {
    return false;
  }
}

int _timeToMinutes(String time) {
  final parts = time.split(':');
  if (parts.length != 2) {
    throw FormatException('Ungültige Uhrzeit: $time');
  }
  final hours = int.tryParse(parts[0]);
  final minutes = int.tryParse(parts[1]);
  if (hours == null ||
      minutes == null ||
      hours < 0 ||
      hours > 23 ||
      minutes < 0 ||
      minutes > 59) {
    throw FormatException('Ungültige Uhrzeit: $time');
  }
  return hours * 60 + minutes;
}

int _nextWallMinutes(int previousWall, int clockMinutes) {
  final previousClock = previousWall % (24 * 60);
  return previousWall + _clockMinutesBetween(previousClock, clockMinutes);
}

int _clockMinutesBetween(int start, int end) {
  final difference = end - start;
  return difference < 0 ? difference + 24 * 60 : difference;
}

String _requireDate(Object? value) {
  if (value is! String || DateTime.tryParse(value) == null) {
    throw FormatException('Ungültiges Datum: $value');
  }
  return value;
}

String _requireTime(Object? value, String field) {
  if (value is! String) {
    throw FormatException('Unvollständiger Schlafeintrag: $field fehlt.');
  }
  _timeToMinutes(value);
  return value;
}

int _requireMinutes(Object? value, String field) {
  if (value is! num || value < 0) {
    throw FormatException('Ungültiger Wert für $field: $value');
  }
  return value.toInt();
}

int? _optionalMinutes(Object? value) =>
    value is num && value >= 0 ? value.toInt() : null;

int? _rating(Object? value) {
  if (value is! num) return null;
  final rating = value.toInt();
  return rating >= 1 && rating <= 5 ? rating : null;
}

int _idFrom(Object? rawId, String date) =>
    rawId is num ? rawId.toInt() : DateTime.parse(date).millisecondsSinceEpoch;

int _awakePeriodMinutes(Object? value) {
  if (value is num) return value.toInt();
  if (value is Map<String, dynamic>) {
    final start = value['start'];
    final end = value['end'];
    if (start is String && end is String) {
      try {
        final startMinutes = _timeToMinutes(start);
        final endMinutes = _timeToMinutes(end);
        final duration = _clockMinutesBetween(startMinutes, endMinutes);
        return duration == 0 ? 15 : duration;
      } on FormatException {
        return 15;
      }
    }
  }
  return int.tryParse('$value') ?? 0;
}
