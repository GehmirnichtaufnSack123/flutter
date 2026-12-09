import '../course/check_in_record.dart';
import '../course/course_progress.dart';
import '../knowledge_model.dart';
import 'diary_metrics.dart';

/// Ein Check-in mit Elli. Der Ablauf ist immer gleich:
/// 1. Befinden, 2. Kennzahlen, 3. Fragen zur Umsetzung, 4. Tipps,
/// 5. Warnzeichen (nur wenn es welche gibt), 6. Ausblick.
class CheckInDefinition {
  const CheckInDefinition({
    required this.id,
    required this.title,
    required this.greeting,
    required this.questions,
    this.windowPart = CheckInWindowPart.none,
  });

  /// Wird im Verlauf gespeichert; nicht umbenennen.
  final String id;
  final String title;
  final OwlLine greeting;

  /// Fragen zur Umsetzung; gestellt wird nur, was zum Stand passt.
  final List<CheckInQuestion> questions;

  /// Zusätzlicher Teil zum Schlaffenster nach den Fragen.
  final CheckInWindowPart windowPart;
}

/// Was ein Check-in zum Schlaffenster beiträgt.
enum CheckInWindowPart {
  none,

  /// Wochen-Check-in: Vorschlag zur Anpassung, der User entscheidet.
  adjust,

  /// Fortsetzen nach einer Pause: das Fenster neu bestätigen.
  resume,
}

class CheckInQuestion {
  const CheckInQuestion({
    required this.id,
    required this.prompt,
    required this.options,
    this.multiple = false,
    this.askWhen = const AskAlways(),
  });

  /// Wird gespeichert und von Tipp-Bedingungen genutzt; nicht umbenennen.
  final String id;
  final String prompt;
  final List<CheckInOption> options;
  final bool multiple;
  final AskWhen askWhen;
}

class CheckInOption {
  const CheckInOption({required this.id, required this.label, this.reply});

  final String id;
  final String label;

  /// Ellis Reaktion auf diese Antwort.
  final OwlLine? reply;
}

/// Wann eine Frage zum Stand passt.
sealed class AskWhen {
  const AskWhen();

  bool applies(CourseProgress progress);
}

final class AskAlways extends AskWhen {
  const AskAlways();

  @override
  bool applies(CourseProgress progress) => true;
}

/// Erst nach einem Schritt, etwa „Bist du aufgestanden?“ nach M6.
final class AskAfterStep extends AskWhen {
  const AskAfterStep(this.stepId);

  final String stepId;

  @override
  bool applies(CourseProgress progress) => progress.isCompleted(stepId);
}

/// Nur mit laufendem Schlaffenster, etwa „Aufstehzeit eingehalten?“.
final class AskWhileWindowActive extends AskWhen {
  const AskWhileWindowActive();

  @override
  bool applies(CourseProgress progress) =>
      progress.sleepWindow.status == SleepWindowStatus.active;
}

/// Mit fester Aufstehzeit, mit oder ohne Schlaffenster.
final class AskWithFixedWakeTime extends AskWhen {
  const AskWithFixedWakeTime();

  @override
  bool applies(CourseProgress progress) {
    final window = progress.sleepWindow;
    return window.wakeTime != null &&
        (window.status == SleepWindowStatus.active ||
            window.status == SleepWindowStatus.declined);
  }
}

/// Warnzeichen, bei denen Elli auf ärztliche Hilfe hinweist.
enum CheckInWarning {
  /// Ungewolltes Einnicken am Tag: ärztlich abklären, nicht Auto fahren.
  daytimeSleepiness,

  /// Gedrückte Stimmung: Ärztin, Arzt oder Psychotherapie.
  lowMood,

  /// Hoffnungslosigkeit: Krisenhinweise sofort.
  crisis,

  /// Sehr schlechte Werte in zwei Check-ins hintereinander.
  persistentlyPoor,
}

/// Ids der Fragen, an denen Warnzeichen hängen.
const String moodQuestionId = 'mood';
const String lowMoodOptionId = 'low';
const String hopelessQuestionId = 'hopeless';
const String sleepinessQuestionId = 'sleepiness';
const String yesOptionId = 'yes';

/// „Sehr schlechte Werte“: Effizienz unter 70 % und unter 5 Stunden Schlaf
/// im Schnitt.
// TODO(fachlich): Schwellen und „zwei Check-ins hintereinander“ prüfen.
const double poorEfficiency = 70;
const double poorSleepMinutes = 300;

/// Ein vorheriger Check-in zählt für „hintereinander“ nur, wenn er
/// mindestens so lange zurückliegt; sonst wären es dieselben Nächte.
const int poorValuesMinimumGapDays = 5;

bool _poor(Map<String, double> metrics) {
  final efficiency = metrics[DiaryMetric.efficiency.name];
  final sleep = metrics[DiaryMetric.sleepDuration.name];
  return efficiency != null &&
      sleep != null &&
      efficiency < poorEfficiency &&
      sleep < poorSleepMinutes;
}

/// Leitet die Warnzeichen aus Antworten und Kennzahlen ab. Rein.
List<CheckInWarning> checkInWarnings({
  required Map<String, Set<String>> answers,
  required Map<String, double> metrics,
  required CheckInRecord? previous,
  required DateTime now,
}) {
  final previousIsSeparate =
      previous != null &&
      now.difference(previous.at).inDays >= poorValuesMinimumGapDays;
  return [
    if (answers[hopelessQuestionId]?.contains(yesOptionId) ?? false)
      CheckInWarning.crisis,
    if (answers[moodQuestionId]?.contains(lowMoodOptionId) ?? false)
      CheckInWarning.lowMood,
    if (answers[sleepinessQuestionId]?.contains(yesOptionId) ?? false)
      CheckInWarning.daytimeSleepiness,
    if (_poor(metrics) && previousIsSeparate && _poor(previous.metrics))
      CheckInWarning.persistentlyPoor,
  ];
}

/// Höchstens ein angebotener Check-in in drei Tagen. Selbst gestartete
/// Check-ins sind immer möglich und zählen nicht mit.
const int offeredCheckInSpacingDays = 3;

bool mayOfferCheckIn(CourseProgress progress, DateTime now) {
  for (final record in progress.checkIns.reversed) {
    if (record.userStarted) continue;
    return now.difference(record.at) >= const Duration(days: offeredCheckInSpacingDays);
  }
  return true;
}
