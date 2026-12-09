import '../../sleep_entry.dart';
import 'course_model.dart';
import 'course_progress.dart';

enum CourseStepState { completed, available, locked }

class StepStatus {
  const StepStatus({
    required this.step,
    required this.state,
    this.hint,
    this.fraction,
  });

  final CourseStep step;
  final CourseStepState state;

  /// Freundlicher Hinweis, was noch fehlt. Nur bei gesperrten Schritten.
  final String? hint;

  /// Fortschritt zur Freischaltung zwischen 0 und 1, wenn er sich zählen lässt.
  final double? fraction;
}

class CourseEvaluation {
  const CourseEvaluation({
    required this.steps,
    required this.recurringWeekly,
    required this.newlyUnlocked,
    required this.daysWithoutEntry,
    required this.welcomeBack,
  });

  final List<StepStatus> steps;

  /// Der wiederkehrende Wochen-Check-in; null, solange die festen
  /// Wochen-Check-ins noch nicht geschafft sind.
  final StepStatus? recurringWeekly;

  /// Schritte, die jetzt erstmals frei sind. Sie werden gespeichert, damit sie
  /// nie wieder gesperrt werden.
  final Set<String> newlyUnlocked;

  /// Tage seit der jüngsten eingetragenen Nacht, gerechnet ab gestern.
  /// Null, wenn es noch keinen Eintrag gibt.
  final int? daysWithoutEntry;

  /// Nach mehr als [welcomeBackAfterDays] Tagen ohne Eintrag begrüßt Elli
  /// freundlich, ohne Vorwurf.
  final bool welcomeBack;

  int get completedCount =>
      steps.where((status) => status.state == CourseStepState.completed).length;

  /// Der erste freie, noch nicht abgeschlossene Schritt.
  StepStatus? get next {
    for (final status in steps) {
      if (status.state == CourseStepState.available) return status;
    }
    final recurring = recurringWeekly;
    return recurring?.state == CourseStepState.available ? recurring : null;
  }
}

const int welcomeBackAfterDays = 5;

/// Wertet den Kurs aus. Rein und ohne Nebenwirkungen: dieselben Eingaben
/// liefern immer dasselbe Ergebnis.
///
/// [unlockAll] schaltet alles frei (nur Debug-Build), ohne es als dauerhaft
/// freigeschaltet zu melden.
CourseEvaluation evaluateCourse(
  CourseDefinition definition,
  CourseProgress progress,
  List<SleepEntry> entries,
  DateTime now, {
  bool unlockAll = false,
}) {
  final context = _RuleContext(definition, progress, entries, now);
  final newlyUnlocked = <String>{};

  StepStatus statusFor(CourseStep step, {bool repeatable = false}) {
    if (!repeatable && progress.isCompleted(step.id)) {
      return StepStatus(step: step, state: CourseStepState.completed);
    }
    final result = context.check(step.unlock);
    if (result.met) {
      if (!progress.unlockedAt.containsKey(step.id)) {
        newlyUnlocked.add(step.id);
      }
      return StepStatus(step: step, state: CourseStepState.available);
    }
    // Einmal Freigeschaltetes bleibt frei. Wiederholbare Check-ins sind
    // davon ausgenommen: Sie öffnen sich jede Woche neu.
    if (unlockAll || (!repeatable && progress.unlockedAt.containsKey(step.id))) {
      return StepStatus(step: step, state: CourseStepState.available);
    }
    return StepStatus(
      step: step,
      state: CourseStepState.locked,
      hint: result.hint,
      fraction: result.fraction,
    );
  }

  final steps = [for (final step in definition.steps) statusFor(step)];
  final fixedWeeklyIds = [
    for (final step in definition.steps)
      if (step is CheckInStep && step.kind == CheckInKind.weekly) step.id,
  ];
  final fixedWeeklyDone = fixedWeeklyIds.every(progress.isCompleted);
  final recurring = fixedWeeklyDone || unlockAll
      ? statusFor(definition.recurringWeeklyCheckIn, repeatable: true)
      : null;

  final latestNight = context.latestEntryDay;
  final daysWithoutEntry = latestNight == null
      ? null
      : (context.today - 1 - latestNight).clamp(0, 1 << 30);
  final courseStarted = progress.completions.isNotEmpty;

  return CourseEvaluation(
    steps: steps,
    recurringWeekly: recurring,
    newlyUnlocked: newlyUnlocked,
    daysWithoutEntry: daysWithoutEntry,
    welcomeBack:
        courseStarted &&
        daysWithoutEntry != null &&
        daysWithoutEntry > welcomeBackAfterDays,
  );
}

