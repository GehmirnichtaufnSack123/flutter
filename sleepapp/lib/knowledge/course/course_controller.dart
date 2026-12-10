import 'package:flutter/foundation.dart';

import '../../sleep_entry.dart';
import '../../sleep_store.dart';
import '../checkin/check_in_model.dart';
import '../course_session.dart';
import 'check_in_record.dart';
import '../knowledge_model.dart';
import '../modules/sleep_course.dart';
import 'course_evaluation.dart';
import 'course_model.dart';
import 'course_progress.dart';
import 'course_store.dart';
import '../sleep_window/sleep_window_plan.dart';
import '../voice/speech_pace.dart';

/// Hält Kursfortschritt, Tagebuch und Auswertung zusammen. Wird von der
/// App-Shell erzeugt und von Kursseite und Einstellungen geteilt.
class CourseController extends ChangeNotifier implements CourseSession {
  CourseController({
    CourseStore? store,
    SleepStore? sleepStore,
    this.definition = sleepCourse,
    DateTime Function()? clock,
  }) : _store = store ?? CourseStore(),
       _sleepStore = sleepStore ?? SleepStore(),
       _clock = clock ?? DateTime.now;

  final CourseStore _store;
  final SleepStore _sleepStore;
  final DateTime Function() _clock;
  final CourseDefinition definition;

  CourseProgress _progress = const CourseProgress();
  List<SleepEntry> _entries = const [];
  bool _unlockAll = false;
  CourseEvaluation? _evaluation;
  bool _loading = false;
  bool _loaded = false;
  Object? _error;

  CourseProgress get progress => _progress;
  @override
  List<SleepEntry> get entries => _entries;
  CourseEvaluation? get evaluation => _evaluation;
  bool get loading => _loading;
  Object? get error => _error;

