import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:schlaf_tracker/app_theme.dart';
import 'package:schlaf_tracker/knowledge/activities/caffeine_calc_view.dart';
import 'package:schlaf_tracker/knowledge/activities/categorize_view.dart';
import 'package:schlaf_tracker/knowledge/activities/diary_insight_view.dart';
import 'package:schlaf_tracker/knowledge/activities/final_quiz_view.dart';
import 'package:schlaf_tracker/knowledge/activities/goals_review_view.dart';
import 'package:schlaf_tracker/knowledge/activities/hotspot_view.dart';
import 'package:schlaf_tracker/knowledge/activities/notes_view.dart';
import 'package:schlaf_tracker/knowledge/checkin/diary_insights.dart';
import 'package:schlaf_tracker/knowledge/course/course_controller.dart';
import 'package:schlaf_tracker/knowledge/course/course_progress.dart';
import 'package:schlaf_tracker/knowledge/course_session.dart';
import 'package:schlaf_tracker/knowledge/knowledge_model.dart';
import 'package:schlaf_tracker/knowledge/modules/m1_welcome_module.dart';
import 'package:schlaf_tracker/sleep_entry.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _now = DateTime(2026, 12, 9, 10);

String _date(DateTime day) =>
    '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';

SleepEntry _night(
  int id,
  DateTime day, {
  String outOfBed = '07:00',
  int? restedness,
}) => SleepEntry(
  id: id,
  date: _date(day),
  bedTime: '23:00',
  lightsOutTime: '23:00',
  sleepLatencyMinutes: 20,
  awakeningCount: 1,
  wakeAfterSleepOnsetMinutes: 30,
  finalWakeTime: outOfBed,
  outOfBedTime: outOfBed,
  restedness: restedness,
);

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  bool reduceMotion = false,
}) async {
  tester.view.physicalSize = const Size(500, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: buildSleepTheme(Brightness.light),
      home: MediaQuery(
        data: MediaQueryData(
          size: const Size(500, 1400),
          disableAnimations: reduceMotion,
        ),
        child: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    ),
  );
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 700));
}

const _myths = CategorizeActivity(
  title: 'Mythen',
  instruction: 'Ordne ein.',
  learningGoal: 'Lernziel der Testübung.',
  categories: mythCategories,
  items: [
    CategorizeItem(
      label: 'Acht Stunden für alle',
      category: 0,
      explanation: 'Der Bedarf ist individuell.',
    ),
    CategorizeItem(
      label: 'Kurz wach ist normal',
      category: 1,
      explanation: 'Das passiert allen.',
    ),
  ],
);

const _notes = NotesActivity(
  title: 'Karte',
  instruction: 'Schreib auf.',
  learningGoal: 'Lernziel der Testübung.',
  summaryTitle: 'Deine Karte',
  prompts: [
    NotePrompt(id: 'test-signs', label: 'Warnzeichen', example: 'z. B. Uhr'),
    NotePrompt(id: 'test-steps', label: 'Erste Schritte', example: 'z. B. Aufstehen'),
  ],
);

const _room = HotspotActivity(
  title: 'Zimmer',
  instruction: 'Tippe.',
  learningGoal: 'Lernziel der Testübung.',
  spots: [
    Hotspot(
      label: 'Wecker',
      icon: HotspotIcon.clock,
      x: 0.1,
      y: 0.5,
      explanation: 'Zur Wand drehen.',
    ),
    Hotspot(
      label: 'Handy',
      icon: HotspotIcon.phone,
      x: 0.6,
      y: 0.5,
      explanation: 'Raus aus dem Schlafzimmer.',
    ),
  ],
);

const _quiz = FinalQuizActivity(
  title: 'Quiz',
  instruction: 'Antworte.',
  learningGoal: 'Lernziel der Testübung.',
  passingScore: 2,
  questions: [
    KnowledgeQuestion(
      prompt: 'Frage A?',
      options: [
        QuizOption(text: 'A richtig', feedback: 'Ja A.', isCorrect: true),
        QuizOption(text: 'A falsch', feedback: 'Nein A.'),
      ],
    ),
    KnowledgeQuestion(
      prompt: 'Frage B?',
      options: [
        QuizOption(text: 'B richtig', feedback: 'Ja B.', isCorrect: true),
        QuizOption(text: 'B falsch', feedback: 'Nein B.'),
      ],
    ),
  ],
);

