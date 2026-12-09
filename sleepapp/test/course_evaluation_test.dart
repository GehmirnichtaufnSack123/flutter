import 'package:flutter_test/flutter_test.dart';
import 'package:schlaf_tracker/knowledge/course/course_evaluation.dart';
import 'package:schlaf_tracker/knowledge/course/course_model.dart';
import 'package:schlaf_tracker/knowledge/course/course_progress.dart';
import 'package:schlaf_tracker/knowledge/modules/sleep_course.dart';
import 'package:schlaf_tracker/sleep_entry.dart';

final now = DateTime(2026, 12, 20, 9, 30);

String day(int offset) {
  final date = DateTime(now.year, now.month, now.day + offset);
  return '${date.year}-${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}

DateTime at(int offset, [int hour = 20]) =>
    DateTime(now.year, now.month, now.day + offset, hour);

SleepEntry night(int offset, {String bed = '23:00', String wake = '07:00'}) =>
    SleepEntry(
      id: offset,
      date: day(offset),
      bedTime: bed,
      lightsOutTime: bed,
      sleepLatencyMinutes: 20,
      awakeningCount: 0,
      wakeAfterSleepOnsetMinutes: 0,
      finalWakeTime: wake,
      outOfBedTime: wake,
      quality: 3,
      restedness: 3,
    );

List<SleepEntry> nights(Iterable<int> offsets) => [
  for (final offset in offsets) night(offset),
];

CourseProgress done(Map<String, int> stepsAtOffset, {SleepWindowState? window}) =>
    CourseProgress(
      completions: {
        for (final entry in stepsAtOffset.entries) entry.key: [at(entry.value)],
      },
      sleepWindow: window ?? const SleepWindowState(),
    );

StepStatus statusOf(CourseEvaluation evaluation, String id) =>
    evaluation.steps.firstWhere((status) => status.step.id == id);

CourseEvaluation evaluate(
  CourseProgress progress,
  List<SleepEntry> entries, {
  bool unlockAll = false,
  CourseDefinition definition = sleepCourse,
}) => evaluateCourse(definition, progress, entries, now, unlockAll: unlockAll);

void main() {
  group('Start', () {
    test('Willkommen und Schlafprotokoll sind sofort frei, der Rest gesperrt', () {
      final evaluation = evaluate(const CourseProgress(), const []);

      expect(statusOf(evaluation, 'm1-welcome').state, CourseStepState.available);
      expect(statusOf(evaluation, 'm2-diary').state, CourseStepState.available);
      final firstLook = statusOf(evaluation, 'checkin-first-look');
      expect(firstLook.state, CourseStepState.locked);
      expect(firstLook.hint, 'Öffnet sich nach „Dein Schlafprotokoll“.');
      expect(evaluation.newlyUnlocked, {'m1-welcome', 'm2-diary'});
      expect(evaluation.recurringWeekly, isNull);
      expect(evaluation.next?.step.id, 'm1-welcome');
    });
  });

  group('Neue Einträge', () {
    test('zählen ab dem Kalendertag des Abschlusses', () {
      // M2 am Abend vor zwei Tagen abgeschlossen; die Nacht desselben Abends zählt.
      final progress = done({'m2-diary': -2});

      final two = evaluate(progress, nights([-2, -1]));
      final status = statusOf(two, 'checkin-first-look');
      expect(status.state, CourseStepState.locked);
      expect(status.hint, 'Noch 1 Eintrag im Schlaftagebuch, dann geht es weiter.');
      expect(status.fraction, closeTo(2 / 3, 0.001));

      final three = evaluate(done({'m2-diary': -3}), nights([-3, -2, -1]));
      expect(statusOf(three, 'checkin-first-look').state, CourseStepState.available);
    });

    test('rückdatierte Nächte vor dem Abschluss zählen nicht', () {
      final progress = done({'m2-diary': -1});

      final evaluation = evaluate(progress, nights([-6, -5, -4, -3, -2, -1]));

      final status = statusOf(evaluation, 'checkin-first-look');
      expect(status.state, CourseStepState.locked);
      expect(status.hint, startsWith('Noch 2 Einträge'));
    });

    test('ein bearbeiteter Eintrag zählt nur einmal', () {
      final progress = done({'m2-diary': -3});
      final edited = [night(-2), night(-2, bed: '22:30'), night(-1)];

      expect(
        statusOf(evaluate(progress, edited), 'checkin-first-look').state,
        CourseStepState.locked,
      );
    });

    test('Lücken im Tagebuch werden nicht bestraft', () {
      final progress = done({'m2-diary': -20});

      final evaluation = evaluate(progress, nights([-19, -10, -1]));

      expect(
        statusOf(evaluation, 'checkin-first-look').state,
        CourseStepState.available,
      );
    });
  });

  group('Ausgangswoche', () {
    final beforeWindow = done({
      'm2-diary': -30,
      'checkin-first-look': -27,
      'm3-how-sleep-works': -26,
      'm4-why-it-persists': -10,
    });

    test('braucht sieben gültige Nächte in den letzten 14 Tagen', () {
      final six = evaluate(beforeWindow, nights([-7, -6, -5, -4, -3, -2]));
      final status = statusOf(six, sleepWindowStepId);
      expect(status.state, CourseStepState.locked);
      expect(
        status.hint,
        'Noch 1 Nacht für deine Ausgangswoche, dann planen wir dein '
        'Schlaffenster.',
      );

      final seven = evaluate(beforeWindow, nights([-13, -7, -6, -5, -4, -3, -2]));
      expect(statusOf(seven, sleepWindowStepId).state, CourseStepState.available);
    });

    test('widersprüchliche Nächte zählen nicht', () {
      final entries = [
        ...nights([-7, -6, -5, -4, -3, -2]),
        // „Aufstehen vor dem Aufwachen“: nicht gültig.
        SleepEntry(
          id: 99,
          date: day(-1),
          bedTime: '23:00',
          lightsOutTime: '23:00',
          sleepLatencyMinutes: 10,
          awakeningCount: 0,
          wakeAfterSleepOnsetMinutes: 0,
          finalWakeTime: '07:00',
          outOfBedTime: '06:30',
        ),
      ];

      expect(
        statusOf(evaluate(beforeWindow, entries), sleepWindowStepId).state,
        CourseStepState.locked,
      );
    });

    test('bittet freundlich um eine neue Ausgangswoche, wenn sie zu alt ist', () {
      final entries = nights([-25, -24, -23, -22, -21, -20, -19, -2]);

      final status = statusOf(evaluate(beforeWindow, entries), sleepWindowStepId);

      expect(status.state, CourseStepState.locked);
      expect(status.hint, contains('frische Ausgangswoche: noch 6 Nächte'));
    });
  });

  group('Schlaffenster und Wochen-Check-ins', () {
    final throughM5 = {
      'm2-diary': -40,
      'checkin-first-look': -37,
      'm3-how-sleep-works': -36,
      'm4-why-it-persists': -30,
      sleepWindowStepId: -20,
    };

    test('Wochen-Check-in 1 öffnet sich 7 Nächte nach dem Start', () {
      SleepWindowState startedAt(int offset) => SleepWindowState(
        status: SleepWindowStatus.active,
        startNight: day(offset),
        targetMinutes: 390,
      );

      final early = evaluate(done(throughM5, window: startedAt(-5)), const []);
      final status = statusOf(early, 'checkin-week-1');
      expect(status.state, CourseStepState.locked);
      expect(status.hint, 'In 2 Nächten schauen wir gemeinsam auf deine Woche.');

      final due = evaluate(done(throughM5, window: startedAt(-7)), const []);
      expect(statusOf(due, 'checkin-week-1').state, CourseStepState.available);
    });

    test('ohne Schlaffenster zählt der Abschluss von M5', () {
      final declined = done(
        throughM5,
        window: const SleepWindowState(status: SleepWindowStatus.declined),
      );

      expect(
        statusOf(evaluate(declined, const []), 'checkin-week-1').state,
        CourseStepState.available,
      );
    });

    test('während einer Pause gibt es keinen Wochen-Check-in', () {
      final paused = done(
        throughM5,
        window: SleepWindowState(
          status: SleepWindowStatus.paused,
          startNight: day(-20),
          pausedAt: at(-3),
        ),
      );

      final status = statusOf(evaluate(paused, const []), 'checkin-week-1');
      expect(status.state, CourseStepState.locked);
      expect(status.hint, startsWith('Dein Schlaffenster ist gerade pausiert'));
    });

    test('Wochen-Check-in 2 kommt 7 Nächte nach dem ersten', () {
      final progress = done({...throughM5, 'checkin-week-1': -6});

      final status = statusOf(evaluate(progress, const []), 'checkin-week-2');

      expect(status.state, CourseStepState.locked);
      expect(status.hint, 'Nach der nächsten Nacht schauen wir gemeinsam auf deine Woche.');
    });

    test('nach Wochen-Check-in 2 folgen weitere im 7-Nächte-Takt', () {
      final base = {...throughM5, 'checkin-week-1': -13, 'checkin-week-2': -6};

      final soon = evaluate(done(base), const []);
      expect(soon.recurringWeekly?.state, CourseStepState.locked);

      final progress = CourseProgress(
        completions: {
          for (final entry in base.entries) entry.key: [at(entry.value - 7)],
          'checkin-weekly': [at(-14), at(-7)],
        },
      );
      final due = evaluate(progress, const []);
      expect(due.recurringWeekly?.state, CourseStepState.available);
    });

    test('M12 braucht einen Wochen-Check-in nach mindestens vier Wochen', () {
      final steps = {
        ...throughM5,
        'm6-bed-and-sleep': -18,
        'm7-difficult-days': -15,
        'checkin-week-1': -13,
        'm8-thoughts': -12,
        'm9-wind-down': -8,
        'checkin-week-2': -6,
        'm10-habits': -5,
        'm11-staying-on-track': -1,
      };
      final window = SleepWindowState(
        status: SleepWindowStatus.active,
        startNight: day(-20),
      );

      final tooEarly = evaluate(done(steps, window: window), const []);
      expect(statusOf(tooEarly, 'm12-my-path').state, CourseStepState.locked);

      final progress = CourseProgress(
        completions: {
          for (final entry in steps.entries) entry.key: [at(entry.value)],
          'checkin-weekly': [at(8)],
        },
        sleepWindow: window,
      );
      final later = evaluateCourse(
        sleepCourse,
        progress,
        const [],
        now.add(const Duration(days: 10)),
      );
      expect(statusOf(later, 'm12-my-path').state, CourseStepState.available);
    });
  });

  group('Nie wieder sperren', () {
    test('einmal Freigeschaltetes bleibt frei, auch ohne Einträge', () {
      final progress = done({'m2-diary': -5}).withUnlocked(
        ['checkin-first-look'],
        at(-1),
      );

      final evaluation = evaluate(progress, const []);

      expect(
        statusOf(evaluation, 'checkin-first-look').state,
        CourseStepState.available,
      );
      expect(evaluation.newlyUnlocked, isNot(contains('checkin-first-look')));
    });

    test('abgeschlossene Schritte bleiben abgeschlossen', () {
      final evaluation = evaluate(done({'m6-bed-and-sleep': -3}), const []);

      expect(
        statusOf(evaluation, 'm6-bed-and-sleep').state,
        CourseStepState.completed,
      );
    });

    test('Entwickler-Schalter schaltet frei, ohne es zu speichern', () {
      final evaluation = evaluate(const CourseProgress(), const [], unlockAll: true);

      expect(
        evaluation.steps.every((s) => s.state == CourseStepState.available),
        isTrue,
      );
      expect(evaluation.newlyUnlocked, {'m1-welcome', 'm2-diary'});
      expect(evaluation.recurringWeekly?.state, CourseStepState.available);
    });
  });

  group('Pausen', () {
    test('nach mehr als fünf Tagen ohne Eintrag begrüßt Elli freundlich', () {
      final progress = done({'m1-welcome': -20});

      final fiveDays = evaluate(progress, nights([-6]));
      expect(fiveDays.daysWithoutEntry, 5);
      expect(fiveDays.welcomeBack, isFalse);

      final sixDays = evaluate(progress, nights([-7]));
      expect(sixDays.daysWithoutEntry, 6);
      expect(sixDays.welcomeBack, isTrue);
    });

    test('ohne begonnenen Kurs gibt es keine Begrüßung', () {
      expect(evaluate(const CourseProgress(), nights([-30])).welcomeBack, isFalse);
    });
  });

  group('Kursdefinition', () {
    test('alle Ids sind eindeutig und alle Verweise gültig', () {
      final ids = <String>{};
      for (final step in [...sleepCourse.steps, sleepCourse.recurringWeeklyCheckIn]) {
        expect(ids.add(step.id), isTrue, reason: step.id);
      }
      void checkRule(UnlockRule rule) {
        switch (rule) {
          case AfterStep(:final stepId):
            expect(ids, contains(stepId));
          case NewDiaryEntries(:final sinceStep):
            expect(ids, contains(sinceStep));
          case NightsSinceLatest(:final stepIds):
            expect(ids, containsAll(stepIds));
          case AllOf(:final rules):
            rules.forEach(checkRule);
          case AlwaysUnlocked() ||
              ValidBaseline() ||
              NightsSinceWindowStart() ||
              WeeklyCheckInAfterWeeks():
            break;
        }
      }

      for (final step in sleepCourse.steps) {
        checkRule(step.unlock);
      }
      expect(
        [for (final step in sleepCourse.steps) if (step is ModuleStep) step.number],
        List.generate(12, (index) => index + 1),
      );
    });
  });
}
