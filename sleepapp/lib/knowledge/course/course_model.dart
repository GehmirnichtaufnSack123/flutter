import '../knowledge_model.dart';

/// Wann ein Kursschritt freigeschaltet wird. Die Regeln sind reine Daten und
/// werden von [evaluateCourse] ausgewertet.
///
/// Einen eigenen Typ „nach Check-in“ gibt es nicht: Check-ins sind
/// Kursschritte, [AfterStep] deckt sie mit ab.
sealed class UnlockRule {
  const UnlockRule();
}

/// Sofort frei.
final class AlwaysUnlocked extends UnlockRule {
  const AlwaysUnlocked();
}

/// Frei, sobald [stepId] abgeschlossen ist.
final class AfterStep extends UnlockRule {
  const AfterStep(this.stepId);

  final String stepId;
}

/// Frei nach [count] neuen Tagebuch-Einträgen seit dem Abschluss von
/// [sinceStep]. Neu ist eine Nacht, deren Datum am oder nach dem Kalendertag
/// des Abschlusses liegt: Nächte sind nach ihrem Abend datiert, die Nacht des
/// Abschlusstags beginnt also danach. Rückdatierte Nächte zählen nicht;
/// Bearbeitungen zählen nicht doppelt, weil es pro Nacht einen Eintrag gibt.
final class NewDiaryEntries extends UnlockRule {
  const NewDiaryEntries(this.count, {required this.sinceStep});

  final int count;
  final String sinceStep;
}

/// Frei, wenn in den letzten [withinDays] Tagen mindestens [nights] gültige
/// Nächte eingetragen sind (Ausgangswoche für das Schlaffenster).
// TODO(fachlich): 7 Nächte innerhalb von 14 Tagen als Ausgangswoche prüfen
// lassen. Die AWMF S3-Leitlinie Insomnie (2025) und Edinger et al. (2021)
// setzen ein ein- bis zweiwöchiges Schlaftagebuch vor der Bettzeitrestriktion.
final class ValidBaseline extends UnlockRule {
  const ValidBaseline({this.nights = 7, this.withinDays = 14});

  final int nights;
  final int withinDays;
}

/// Frei, wenn seit dem Start des Schlaffensters [nights] Nächte vergangen
/// sind. Ohne Schlaffenster zählt der Abschluss des Schlaffenster-Moduls.
/// Während einer Pause ist die Regel nicht erfüllt.
final class NightsSinceWindowStart extends UnlockRule {
  const NightsSinceWindowStart(this.nights);

  final int nights;
}

/// Frei, wenn seit dem jüngsten Abschluss eines der [stepIds] [nights]
/// Nächte vergangen sind. Während einer Pause des Schlaffensters ist die
/// Regel nicht erfüllt.
final class NightsSinceLatest extends UnlockRule {
  const NightsSinceLatest(this.nights, {required this.stepIds});

  final int nights;
  final List<String> stepIds;
}

/// Frei, wenn ein Wochen-Check-in mindestens [weeks] Wochen nach dem Start
/// des Schlaffensters (ohne Schlaffenster: nach dem Schlaffenster-Modul)
/// abgeschlossen wurde.
final class WeeklyCheckInAfterWeeks extends UnlockRule {
  const WeeklyCheckInAfterWeeks(this.weeks);

  final int weeks;
}

/// Frei, wenn alle [rules] erfüllt sind. Der Hinweis nennt die erste offene.
final class AllOf extends UnlockRule {
  const AllOf(this.rules);

  final List<UnlockRule> rules;
}

enum CheckInKind {
  /// 1–2 Minuten: vor Modulen und nach längeren Pausen.
  short,

  /// 3–5 Minuten: alle 7 Nächte, mit Vorschlag zum Schlaffenster.
  weekly,
}

sealed class CourseStep {
  const CourseStep({
    required this.id,
    required this.title,
    required this.preview,
    required this.unlock,
  });

  final String id;
  final String title;

  /// Ein Satz, der auch bei gesperrten Schritten sichtbar ist.
  final String preview;
  final UnlockRule unlock;
}

final class ModuleStep extends CourseStep {
  const ModuleStep({
    required this.number,
    required super.id,
    required super.title,
    required super.preview,
    required super.unlock,
    this.module,
  });

  /// Nummer im Kurs (M1 bis M12).
  final int number;

  /// Inhalt des Moduls; null, solange es noch nicht im neuen Format vorliegt.
  final KnowledgeModule? module;
}

final class CheckInStep extends CourseStep {
  const CheckInStep({
    required this.kind,
    required super.id,
    required super.title,
    required super.preview,
    required super.unlock,
  });

  final CheckInKind kind;
}

final class CourseDefinition {
  const CourseDefinition({
    required this.steps,
    required this.recurringWeeklyCheckIn,
    required this.sleepWindowStepId,
  });

  /// Feste Schritte in Kursreihenfolge.
  final List<CourseStep> steps;

  /// Wiederkehrender Wochen-Check-in nach den festen Check-ins. Er kann
  /// beliebig oft abgeschlossen werden.
  final CheckInStep recurringWeeklyCheckIn;

  /// Schritt, in dem das Schlaffenster eingerichtet wird.
  final String sleepWindowStepId;

  CourseStep? stepById(String id) {
    if (recurringWeeklyCheckIn.id == id) return recurringWeeklyCheckIn;
    for (final step in steps) {
      if (step.id == id) return step;
    }
    return null;
  }

  /// Ids aller Wochen-Check-ins, auch des wiederkehrenden.
  List<String> get weeklyCheckInIds => [
    for (final step in steps)
      if (step is CheckInStep && step.kind == CheckInKind.weekly) step.id,
    recurringWeeklyCheckIn.id,
  ];
}
