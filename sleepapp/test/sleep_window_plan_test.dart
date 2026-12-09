import 'package:flutter_test/flutter_test.dart';
import 'package:schlaf_tracker/knowledge/checkin/diary_metrics.dart';
import 'package:schlaf_tracker/knowledge/course/course_evaluation.dart';
import 'package:schlaf_tracker/knowledge/course/course_progress.dart';
import 'package:schlaf_tracker/knowledge/modules/sleep_course.dart';
import 'package:schlaf_tracker/knowledge/sleep_window/sleep_window_plan.dart';
import 'package:schlaf_tracker/sleep_entry.dart';

final _now = DateTime(2026, 12, 20, 9);

String _date(int day) => '2026-12-${day.toString().padLeft(2, '0')}';

/// 23:00 ins Bett, 07:00 aufgestanden: 8 Stunden im Bett. Ohne Einschlaf-
/// und Wachzeit 100 % Effizienz.
SleepEntry _night(
  int day, {
  int latency = 0,
  int waso = 0,
  String bedTime = '23:00',
  String outOfBed = '07:00',
}) => SleepEntry(
  id: day,
  date: _date(day),
  bedTime: bedTime,
  lightsOutTime: bedTime,
  sleepLatencyMinutes: latency,
  awakeningCount: waso > 0 ? 1 : 0,
  wakeAfterSleepOnsetMinutes: waso,
  finalWakeTime: outOfBed,
  outOfBedTime: outOfBed,
);

/// Nächte mit [sleep] Minuten Schlaf bei 8 Stunden im Bett.
List<SleepEntry> _nights(Iterable<int> days, {int sleep = 360}) => [
  for (final day in days) _night(day, latency: 30, waso: 480 - sleep - 30),
];

const _active = SleepWindowState(
  status: SleepWindowStatus.active,
  startNight: '2026-12-06',
  targetMinutes: 360,
  wakeTime: '06:30',
  baselineFrom: '2026-11-28',
  baselineTo: '2026-12-04',
);

