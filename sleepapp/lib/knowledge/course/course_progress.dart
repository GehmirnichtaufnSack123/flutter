import '../knowledge_model.dart';
import 'check_in_record.dart';
import '../voice/speech_pace.dart';

/// Version des gespeicherten Kurszustands.
const int courseProgressSchemaVersion = 1;

enum SleepWindowStatus {
  /// Noch nicht eingerichtet.
  notStarted,

  /// Aus einer früheren App-Version liegt ein Bettzeit-Ziel vor. Es wird im
  /// Schlaffenster-Modul als Ausgangswert angeboten, gilt aber noch nicht.
  pendingLegacy,

  /// Läuft seit [SleepWindowState.startNight].
  active,

  /// Vorübergehend ausgesetzt, etwa wegen Krankheit oder Reise.
  paused,

  /// Bewusst ohne Schlaffenster (Sicherheit oder eigener Wunsch). Kann
  /// später jederzeit gestartet werden.
  declined,
}

class SleepWindowState {
  const SleepWindowState({
    this.status = SleepWindowStatus.notStarted,
    this.startNight,
    this.targetMinutes,
    this.wakeTime,
    this.pausedAt,
    this.resumedNight,
    this.baselineFrom,
    this.baselineTo,
    this.legacyTargetMinutes,
  });

  final SleepWindowStatus status;

  /// Erste Nacht im Schlaffenster (`yyyy-MM-dd`, Abend der Nacht).
  final String? startNight;

  /// Bettzeit-Ziel in Minuten, nie unter 5 Stunden. Ändert sich nur durch
  /// eine Entscheidung des Users (Einrichten, Wochen-Check-in, Fortsetzen).
  final int? targetMinutes;

  /// Feste Aufstehzeit `HH:mm`. Gibt es auch ohne Schlaffenster.
  final String? wakeTime;
  final DateTime? pausedAt;

  /// Erste Nacht nach dem letzten Fortsetzen. Wochen zählen ab hier neu,
  /// damit nach einer Pause nicht sofort ein Wochen-Check-in ansteht.
  final String? resumedNight;

  /// Erste und letzte Nacht der Ausgangswoche, mit der Check-ins vergleichen.
  final String? baselineFrom;
  final String? baselineTo;

  /// Bettzeit-Ziel aus einer früheren App-Version.
  final int? legacyTargetMinutes;

  bool get isActive => status == SleepWindowStatus.active;

  /// Das Ziel, das gerade gilt: nur bei laufendem Schlaffenster.
  int? get activeTarget => isActive ? targetMinutes : null;

  SleepWindowState copyWith({
    SleepWindowStatus? status,
    String? startNight,
    int? targetMinutes,
    String? wakeTime,
    DateTime? pausedAt,
    bool clearPausedAt = false,
    String? resumedNight,
    String? baselineFrom,
    String? baselineTo,
  }) => SleepWindowState(
    status: status ?? this.status,
    startNight: startNight ?? this.startNight,
    targetMinutes: targetMinutes ?? this.targetMinutes,
    wakeTime: wakeTime ?? this.wakeTime,
    pausedAt: clearPausedAt ? null : pausedAt ?? this.pausedAt,
    resumedNight: resumedNight ?? this.resumedNight,
    baselineFrom: baselineFrom ?? this.baselineFrom,
    baselineTo: baselineTo ?? this.baselineTo,
    legacyTargetMinutes: legacyTargetMinutes,
  );

  Map<String, Object?> toJson() => {
    'status': status.name,
    'startNight': startNight,
    'targetMinutes': targetMinutes,
    'wakeTime': wakeTime,
    'pausedAt': pausedAt?.toIso8601String(),
    'resumedNight': resumedNight,
    'baselineFrom': baselineFrom,
    'baselineTo': baselineTo,
    'legacyTargetMinutes': legacyTargetMinutes,
  };

  factory SleepWindowState.fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return const SleepWindowState();
    String? text(String key) => json[key] is String ? json[key] as String : null;
    return SleepWindowState(
      status: SleepWindowStatus.values.firstWhere(
        (status) => status.name == json['status'],
        orElse: () => SleepWindowStatus.notStarted,
      ),
      startNight: text('startNight'),
      targetMinutes: _int(json['targetMinutes']),
      wakeTime: text('wakeTime'),
      pausedAt: _date(json['pausedAt']),
      resumedNight: text('resumedNight'),
      baselineFrom: text('baselineFrom'),
      baselineTo: text('baselineTo'),
      legacyTargetMinutes: _int(json['legacyTargetMinutes']),
    );
  }
}

