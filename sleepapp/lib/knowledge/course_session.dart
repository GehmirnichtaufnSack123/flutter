import 'package:flutter/foundation.dart';

import '../sleep_entry.dart';
import 'course/course_progress.dart';
import 'knowledge_model.dart';
import 'sleep_window/sleep_window_plan.dart';
import 'voice/speech_pace.dart';

/// Was ein laufendes Modul vom Kurs braucht: eigene Daten für Ellis Sätze,
/// die Vorlese-Einstellung, die Auswahl aus Profil-Übungen und das
/// Schlaffenster. Der `CourseController` erfüllt das; Tests können eine
/// einfache Fassung nutzen.
abstract interface class CourseSession implements Listenable {
  CourseDataContext get data;

  /// Die Nächte aus dem Tagebuch, neueste zuerst.
  List<SleepEntry> get entries;

  /// Uhr des Kurses.
  DateTime now();

  /// Standard ist aus, bis man in M1 oder per Lautsprecher-Button zustimmt.
  bool get readAloud;
  Future<void> setReadAloud(bool value);

  /// Wie schnell Elli spricht; gilt für Kurs und Check-ins.
  SpeechPace get speechPace;
  Future<void> setSpeechPace(SpeechPace value);

  List<String> profileSelection(ProfileKind kind);
  Future<void> saveProfileSelection(ProfileKind kind, List<String> ids);

  SleepWindowState get sleepWindow;

  /// Startet das Schlaffenster nach ausdrücklicher Bestätigung im
  /// Einrichtungs-Assistenten.
  Future<void> startSleepWindow({
    required int targetMinutes,
    required String wakeTime,
    required BaselineWeek baseline,
  });

  /// Weiter ohne Schlaffenster, mit fester Aufstehzeit.
  Future<void> declineSleepWindow({String? wakeTime});

  /// Freie Notiz aus dem Kurs; leer, wenn es keine gibt.
  String note(String id);

  /// Speichert mehrere Notizen auf einmal. Leerer Text löscht eine Notiz.
  Future<void> saveNotes(Map<String, String> notes);

  DateTime? get certificateDate;
  int? get latestQuizScore;
  Future<void> saveQuizResult({required int score, required bool passed});
}

/// Eine Kursbegleitung ohne Speicher, etwa für Vorschauen und Tests.
class MemoryCourseSession extends ChangeNotifier implements CourseSession {
  MemoryCourseSession({
    this.data = const CourseDataContext({}),
    this.entries = const [],
    this._sleepWindow = const SleepWindowState(),
    DateTime Function()? clock,
    this._readAloud = false,
    this._speechPace = SpeechPace.normal,
  }) : _clock = clock ?? DateTime.now;

  @override
  final CourseDataContext data;
  @override
  final List<SleepEntry> entries;
  final DateTime Function() _clock;
  SleepWindowState _sleepWindow;
  bool _readAloud;
  SpeechPace _speechPace;
  final Map<ProfileKind, List<String>> _profile = {};
  CourseProgress _progress = const CourseProgress();

  @override
  DateTime now() => _clock();

  @override
  bool get readAloud => _readAloud;

  @override
  Future<void> setReadAloud(bool value) async {
    _readAloud = value;
    notifyListeners();
  }

  @override
  SpeechPace get speechPace => _speechPace;

  @override
  Future<void> setSpeechPace(SpeechPace value) async {
    _speechPace = value;
    notifyListeners();
  }

  @override
  List<String> profileSelection(ProfileKind kind) => _profile[kind] ?? const [];

  @override
  Future<void> saveProfileSelection(ProfileKind kind, List<String> ids) async {
    _profile[kind] = List.unmodifiable(ids);
    notifyListeners();
  }

  @override
  SleepWindowState get sleepWindow => _sleepWindow;

  @override
  Future<void> startSleepWindow({
    required int targetMinutes,
    required String wakeTime,
    required BaselineWeek baseline,
  }) async {
    _sleepWindow = startedWindow(
      _sleepWindow,
      targetMinutes: targetMinutes,
      wakeTime: wakeTime,
      baseline: baseline,
      now: now(),
    );
    notifyListeners();
  }

