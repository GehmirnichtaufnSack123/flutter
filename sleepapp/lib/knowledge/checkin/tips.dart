import '../../sleep_entry.dart';
import '../course/sleep_focus.dart';
import 'diary_metrics.dart';

/// Ein Tipp aus der Bibliothek. Ob er passt, entscheidet allein seine
/// [condition] über Tagebuchdaten und Antworten im Check-in: regelbasiert,
/// nachvollziehbar und ohne Netzwerk- oder KI-Dienste.
class CourseTip {
  const CourseTip({
    required this.id,
    required this.title,
    required this.text,
    required this.source,
    required this.condition,
    this.spokenText,
    this.priority = 1,
    this.focuses = const {},
  });

  /// Wird im Check-in-Verlauf gespeichert; nicht umbenennen.
  final String id;
  final String title;
  final String text;
  final String? spokenText;
  final String source;
  final TipCondition condition;

  /// Höhere Werte zuerst. Sicherheits- und datenbasierte Tipps stehen über
  /// allgemeinen.
  final int priority;

  /// Schwerpunkte, zu denen der Tipp gehört. Ein passender Tipp zum eigenen
  /// Schwerpunkt kommt vor den anderen passenden.
  final Set<SleepFocus> focuses;
}

/// Alles, was eine Bedingung prüfen darf.
class TipContext {
  TipContext({
    required List<SleepEntry> nights,
    this.answers = const {},
    this.nightTypes = const {},
    this.focuses = const {},
    UtcOffsetRule offsetRule = deviceUtcOffset,
  }) : nights = [...nights]..sort((a, b) => a.date.compareTo(b.date)),
       calculations = {
         for (final night in nights)
           night.date: calculateSleep(night, offsetRule: offsetRule),
       };

  /// Die Nächte des Check-in-Zeitraums.
  final List<SleepEntry> nights;
  final Map<String, SleepCalculation> calculations;

  /// Antworten im Check-in: Frage-Id → gewählte Options-Ids.
  final Map<String, Set<String>> answers;

  /// Nachttypen aus M1.
  final Set<String> nightTypes;

  /// Schwerpunkte aus der Anamnese und dem Tagebuch.
  final Set<SleepFocus> focuses;

  bool get hasEnoughNights => nights.length >= minimumNightsForComparison;

  double? average(int Function(SleepCalculation night) value) {
    if (!hasEnoughNights) return null;
    final values = calculations.values.map(value).toList();
    return values.reduce((a, b) => a + b) / values.length;
  }
}

/// Bedingung eines Tipps. Datenbasierte Bedingungen gelten erst ab
/// [minimumNightsForComparison] Nächten, damit kein Tipp an einer einzelnen
/// Nacht hängt.
sealed class TipCondition {
  const TipCondition();

  bool matches(TipContext context);

  /// Kurzer Grund für die Anzeige („Warum dieser Tipp?“).
  String? get reason => null;

  /// Der Grund, falls die Bedingung zutrifft.
  String? reasonFor(TipContext context) => matches(context) ? reason : null;
}

/// Passt immer; für allgemeine Tipps mit niedriger Priorität.
final class TipAlways extends TipCondition {
  const TipAlways();

  @override
  bool matches(TipContext context) => true;
}

/// Durchschnittliche Einschlafdauer ab [minutes].
// TODO(fachlich): 30 Minuten entsprechen dem üblichen Kriterium für
// Einschlafprobleme (AASM/ICSD-3); prüfen.
final class LongSleepLatency extends TipCondition {
  const LongSleepLatency({this.minutes = 30});

  @override
  String get reason => 'Du brauchst im Schnitt $minutes Minuten oder länger zum Einschlafen.';

  final int minutes;

  @override
  bool matches(TipContext context) =>
      (context.average((night) => night.sleepLatency) ?? 0) >= minutes;
}

/// Durchschnittliche Wachzeit in der Nacht ab [minutes].
// TODO(fachlich): 30 Minuten (übliches Kriterium für Durchschlafprobleme) prüfen.
final class LongWakeAfterSleepOnset extends TipCondition {
  const LongWakeAfterSleepOnset({this.minutes = 30});

