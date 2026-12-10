import '../../sleep_entry.dart';
import '../course/course_evaluation.dart';
import '../course/course_progress.dart';

// Reine Funktionen rund um das Schlaffenster (Bettzeitrestriktion): Ausgangs-
// woche, Vorschlag für das Bettzeit-Ziel und Vorschläge im Wochen-Check-in.
// Grundlage: AWMF S3-Leitlinie Insomnie (2025), Kap. Bettzeitrestriktion;
// Edinger et al. (2021); Kyle et al. (2014, doi:10.5665/sleep.3386).
//
// Die App ändert das Ziel nie von selbst. Diese Funktionen machen nur
// Vorschläge; entschieden wird in der Oberfläche.
//
// Hinweis zur Effizienz: Seit dem erweiterten Tagebuch (Wachphasen in der
// Nacht, Aufstehzeit) liegt die berechnete Schlafeffizienz niedriger als in
// früheren App-Versionen, die nur Einschlafen und Aufwachen kannten. Die
// Schwellen unten beziehen sich auf die neue, vollständige Berechnung
// (Schlafdauer / Zeit vom Zubettgehen bis zum Aufstehen).

/// So viele gültige Nächte bilden die Ausgangswoche …
const int baselineWeekNights = 7;

/// … innerhalb dieser Anzahl an Tagen.
// TODO(fachlich): 7 Nächte in 14 Tagen prüfen (AWMF 2025: ein- bis
// zweiwöchiges Schlaftagebuch vor der Bettzeitrestriktion).
const int baselineWithinDays = 14;

/// Weniger Einträge in der Woche: keine Anpassung, sondern die Bitte, weiter
/// einzutragen.
// TODO(fachlich): Mindestzahl von 5 Einträgen pro Woche prüfen.
const int adjustmentMinimumNights = 5;

/// Ab dieser mittleren Effizienz wird eine Verlängerung vorgeschlagen.
// TODO(fachlich): 90 % nach Kyle et al. (2014); andere Protokolle nutzen
// abweichende Schwellen und Schrittgrößen. Mit der AWMF-Leitlinie abgleichen.
const int extendAtEfficiency = bedTargetIncreaseEfficiency;

/// Ab hier bleibt das Ziel; darunter gibt es nur einen Hinweis.
// TODO(fachlich): 85 % prüfen. Ein Verkürzen schlägt die App bewusst nie
// vor; der User kann es selbst wählen, nie unter 5 Stunden.
const int keepAtEfficiency = 85;

/// Bei gefährlicher Tagesmüdigkeit wird immer verlängert.
// TODO(fachlich): Umfang der Verlängerung bei Tagesmüdigkeit (30 Minuten)
// prüfen; Sicherheit geht vor (AWMF 2025, Kap. Bettzeitrestriktion).
const int safetyExtensionMinutes = 30;

/// Eine Nacht der Ausgangswoche.
class BaselineNight {
  const BaselineNight({
    required this.date,
    required this.bedMinutes,
    required this.sleepMinutes,
    required this.efficiency,
    required this.outOfBedTime,
  });

  /// `yyyy-MM-dd`, Abend der Nacht.
  final String date;

  /// Zeit im Bett (Zubettgehen bis Aufstehen).
  final int bedMinutes;
  final int sleepMinutes;
  final int efficiency;
  final String outOfBedTime;
}

/// Die Ausgangswoche: die neuesten [baselineWeekNights] gültigen Nächte aus
/// den letzten [baselineWithinDays] Tagen.
class BaselineWeek {
  const BaselineWeek(this.nights);

  /// Älteste zuerst.
  final List<BaselineNight> nights;

  String get from => nights.first.date;
  String get to => nights.last.date;

  int get averageBedMinutes => _mean(nights.map((night) => night.bedMinutes));
  int get averageSleepMinutes =>
      _mean(nights.map((night) => night.sleepMinutes));
  int get averageAwakeInBedMinutes => averageBedMinutes - averageSleepMinutes;
  int get averageEfficiency => averageBedMinutes == 0
      ? 0
      : (averageSleepMinutes / averageBedMinutes * 100).round();

  /// Vorschlag für die feste Aufstehzeit: der Mittelwert der bisherigen
  /// Aufstehzeiten, auf 15 Minuten gerundet.
  String get suggestedWakeTime {
    final minutes = [
      for (final night in nights)
        if (clockMinutes(night.outOfBedTime) case final int time) time,
    ];
    if (minutes.isEmpty) return '07:00';
    final rounded = (_mean(minutes) / bedTargetStepMinutes).round() *
        bedTargetStepMinutes;
    return formatClock(rounded);
  }

  /// Vorschlag für das Bettzeit-Ziel: mittlere Schlafdauer, auf 15 Minuten
  /// gerundet, zwischen 5 und 10 Stunden.
  int get suggestedTargetMinutes =>
      normalizeBedTargetMinutes(averageSleepMinutes);