void main() {
  group('Koffein-Rechner', () {
    test('rechnet die Stunden über Mitternacht', () {
      expect(hoursBetween('15:00', '23:00'), 8);
      expect(hoursBetween('22:00', '01:30'), 3.5);
    });

    test('halbiert je Halbwertszeit', () {
      expect(remainingCaffeine(100, 0, 5), 100);
      expect(remainingCaffeine(100, 5, 5), closeTo(50, 0.001));
      expect(remainingCaffeine(100, 10, 5), closeTo(25, 0.001));
    });

    testWidgets('zeigt eine Spanne und nutzt die Bettzeit des Schlaffensters', (
      tester,
    ) async {
      var completed = 0;
      final session = MemoryCourseSession(
        clock: () => _now,
        sleepWindow: const SleepWindowState(
          status: SleepWindowStatus.active,
          targetMinutes: 360,
          wakeTime: '06:00',
        ),
      );
      await _pump(
        tester,
        CaffeineCalcActivityView(
          activity: const CaffeineCalcActivity(
            title: 'Koffein',
            instruction: 'Rechne.',
            learningGoal: 'Lernziel der Testübung.',
            halfLifeShortHours: 3,
            halfLifeLongHours: 6,
            drinks: [CaffeineDrink(label: 'Kaffee', milligrams: 80)],
          ),
          session: session,
          onCompleted: () => completed++,
        ),
      );

      // 15:00 bis 00:00 sind 9 Stunden: 80 mg × 0,5^3 = 10, × 0,5^1,5 ≈ 28.
      expect(find.textContaining('um 00:00 Uhr'), findsOneWidget);
      expect(find.textContaining('etwa 10 bis 28 mg'), findsOneWidget);
      expect(completed, 0);

      await _tap(tester, find.textContaining('Kaffee ·'));
      // Dasselbe Getränk erneut zu wählen zählt als Ausprobieren.
      expect(completed, 1);
    });
  });

  group('Zuordnen', () {
    for (final reduceMotion in [false, true]) {
      testWidgets(
        'zeigt Einordnung und Erklärung (Bewegung reduzieren: $reduceMotion)',
        (tester) async {
          var completed = 0;
          await _pump(
            tester,
            CategorizeActivityView(activity: _myths, onCompleted: () => completed++),
            reduceMotion: reduceMotion,
          );

          await _tap(tester, find.text('Stimmt so').first);
          expect(
            find.text('Die Forschung sieht das so: Das ist ein Mythos.'),
            findsOneWidget,
          );
          expect(find.text('Der Bedarf ist individuell.'), findsOneWidget);
          expect(completed, 0);

          await _tap(tester, find.text('Stimmt so').last);
          expect(find.text('So sieht es die Forschung auch.'), findsOneWidget);
          expect(completed, 1);
        },
      );
    }
  });

  group('Notizen', () {
    testWidgets('speichert lokal und zeigt die Karte', (tester) async {
      var completed = 0;
      final session = MemoryCourseSession(clock: () => _now);
      await _pump(
        tester,
        NotesActivityView(
          activity: _notes,
          session: session,
          onCompleted: () => completed++,
        ),
      );

      await tester.enterText(find.byType(TextField).first, 'Ich schaue auf die Uhr');
      await _tap(tester, find.text('Speichern'));

      expect(session.note('test-signs'), 'Ich schaue auf die Uhr');
      expect(session.note('test-steps'), isEmpty);
      expect(find.text('Deine Karte'), findsOneWidget);
      expect(find.text('Gespeichert'), findsOneWidget);
      expect(completed, 1);
    });

    testWidgets('Ausfüllen ist freiwillig', (tester) async {
      var completed = 0;
      final session = MemoryCourseSession(clock: () => _now);
      await _pump(
        tester,
        NotesActivityView(
          activity: _notes,
          session: session,
          onCompleted: () => completed++,
        ),
        reduceMotion: true,
      );

      await _tap(tester, find.text('Später ausfüllen'));

      expect(completed, 1);
      expect(session.note('test-signs'), isEmpty);
    });

    testWidgets('zeigt gespeicherte Notizen wieder an', (tester) async {
      final session = MemoryCourseSession(clock: () => _now);
      await session.saveNotes({'test-steps': 'Aufstehzeit halten'});
      await _pump(
        tester,
        NotesActivityView(activity: _notes, session: session, onCompleted: () {}),
      );

      expect(find.text('Aufstehzeit halten'), findsWidgets);
    });
  });

  group('Schlafzimmer', () {
    for (final reduceMotion in [false, true]) {
      testWidgets('erklärt jede Stelle (Bewegung reduzieren: $reduceMotion)', (
        tester,
      ) async {
        var completed = 0;
        await _pump(
          tester,
          HotspotActivityView(activity: _room, onCompleted: () => completed++),
          reduceMotion: reduceMotion,
        );

        await _tap(tester, find.bySemanticsLabel('Wecker'));
        expect(find.text('Zur Wand drehen.'), findsOneWidget);
        expect(find.text('Angesehen: 1 von 2'), findsOneWidget);
        expect(completed, 0);

        await _tap(tester, find.bySemanticsLabel('Handy'));
        expect(find.text('Raus aus dem Schlafzimmer.'), findsOneWidget);
        expect(completed, 1);
      });
    }
  });

  group('Abschlussquiz', () {
    testWidgets('ab der Grenze gibt es den Lernnachweis', (tester) async {
      var completed = 0;
      final session = MemoryCourseSession(clock: () => _now);
      await _pump(
        tester,
        FinalQuizActivityView(
          activity: _quiz,
          session: session,
          onCompleted: () => completed++,
        ),
      );

      final evaluate = find.widgetWithText(FilledButton, 'Auswerten');
      expect(tester.widget<FilledButton>(evaluate).onPressed, isNull);

      await _tap(tester, find.text('A richtig'));
      expect(find.text('Genau. Ja A.'), findsOneWidget);
      await _tap(tester, find.text('B richtig'));
      await _tap(tester, evaluate);

      expect(find.textContaining('2 von 2 richtig'), findsOneWidget);
      expect(find.byType(LearningCertificateCard), findsOneWidget);
      expect(session.certificateDate, _now);
      expect(session.latestQuizScore, 2);
      expect(completed, 1);
    });

    testWidgets('unter der Grenze kein Nachweis, aber erledigt und wiederholbar', (
      tester,
    ) async {
      var completed = 0;
      final session = MemoryCourseSession(clock: () => _now);
      await _pump(
        tester,
        FinalQuizActivityView(
          activity: _quiz,
          session: session,
          onCompleted: () => completed++,
        ),
        reduceMotion: true,
      );

      await _tap(tester, find.text('A richtig'));
      await _tap(tester, find.text('B falsch'));
      await _tap(tester, find.text('Auswerten'));

      expect(find.textContaining('1 von 2 richtig'), findsOneWidget);
      expect(find.byType(LearningCertificateCard), findsNothing);
      expect(session.certificateDate, isNull);
      expect(completed, 1);

      await _tap(tester, find.text('Noch einmal versuchen'));
      expect(find.text('Auswerten'), findsOneWidget);
    });
  });

  group('Rückblick auf die Ziele', () {
    const review = GoalsReviewActivity(
      title: 'Ziele',
      instruction: 'Schau zurück.',
      learningGoal: 'Lernziel der Testübung.',
      goals: welcomeGoalOptions,
      answers: [
        GoalAnswer(label: 'Schon besser', reply: 'Schön.'),
        GoalAnswer(label: 'Noch nicht', reply: 'Bleib dran.'),
      ],
    );

    testWidgets('zeigt nur die eigenen Ziele aus M1', (tester) async {
      var completed = 0;
      final session = MemoryCourseSession(clock: () => _now);
      await session.saveProfileSelection(ProfileKind.goals, ['feel-rested']);
      await _pump(
        tester,
        GoalsReviewActivityView(
          activity: review,
          session: session,
          onCompleted: () => completed++,
        ),
      );

      expect(find.text('Erholter in den Tag starten'), findsOneWidget);
      expect(find.text('Leichter einschlafen'), findsNothing);

      await _tap(tester, find.text('Schon besser'));
      expect(find.text('Schön.'), findsOneWidget);
      expect(completed, 1);
    });

    testWidgets('ohne gewählte Ziele stehen alle zur Auswahl', (tester) async {
      final session = MemoryCourseSession(clock: () => _now);
      await _pump(
        tester,
        GoalsReviewActivityView(activity: review, session: session, onCompleted: () {}),
      );

      expect(find.text('Leichter einschlafen'), findsOneWidget);
      expect(find.textContaining('keine Ziele gewählt'), findsOneWidget);
    });
  });

  group('Eigene Daten', () {
    test('Erholung nach kürzeren und längeren Nächten', () {
      final entries = [
        for (var i = 0; i < 3; i++)
          _night(i, DateTime(2026, 12, 1 + i), outOfBed: '05:00', restedness: 2),
        for (var i = 3; i < 6; i++)
          _night(i, DateTime(2026, 12, 1 + i), outOfBed: '07:30', restedness: 4),
      ];

      final rest = compareRestAfterShortNights(entries)!;

      expect(rest.shortNights, 3);
      expect(rest.longNights, 3);
      expect(rest.shortRest, 2);
      expect(rest.longRest, 4);
      expect(rest.shortSleepMinutes, lessThan(rest.longSleepMinutes));
    });

    test('ohne genügend Angaben zur Erholung kein Vergleich', () {
      final entries = [
        for (var i = 0; i < 8; i++)
          _night(i, DateTime(2026, 12, 1 + i), restedness: i < 5 ? 3 : null),
      ];
      expect(compareRestAfterShortNights(entries), isNull);
    });

    test('Verlauf in Wochen ab der ersten Nacht; dünne Wochen fehlen', () {
      final entries = [
        for (var i = 0; i < 7; i++) _night(i, DateTime(2026, 11, 1 + i)),
        // Zweite Woche nur mit zwei Nächten.
        _night(20, DateTime(2026, 11, 8)),
        _night(21, DateTime(2026, 11, 9)),
        for (var i = 0; i < 4; i++) _night(30 + i, DateTime(2026, 11, 15 + i)),
      ];

      final weeks = weeklyTimeline(entries);

      expect(weeks.map((week) => week.from), ['2026-11-01', '2026-11-15']);
      expect(weeks.first.nights, 7);
      expect(weeks.last.nights, 4);
    });

    testWidgets('Erholung ohne Daten zeigt das Beispiel', (tester) async {
      await _pump(
        tester,
        DiaryInsightActivityView(
          activity: const DiaryInsightActivity(
            kind: DiaryInsightKind.restAfterShortNights,
            title: 'Erholung',
            instruction: 'Vergleiche.',
            learningGoal: 'Lernziel der Testübung.',
            fallback: 'Noch zu wenige Angaben.',
          ),
          session: MemoryCourseSession(clock: () => _now),
          onCompleted: () {},
        ),
      );
      await tester.pump();

      expect(find.text('Noch zu wenige Angaben.'), findsOneWidget);
    });

    testWidgets('vorher und jetzt mit der Ausgangswoche', (tester) async {
      final entries = [
        // Ausgangswoche: 8 Std im Bett.
        for (var i = 0; i < 7; i++) _night(i, DateTime(2026, 11, 1 + i), outOfBed: '07:00'),
        // Letzte Woche: kürzer im Bett.
        for (var i = 0; i < 5; i++) _night(10 + i, DateTime(2026, 12, 3 + i), outOfBed: '05:30'),
      ];
      await _pump(
        tester,
        DiaryInsightActivityView(
          activity: const DiaryInsightActivity(
            kind: DiaryInsightKind.beforeAfter,
            title: 'Vorher und jetzt',
            instruction: 'Vergleiche.',
            learningGoal: 'Lernziel der Testübung.',
            fallback: 'Noch zu wenige Nächte.',
          ),
          session: MemoryCourseSession(
            clock: () => _now,
            entries: entries,
            sleepWindow: const SleepWindowState(
              status: SleepWindowStatus.active,
              baselineFrom: '2026-11-01',
              baselineTo: '2026-11-07',
            ),
          ),
          onCompleted: () {},
        ),
      );
      await tester.pump();

      expect(find.text('Noch zu wenige Nächte.'), findsNothing);
      expect(find.bySemanticsLabel(RegExp('^Schlafeffizienz: vorher')), findsOneWidget);
    });
  });

  group('Kursfortschritt', () {
    test('Notizen, eigene Faktoren und Quiz überstehen das Speichern', () {
      final progress = const CourseProgress()
          .withNotes({'a': ' Text ', 'b': ''})
          .withProfile(ProfileKind.ownFactors, ['napping'])
          .withQuizResult(score: 7, passed: true, at: _now);

      final restored = CourseProgress.fromJson(progress.toJson());

      expect(restored.notes, {'a': 'Text'});
      expect(restored.profile(ProfileKind.ownFactors), ['napping']);
      expect(restored.certificateDate, _now);
      expect(restored.latestQuizScore, 7);
    });

    test('leerer Text löscht eine Notiz', () {
      final progress = const CourseProgress()
          .withNotes({'a': 'Text'})
          .withNotes({'a': '  '});
      expect(progress.notes, isEmpty);
    });

    test('ein späterer schwächerer Versuch nimmt den Lernnachweis nicht weg', () {
      final later = _now.add(const Duration(days: 3));
      final progress = const CourseProgress()
          .withQuizResult(score: 7, passed: true, at: _now)
          .withQuizResult(score: 4, passed: false, at: later);

      expect(progress.certificateDate, _now);
      expect(progress.latestQuizScore, 4);
    });

    testWidgets('der Kurs speichert Notizen und Quiz dauerhaft', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final controller = CourseController(clock: () => _now);
      await tester.runAsync(() async {
        await controller.load();
        await controller.saveNotes({'m11-first-steps': 'Aufstehzeit halten'});
        await controller.saveQuizResult(score: 6, passed: true);
      });

      final reloaded = CourseController(clock: () => _now);
      await tester.runAsync(reloaded.load);

      expect(reloaded.note('m11-first-steps'), 'Aufstehzeit halten');
      expect(reloaded.certificateDate, _now);
      expect(reloaded.latestQuizScore, 6);
    });
  });
}