  @override
  String get reason => 'Du liegst nachts im Schnitt $minutes Minuten oder länger wach.';

  final int minutes;

  @override
  bool matches(TipContext context) =>
      (context.average((night) => night.midNightAwake) ?? 0) >= minutes;
}

/// Im Schnitt ab [minutes] im Bett vor „Licht aus“, etwa lesen oder Handy.
final class LongBeforeLightsOut extends TipCondition {
  const LongBeforeLightsOut({this.minutes = 30});

  @override
  String get reason => 'Vor „Licht aus“ liegst du im Schnitt $minutes Minuten oder länger im Bett.';

  final int minutes;

  @override
  bool matches(TipContext context) =>
      (context.average((night) => night.beforeLightsOut) ?? 0) >= minutes;
}

/// Im Schnitt ab [minutes] im Bett nach dem endgültigen Aufwachen.
final class LongAfterFinalWake extends TipCondition {
  const LongAfterFinalWake({this.minutes = 30});

  @override
  String get reason => 'Nach dem Aufwachen bleibst du im Schnitt $minutes Minuten oder länger liegen.';

  final int minutes;

  @override
  bool matches(TipContext context) =>
      (context.average((night) => night.afterFinalWake) ?? 0) >= minutes;
}

/// Nickerchen an mindestens [days] Tagen.
final class NapsOnDays extends TipCondition {
  const NapsOnDays({this.days = 3});

  @override
  String get reason => 'Du hast an $days oder mehr Tagen ein Nickerchen eingetragen.';

  final int days;

  @override
  bool matches(TipContext context) =>
      context.hasEnoughNights &&
      context.nights.where((night) => (night.napMinutes ?? 0) > 0).length >= days;
}

/// Koffein nach 14 Uhr an mindestens [days] Tagen.
final class CaffeineAfternoons extends TipCondition {
  const CaffeineAfternoons({this.days = 3});

  @override
  String get reason => 'Du hast an $days oder mehr Tagen Koffein nach 14 Uhr eingetragen.';

  final int days;

  @override
  bool matches(TipContext context) =>
      context.hasEnoughNights &&
      context.nights.where((night) => night.caffeineAfter14 == true).length >= days;
}

/// Alkohol am Abend an mindestens [days] Abenden.
final class AlcoholEvenings extends TipCondition {
  const AlcoholEvenings({this.days = 2});

  @override
  String get reason => 'Du hast an $days oder mehr Abenden Alkohol eingetragen.';

  final int days;

  @override
  bool matches(TipContext context) =>
      context.hasEnoughNights &&
      context.nights.where((night) => night.alcoholEvening == true).length >= days;
}

/// Am Wochenende im Schnitt mindestens [minutes] später aufgestanden als
/// unter der Woche. Wochenend-Morgen sind die Nächte von Freitag und
/// Samstag.
// TODO(fachlich): Schwelle von 60 Minuten prüfen.
final class WeekendSleepIn extends TipCondition {
  const WeekendSleepIn({this.minutes = 60});

  @override
  String get reason => 'Am Wochenende stehst du $minutes Minuten oder mehr später auf als unter der Woche.';

  final int minutes;

  @override
  bool matches(TipContext context) {
    final weekend = <int>[];
    final weekdays = <int>[];
    for (final night in context.nights) {
      final evening = DateTime.tryParse(night.date);
      final time = _clockMinutes(night.outOfBedTime);
      if (evening == null || time == null) continue;
      final isWeekend =
          evening.weekday == DateTime.friday || evening.weekday == DateTime.saturday;
      (isWeekend ? weekend : weekdays).add(time);
    }
    if (weekend.isEmpty || weekdays.length < 2) return false;
    double mean(List<int> values) => values.reduce((a, b) => a + b) / values.length;
    return mean(weekend) - mean(weekdays) >= minutes;
  }
}

/// „Licht aus“ schwankt stark: Standardabweichung ab [minutes].
// TODO(fachlich): Maß und Schwelle für unregelmäßige Zeiten prüfen.
final class IrregularLightsOut extends TipCondition {
  const IrregularLightsOut({this.minutes = 60});