/// Der gesamte Kursfortschritt. Unveränderlich; Änderungen erzeugen eine
/// neue Instanz.
class CourseProgress {
  const CourseProgress({
    this.completions = const {},
    this.unlockedAt = const {},
    this.sleepWindow = const SleepWindowState(),
    this.goals = const [],
    this.nightTypes = const [],
    this.ownFactors = const [],
    this.intake = const {},
    this.notes = const {},
    this.readAloud = false,
    this.speechPace = SpeechPace.normal,
    this.checkIns = const [],
    this.certificateDate,
    this.latestQuizScore,
  });

  /// Abschlusszeitpunkte je Schritt, älteste zuerst. Wiederholbare Schritte
  /// wie der wöchentliche Check-in haben mehrere Einträge.
  final Map<String, List<DateTime>> completions;

  /// Wann ein Schritt erstmals frei wurde. Was hier steht, bleibt frei.
  final Map<String, DateTime> unlockedAt;
  final SleepWindowState sleepWindow;

  /// Persönliche Ziele aus dem Willkommensmodul.
  final List<String> goals;

  /// „Welche Nacht kennst du?“ aus dem Willkommensmodul.
  final List<String> nightTypes;

  /// Eigene Faktoren aus M4, die den Schlaf gerade schwer machen.
  final List<String> ownFactors;

  /// Weitere Antworten der Anamnese aus M1 und der Schwerpunkt, den man aus
  /// dem Tagebuch übernommen hat.
  final Map<ProfileKind, List<String>> intake;

  /// Freie Notizen aus dem Kurs, etwa Gedankenparkplatz oder Plan für
  /// schwierige Phasen. Schlüssel ist die Id der Notiz.
  final Map<String, String> notes;

  /// Elli liest vor. Standard ist aus, bis der User zustimmt.
  final bool readAloud;

  /// Wie schnell Elli spricht.
  final SpeechPace speechPace;

  /// Abgeschlossene Check-ins, älteste zuerst.
  final List<CheckInRecord> checkIns;
  /// Datum des ersten bestandenen Abschlussquiz.
  final DateTime? certificateDate;

  /// Ergebnis des letzten Abschlussquiz.
  final int? latestQuizScore;

  DateTime? completedAt(String stepId) => completions[stepId]?.first;

  bool isCompleted(String stepId) => completions[stepId]?.isNotEmpty ?? false;

  /// Jüngster Abschluss eines der [stepIds].
  DateTime? latestCompletion(Iterable<String> stepIds) {
    DateTime? latest;
    for (final id in stepIds) {
      for (final time in completions[id] ?? const <DateTime>[]) {
        if (latest == null || time.isAfter(latest)) latest = time;
      }
    }
    return latest;
  }

  CourseProgress withCompletion(String stepId, DateTime at) => _copy(
    completions: {
      ...completions,
      stepId: [...?completions[stepId], at],
    },
  );

  CourseProgress withUnlocked(Iterable<String> stepIds, DateTime at) => _copy(
    unlockedAt: {
      ...unlockedAt,
      for (final id in stepIds)
        if (!unlockedAt.containsKey(id)) id: at,
    },
  );

  CourseProgress withSleepWindow(SleepWindowState state) =>
      _copy(sleepWindow: state);

  CourseProgress withReadAloud(bool value) => _copy(readAloud: value);

  CourseProgress withSpeechPace(SpeechPace value) => _copy(speechPace: value);

  /// Hält die Liste zeitlich sortiert, auch wenn die Geräteuhr springt.
  CourseProgress withCheckIn(CheckInRecord record) => _copy(
    checkIns: [...checkIns, record]..sort((a, b) => a.at.compareTo(b.at)),
  );

  CheckInRecord? get lastCheckIn => checkIns.isEmpty ? null : checkIns.last;

  /// Auswahl über sich selbst aus M1 und M4; die Ziele greift M12 wieder auf.
  CourseProgress withProfile(ProfileKind kind, List<String> ids) =>
      switch (kind) {
        ProfileKind.goals => _copy(goals: List.unmodifiable(ids)),
        ProfileKind.nightTypes => _copy(nightTypes: List.unmodifiable(ids)),
        ProfileKind.ownFactors => _copy(ownFactors: List.unmodifiable(ids)),
        _ => _copy(
          intake: Map.unmodifiable({...intake, kind: List<String>.unmodifiable(ids)}),
        ),
      };

