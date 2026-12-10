import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:schlaf_tracker/app_theme.dart';
import 'package:schlaf_tracker/knowledge/activities/sleep_window_setup_view.dart';
import 'package:schlaf_tracker/knowledge/checkin/check_in_content.dart';
import 'package:schlaf_tracker/knowledge/checkin/check_in_model.dart';
import 'package:schlaf_tracker/knowledge/checkin/check_in_page.dart';
import 'package:schlaf_tracker/knowledge/course/course_controller.dart';
import 'package:schlaf_tracker/knowledge/course/course_evaluation.dart';
import 'package:schlaf_tracker/knowledge/course/course_progress.dart';
import 'package:schlaf_tracker/knowledge/course/course_store.dart';
import 'package:schlaf_tracker/knowledge/course_session.dart';
import 'package:schlaf_tracker/knowledge/knowledge_model.dart';
import 'package:schlaf_tracker/knowledge/modules/m5_sleep_window_module.dart';
import 'package:schlaf_tracker/knowledge/owl_voice.dart';
import 'package:schlaf_tracker/main.dart';
import 'package:schlaf_tracker/knowledge/safety_texts.dart';
import 'package:schlaf_tracker/sleep_entry.dart';
import 'package:schlaf_tracker/sleep_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _now = DateTime(2026, 12, 20, 9, 30);

class _FakeVoice extends OwlVoice {
  @override
  Future<void> speak(String text, {List<String>? parts}) async {}

  @override
  Future<void> stop() async {}
}

String _date(int month, int day) =>
    '2026-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';

/// 23:00 bis 07:00 im Bett, 30 Minuten Einschlafen.
SleepEntry _night(String date, {int waso = 82}) => SleepEntry(
  id: date.hashCode,
  date: date,
  bedTime: '23:00',
  lightsOutTime: '23:00',
  sleepLatencyMinutes: 30,
  awakeningCount: waso > 0 ? 1 : 0,
  wakeAfterSleepOnsetMinutes: waso,
  finalWakeTime: '07:00',
  outOfBedTime: '07:00',
);

/// Sieben Nächte mit 6 Std 8 Min Schlaf: Vorschlag 6 Std 15 Min.
final _baselineNights = [for (var day = 13; day <= 19; day++) _night(_date(12, day))];

const _activeWindow = SleepWindowState(
  status: SleepWindowStatus.active,
  startNight: '2026-12-06',
  targetMinutes: 360,
  wakeTime: '06:30',
  baselineFrom: '2026-11-28',
  baselineTo: '2026-12-04',
);

final SleepWindowSetupActivity _setup = () {
  for (final slide in sleepWindowModule.slides) {
    if (slide.activity case final SleepWindowSetupActivity activity) return activity;
  }
  throw StateError('kein Assistent');
}();

Widget _app(Widget home) => MaterialApp(
  theme: buildSleepTheme(Brightness.light),
  locale: const Locale('de'),
  supportedLocales: const [Locale('de')],
  localizationsDelegates: GlobalMaterialLocalizations.delegates,
  home: home,
);

Future<void> _setSurface(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(500, 1400));
  addTearDown(() => tester.binding.setSurfaceSize(null));
}

// Elli atmet dauerhaft, daher kein pumpAndSettle.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
}

Future<void> _tapFinder(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await _settle(tester);
}

Future<void> _tapText(WidgetTester tester, String text) =>
    _tapFinder(tester, find.text(text));

Future<void> _pumpSetup(
  WidgetTester tester,
  MemoryCourseSession session,
  VoidCallback onCompleted,
) async {
  await _setSurface(tester);
  await tester.pumpWidget(
    _app(
      Scaffold(
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SleepWindowSetupView(
              activity: _setup,
              session: session,
              onCompleted: onCompleted,
            ),
          ],
        ),
      ),
    ),
  );
  await _settle(tester);
}

Future<void> _answerSafety(WidgetTester tester, {int? yesAt}) async {
  for (var i = 0; i < sleepWindowSafetyItems.length; i++) {
    final label = i == yesAt ? 'Ja' : 'Nein';
    // Pro Frage gibt es ein „Ja“ und ein „Nein“, in Reihenfolge der Fragen.
    await _tapFinder(tester, find.text(label).at(i));
  }
}

Future<CourseController> _controller(
  WidgetTester tester, {
  required CourseProgress progress,
  required List<SleepEntry> nights,
}) async {
  final controller = CourseController(clock: () => _now);
  addTearDown(controller.dispose);
  await tester.runAsync(() async {
    await CourseStore().save(progress);
    await SleepStore().saveEntries(nights);
    await controller.load();
  });
  return controller;
}

