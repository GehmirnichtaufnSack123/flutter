import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:schlaf_tracker/app_theme.dart';
import 'package:schlaf_tracker/knowledge/checkin/check_in_content.dart';
import 'package:schlaf_tracker/knowledge/checkin/check_in_model.dart';
import 'package:schlaf_tracker/knowledge/checkin/check_in_page.dart';
import 'package:schlaf_tracker/knowledge/checkin/metric_chart.dart';
import 'package:schlaf_tracker/knowledge/course/check_in_record.dart';
import 'package:schlaf_tracker/knowledge/course/course_controller.dart';
import 'package:schlaf_tracker/knowledge/course/course_page.dart';
import 'package:schlaf_tracker/knowledge/course/course_progress.dart';
import 'package:schlaf_tracker/knowledge/course/course_store.dart';
import 'package:schlaf_tracker/knowledge/knowledge_model.dart';
import 'package:schlaf_tracker/knowledge/owl_voice.dart';
import 'package:schlaf_tracker/knowledge/safety_texts.dart';
import 'package:schlaf_tracker/sleep_entry.dart';
import 'package:schlaf_tracker/sleep_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _now = DateTime(2026, 12, 20, 9, 30);

class _FakeVoice extends OwlVoice {
  final List<String> spoken = [];

  @override
  Future<void> speak(String text, {List<String>? parts}) async =>
      spoken.add(text);

  @override
  Future<void> stop() async {}
}

SleepEntry _night(int id, String date, {int latency = 40}) => SleepEntry(
  id: id,
  date: date,
  bedTime: '23:00',
  lightsOutTime: '23:00',
  sleepLatencyMinutes: latency,
  awakeningCount: 1,
  wakeAfterSleepOnsetMinutes: 10,
  finalWakeTime: '07:00',
  outOfBedTime: '07:00',
);

final _diaryDone = const CourseProgress()
    .withCompletion('m1-welcome', DateTime(2026, 12, 14, 8))
    .withCompletion('m2-diary', DateTime(2026, 12, 14, 8, 30));

Future<CourseController> _loadController(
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

Widget _app(Widget home, {double textScale = 1}) => MaterialApp(
  theme: buildSleepTheme(Brightness.light),
  locale: const Locale('de'),
  supportedLocales: const [Locale('de')],
  localizationsDelegates: GlobalMaterialLocalizations.delegates,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(
      textScaler: TextScaler.linear(textScale),
    ),
    child: child!,
  ),
  home: home,
);

/// Öffnet den Check-in wie aus dem Kurs heraus, damit das Schließen
/// zurückführt.
Future<void> _openCheckIn(
  WidgetTester tester,
  CourseController controller, {
  required CheckInDefinition definition,
  bool userStarted = false,
  String? stepId,
  Size size = const Size(500, 1400),
  double textScale = 1,
}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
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
                    userStarted: userStarted,
                    stepId: stepId,
                    voice: _FakeVoice(),
                  ),
                ),
              ),
              child: const Text('Öffnen'),
            ),
          ),
        ),
      ),
      textScale: textScale,
    ),
  );
  await tester.tap(find.text('Öffnen'));
  await _settle(tester);
}

// Elli atmet dauerhaft, daher kein pumpAndSettle.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
}

Future<void> _tapText(WidgetTester tester, String text) async {
  final finder = find.text(text);
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await _settle(tester);
}

Future<void> _next(WidgetTester tester) => _tapText(tester, 'Weiter');

Future<void> _finish(WidgetTester tester) async {
  await tester.runAsync(() async {
    await tester.tap(find.text('Check-in abschließen'));
    await Future<void>.delayed(const Duration(milliseconds: 50));
  });
  await _settle(tester);
}