  @override
  String get reason => 'Deine Zeit für „Licht aus“ schwankt stark von Abend zu Abend.';

  final int minutes;

  @override
  bool matches(TipContext context) {
    if (!context.hasEnoughNights) return false;
    final times = [
      for (final night in context.nights)
        if (_clockMinutes(night.lightsOutTime) case final int time)
          // Nach Mitternacht zählt zum selben Abend.
          time < 12 * 60 ? time + 24 * 60 : time,
    ];
    if (times.length < minimumNightsForComparison) return false;
    final mean = times.reduce((a, b) => a + b) / times.length;
    final variance =
        times.map((t) => (t - mean) * (t - mean)).reduce((a, b) => a + b) /
        times.length;
    return variance >= minutes * minutes;
  }
}

/// Eine bestimmte Antwort im Check-in.
final class AnswerIs extends TipCondition {
  const AnswerIs(this.questionId, this.optionId);

  @override
  String get reason => 'Passt zu deiner Antwort in diesem Check-in.';

  final String questionId;
  final String optionId;

  @override
  bool matches(TipContext context) =>
      context.answers[questionId]?.contains(optionId) ?? false;
}

/// Ein in M1 gewählter Nachttyp.
final class NightTypeIs extends TipCondition {
  const NightTypeIs(this.nightType);

  @override
  String get reason => 'Passt zu den Nächten, die du am Anfang des Kurses beschrieben hast.';

  final String nightType;

  @override
  bool matches(TipContext context) => context.nightTypes.contains(nightType);
}

final class TipAllOf extends TipCondition {
  const TipAllOf(this.conditions);

  @override
  String? reasonFor(TipContext context) => matches(context)
      ? conditions.map((c) => c.reasonFor(context)).nonNulls.join(' ')
      : null;

  final List<TipCondition> conditions;

  @override
  bool matches(TipContext context) =>
      conditions.every((condition) => condition.matches(context));
}

final class TipAnyOf extends TipCondition {
  const TipAnyOf(this.conditions);

  @override
  String? reasonFor(TipContext context) {
    for (final condition in conditions) {
      final reason = condition.reasonFor(context);
      if (reason != null) return reason;
    }
    return null;
  }

  final List<TipCondition> conditions;

  @override
  bool matches(TipContext context) =>
      conditions.any((condition) => condition.matches(context));
}

/// Wählt höchstens [max] passende Tipps, zuerst die zum eigenen Schwerpunkt,
/// dann nach Priorität. Tipps aus dem
/// letzten Check-in ([recentlyShown]) kommen nur zum Zug, wenn sonst nichts
/// passt, damit sich Elli nicht ständig wiederholt.
List<CourseTip> selectTips(
  List<CourseTip> library,
  TipContext context, {
  Set<String> recentlyShown = const {},
  int max = 3,
}) {
  final matching = [
    for (final tip in library)
      if (tip.condition.matches(context)) tip,
  ];
  int focusRank(CourseTip tip) =>
      tip.focuses.any(context.focuses.contains) ? 0 : 1;
  // Stabile Reihenfolge: Schwerpunkt, Priorität, dann die Bibliothek.
  final order = {for (var i = 0; i < library.length; i++) library[i].id: i};
  matching.sort((a, b) {
    final byFocus = focusRank(a).compareTo(focusRank(b));
    if (byFocus != 0) return byFocus;
    final byPriority = b.priority.compareTo(a.priority);
    return byPriority != 0 ? byPriority : order[a.id]!.compareTo(order[b.id]!);
  });
  final fresh = matching.where((tip) => !recentlyShown.contains(tip.id));
  final repeated = matching.where((tip) => recentlyShown.contains(tip.id));
  return [...fresh, ...repeated].take(max).toList();
}

int? _clockMinutes(String time) {
  final parts = time.split(':');
  if (parts.length != 2) return null;
  final hours = int.tryParse(parts[0]);
  final minutes = int.tryParse(parts[1]);
  if (hours == null || minutes == null) return null;
  return hours * 60 + minutes;
}