  static BaselineWeek? fromEntries(List<SleepEntry> entries, DateTime now) {
    final today = dayNumber(now);
    final valid = <BaselineNight>[];
    final newestFirst = [...entries]..sort((a, b) => b.date.compareTo(a.date));
    final seen = <String>{};
    for (final entry in newestFirst) {
      final date = DateTime.tryParse(entry.date);
      if (date == null || !seen.add(entry.date)) continue;
      final day = dayNumber(date);
      if (day >= today || day < today - baselineWithinDays) continue;
      if (!isValidBaselineNight(entry)) continue;
      final night = entry.calculation;
      valid.add(
        BaselineNight(
          date: entry.date,
          bedMinutes: night.timeInBed,
          sleepMinutes: night.sleepDuration,
          efficiency: night.efficiency,
          outOfBedTime: entry.outOfBedTime,
        ),
      );
      if (valid.length == baselineWeekNights) break;
    }
    if (valid.length < baselineWeekNights) return null;
    return BaselineWeek(valid.reversed.toList());
  }
}

/// Früheste Zubettgehzeit für ein Ziel und eine Aufstehzeit.
String earliestBedTime(String wakeTime, int targetMinutes) {
  final wake = clockMinutes(wakeTime) ?? 0;
  return formatClock(wake - targetMinutes);
}

enum AdjustmentKind {
  /// Gefährliche Tagesmüdigkeit: verlängern und ärztlich abklären.
  extendForSafety,

  /// Zu wenige Einträge: keine Anpassung, weiter eintragen.
  keepLogging,

  /// Hohe Effizienz: 15 Minuten mehr.
  extend,

  /// Hohe Effizienz, aber das Ziel liegt schon bei 10 Stunden.
  atMaximum,

  /// Effizienz im mittleren Bereich: Ziel bleibt.
  keep,

  /// Niedrige Effizienz: Ziel bleibt, mit Hinweis.
  keepWithHint,
}

class AdjustmentSuggestion {
  const AdjustmentSuggestion({
    required this.kind,
    required this.currentTarget,
    required this.suggestedTarget,
    required this.nights,
    this.efficiency,
  });

  final AdjustmentKind kind;
  final int currentTarget;
  final int suggestedTarget;

  /// Eingetragene Nächte der Woche.
  final int nights;

  /// Mittlere Effizienz der Woche; null ohne genügend Nächte.
  final int? efficiency;

  bool get changesTarget => suggestedTarget != currentTarget;
}

/// Die Nächte, die für den Wochen-Check-in zählen: die letzten 7 Abende,
/// frühestens ab dem Start oder dem letzten Fortsetzen des Schlaffensters.
List<SleepEntry> windowWeekNights(
  List<SleepEntry> entries,
  SleepWindowState window,
  DateTime now,
) {
  final today = dayNumber(now);
  final anchors = [
    for (final date in [window.startNight, window.resumedNight])
      if (date != null)
        if (DateTime.tryParse(date) case final DateTime parsed)
          dayNumber(parsed),
  ];
  final since = anchors.fold(today - 7, (a, b) => a > b ? a : b);
  return [
    for (final entry in entries)
      if (DateTime.tryParse(entry.date) case final DateTime date)
        if (dayNumber(date) >= since && dayNumber(date) < today) entry,
  ];
}

/// Vorschlag für den Wochen-Check-in. Reihenfolge der Regeln:
/// 1. Gefährliche Tagesmüdigkeit → verlängern und ärztlich abklären.
/// 2. Weniger als [adjustmentMinimumNights] Einträge → weiter eintragen.
/// 3. Effizienz ≥ [extendAtEfficiency] % → 15 Minuten mehr (höchstens 10 h).
/// 4. Effizienz ≥ [keepAtEfficiency] % → Ziel bleibt.
/// 5. Darunter → Ziel bleibt, mit Hinweis.
AdjustmentSuggestion suggestAdjustment({
  required int currentTarget,
  required List<SleepEntry> weekNights,
  required bool dangerousSleepiness,
}) {
  final efficiencies = <int>[];
  for (final entry in weekNights) {
    if (!isValidBaselineNight(entry)) continue;
    efficiencies.add(entry.calculation.efficiency);
  }
  final nights = efficiencies.length;
  final efficiency = nights == 0 ? null : _mean(efficiencies);

  AdjustmentSuggestion result(AdjustmentKind kind, int target) =>
      AdjustmentSuggestion(
        kind: kind,
        currentTarget: currentTarget,
        suggestedTarget: target,
        nights: nights,
        efficiency: nights >= adjustmentMinimumNights ? efficiency : null,
      );

  if (dangerousSleepiness) {
    return result(
      AdjustmentKind.extendForSafety,
      normalizeBedTargetMinutes(currentTarget + safetyExtensionMinutes),
    );
  }
  if (nights < adjustmentMinimumNights || efficiency == null) {
    return result(AdjustmentKind.keepLogging, currentTarget);
  }
  if (efficiency >= extendAtEfficiency) {
    final longer = normalizeBedTargetMinutes(
      currentTarget + bedTargetStepMinutes,
    );
    return longer > currentTarget
        ? result(AdjustmentKind.extend, longer)
        : result(AdjustmentKind.atMaximum, currentTarget);
  }
  if (efficiency >= keepAtEfficiency) {
    return result(AdjustmentKind.keep, currentTarget);
  }
  return result(AdjustmentKind.keepWithHint, currentTarget);
}