void main() {
  setUpAll(() => initializeDateFormatting('de_DE'));
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('große Schrift auf kleinem Bildschirm: Erster Blick ohne Überlauf', (
    tester,
  ) async {
    final controller = await _loadController(
      tester,
      progress: _diaryDone,
      nights: [
        for (var day = 15; day <= 19; day++) _night(day, '2026-12-${'$day'.padLeft(2, '0')}'),
      ],
    );
    await _openCheckIn(
      tester,
      controller,
      definition: firstLookCheckIn,
      stepId: 'checkin-first-look',
      size: const Size(360, 780),
      textScale: 2,
    );

    await _tapText(tester, 'Durchwachsen');
    await _next(tester);
    expect(find.byType(MetricChart), findsNWidgets(3));
    await _next(tester);
    await _tapText(tester, 'Ich vergesse es manchmal');
    await _tapText(tester, 'Oft');
    await _tapText(tester, 'Grübeln');
    await _tapText(tester, 'Nein');
    await _next(tester);
    await _next(tester);
    expect(find.textContaining('Als Nächstes'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Erster Blick: Befinden, Kennzahlen, Fragen, Tipps, Ausblick', (
    tester,
  ) async {
    final controller = await _loadController(
      tester,
      progress: _diaryDone,
      nights: [
        for (var day = 15; day <= 19; day++) _night(day, '2026-12-${'$day'.padLeft(2, '0')}'),
      ],
    );
    await _openCheckIn(
      tester,
      controller,
      definition: firstLookCheckIn,
      stepId: 'checkin-first-look',
    );

    // 1. Befinden
    expect(find.text('Erster Blick'), findsOneWidget);
    expect(find.text('Wie geht es dir gerade?'), findsOneWidget);
    await _tapText(tester, 'Durchwachsen');
    expect(find.textContaining('Das kennen viele'), findsOneWidget);

    // 2. Kennzahlen: noch ohne Vergleich, mit Diagramm und Liste.
    await _next(tester);
    expect(find.textContaining('Das sind deine ersten Nächte'), findsOneWidget);
    expect(find.byType(MetricChart), findsNWidgets(3));
    expect(find.textContaining('Schlafeffizienz im Schnitt'), findsWidgets);
    await tester.tap(find.text('Werte als Liste').first);
    await _settle(tester);
    expect(find.textContaining('Nacht vom'), findsWidgets);

    // 3. Fragen zur Umsetzung; M2 ist abgeschlossen, also auch die Uhr.
    await _next(tester);
    expect(find.text('Hast du nachts auf die Uhr geschaut?'), findsOneWidget);
    await _tapText(tester, 'Ich vergesse es manchmal');
    await _tapText(tester, 'Oft');
    await _tapText(tester, 'Grübeln');
    await _tapText(tester, 'Nein');

    // 4. Tipps: Einschlafdauer aus den Daten, dazu passende Antworten.
    await _next(tester);
    expect(find.text('Eine Pufferzeit vor dem Bett'), findsOneWidget);
    expect(find.textContaining('Warum dieser Tipp?'), findsNWidgets(3));
    expect(find.textContaining('Quelle:'), findsNWidgets(3));

    // Keine Warnzeichen: direkt der Ausblick.
    await _next(tester);
    expect(find.textContaining('Als Nächstes'), findsOneWidget);
    expect(find.text('Eine Sache ist mir wichtig'), findsNothing);
    await _finish(tester);

    expect(find.text('Öffnen'), findsOneWidget);
    final record = controller.progress.checkIns.single;
    expect(record.definitionId, 'first-look');
    expect(record.userStarted, isFalse);
    expect(record.answers, {
      'mood': ['mixed'],
      'diary': ['forget'],
      'clock': ['often'],
      'difficult': ['thoughts'],
      'sleepiness': ['no'],
    });
    expect(record.tipIds, ['buffer-time', 'clock-away', 'worry-time']);
    expect(record.metrics['efficiency'], closeTo(90, 0.01));
    expect(record.baselineMetrics, isEmpty);
    expect(record.warnings, isEmpty);
    expect(controller.progress.isCompleted('checkin-first-look'), isTrue);

    // Lokal gespeichert.
    final reloaded = CourseController(clock: () => _now);
    addTearDown(reloaded.dispose);
    await tester.runAsync(reloaded.load);
    expect(reloaded.progress.checkIns, hasLength(1));
  });

  testWidgets('Erster Blick: Schwerpunkt aus dem Tagebuch übernehmen', (tester) async {
    final controller = await _loadController(
      tester,
      progress: _diaryDone.withProfile(ProfileKind.nightTypes, ['staying-asleep']),
      nights: [
        for (var day = 15; day <= 19; day++) _night(day, '2026-12-$day'),
      ],
    );
    await _openCheckIn(
      tester,
      controller,
      definition: firstLookCheckIn,
      stepId: 'checkin-first-look',
      size: const Size(360, 780),
      textScale: 2,
    );

    await _tapText(tester, 'Durchwachsen');
    await _next(tester);
    expect(find.textContaining('vor allem das lange Einschlafen'), findsOneWidget);
    await _tapText(tester, 'Ja, übernehmen');
    // Gespeichert wird erst mit dem Abschluss.
    expect(controller.progress.profile(ProfileKind.diaryFocus), isEmpty);
    await _next(tester);
    await _tapText(tester, 'Ich vergesse es manchmal');
    await _tapText(tester, 'Oft');
    await _tapText(tester, 'Grübeln');
    await _tapText(tester, 'Nein');
    await _next(tester);
    await _next(tester);
    await _finish(tester);

    expect(controller.progress.profile(ProfileKind.diaryFocus), ['fallingAsleep']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Hoffnungslosigkeit zeigt sofort die Krisenhinweise', (tester) async {
    final controller = await _loadController(
      tester,
      progress: _diaryDone,
      nights: const [],
    );
    await _openCheckIn(
      tester,
      controller,
      definition: manualCheckIn,
      userStarted: true,
    );

    expect(find.text(hopelessQuestion.prompt), findsNothing);
    await _tapText(tester, 'Ich fühle mich oft niedergeschlagen');
    expect(find.text(hopelessQuestion.prompt), findsOneWidget);
    expect(find.text(crisisNoticeTitle), findsNothing);
    await _tapText(tester, 'Ja');
    expect(find.text(crisisNoticeTitle), findsOneWidget);
    expect(find.textContaining('0800 111 0 111'), findsOneWidget);

    // Ohne Nächte erklärt Elli, warum es keine Kennzahlen gibt.
    await _next(tester);
    expect(find.textContaining('mindestens drei eingetragene Nächte'), findsOneWidget);
    await _next(tester);
    await _next(tester);

    // Vor dem Ausblick: Warnzeichen mit ärztlichem Hinweis.
    await _next(tester);
    expect(find.textContaining('Eine Sache ist mir wichtig'), findsOneWidget);
    expect(find.text(crisisNoticeTitle), findsOneWidget);
    expect(find.text('Gedrückte Stimmung ernst nehmen'), findsOneWidget);

    await _next(tester);
    await _finish(tester);
    final record = controller.progress.checkIns.single;
    expect(record.userStarted, isTrue);
    expect(record.stepId, isNull);
    expect(record.warnings, ['crisis', 'lowMood']);
  });

  testWidgets('Willkommen zurück nur mit Abstand, Verlauf zeigt Check-ins', (
    tester,
  ) async {
    // Letzter Eintrag vor zehn Tagen: Elli begrüßt freundlich.
    final nights = [for (var day = 8; day <= 10; day++) _night(day, '2026-12-${'$day'.padLeft(2, '0')}')];
    final offeredYesterday = CheckInRecord(
      definitionId: 'welcome-back',
      at: _now.subtract(const Duration(days: 1)),
      userStarted: false,
      answers: const {
        'mood': ['hard'],
      },
      tipIds: const ['keep-going'],
    );

    // Gestern schon angeboten: kein weiteres Angebot.
    var controller = await _loadController(
      tester,
      progress: _diaryDone.withCheckIn(offeredYesterday),
      nights: nights,
    );
    expect(controller.evaluation!.welcomeBack, isTrue);
    expect(controller.offerWelcomeBack, isFalse);

    // Ohne vorherigen Check-in bietet Elli einen an.
    controller = await _loadController(tester, progress: _diaryDone, nights: nights);
    expect(controller.offerWelcomeBack, isTrue);
    await tester.pumpWidget(
      _app(Scaffold(body: CoursePage(controller: controller, active: true))),
    );
    await _settle(tester);
    await tester.scrollUntilVisible(find.text('Kurz-Check-in mit Elli'), 200);
    expect(find.text('Check-in starten'), findsOneWidget);

    // Verlauf
    await tester.runAsync(() => controller.saveCheckIn(offeredYesterday));
    await _settle(tester);
    expect(controller.offerWelcomeBack, isFalse);
    expect(find.text('Kurz-Check-in mit Elli'), findsNothing);
    final history = find.text('Deine Check-ins (1)');
    await tester.scrollUntilVisible(history, 200);
    await tester.tap(history);
    await _settle(tester);
    expect(find.text('Deine Check-ins'), findsOneWidget);
    expect(find.text('Willkommen zurück'), findsOneWidget);
    expect(find.textContaining('Anstrengend'), findsOneWidget);
  });
}