  @override
  Future<void> declineSleepWindow({String? wakeTime}) async {
    _sleepWindow = declinedWindow(_sleepWindow, wakeTime: wakeTime);
    notifyListeners();
  }

  @override
  String note(String id) => _progress.notes[id] ?? '';

  @override
  Future<void> saveNotes(Map<String, String> notes) async {
    _progress = _progress.withNotes(notes);
    notifyListeners();
  }

  @override
  DateTime? get certificateDate => _progress.certificateDate;

  @override
  int? get latestQuizScore => _progress.latestQuizScore;

  @override
  Future<void> saveQuizResult({required int score, required bool passed}) async {
    _progress = _progress.withQuizResult(score: score, passed: passed, at: now());
    notifyListeners();
  }
}

/// Ein Wert aus den eigenen Daten, einmal zum Lesen und einmal zum Vorlesen.
typedef SpokenValue = ({String text, String spoken});

/// Werte aus dem Tagebuch für Platzhalter in Ellis Sätzen. Ein Platzhalter
/// fehlt, wenn die Daten nicht reichen; dann gilt der Ersatztext der Zeile.
final class CourseDataContext {
  const CourseDataContext(this.values);

  /// Durchschnitte erst ab drei Nächten: Einzelne Schätzungen schwanken
  /// stark, und Elli soll nicht aus einer Nacht etwas ableiten.
  // TODO(fachlich): Mindestzahl an Nächten für Aussagen in Ellis Sätzen prüfen.
  static const int minimumNightsForAverages = 3;

  /// Wie viele Nächte in Durchschnitte eingehen (die neuesten).
  static const int averageWindow = 7;

  factory CourseDataContext.fromEntries(List<SleepEntry> entries) {
    final recorded = entries.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    final values = <String, SpokenValue>{
      if (recorded.isNotEmpty)
        'nightCount': (
          text: recorded.length == 1 ? '1 Nacht' : '${recorded.length} Nächte',
          spoken: recorded.length == 1 ? 'eine Nacht' : '${recorded.length} Nächte',
        ),
    };
    if (recorded.length >= minimumNightsForAverages) {
      final recent = recorded.take(averageWindow).map(calculateSleep).toList();
      int average(int Function(SleepCalculation) value) =>
          (recent.map(value).reduce((a, b) => a + b) / recent.length).round();
      final efficiency = average((night) => night.efficiency);
      values['avgEfficiency'] = (
        text: '$efficiency %',
        spoken: '$efficiency Prozent',
      );
      values['avgAwakeInBed'] = spokenDuration(average((night) => night.awakeInBed));
      values['avgSleep'] = spokenDuration(average((night) => night.sleepDuration));
      values['averagedNights'] = (
        text: '${recent.length}',
        spoken: '${recent.length}',
      );
    }
    return CourseDataContext(values);
  }

  final Map<String, SpokenValue> values;
}

/// Dauer in Minuten, etwa „1 Std 5 Min“ und „1 Stunde und 5 Minuten“.
SpokenValue spokenDuration(int minutes) {
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  final spokenHours = hours == 1 ? 'eine Stunde' : '$hours Stunden';
  final spokenMinutes = rest == 1 ? 'eine Minute' : '$rest Minuten';
  return (
    text: formatDuration(minutes),
    spoken: hours == 0
        ? spokenMinutes
        : rest == 0
        ? spokenHours
        : '$spokenHours und $spokenMinutes',
  );
}

/// Eine Zeile, fertig zum Anzeigen und Vorlesen.
final class ResolvedOwlLine {
  const ResolvedOwlLine({
    required this.text,
    required this.spoken,
    required this.mood,
    this.simpler,
    this._spokenParts,
  });

  final String text;
  final String spoken;
  final OwlMood mood;
  final OwlLine? simpler;
  final List<String>? _spokenParts;

  /// [spoken] in Teilen: feste Textstücke und eingesetzte Werte. Für die
  /// mitgelieferten Aufnahmen, die Elli daraus zusammensetzt.
  List<String> get spokenParts => _spokenParts ?? [spoken];
}