Future<void> _openCheckIn(
  WidgetTester tester,
  CourseController controller,
  CheckInDefinition definition, {
  String? stepId,
  bool userStarted = false,
}) async {
  await _setSurface(tester);
  await tester.pumpWidget(
    _app(
      Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => CheckInPage(
                    controller: controller,
                    definition: definition,
                    stepId: stepId,
                    userStarted: userStarted,
                    voice: _FakeVoice(),
                  ),
                ),
              ),
              child: const Text('Öffnen'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Öffnen'));
  await _settle(tester);
}

/// Blättert mit „Weiter“, bis [text] zu sehen ist.
Future<void> _nextUntil(WidgetTester tester, Finder target) async {
  for (var guard = 0; guard < 8; guard++) {
    if (target.evaluate().isNotEmpty) return;
    await _tapText(tester, 'Weiter');
  }
  expect(target, findsWidgets);
}

Future<void> _finish(WidgetTester tester) async {
  await tester.runAsync(() async {
    await tester.tap(find.text('Check-in abschließen'));
    await Future<void>.delayed(const Duration(milliseconds: 50));
  });
  await _settle(tester);
}

final _weekProgress = const CourseProgress()
    .withCompletion('m1-welcome', DateTime(2026, 11, 20))
    .withCompletion('m2-diary', DateTime(2026, 11, 20))
    .withCompletion('checkin-first-look', DateTime(2026, 11, 24))
    .withCompletion('m3-how-sleep-works', DateTime(2026, 11, 24))
    .withCompletion('m4-why-it-persists', DateTime(2026, 11, 28))
    .withCompletion('m5-sleep-window', DateTime(2026, 12, 6, 20))
    .withSleepWindow(_activeWindow);

/// Ausgangswoche mit 77 %, letzte Woche mit 94 % Effizienz.
final _weekNights = [
  for (var day = 28; day <= 30; day++) _night(_date(11, day)),
  for (var day = 1; day <= 4; day++) _night(_date(12, day)),
  for (var day = 13; day <= 19; day++) _night(_date(12, day), waso: 0),
];

void main() {
  setUpAll(() => initializeDateFormatting('de_DE'));
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('Schlaffenster einrichten', () {
    testWidgets('Sicherheitsfragen, Aufstehzeit, Ziel bestätigen', (tester) async {
      final session = MemoryCourseSession(
        entries: _baselineNights,
        clock: () => _now,
        sleepWindow: const SleepWindowState(
          status: SleepWindowStatus.pendingLegacy,
          legacyTargetMinutes: 330,
        ),
      );
      var completed = false;
      await _pumpSetup(tester, session, () => completed = true);

      expect(find.text('Schritt 1 von 3: Kurz zur Sicherheit'), findsOneWidget);
      await _answerSafety(tester);
      expect(find.text('Nichts spricht dagegen'), findsOneWidget);

      await _tapText(tester, 'Weiter zur Aufstehzeit');
      expect(find.textContaining('im Schnitt um 07:00 Uhr aufgestanden'), findsOneWidget);
      await _tapText(tester, 'Weiter zum Bettzeit-Ziel');

      expect(find.textContaining('Bettzeit-Ziel von 6 Std 15 Min'), findsOneWidget);
      expect(find.text('6 Std 15 Min'), findsOneWidget);
      expect(find.textContaining('frühestens ins Bett um 00:45 Uhr'), findsOneWidget);
      // Kürzer als der Vorschlag geht nicht; das alte, kürzere Ziel auch nicht.
      final shorter = find.widgetWithIcon(IconButton, Icons.remove);
      expect(tester.widget<IconButton>(shorter).onPressed, isNull);
      expect(find.textContaining('früheres Ziel von 5 Std 30 Min liegt unter'), findsOneWidget);

      await _tapFinder(tester, find.widgetWithIcon(IconButton, Icons.add));
      expect(find.text('6 Std 30 Min'), findsOneWidget);
      expect(find.textContaining('frühestens ins Bett um 00:30 Uhr'), findsOneWidget);
      expect(completed, isFalse);
      expect(session.sleepWindow.status, SleepWindowStatus.pendingLegacy);

      await _tapText(tester, 'Schlaffenster ab heute Abend starten');
      expect(completed, isTrue);
      final window = session.sleepWindow;
      expect(window.status, SleepWindowStatus.active);
      expect(window.targetMinutes, 390);
      expect(window.wakeTime, '07:00');
      expect(window.startNight, '2026-12-20');
      expect(window.baselineFrom, '2026-12-13');
      expect(find.text('Dein Schlaffenster steht'), findsOneWidget);
    });

    testWidgets('bei einem Warnzeichen: ärztlicher Rat und Weg ohne Fenster', (
      tester,
    ) async {
      final session = MemoryCourseSession(entries: _baselineNights, clock: () => _now);
      var completed = false;
      await _pumpSetup(tester, session, () => completed = true);

      // Tagesschläfrigkeit ist die letzte Frage.
      await _answerSafety(tester, yesAt: sleepWindowSafetyItems.length - 1);
      expect(
        find.text('Bitte sprich vorher mit deiner Ärztin oder deinem Arzt'),
        findsOneWidget,
      );
      expect(find.text(sleepWindowSafetyItems.last.reason), findsOneWidget);
      // Auch der Weg ohne Schlaffenster braucht Vorsicht.
      expect(find.textContaining(getUpRuleCaution), findsOneWidget);
      expect(find.text('Weiter zur Aufstehzeit'), findsNothing);

      await _tapText(tester, 'Ohne Schlaffenster weitermachen');
      expect(find.text('Deine feste Aufstehzeit'), findsOneWidget);
      await _tapText(tester, 'Mit dieser Aufstehzeit weitermachen');

      expect(completed, isTrue);
      expect(session.sleepWindow.status, SleepWindowStatus.declined);
      expect(session.sleepWindow.wakeTime, '07:00');
      expect(session.sleepWindow.activeTarget, isNull);
      expect(find.text('Weiter ohne Schlaffenster'), findsOneWidget);
    });

    testWidgets('ohne Ausgangswoche nur der Weg ohne Fenster', (tester) async {
      final session = MemoryCourseSession(
        entries: _baselineNights.take(5).toList(),
        clock: () => _now,
      );
      await _pumpSetup(tester, session, () {});
      await _answerSafety(tester);
      expect(find.textContaining('Für den Vorschlag brauche ich eine Ausgangswoche'), findsOneWidget);
      expect(find.text('Weiter zur Aufstehzeit'), findsNothing);
      await _tapText(tester, 'Bis dahin ohne Schlaffenster weitermachen');
      await _tapText(tester, 'Mit dieser Aufstehzeit weitermachen');
      expect(session.sleepWindow.status, SleepWindowStatus.declined);
    });

    testWidgets('ein laufendes Fenster wird nur angezeigt', (tester) async {
      final session = MemoryCourseSession(
        entries: _baselineNights,
        clock: () => _now,
        sleepWindow: _activeWindow,
      );
      var completed = false;
      await _pumpSetup(tester, session, () => completed = true);
      expect(completed, isTrue);
      expect(find.text('Dein Schlaffenster steht'), findsOneWidget);
      expect(find.textContaining('frühestens ins Bett um 00:30 Uhr'), findsOneWidget);
      expect(find.text('Nein'), findsNothing);
    });
  });

  group('Wochen-Check-in', () {
    testWidgets('schlägt bei hoher Effizienz 15 Minuten mehr vor; der User entscheidet', (
      tester,
    ) async {
      final controller = await _controller(
        tester,
        progress: _weekProgress,
        nights: _weekNights,
      );
      expect(
        controller.evaluation!.steps
            .firstWhere((status) => status.step.id == 'checkin-week-1')
            .state,
        CourseStepState.available,
      );
      await _openCheckIn(
        tester,
        controller,
        weeklyCheckIn,
        stepId: 'checkin-week-1',
      );

      // Vergleich mit der gespeicherten Ausgangswoche.
      await _nextUntil(tester, find.textContaining('mit deinem Start verglichen'));
      expect(find.textContaining('von 77 % auf 94 %'), findsWidgets);

      await _nextUntil(tester, find.text('Hast du deine Aufstehzeit meistens eingehalten?'));
      await _tapText(tester, 'Nein');

      await _nextUntil(tester, find.text('Du entscheidest:'));
      expect(find.textContaining('lag diese Woche bei 94 %'), findsOneWidget);
      expect(find.text('Ziel so lassen: 6 Std'), findsOneWidget);
      expect(find.text('Vorschlag übernehmen: 6 Std 15 Min'), findsOneWidget);
      expect(find.text('15 Minuten weniger: 5 Std 45 Min'), findsOneWidget);
      // Ohne Auswahl bleibt alles, wie es ist.
      expect(find.textContaining('frühestens ins Bett um 00:30 Uhr'), findsOneWidget);
      await _tapText(tester, 'Vorschlag übernehmen: 6 Std 15 Min');
      expect(find.textContaining('frühestens ins Bett um 00:15 Uhr'), findsOneWidget);
      expect(controller.sleepWindow.targetMinutes, 360);

      await _nextUntil(tester, find.text('Check-in abschließen'));
      await _finish(tester);

      expect(controller.sleepWindow.targetMinutes, 375);
      expect(controller.progress.isCompleted('checkin-week-1'), isTrue);
      final record = controller.progress.checkIns.single;
      expect(record.adjustment, 'extend');
      expect(record.targetBefore, 360);
      expect(record.targetAfter, 375);
      expect(
        describeCheckIn(record).map((line) => line.value),
        contains('von 6 Std auf 6 Std 15 Min verlängert'),
      );
    });

    testWidgets('ohne Auswahl bleibt das Ziel; bei Tagesmüdigkeit nie kürzer', (
      tester,
    ) async {
      final controller = await _controller(
        tester,
        progress: _weekProgress,
        nights: _weekNights,
      );
      await _openCheckIn(tester, controller, weeklyCheckIn, stepId: 'checkin-week-1');

      await _nextUntil(
        tester,
        find.text(
          'Bist du tagsüber ungewollt eingenickt, etwa beim Fernsehen oder am Steuer?',
        ),
      );
      await _tapFinder(tester, find.text('Ja').last);

      await _nextUntil(tester, find.text('Du entscheidest:'));
      expect(find.textContaining('Das hat Vorrang'), findsOneWidget);
      expect(find.text('Vorschlag übernehmen: 6 Std 30 Min'), findsOneWidget);
      expect(find.textContaining('Minuten weniger'), findsNothing);

      await _nextUntil(tester, find.text('Check-in abschließen'));
      expect(find.text('Müdigkeit am Tag abklären'), findsNothing);
      await _finish(tester);

      expect(controller.sleepWindow.targetMinutes, 360);
      final record = controller.progress.checkIns.single;
      expect(record.adjustment, 'extendForSafety');
      expect(record.targetAfter, 360);
      expect(record.warnings, contains('daytimeSleepiness'));
    });
  });

  testWidgets('Fortsetzen nach einer Pause bestätigt das Fenster neu', (tester) async {
    final controller = await _controller(
      tester,
      progress: _weekProgress.withSleepWindow(
        _activeWindow.copyWith(
          status: SleepWindowStatus.paused,
          pausedAt: DateTime(2026, 12, 12),
        ),
      ),
      nights: _weekNights,
    );
    expect(controller.sleepWindow.activeTarget, isNull);
    await _openCheckIn(tester, controller, resumeCheckIn, userStarted: true);

    await _nextUntil(tester, find.text('Du entscheidest:'));
    expect(find.text('So fortsetzen: 6 Std'), findsOneWidget);
    expect(find.text('30 Minuten mehr: 6 Std 30 Min'), findsOneWidget);
    expect(find.textContaining('weniger'), findsNothing);
    await _tapText(tester, '15 Minuten mehr: 6 Std 15 Min');

    await _nextUntil(tester, find.text('Check-in abschließen'));
    await _finish(tester);

    final window = controller.sleepWindow;
    expect(window.status, SleepWindowStatus.active);
    expect(window.targetMinutes, 375);
    expect(window.resumedNight, '2026-12-20');
    expect(window.pausedAt, isNull);
    expect(controller.progress.checkIns.single.userStarted, isTrue);
  });

  testWidgets('das Schlaftagebuch zeigt das Ziel aus dem Kurs und kann pausieren', (
    tester,
  ) async {
    final controller = await _controller(
      tester,
      progress: _weekProgress,
      nights: _weekNights,
    );
    await _setSurface(tester);
    await tester.pumpWidget(_app(SleepTrackerPage(course: controller)));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await _settle(tester);

    expect(find.text('6 Std'), findsOneWidget);
    expect(
      find.text('Aufstehen um 06:30 Uhr · frühestens ins Bett um 00:30 Uhr'),
      findsOneWidget,
    );
    await _tapText(tester, 'Schlaffenster pausieren');
    expect(find.text('Schlaffenster pausieren?'), findsOneWidget);
    await tester.runAsync(() async {
      await tester.tap(find.text('Pausieren'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await _settle(tester);

    expect(controller.sleepWindow.status, SleepWindowStatus.paused);
    expect(find.text('pausiert'), findsOneWidget);
    expect(find.text('Schlaffenster fortsetzen'), findsOneWidget);
  });
}