  List<String> profile(ProfileKind kind) => switch (kind) {
    ProfileKind.goals => goals,
    ProfileKind.nightTypes => nightTypes,
    ProfileKind.ownFactors => ownFactors,
    _ => intake[kind] ?? const [],
  };

  /// Leerer Text löscht die Notiz.
  CourseProgress withNotes(Map<String, String> changes) {
    final next = {...notes};
    for (final MapEntry(:key, :value) in changes.entries) {
      if (value.trim().isEmpty) {
        next.remove(key);
      } else {
        next[key] = value.trim();
      }
    }
    return _copy(notes: Map.unmodifiable(next));
  }

  /// Speichert das Ergebnis des Abschlussquiz. Der Lernnachweis behält das
  /// Datum des ersten Bestehens; ein späterer schwächerer Versuch nimmt ihn
  /// nicht weg.
  CourseProgress withQuizResult({
    required int score,
    required bool passed,
    required DateTime at,
  }) => _copy(
    latestQuizScore: score,
    certificateDate: certificateDate ?? (passed ? at : null),
  );

  CourseProgress _copy({
    Map<String, List<DateTime>>? completions,
    Map<String, DateTime>? unlockedAt,
    SleepWindowState? sleepWindow,
    List<String>? goals,
    List<String>? nightTypes,
    List<String>? ownFactors,
    Map<ProfileKind, List<String>>? intake,
    Map<String, String>? notes,
    bool? readAloud,
    SpeechPace? speechPace,
    List<CheckInRecord>? checkIns,
    DateTime? certificateDate,
    int? latestQuizScore,
  }) => CourseProgress(
    completions: completions ?? this.completions,
    unlockedAt: unlockedAt ?? this.unlockedAt,
    sleepWindow: sleepWindow ?? this.sleepWindow,
    goals: goals ?? this.goals,
    nightTypes: nightTypes ?? this.nightTypes,
    ownFactors: ownFactors ?? this.ownFactors,
    intake: intake ?? this.intake,
    notes: notes ?? this.notes,
    readAloud: readAloud ?? this.readAloud,
    speechPace: speechPace ?? this.speechPace,
    checkIns: checkIns ?? this.checkIns,
    certificateDate: certificateDate ?? this.certificateDate,
    latestQuizScore: latestQuizScore ?? this.latestQuizScore,
  );

  Map<String, Object?> toJson() => {
    'schemaVersion': courseProgressSchemaVersion,
    'completions': {
      for (final entry in completions.entries)
        entry.key: [for (final time in entry.value) time.toIso8601String()],
    },
    'unlockedAt': {
      for (final entry in unlockedAt.entries)
        entry.key: entry.value.toIso8601String(),
    },
    'sleepWindow': sleepWindow.toJson(),
    'goals': goals,
    'nightTypes': nightTypes,
    'ownFactors': ownFactors,
    'intake': {for (final entry in intake.entries) entry.key.name: entry.value},
    'notes': notes,
    'readAloud': readAloud,
    'speechPace': speechPace.name,
    'checkIns': [for (final record in checkIns) record.toJson()],
    'certificateDate': certificateDate?.toIso8601String(),
    'latestQuizScore': latestQuizScore,
  };

  factory CourseProgress.fromJson(Map<String, dynamic> json) {
    final version = json['schemaVersion'];
    if (version is! num) {
      throw const FormatException('Der Kursfortschritt ist ungültig.');
    }
    if (version > courseProgressSchemaVersion) {
      throw const FormatException(
        'Der Kursfortschritt stammt aus einer neueren App-Version.',
      );
    }
    final completions = <String, List<DateTime>>{};
    final rawCompletions = json['completions'];
    if (rawCompletions is Map<String, dynamic>) {
      for (final entry in rawCompletions.entries) {
        final times = entry.value is List
            ? [
                for (final value in entry.value as List)
                  if (_date(value) case final DateTime time) time,
              ]
            : <DateTime>[];
        if (times.isNotEmpty) completions[entry.key] = times..sort();
      }
    }
    final unlockedAt = <String, DateTime>{};
    final rawUnlocked = json['unlockedAt'];
    if (rawUnlocked is Map<String, dynamic>) {
      for (final entry in rawUnlocked.entries) {
        if (_date(entry.value) case final DateTime time) {
          unlockedAt[entry.key] = time;
        }
      }
    }
    return CourseProgress(
      completions: completions,
      unlockedAt: unlockedAt,
      sleepWindow: SleepWindowState.fromJson(json['sleepWindow']),
      goals: _strings(json['goals']),
      nightTypes: _strings(json['nightTypes']),
      ownFactors: _strings(json['ownFactors']),
      intake: _intake(json['intake']),
      notes: _notes(json['notes']),
      readAloud: json['readAloud'] == true,
      speechPace: SpeechPace.fromName(json['speechPace']),
      checkIns: [
        if (json['checkIns'] case final List<dynamic> records)
          for (final raw in records)
            if (CheckInRecord.fromJson(raw) case final CheckInRecord record) record,
      ]..sort((a, b) => a.at.compareTo(b.at)),
      certificateDate: _date(json['certificateDate']),
      latestQuizScore: _int(json['latestQuizScore']),
    );
  }
}