final RegExp _placeholder = RegExp(r'\{(\w+)\}');

/// Füllt die Platzhalter aus [data]. Fehlt ein Wert, gilt der Ersatztext.
/// Fehlt auch der, ist das ein Fehler im Inhalt (Tests prüfen, dass jede Zeile mit
/// Platzhaltern einen Ersatz hat).
ResolvedOwlLine resolveOwlLine(OwlLine line, CourseDataContext data) {
  String? fill(String template, bool spoken) {
    var missing = false;
    final result = template.replaceAllMapped(_placeholder, (match) {
      final value = data.values[match.group(1)];
      if (value == null) {
        missing = true;
        return '';
      }
      return spoken ? value.spoken : value.text;
    });
    return missing ? null : result;
  }

  final spokenTemplate = line.spokenText ?? spokenFallback(line.text);
  final text = fill(line.text, false);
  final spoken = fill(spokenTemplate, true);
  if (text == null || spoken == null) {
    final fallback = line.fallback;
    if (fallback == null) {
      throw ArgumentError('Ellis Zeile braucht einen Ersatztext: ${line.text}');
    }
    return resolveOwlLine(fallback, data);
  }
  return ResolvedOwlLine(
    text: text,
    spoken: spoken,
    mood: line.mood,
    simpler: line.simpler,
    spokenParts: [
      for (final part in splitSpokenTemplate(spokenTemplate))
        switch (part) {
          (isValue: true, :final text) => data.values[text]!.spoken,
          (isValue: false, :final text) => text,
        },
    ],
  );
}

/// Teilt eine Vorlese-Vorlage an den Platzhaltern. Feste Stücke verlieren
/// Satzzeichen und Leerraum am Anfang, weil sie direkt hinter einem Wert
/// stehen; reine Satzzeichen fallen weg. Bei Werten steht im Text der Name
/// des Platzhalters. Das Skript für die Aufnahmen nutzt dieselbe Teilung.
List<({bool isValue, String text})> splitSpokenTemplate(String template) {
  final parts = <({bool isValue, String text})>[];
  void addFixed(String piece) {
    final cleaned = piece.replaceFirst(RegExp(r'^[\s.,;:!?]+'), '').trim();
    if (cleaned.isNotEmpty) parts.add((isValue: false, text: cleaned));
  }

  var last = 0;
  for (final match in _placeholder.allMatches(template)) {
    addFixed(template.substring(last, match.start));
    parts.add((isValue: true, text: match.group(1)!));
    last = match.end;
  }
  addFixed(template.substring(last));
  return parts;
}

/// Ob eine Zeile Platzhalter enthält.
bool hasPlaceholders(OwlLine line) =>
    _placeholder.hasMatch(line.text) ||
    _placeholder.hasMatch(line.spokenText ?? '');

/// Macht geschriebene Kurzformen aussprechbar, wenn eine Zeile keine eigene
/// Vorlese-Fassung hat. Es ersetzt nur eindeutige Fälle; alles Weitere
/// gehört in `spokenText`.
String spokenFallback(String text) => text
    .replaceAll('KVT-I', 'K-V-T-I')
    .replaceAll('CBT-I', 'C-B-T-I')
    .replaceAll('z. B.', 'zum Beispiel')
    .replaceAll('ca.', 'circa')
    .replaceAll(' %', ' Prozent')
    .replaceAllMapped(
      RegExp(r'(\d)\s?[–-]\s?(\d)'),
      (match) => '${match[1]} bis ${match[2]}',
    )
    .replaceAll('„', '')
    .replaceAll('“', '');

/// Ruhige Momente am späten Abend zeigt Elli schläfrig, alles andere wie
/// vorgesehen. Nur `calm` wird ersetzt, damit Reaktionen erkennbar bleiben.
OwlMood owlMoodAt(OwlMood mood, DateTime now) {
  final evening = now.hour >= 21 || now.hour < 5;
  return mood == OwlMood.calm && evening ? OwlMood.sleepy : mood;
}
