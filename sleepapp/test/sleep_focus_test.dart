import 'package:flutter_test/flutter_test.dart';
import 'package:schlaf_tracker/knowledge/course/course_model.dart';
import 'package:schlaf_tracker/knowledge/course/sleep_focus.dart';
import 'package:schlaf_tracker/knowledge/knowledge_model.dart';
import 'package:schlaf_tracker/knowledge/modules/m1_welcome_module.dart';
import 'package:schlaf_tracker/knowledge/modules/sleep_course.dart';

List<SleepFocus> _focuses(Map<ProfileKind, List<String>> answers) =>
    sleepFocuses((kind) => answers[kind] ?? const []);

void main() {
  group('Schwerpunkt aus der Anamnese', () {
    test('ohne Antworten gibt es keinen', () {
      expect(_focuses(const {}), isEmpty);
      expect(
        _focuses({
          ProfileKind.daytime: ['fine'],
          ProfileKind.since: ['years'],
        }),
        isEmpty,
      );
    });

    test('Nächte zählen mehr als Tage, höchstens zwei', () {
      expect(
        _focuses({
          ProfileKind.nightTypes: ['falling-asleep', 'racing-thoughts'],
          ProfileKind.daytime: ['tired', 'worry'],
        }),
        [SleepFocus.thoughts, SleepFocus.fallingAsleep],
      );
      expect(
        _focuses({
          ProfileKind.nightTypes: ['staying-asleep', 'early-waking'],
          ProfileKind.daytime: ['tired'],
        }),
        [SleepFocus.stayingAsleep, SleepFocus.days],
      );
    });

    test('was aus dem Tagebuch übernommen wurde, steht vorn', () {
      expect(
        _focuses({
          ProfileKind.nightTypes: ['falling-asleep', 'racing-thoughts'],
          ProfileKind.diaryFocus: ['stayingAsleep'],
        }),
        [SleepFocus.stayingAsleep, SleepFocus.fallingAsleep],
      );
      expect(
        _focuses({
          ProfileKind.diaryFocus: ['gibt-es-nicht'],
        }),
        isEmpty,
      );
    });

    test('jede gewertete Antwort gibt es in M1 wirklich', () {
      final intake = welcomeModule.slides
          .map((slide) => slide.activity)
          .whereType<IntakeActivity>()
          .single;
      for (final question in intake.questions) {
        if (question.kind != ProfileKind.nightTypes) continue;
        for (final option in question.options) {
          expect(
            _focuses({
              question.kind: [option.id],
            }),
            hasLength(1),
            reason: option.label,
          );
        }
      }
    });

    test('hebt nur vorhandene Module hervor', () {
      for (final focus in SleepFocus.values) {
        expect(focus.stepIds, isNotEmpty);
        for (final id in focus.stepIds) {
          expect(sleepCourse.stepById(id), isA<ModuleStep>(), reason: id);
        }
      }
    });
  });

  test('Schwerpunkt aus dem Tagebuch ab 30 Minuten', () {
    SleepFocus? focus(double? latency, double? awake) =>
        focusFromDiary(sleepLatency: latency, wakeAfterSleepOnset: awake);

    expect(focus(null, null), isNull);
    expect(focus(29, 10), isNull);
    expect(focus(45, 30), SleepFocus.fallingAsleep);
    expect(focus(30, 60), SleepFocus.stayingAsleep);
  });
}