/// Zuordnung der Module aus dem früheren Lernbereich zu den neuen Schritten.
/// Ein Wert ist entweder ein Schritt, der als abgeschlossen gilt, oder einer,
/// der nur freigeschaltet wird.
const Map<String, ({String stepId, bool complete})> legacyModuleMapping = {
  'start': (stepId: 'm1-welcome', complete: true),
  'journal': (stepId: 'm2-diary', complete: true),
  'sleep-basics': (stepId: 'm3-how-sleep-works', complete: true),
  // Drei-P-Modell und Insomnie-Kreislauf bilden zusammen M4.
  'three-p': (stepId: 'm4-why-it-persists', complete: false),
  'insomnia-cycle': (stepId: 'm4-why-it-persists', complete: false),
  // Das neue M5 richtet das Schlaffenster erst nach den Sicherheitsfragen
  // ein. Das frühere Modul war reines Wissen, deshalb nur freischalten.
  'sleep-window': (stepId: 'm5-sleep-window', complete: false),
  'sleep-behavior': (stepId: 'm6-bed-and-sleep', complete: true),
  'everyday-decisions': (stepId: 'm7-difficult-days', complete: true),
  'thoughts': (stepId: 'm8-thoughts', complete: true),
  'relaxation': (stepId: 'm9-wind-down', complete: true),
  'sleep-environment': (stepId: 'm10-habits', complete: true),
  'practice': (stepId: 'm11-staying-on-track', complete: true),
};

/// Baut den Kursfortschritt aus dem früheren Lernbereich auf. Bereits
/// erreichte Inhalte werden abgeschlossen oder freigeschaltet, nie gesperrt.
/// Ein vorhandenes Bettzeit-Ziel wird in M5 als Ausgangswert angeboten.
CourseProgress migrateLegacyProgress({
  required List<String> completedModuleIds,
  required DateTime? certificateDate,
  required int? latestQuizScore,
  required int? legacyBedTargetMinutes,
  required DateTime now,
}) {
  final completed = completedModuleIds.toSet();
  final completions = <String, List<DateTime>>{};
  final unlocked = <String, DateTime>{};
  for (final id in completed) {
    final mapping = legacyModuleMapping[id];
    if (mapping == null) continue;
    unlocked[mapping.stepId] = now;
    if (mapping.complete) completions[mapping.stepId] = [now];
  }
  // M4 gilt als abgeschlossen, wenn beide früheren Teile erledigt waren.
  if (completed.contains('three-p') && completed.contains('insomnia-cycle')) {
    completions['m4-why-it-persists'] = [now];
  }
  return CourseProgress(
    completions: completions,
    unlockedAt: unlocked,
    sleepWindow: legacyBedTargetMinutes == null
        ? const SleepWindowState()
        : SleepWindowState(
            status: SleepWindowStatus.pendingLegacy,
            legacyTargetMinutes: legacyBedTargetMinutes,
          ),
    certificateDate: certificateDate,
    latestQuizScore: latestQuizScore,
  );
}

int? _int(Object? value) => value is num ? value.toInt() : null;

DateTime? _date(Object? value) =>
    value is String ? DateTime.tryParse(value) : null;

List<String> _strings(Object? value) =>
    value is List ? [for (final item in value) if (item is String) item] : [];

// Unbekannte Fragen aus anderen App-Versionen werden übergangen.
Map<ProfileKind, List<String>> _intake(Object? value) =>
    value is Map<String, dynamic>
    ? {
        for (final kind in ProfileKind.values)
          if (value[kind.name] case final List<dynamic> ids) kind: _strings(ids),
      }
    : const {};

Map<String, String> _notes(Object? value) => value is Map<String, dynamic>
    ? {
        for (final entry in value.entries)
          if (entry.value case final String text) entry.key: text,
      }
    : const {};