/// Minuten seit Mitternacht für `HH:mm`; null bei ungültiger Angabe.
int? clockMinutes(String time) {
  final parts = time.split(':');
  if (parts.length != 2) return null;
  final hours = int.tryParse(parts[0]);
  final minutes = int.tryParse(parts[1]);
  if (hours == null || minutes == null) return null;
  if (hours < 0 || hours > 23 || minutes < 0 || minutes > 59) return null;
  return hours * 60 + minutes;
}

/// `HH:mm` für Minuten seit Mitternacht, auch über Mitternacht hinweg.
String formatClock(int minutes) {
  final normalized = minutes % (24 * 60);
  final hours = normalized ~/ 60;
  final rest = normalized % 60;
  return '${hours.toString().padLeft(2, '0')}:${rest.toString().padLeft(2, '0')}';
}

int _mean(Iterable<int> values) {
  final list = values.toList();
  if (list.isEmpty) return 0;
  return (list.reduce((a, b) => a + b) / list.length).round();
}

// ---------------------------------------------------------------------------
// Zustandswechsel. Rein; gespeichert wird im Kurs-Controller.
// ---------------------------------------------------------------------------

/// `yyyy-MM-dd` des Kalendertags von [time]: die Nacht, die an diesem Abend
/// beginnt.
String nightOf(DateTime time) =>
    '${time.year.toString().padLeft(4, '0')}-'
    '${time.month.toString().padLeft(2, '0')}-'
    '${time.day.toString().padLeft(2, '0')}';

/// Startet das Schlaffenster ab heute Abend. Das Ziel liegt nie unter dem
/// Vorschlag aus der Ausgangswoche und nie unter 5 Stunden.
SleepWindowState startedWindow(
  SleepWindowState previous, {
  required int targetMinutes,
  required String wakeTime,
  required BaselineWeek baseline,
  required DateTime now,
}) {
  if (targetMinutes < baseline.suggestedTargetMinutes) {
    throw ArgumentError.value(
      targetMinutes,
      'targetMinutes',
      'Darf nicht kürzer sein als der Vorschlag.',
    );
  }
  if (clockMinutes(wakeTime) == null) {
    throw ArgumentError.value(wakeTime, 'wakeTime', 'Ungültige Uhrzeit.');
  }
  return SleepWindowState(
    status: SleepWindowStatus.active,
    startNight: nightOf(now),
    targetMinutes: normalizeBedTargetMinutes(targetMinutes),
    wakeTime: wakeTime,
    baselineFrom: baseline.from,
    baselineTo: baseline.to,
    legacyTargetMinutes: previous.legacyTargetMinutes,
  );
}

/// Weiter ohne Schlaffenster, mit fester Aufstehzeit, falls gewählt.
SleepWindowState declinedWindow(SleepWindowState previous, {String? wakeTime}) =>
    SleepWindowState(
      status: SleepWindowStatus.declined,
      wakeTime: wakeTime ?? previous.wakeTime,
      legacyTargetMinutes: previous.legacyTargetMinutes,
    );

SleepWindowState pausedWindow(SleepWindowState previous, DateTime now) {
  if (previous.status != SleepWindowStatus.active) return previous;
  return previous.copyWith(status: SleepWindowStatus.paused, pausedAt: now);
}

/// Fortsetzen nach einer Pause, mit dem im Check-in bestätigten Ziel. Kürzer
/// als vor der Pause geht es dabei nicht.
SleepWindowState resumedWindow(
  SleepWindowState previous, {
  required int targetMinutes,
  required DateTime now,
}) {
  if (previous.status != SleepWindowStatus.paused) return previous;
  final before = previous.targetMinutes ?? minimumBedTargetMinutes;
  return previous.copyWith(
    status: SleepWindowStatus.active,
    targetMinutes: normalizeBedTargetMinutes(
      targetMinutes < before ? before : targetMinutes,
    ),
    clearPausedAt: true,
    resumedNight: nightOf(now),
  );
}

/// Übernimmt die Entscheidung aus dem Wochen-Check-in. Nie unter 5 Stunden.
SleepWindowState adjustedWindow(SleepWindowState previous, int targetMinutes) {
  if (previous.status != SleepWindowStatus.active) return previous;
  return previous.copyWith(
    targetMinutes: normalizeBedTargetMinutes(targetMinutes),
  );
}