  /// Alle Schritte frei. Nur im Debug-Build wirksam.
  bool get unlockAll => kDebugMode && _unlockAll;

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final stored = await _sleepStore.load();
      _entries = stored.entries;
      _data = null;
      _progress = await _store.load(
        legacyBedTargetMinutes: stored.legacyBedTargetMinutes,
        now: _clock(),
      );
      _unlockAll = kDebugMode && await _store.loadDebugUnlockAll();
      await _evaluate();
      _loaded = true;
    } on Object catch (error) {
      _error = error;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Lädt einmal, falls noch nicht geschehen. Speichern vor dem Laden würde
  /// den gespeicherten Fortschritt mit einem leeren Stand überschreiben.
  Future<bool> ensureLoaded() async {
    if (!_loaded) await load();
    return _loaded;
  }

  CourseDataContext? _data;

  @override
  CourseDataContext get data =>
      _data ??= CourseDataContext.fromEntries(_entries);

  @override
  bool get readAloud => _progress.readAloud;

  // Die Oberfläche ändert sich sofort; gespeichert wird danach.
  @override
  Future<void> setReadAloud(bool value) async {
    if (!await ensureLoaded()) return;
    if (_progress.readAloud == value) return;
    _progress = _progress.withReadAloud(value);
    notifyListeners();
    await _store.save(_progress);
  }

  @override
  SpeechPace get speechPace => _progress.speechPace;

  @override
  Future<void> setSpeechPace(SpeechPace value) async {
    if (!await ensureLoaded()) return;
    if (_progress.speechPace == value) return;
    _progress = _progress.withSpeechPace(value);
    notifyListeners();
    await _store.save(_progress);
  }

  @override
  List<String> profileSelection(ProfileKind kind) => _progress.profile(kind);

  @override
  Future<void> saveProfileSelection(ProfileKind kind, List<String> ids) async {
    if (!await ensureLoaded()) return;
    _progress = _progress.withProfile(kind, ids);
    notifyListeners();
    await _store.save(_progress);
  }

  /// Uhr des Kurses, damit Check-ins und Tests dieselbe Zeit sehen.
  @override
  DateTime now() => _clock();

  /// Elli bietet nach einer Pause einen Kurz-Check-in an, höchstens einen
  /// angebotenen in drei Tagen.
  bool get offerWelcomeBack =>
      (_evaluation?.welcomeBack ?? false) && mayOfferCheckIn(_progress, _clock());

  /// Speichert einen Check-in und schließt seinen Kursschritt ab, falls er
  /// zu einem gehört. [window] ist der Zustand des Schlaffensters nach der
  /// Entscheidung des Users im Check-in (Anpassen oder Fortsetzen).
  Future<void> saveCheckIn(
    CheckInRecord record, {
    SleepWindowState? window,
  }) async {
    if (!await ensureLoaded()) return;
    var progress = _progress.withCheckIn(record);
    final stepId = record.stepId;
    if (stepId != null) progress = progress.withCompletion(stepId, record.at);
    if (window != null) progress = progress.withSleepWindow(window);
    await _saveProgress(progress);
  }

  // --- Schlaffenster --------------------------------------------------------

  @override
  SleepWindowState get sleepWindow => _progress.sleepWindow;

  /// Die Ausgangswoche, falls genug gültige Nächte vorliegen.
  BaselineWeek? get baselineWeek => BaselineWeek.fromEntries(_entries, _clock());

  @override
  Future<void> startSleepWindow({
    required int targetMinutes,
    required String wakeTime,
    required BaselineWeek baseline,
  }) async {
    if (!await ensureLoaded()) return;
    await _saveProgress(
      _progress.withSleepWindow(
        startedWindow(
          _progress.sleepWindow,
          targetMinutes: targetMinutes,
          wakeTime: wakeTime,
          baseline: baseline,
          now: _clock(),
        ),
      ),
    );
  }

  @override
  Future<void> declineSleepWindow({String? wakeTime}) async {
    if (!await ensureLoaded()) return;
    await _saveProgress(
      _progress.withSleepWindow(
        declinedWindow(_progress.sleepWindow, wakeTime: wakeTime),
      ),
    );
  }

  /// Pausiert ein laufendes Schlaffenster, etwa bei Krankheit oder Reise.
  /// Fortgesetzt wird über einen kurzen Check-in.
  Future<void> pauseSleepWindow() async {
    if (!await ensureLoaded()) return;
    await _saveProgress(
      _progress.withSleepWindow(pausedWindow(_progress.sleepWindow, _clock())),
    );
  }

  // --- Notizen und Abschlussquiz -------------------------------------------

  @override
  String note(String id) => _progress.notes[id] ?? '';

  @override
  Future<void> saveNotes(Map<String, String> notes) async {
    if (!await ensureLoaded()) return;
    _progress = _progress.withNotes(notes);
    notifyListeners();
    await _store.save(_progress);
  }

  @override
  DateTime? get certificateDate => _progress.certificateDate;

  @override
  int? get latestQuizScore => _progress.latestQuizScore;

  @override
  Future<void> saveQuizResult({required int score, required bool passed}) async {
    if (!await ensureLoaded()) return;
    _progress = _progress.withQuizResult(
      score: score,
      passed: passed,
      at: _clock(),
    );
    notifyListeners();
    await _store.save(_progress);
  }

  Future<void> _saveProgress(CourseProgress progress) async {
    _progress = progress;
    await _store.save(_progress);
    await _evaluate();
    notifyListeners();
  }

  Future<void> completeStep(String stepId) async {
    _progress = _progress.withCompletion(stepId, _clock());
    await _store.save(_progress);
    await _evaluate();
    notifyListeners();
  }

  Future<void> setUnlockAll(bool value) async {
    if (!kDebugMode) return;
    _unlockAll = value;
    await _store.saveDebugUnlockAll(value);
    await _evaluate();
    notifyListeners();
  }

  // Neu Freigeschaltetes wird sofort gespeichert, damit es auch dann frei
  // bleibt, wenn sich die Grundlage ändert (etwa gelöschte Einträge).
  Future<void> _evaluate() async {
    final now = _clock();
    var evaluation = evaluateCourse(
      definition,
      _progress,
      _entries,
      now,
      unlockAll: unlockAll,
    );
    if (evaluation.newlyUnlocked.isNotEmpty) {
      _progress = _progress.withUnlocked(evaluation.newlyUnlocked, now);
      await _store.save(_progress);
      evaluation = evaluateCourse(
        definition,
        _progress,
        _entries,
        now,
        unlockAll: unlockAll,
      );
    }
    _evaluation = evaluation;
  }
}