class _RuleResult {
  const _RuleResult.met() : met = true, hint = null, fraction = null;
  const _RuleResult.unmet(this.hint, {this.fraction}) : met = false;

  final bool met;
  final String? hint;
  final double? fraction;
}

class _RuleContext {
  _RuleContext(this.definition, this.progress, this.entries, DateTime now)
    : today = dayNumber(now),
      _entryDays = [
        for (final entry in entries)
          if (DateTime.tryParse(entry.date) case final DateTime date)
            dayNumber(date),
      ];

  final CourseDefinition definition;
  final CourseProgress progress;
  final List<SleepEntry> entries;
  final int today;
  final List<int> _entryDays;

  int? get latestEntryDay => _entryDays.isEmpty
      ? null
      : _entryDays.reduce((a, b) => a > b ? a : b);

  _RuleResult check(UnlockRule rule) {
    return switch (rule) {
      AlwaysUnlocked() => const _RuleResult.met(),
      AfterStep(:final stepId) => _afterStep(stepId),
      NewDiaryEntries(:final count, :final sinceStep) => _newEntries(
        count,
        sinceStep,
      ),
      ValidBaseline(:final nights, :final withinDays) => _baseline(
        nights,
        withinDays,
      ),
      NightsSinceWindowStart(:final nights) => _nightsSinceWindow(nights),
      NightsSinceLatest(:final nights, :final stepIds) => _nightsSinceLatest(
        nights,
        stepIds,
      ),
      WeeklyCheckInAfterWeeks(:final weeks) => _weeklyAfter(weeks),
      AllOf(:final rules) => _allOf(rules),
    };
  }

  _RuleResult _allOf(List<UnlockRule> rules) {
    for (final rule in rules) {
      final result = check(rule);
      if (!result.met) return result;
    }
    return const _RuleResult.met();
  }

  _RuleResult _afterStep(String stepId) {
    if (progress.isCompleted(stepId)) return const _RuleResult.met();
    final title = definition.stepById(stepId)?.title ?? stepId;
    return _RuleResult.unmet('Öffnet sich nach „$title“.');
  }

  _RuleResult _newEntries(int count, String sinceStep) {
    final completed = progress.completedAt(sinceStep);
    if (completed == null) return _afterStep(sinceStep);
    final since = dayNumber(completed);
    final fresh = _entryDays.where((day) => day >= since).toSet().length;
    if (fresh >= count) return const _RuleResult.met();
    final missing = count - fresh;
    return _RuleResult.unmet(
      'Noch $missing ${missing == 1 ? 'Eintrag' : 'Einträge'} im '
      'Schlaftagebuch, dann geht es weiter.',
      fraction: fresh / count,
    );
  }

  _RuleResult _baseline(int nights, int withinDays) {
    final earliest = today - withinDays;
    final validDays = <int>{};
    var olderValid = 0;
    for (final entry in entries) {
      if (!isValidBaselineNight(entry)) continue;
      final date = DateTime.tryParse(entry.date);
      if (date == null) continue;
      final day = dayNumber(date);
      if (day >= earliest && day < today) {
        validDays.add(day);
      } else if (day < earliest) {
        olderValid++;
      }
    }
    if (validDays.length >= nights) return const _RuleResult.met();
    final missing = nights - validDays.length;
    final nightsWord = missing == 1 ? 'Nacht' : 'Nächte';
    // Liegt die Ausgangswoche zu weit zurück, braucht es eine neue, ohne
    // Vorwurf: Pausen gehören dazu.
    final hint = olderValid > 0 && olderValid + validDays.length >= nights
        ? 'Deine letzten Einträge liegen schon etwas zurück. Für dein '
              'Schlaffenster brauchen wir eine frische Ausgangswoche: noch '
              '$missing $nightsWord.'
        : 'Noch $missing $nightsWord für deine Ausgangswoche, dann planen '
              'wir dein Schlaffenster.';
    return _RuleResult.unmet(hint, fraction: validDays.length / nights);
  }