void main() {
  group('Ausgangswoche', () {
    test('braucht 7 gültige Nächte aus den letzten 14 Tagen', () {
      expect(BaselineWeek.fromEntries(_nights([14, 15, 16, 17, 18, 19]), _now), isNull);
      final week = BaselineWeek.fromEntries(
        _nights([13, 14, 15, 16, 17, 18, 19]),
        _now,
      )!;
      expect(week.nights, hasLength(7));
      expect(week.from, '2026-12-13');
      expect(week.to, '2026-12-19');
    });

    test('nimmt die neuesten 7 Nächte, ohne alte und ohne heutige', () {
      final week = BaselineWeek.fromEntries([
        ..._nights([1, 2, 3, 4, 5]), // älter als 14 Tage
        ..._nights([8, 9, 10, 11, 12, 13, 14, 15, 16]),
        _night(20), // heute Abend: noch keine Nacht
      ], _now)!;
      expect(week.from, '2026-12-10');
      expect(week.to, '2026-12-16');
    });

    test('ungültige Nächte zählen nicht', () {
      final broken = SleepEntry(
        id: 99,
        date: _date(19),
        bedTime: '23:00',
        lightsOutTime: '23:00',
        sleepLatencyMinutes: 0,
        awakeningCount: 0,
        wakeAfterSleepOnsetMinutes: 0,
        finalWakeTime: 'kaputt',
        outOfBedTime: '07:00',
      );
      expect(
        BaselineWeek.fromEntries([..._nights([13, 14, 15, 16, 17, 18]), broken], _now),
        isNull,
      );
    });

    test('Mittelwerte, Effizienz und Vorschläge', () {
      final week = BaselineWeek.fromEntries(
        _nights([13, 14, 15, 16, 17, 18, 19], sleep: 368),
        _now,
      )!;
      expect(week.averageBedMinutes, 480);
      expect(week.averageSleepMinutes, 368);
      expect(week.averageAwakeInBedMinutes, 112);
      expect(week.averageEfficiency, 77);
      // 368 Minuten → auf 15 Minuten gerundet 6 Std 15 Min.
      expect(week.suggestedTargetMinutes, 375);
      expect(week.suggestedWakeTime, '07:00');
    });

    test('der Vorschlag liegt nie unter 5 und nie über 10 Stunden', () {
      final short = BaselineWeek.fromEntries(
        _nights([13, 14, 15, 16, 17, 18, 19], sleep: 200),
        _now,
      )!;
      expect(short.suggestedTargetMinutes, minimumBedTargetMinutes);

      final long = BaselineWeek.fromEntries([
        for (var day = 13; day <= 19; day++)
          _night(day, bedTime: '20:00', outOfBed: '07:30'),
      ], _now)!;
      expect(long.suggestedTargetMinutes, maximumBedTargetMinutes);
    });

    test('Aufstehzeit-Vorschlag auf 15 Minuten gerundet', () {
      final week = BaselineWeek.fromEntries([
        for (final (day, time) in [
          (13, '06:10'),
          (14, '06:20'),
          (15, '06:35'),
          (16, '06:25'),
          (17, '06:30'),
          (18, '06:40'),
          (19, '06:20'),
        ])
          _night(day, outOfBed: time),
      ], _now)!;
      expect(week.suggestedWakeTime, '06:30');
    });
  });

  test('früheste Zubettgehzeit, auch über Mitternacht', () {
    expect(earliestBedTime('06:30', 360), '00:30');
    expect(earliestBedTime('07:00', 375), '00:45');
    expect(earliestBedTime('08:00', 600), '22:00');
    expect(formatClock(-30), '23:30');
    expect(clockMinutes('24:00'), isNull);
  });

  group('suggestAdjustment', () {
    List<SleepEntry> week(int efficiencyWaso, {int count = 7}) => [
      for (var day = 13; day < 13 + count; day++)
        _night(day, latency: 0, waso: efficiencyWaso),
    ];

    AdjustmentSuggestion suggest(
      List<SleepEntry> nights, {
      int target = 360,
      bool sleepy = false,
    }) => suggestAdjustment(
      currentTarget: target,
      weekNights: nights,
      dangerousSleepiness: sleepy,
    );

    test('ab 90 % Effizienz: 15 Minuten mehr', () {
      // 480 Minuten im Bett, 48 Minuten wach: 90 %.
      final result = suggest(week(48));
      expect(result.kind, AdjustmentKind.extend);
      expect(result.efficiency, 90);
      expect(result.suggestedTarget, 375);
      expect(result.changesTarget, isTrue);
    });

    test('85 bis 89 %: Ziel bleibt', () {
      final result = suggest(week(53)); // 89 %
      expect(result.kind, AdjustmentKind.keep);
      expect(result.suggestedTarget, 360);
      expect(suggest(week(72)).kind, AdjustmentKind.keep); // 85 %
    });

    test('unter 85 %: nur ein Hinweis, nie ein kürzerer Vorschlag', () {
      final result = suggest(week(120)); // 75 %
      expect(result.kind, AdjustmentKind.keepWithHint);
      expect(result.suggestedTarget, 360);
    });

    test('weniger als 5 Einträge: weiter eintragen, keine Anpassung', () {
      final result = suggest(week(0, count: 4));
      expect(result.kind, AdjustmentKind.keepLogging);
      expect(result.nights, 4);
      expect(result.efficiency, isNull);
      expect(result.changesTarget, isFalse);
      expect(suggest(week(0, count: 5)).kind, AdjustmentKind.extend);
    });

    test('Tagesmüdigkeit geht vor: immer verlängern, auch bei wenigen Nächten', () {
      final result = suggest(week(120, count: 2), sleepy: true);
      expect(result.kind, AdjustmentKind.extendForSafety);
      expect(result.suggestedTarget, 360 + safetyExtensionMinutes);
      expect(
        suggest(week(0), target: maximumBedTargetMinutes, sleepy: true).suggestedTarget,
        maximumBedTargetMinutes,
      );
    });

    test('bei 10 Stunden ist Schluss', () {
      final result = suggest(week(0), target: maximumBedTargetMinutes);
      expect(result.kind, AdjustmentKind.atMaximum);
      expect(result.suggestedTarget, maximumBedTargetMinutes);
    });
  });

  group('Wochen-Nächte', () {
    test('nur die letzten 7 Abende, ab Start oder Fortsetzen', () {
      final entries = _nights([10, 12, 13, 15, 17, 19, 20]);
      final dates = windowWeekNights(entries, _active, _now).map((e) => e.date);
      expect(dates, ['2026-12-13', '2026-12-15', '2026-12-17', '2026-12-19']);

      final resumed = _active.copyWith(resumedNight: '2026-12-16');
      expect(
        windowWeekNights(entries, resumed, _now).map((e) => e.date),
        ['2026-12-17', '2026-12-19'],
      );
    });
  });

  group('Zustandswechsel', () {
    final baseline = BaselineWeek.fromEntries(
      _nights([13, 14, 15, 16, 17, 18, 19], sleep: 368),
      _now,
    )!;

    test('Start nur mit Ziel ab dem Vorschlag', () {
      const legacy = SleepWindowState(
        status: SleepWindowStatus.pendingLegacy,
        legacyTargetMinutes: 420,
      );
      expect(
        () => startedWindow(
          legacy,
          targetMinutes: 360,
          wakeTime: '06:30',
          baseline: baseline,
          now: _now,
        ),
        throwsArgumentError,
      );
      final started = startedWindow(
        legacy,
        targetMinutes: 390,
        wakeTime: '06:30',
        baseline: baseline,
        now: _now,
      );
      expect(started.status, SleepWindowStatus.active);
      expect(started.startNight, '2026-12-20');
      expect(started.targetMinutes, 390);
      expect(started.activeTarget, 390);
      expect(started.wakeTime, '06:30');
      expect(started.baselineFrom, '2026-12-13');
      expect(started.baselineTo, '2026-12-19');
      expect(started.legacyTargetMinutes, 420);
    });

    test('Pause und Fortsetzen; nach der Pause nie kürzer', () {
      final paused = pausedWindow(_active, _now);
      expect(paused.status, SleepWindowStatus.paused);
      expect(paused.pausedAt, _now);
      expect(paused.activeTarget, isNull);
      expect(pausedWindow(const SleepWindowState(), _now).status, SleepWindowStatus.notStarted);

      final later = DateTime(2026, 12, 27, 8);
      final resumed = resumedWindow(paused, targetMinutes: 330, now: later);
      expect(resumed.status, SleepWindowStatus.active);
      expect(resumed.targetMinutes, 360);
      expect(resumed.pausedAt, isNull);
      expect(resumed.resumedNight, '2026-12-27');
      expect(resumed.startNight, '2026-12-06');
      expect(resumedWindow(paused, targetMinutes: 390, now: later).targetMinutes, 390);
    });

    test('Anpassung nie unter 5 Stunden und nur bei laufendem Fenster', () {
      expect(adjustedWindow(_active, 200).targetMinutes, minimumBedTargetMinutes);
      expect(adjustedWindow(_active, 375).targetMinutes, 375);
      final paused = pausedWindow(_active, _now);
      expect(adjustedWindow(paused, 400).targetMinutes, 360);
    });

    test('ohne Schlaffenster bleibt die feste Aufstehzeit', () {
      final declined = declinedWindow(_active, wakeTime: '06:45');
      expect(declined.status, SleepWindowStatus.declined);
      expect(declined.wakeTime, '06:45');
      expect(declined.targetMinutes, isNull);
      expect(declined.activeTarget, isNull);
    });

    test('JSON hin und zurück', () {
      final state = pausedWindow(_active, _now).copyWith(resumedNight: '2026-12-10');
      final copy = SleepWindowState.fromJson(state.toJson());
      expect(copy.status, SleepWindowStatus.paused);
      expect(copy.startNight, '2026-12-06');
      expect(copy.targetMinutes, 360);
      expect(copy.wakeTime, '06:30');
      expect(copy.pausedAt, _now);
      expect(copy.resumedNight, '2026-12-10');
      expect(copy.baselineFrom, '2026-11-28');
      expect(copy.baselineTo, '2026-12-04');
    });
  });

  group('Wochen-Check-ins im Kurs', () {
    CourseProgress progressWith(SleepWindowState window) => const CourseProgress()
        .withCompletion(sleepWindowStepId, DateTime(2026, 12, 6, 20))
        .withSleepWindow(window);

    StepStatus week1(CourseProgress progress, DateTime now) =>
        evaluateCourse(sleepCourse, progress, const [], now).steps.firstWhere(
          (status) => status.step.id == 'checkin-week-1',
        );

    test('nach dem Fortsetzen zählen die Nächte neu', () {
      final now = DateTime(2026, 12, 20, 9);
      expect(week1(progressWith(_active), now).state, CourseStepState.available);
      final resumed = _active.copyWith(resumedNight: '2026-12-17');
      final status = week1(progressWith(resumed), now);
      expect(status.state, CourseStepState.locked);
      expect(status.hint, contains('In 4 Nächten'));
      expect(
        week1(progressWith(resumed), DateTime(2026, 12, 24, 9)).state,
        CourseStepState.available,
      );
    });

    test('während der Pause warten die Wochen-Check-ins', () {
      final status = week1(progressWith(pausedWindow(_active, _now)), _now);
      expect(status.state, CourseStepState.locked);
      expect(status.hint, contains('pausiert'));
    });
  });

  test('Check-ins vergleichen mit der gespeicherten Ausgangswoche', () {
    final entries = [
      ..._nights([1, 2, 3], sleep: 420), // früher eingetragen, nicht Ausgangswoche
      ..._nights([6, 7, 8, 9], sleep: 300), // Ausgangswoche
      ..._nights([15, 16, 17], sleep: 400),
    ];
    final withoutWindow = compareToBaseline(entries, _now);
    expect(
      withoutWindow.metrics[DiaryMetric.sleepDuration]!.baselineAverage,
      closeTo(2460 / 7, 0.01), // die frühesten 7 Nächte
    );
    final withWindow = compareToBaseline(
      entries,
      _now,
      baselineFrom: '2026-12-06',
      baselineTo: '2026-12-09',
    );
    expect(withWindow.baselineNights, 4);
    expect(withWindow.metrics[DiaryMetric.sleepDuration]!.baselineAverage, 300);
    expect(withWindow.metrics[DiaryMetric.sleepDuration]!.recentAverage, 400);
  });
}
