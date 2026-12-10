import 'package:flutter_test/flutter_test.dart';
import 'package:schlaf_tracker/knowledge/activities/diary_practice_view.dart';
import 'package:schlaf_tracker/knowledge/course/course_model.dart';
import 'package:schlaf_tracker/knowledge/course_session.dart';
import 'package:schlaf_tracker/knowledge/knowledge_model.dart';
import 'package:schlaf_tracker/knowledge/modules/m12_my_path_module.dart';
import 'package:schlaf_tracker/knowledge/modules/sleep_course.dart';
import 'package:schlaf_tracker/sleep_entry.dart';

SleepEntry _night(int id, String date, {int waso = 30}) => SleepEntry(
  id: id,
  date: date,
  bedTime: '23:00',
  lightsOutTime: '23:00',
  sleepLatencyMinutes: 30,
  awakeningCount: waso > 0 ? 1 : 0,
  wakeAfterSleepOnsetMinutes: waso,
  finalWakeTime: '07:00',
  outOfBedTime: '07:00',
);

const _empty = CourseDataContext({});

final _full = CourseDataContext.fromEntries([
  _night(1, '2026-12-01'),
  _night(2, '2026-12-02'),
  _night(3, '2026-12-03'),
]);

List<KnowledgeModule> get _modules => [
  for (final step in sleepCourse.steps)
    if (step case ModuleStep(:final module?)) module,
];