  /// Tag, ab dem Wochen gezählt werden: Start des Schlaffensters, ohne
  /// Schlaffenster der Abschluss des Schlaffenster-Moduls. Null während einer
  /// Pause oder solange es keinen Anker gibt.
  int? get _windowAnchor {
    final window = progress.sleepWindow;
    if (window.status == SleepWindowStatus.paused) return null;
    final start = window.startNight;
    if (window.status == SleepWindowStatus.active && start != null) {
      final date = DateTime.tryParse(start);
      if (date != null) return dayNumber(date);
    }
    final moduleDone = progress.completedAt(definition.sleepWindowStepId);
    return moduleDone == null ? null : dayNumber(moduleDone);
  }

  _RuleResult? _pausedResult() =>
      progress.sleepWindow.status == SleepWindowStatus.paused
      ? const _RuleResult.unmet(
          'Dein Schlaffenster ist gerade pausiert. Wenn du es fortsetzt, '
          'geht es hier weiter.',
        )
      : null;

  _RuleResult _nightsSince(int? anchor, int nights) {
    if (anchor == null) {
      return const _RuleResult.unmet(
        'Öffnet sich, sobald du dein Schlaffenster geplant hast.',
      );
    }
    final passed = today - anchor;
    if (passed >= nights) return const _RuleResult.met();
    final missing = nights - passed;
    return _RuleResult.unmet(
      missing == 1
          ? 'Nach der nächsten Nacht schauen wir gemeinsam auf deine Woche.'
          : 'In $missing Nächten schauen wir gemeinsam auf deine Woche.',
      fraction: passed / nights,
    );
  }

  /// Nach einer Pause zählen die Nächte ab dem Fortsetzen neu.
  int? _laterOf(int? anchor) {
    final resumed = progress.sleepWindow.resumedNight;
    final resumedDate = resumed == null ? null : DateTime.tryParse(resumed);
    if (anchor == null || resumedDate == null) return anchor;
    final resumedDay = dayNumber(resumedDate);
    return resumedDay > anchor ? resumedDay : anchor;
  }

  _RuleResult _nightsSinceWindow(int nights) =>
      _pausedResult() ?? _nightsSince(_laterOf(_windowAnchor), nights);

  _RuleResult _nightsSinceLatest(int nights, List<String> stepIds) {
    final paused = _pausedResult();
    if (paused != null) return paused;
    final latest = progress.latestCompletion(stepIds);
    if (latest == null) return _afterStep(stepIds.first);
    return _nightsSince(_laterOf(dayNumber(latest)), nights);
  }

  _RuleResult _weeklyAfter(int weeks) {
    final anchor = _windowAnchor;
    final weeklyIds = definition.weeklyCheckInIds;
    if (anchor != null) {
      for (final id in weeklyIds) {
        for (final time in progress.completions[id] ?? const <DateTime>[]) {
          if (dayNumber(time) - anchor >= weeks * 7) {
            return const _RuleResult.met();
          }
        }
      }
    }
    final passedWeeks = anchor == null ? 0 : ((today - anchor) ~/ 7);
    return _RuleResult.unmet(
      passedWeeks >= weeks
          ? 'Öffnet sich nach deinem nächsten Wochen-Check-in.'
          : 'Öffnet sich nach einem Wochen-Check-in, wenn du rund $weeks '
                'Wochen dabei bist.',
      fraction: (passedWeeks / weeks).clamp(0, 1).toDouble(),
    );
  }
}

/// Eine Nacht zählt für die Ausgangswoche, wenn sie sich berechnen lässt,
/// eine Bettzeit hat und keine widersprüchlichen Angaben enthält.
bool isValidBaselineNight(SleepEntry entry) {
  try {
    return entry.calculation.timeInBed > 0 &&
        validateSleepEntry(entry).isEmpty;
  } on FormatException {
    return false;
  }
}

/// Kalendertag als fortlaufende Zahl, unabhängig von Zeitumstellungen.
int dayNumber(DateTime date) =>
    DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch ~/
    Duration.millisecondsPerDay;