void main() {
  test('Rückmeldungen enthalten kein eigenes Urteil', () {
    // „Genau.“ und „Nicht ganz.“ setzt die Ansicht davor. Stünde es auch im
    // Text, käme es doppelt oder bei einer falschen Antwort.
    final verdict = RegExp(
      r'^(Genau|Richtig|Stimmt|Korrekt|Nicht ganz)[.,:! ]',
    );
    final texts = [
      for (final question in finalQuizQuestions)
        for (final option in question.options) option.feedback,
      for (final module in _modules) ...[
        for (final question in module.questions)
          for (final option in question.options) option.feedback,
        for (final slide in module.slides)
          ...switch (slide.activity) {
            PressureActivity(:final groups) => [
              for (final group in groups)
                for (final option in group.options) option.explanation,
            ],
            CircadianActivity(:final groups) => [
              for (final group in groups)
                for (final option in group.options) option.explanation,
            ],
            _ => const <String>[],
          },
      ],
    ];
    expect(texts, isNotEmpty);
    expect(texts.where(verdict.hasMatch), isEmpty);
  });

  group('Ellis Zeilen', () {
    test('füllt Platzhalter getrennt zum Lesen und zum Vorlesen', () {
      const line = OwlLine(
        'Wach im Bett: {avgAwakeInBed}, Effizienz {avgEfficiency}.',
      );

      final resolved = resolveOwlLine(line, _full);

      // 8 Std im Bett, 7 Std Schlaf: 1 Std wach, 87,5 % (gerundet wie im Tagebuch).
      expect(resolved.text, 'Wach im Bett: 1 Std, Effizienz 88 %.');
      expect(
        resolved.spoken,
        'Wach im Bett: eine Stunde, Effizienz 88 Prozent.',
      );
    });

    test('nutzt den Ersatztext, wenn Daten fehlen', () {
      const line = OwlLine(
        'Im Schnitt {avgEfficiency}.',
        fallback: OwlLine('Noch keine Werte.', mood: OwlMood.thinking),
      );

      final resolved = resolveOwlLine(line, _empty);

      expect(resolved.text, 'Noch keine Werte.');
      expect(resolved.mood, OwlMood.thinking);
    });

    test(
      'ohne Ersatztext ist eine Zeile mit fehlenden Daten ein Inhaltsfehler',
      () {
        expect(
          () => resolveOwlLine(
            const OwlLine('Im Schnitt {avgEfficiency}.'),
            _empty,
          ),
          throwsArgumentError,
        );
      },
    );

    test('eigene Vorlese-Fassung hat Vorrang', () {
      const line = OwlLine('KVT-I hilft.', spokenText: 'Die Therapie hilft.');
      expect(resolveOwlLine(line, _empty).spoken, 'Die Therapie hilft.');
    });

    test('macht Kurzformen aussprechbar', () {
      expect(
        spokenFallback('KVT-I, z. B. 15–20 Minuten, 85 %'),
        'K-V-T-I, zum Beispiel 15 bis 20 Minuten, 85 Prozent',
      );
      expect(spokenFallback('„Schätzen“ reicht'), 'Schätzen reicht');
    });

    test('ruhige Momente am späten Abend zeigen Elli schläfrig', () {
      expect(
        owlMoodAt(OwlMood.calm, DateTime(2026, 12, 1, 22)),
        OwlMood.sleepy,
      );
      expect(owlMoodAt(OwlMood.calm, DateTime(2026, 12, 1, 3)), OwlMood.sleepy);
      expect(owlMoodAt(OwlMood.calm, DateTime(2026, 12, 1, 14)), OwlMood.calm);
      // Reaktionen bleiben erkennbar.
      expect(
        owlMoodAt(OwlMood.pleased, DateTime(2026, 12, 1, 22)),
        OwlMood.pleased,
      );
    });
  });

  group('Eigene Daten für Elli', () {
    test('ohne Einträge gibt es keine Werte', () {
      expect(CourseDataContext.fromEntries(const []).values, isEmpty);
    });

    test('Durchschnitte erst ab drei Nächten', () {
      final two = CourseDataContext.fromEntries([
        _night(1, '2026-12-01'),
        _night(2, '2026-12-02'),
      ]);

      expect(two.values['nightCount']?.text, '2 Nächte');
      expect(two.values, isNot(contains('avgEfficiency')));
    });

    test('mittelt nur die sieben neuesten Nächte', () {
      final context = CourseDataContext.fromEntries([
        for (var day = 1; day <= 7; day++)
          _night(day, '2026-12-1$day', waso: 0),
        // Älter und viel schlechter: darf nicht mitzählen.
        _night(99, '2026-11-01', waso: 300),
      ]);

      expect(context.values['averagedNights']?.text, '7');
      expect(context.values['avgAwakeInBed']?.text, '30 Min');
    });

    test('Dauer zum Vorlesen', () {
      expect(spokenDuration(65).spoken, 'eine Stunde und 5 Minuten');
      expect(spokenDuration(120).spoken, '2 Stunden');
      expect(spokenDuration(1).spoken, 'eine Minute');
    });
  });

  group('Kursinhalte', () {
    test('M1 und M2 sind fertig und abspielbar', () {
      final ids = _modules.map((module) => module.id);
      expect(ids, containsAll(['m1-welcome', 'm2-diary']));
    });

    for (final module in _modules) {
      group(module.title, () {
        test(
          'jede Zeile von Elli lässt sich mit und ohne eigene Daten zeigen',
          () {
            final lines = [
              for (final slide in module.slides) ...[
                slide.owl,
                ?slide.owl.simpler,
                if (slide.ask case final ask?) ...[
                  ask.prompt,
                  for (final choice in ask.choices) choice.reply,
                ],
              ],
            ];
            for (final line in lines) {
              expect(resolveOwlLine(line, _empty).text, isNot(contains('{')));
              expect(resolveOwlLine(line, _full).text, isNot(contains('{')));
            }
          },
        );

        test('jede Übung hat ein Lernziel', () {
          for (final slide in module.slides) {
            final activity = slide.activity;
            if (activity == null) continue;
            expect(
              activity.learningGoal.trim(),
              isNotEmpty,
              reason: activity.title,
            );
          }
        });

        test('jede Frage hat genau eine richtige Antwort', () {
          for (final question in module.questions) {
            expect(
              question.options.where((option) => option.isCorrect),
              hasLength(1),
              reason: question.prompt,
            );
          }
        });

        test('hat Quellen, Mitnehm-Sätze und eine Aufgabe', () {
          expect(module.sources, isNotEmpty);
          expect(module.takeaways, isNotEmpty);
          expect(module.dailyTask.instruction, isNotEmpty);
        });

        test('Probe-Einträge sind gültige Nächte', () {
          for (final slide in module.slides) {
            if (slide.activity case final DiaryPracticeActivity practice) {
              expect(
                validateSleepEntry(practiceEntry(practice.sample)),
                isEmpty,
              );
            }
          }
        });

        test('hat drei Fragen, Lernziele und Ziele für jede Auswahl', () {
          expect(module.questions, hasLength(3));
          expect(module.slides, isNotEmpty);
          for (final slide in module.slides) {
            expect(slide.paragraphs, isNotEmpty, reason: slide.title);
            if (slide.example case final example?) {
              expect(
                example.solutionSteps,
                isNotEmpty,
                reason: example.situation,
              );
            }
          }
        });

        test('Zuordnungen, Bilder und Rechner sind gültig', () {
          for (final slide in module.slides) {
            switch (slide.activity) {
              case final CategorizeActivity sort:
                expect(sort.categories.length, greaterThanOrEqualTo(2));
                for (final item in sort.items) {
                  expect(
                    item.category,
                    inInclusiveRange(0, sort.categories.length - 1),
                    reason: item.label,
                  );
                }
              case final HotspotActivity room:
                for (final spot in room.spots) {
                  expect(spot.x, inInclusiveRange(0, 1), reason: spot.label);
                  expect(spot.y, inInclusiveRange(0, 1), reason: spot.label);
                }
              case final CaffeineCalcActivity calc:
                expect(
                  calc.halfLifeShortHours,
                  lessThan(calc.halfLifeLongHours),
                );
                expect(calc.drinks, isNotEmpty);
              case final LoopActivity loop:
                for (final loopBreak in loop.breaks) {
                  expect(
                    loopBreak.nodeIndex,
                    inInclusiveRange(0, loop.nodes.length - 1),
                  );
                }
              case final PressureActivity pressure:
                for (final group in pressure.groups) {
                  expect(
                    group.options.map((o) => o.effect),
                    contains(group.answer),
                  );
                }
              case final CircadianActivity circadian:
                for (final group in circadian.groups) {
                  expect(
                    group.options.map((o) => o.effect),
                    contains(group.answer),
                  );
                }
              case final ThoughtActivity thought:
                expect(thought.reframes.where((r) => r.isHelpful), isNotEmpty);
              case final NightStagesActivity nights:
                for (final stage in nights.stages) {
                  // Beginnt und endet mit einer wachen Zeit.
                  expect(stage.segments.length.isOdd, isTrue);
                  expect(stage.segments.every((m) => m > 0), isTrue);
                  // Auch im Beispiel nie unter fünf Stunden im Bett.
                  expect(stage.minutesInBed, greaterThanOrEqualTo(300));
                }
              case final DecisionActivity decision:
                for (final step in decision.steps) {
                  expect(
                    step.options.where((o) => o.isRecommended),
                    hasLength(1),
                    reason: step.prompt,
                  );
                }
              case _:
                break;
            }
          }
        });

        test('Auswahl-Ids sind eindeutig', () {
          for (final slide in module.slides) {
            if (slide.activity case final ProfileChoiceActivity choice) {
              final ids = choice.options.map((option) => option.id).toList();
              expect(ids.toSet(), hasLength(ids.length));
            }
          }
        });
      });
    }

    test('alle zwölf Module sind im neuen Format', () {
      expect(_modules, hasLength(12));
      final ids = _modules.map((module) => module.id).toList();
      expect(ids.toSet(), hasLength(12));
    });

    test('Notiz-Ids sind im ganzen Kurs eindeutig', () {
      final ids = [
        for (final module in _modules)
          for (final slide in module.slides)
            if (slide.activity case final NotesActivity notes)
              for (final prompt in notes.prompts) prompt.id,
      ];
      expect(ids, isNotEmpty);
      expect(ids.toSet(), hasLength(ids.length));
    });

    test('Mara, Jonas und Helga begleiten durch den Kurs', () {
      final text = [
        for (final module in _modules)
          for (final slide in module.slides) ...[
            ...slide.paragraphs,
            ?slide.example?.situation,
          ],
      ].join(' ');
      for (final name in ['Mara', 'Jonas', 'Helga']) {
        expect(text, contains(name));
      }
    });

    test('Abschlussquiz: acht Fragen, Lernnachweis ab sechs richtigen', () {
      expect(finalQuizQuestions, hasLength(8));
      expect(finalQuizPassingScore, 6);
      for (final question in finalQuizQuestions) {
        expect(
          question.options.where((o) => o.isCorrect),
          hasLength(1),
          reason: question.prompt,
        );
      }
      final myPath = _modules.firstWhere(
        (module) => module.id == 'm12-my-path',
      );
      final quiz = myPath.slides
          .map((slide) => slide.activity)
          .whereType<FinalQuizActivity>()
          .single;
      expect(quiz.passingScore, lessThanOrEqualTo(quiz.questions.length));
    });

    test('M12 greift die Ziele aus M1 wieder auf', () {
      final myPath = _modules.firstWhere(
        (module) => module.id == 'm12-my-path',
      );
      final review = myPath.slides
          .map((slide) => slide.activity)
          .whereType<GoalsReviewActivity>()
          .single;
      final welcome = _modules.firstWhere(
        (module) => module.id == 'm1-welcome',
      );
      final goals = welcome.slides
          .map((slide) => slide.activity)
          .whereType<ProfileChoiceActivity>()
          .firstWhere((choice) => choice.kind == ProfileKind.goals);
      expect(review.goals.map((g) => g.id), goals.options.map((g) => g.id));
    });

    test('M1 fragt nach dem Vorlesen, mit Zustimmung und Ablehnung', () {
      final welcome = _modules.firstWhere(
        (module) => module.id == 'm1-welcome',
      );
      final effects = [
        for (final slide in welcome.slides)
          if (slide.ask case final ask?)
            for (final choice in ask.choices) choice.effect,
      ];
      expect(
        effects,
        containsAll([OwlEffect.readAloudOn, OwlEffect.readAloudOff]),
      );
    });

    test(
      'M1 fragt Anamnese und Ziele ab und prüft Warnzeichen mit Krisenfrage',
      () {
        final welcome = _modules.firstWhere(
          (module) => module.id == 'm1-welcome',
        );
        final activities = welcome.slides
            .map((slide) => slide.activity)
            .nonNulls;
        final kinds = activities.whereType<ProfileChoiceActivity>().map(
          (a) => a.kind,
        );
        expect(kinds, contains(ProfileKind.goals));
        final intake = activities.whereType<IntakeActivity>().single;
        expect(intake.questions, hasLength(6));
        for (final question in intake.questions) {
          final ids = question.options.map((option) => option.id);
          expect(ids.toSet(), hasLength(ids.length), reason: question.prompt);
        }
        final safety = activities.whereType<SafetyCheckActivity>().single;
        expect(safety.items.where((item) => item.crisis), isNotEmpty);
      },
    );
  });
}
