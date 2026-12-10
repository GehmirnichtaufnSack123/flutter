import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:schlaf_tracker/app_theme.dart';
import 'package:schlaf_tracker/knowledge/course/course_controller.dart';
import 'package:schlaf_tracker/knowledge/course/course_page.dart';
import 'package:schlaf_tracker/knowledge/course/course_progress.dart';
import 'package:schlaf_tracker/knowledge/course/course_store.dart';
import 'package:schlaf_tracker/knowledge/knowledge_model.dart';
import 'package:schlaf_tracker/knowledge/course/sleep_focus.dart';
import 'package:schlaf_tracker/sleep_entry.dart';
import 'package:schlaf_tracker/sleep_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _now = DateTime(2026, 12, 20, 9, 30);

SleepEntry _night(int id, String date) => SleepEntry.fromJson({
  'id': id,
  'date': date,
  'bedTime': '22:30',
  'lightsOutTime': '22:50',
  'sleepLatencyMinutes': 20,
  'awakeningCount': 1,
  'wakeAfterSleepOnsetMinutes': 15,
  'finalWakeTime': '06:10',
  'outOfBedTime': '06:30',
  'quality': 3,
  'restedness': 3,
  'comment': '',
});

Future<CourseController> _pumpCourse(WidgetTester tester) async {
  final controller = CourseController(clock: () => _now);
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    MaterialApp(
      theme: buildSleepTheme(Brightness.light),
      locale: const Locale('de'),
      supportedLocales: const [Locale('de')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: Scaffold(body: CoursePage(controller: controller, active: true)),
    ),
  );
  await tester.pump();
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
  await tester.pump();
  return controller;
}

Finder _button(String label) => find.ancestor(
  of: find.text(label),
  matching: find.byWidgetPredicate((widget) => widget is ButtonStyleButton),
);

void main() {
  setUpAll(() => initializeDateFormatting('de_DE'));
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('große Schrift: Übersicht mit Schlaffenster, Karte und Lernnachweis', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await CourseStore().save(
        const CourseProgress()
            .withSleepWindow(
              const SleepWindowState(
                status: SleepWindowStatus.active,
                startNight: '2026-12-10',
                targetMinutes: 390,
                wakeTime: '06:30',
              ),
            )
            .withNotes({
              'm11-warning-signs': 'Ich schaue nachts wieder auf die Uhr',
              'm11-first-steps': 'Aufstehzeit halten',
            })
            .withQuizResult(score: 7, passed: true, at: DateTime(2026, 12, 19)),
      );
    });
    await tester.binding.setSurfaceSize(const Size(360, 780));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final controller = CourseController(clock: () => _now);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildSleepTheme(Brightness.light),
        locale: const Locale('de'),
        supportedLocales: const [Locale('de')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 780),
            textScaler: TextScaler.linear(2),
          ),
          child: Scaffold(body: CoursePage(controller: controller, active: true)),
        ),
      ),
    );
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump();

    await tester.scrollUntilVisible(find.text('Deine Erste-Hilfe-Karte'), 200);
    expect(find.text('Aufstehzeit halten'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('SleepAI · Lernnachweis'), 200);
    expect(find.textContaining('7 von 8 Fragen richtig'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('MODUL 12'), 300);
    expect(tester.takeException(), isNull);
  });

  testWidgets('zeigt Fortschritt, gesperrte Schritte mit Hinweis und Startbares', (
    tester,
  ) async {
    await _pumpCourse(tester);

    expect(find.text('0 von 15 Schritten abgeschlossen'), findsOneWidget);
    expect(find.text('MODUL 1'), findsOneWidget);
    // M1 und M2 sind sofort frei und haben Inhalt.
    expect(_button('Starten'), findsNWidgets(2));
    await tester.scrollUntilVisible(find.text('KURZ-CHECK-IN'), 200);
    expect(find.textContaining('Öffnet sich nach'), findsWidgets);
  });

  testWidgets('Schwerpunkt hebt Module hervor und sperrt nichts', (tester) async {
    await tester.runAsync(
      () => CourseStore().save(
        const CourseProgress().withProfile(
          ProfileKind.nightTypes,
          ['racing-thoughts'],
        ),
      ),
    );
    await tester.binding.setSurfaceSize(const Size(500, 5000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _pumpCourse(tester);

    expect(find.textContaining('Für dich wichtig'), findsNWidgets(SleepFocus.thoughts.stepIds.length));
    expect(_button('Starten'), findsNWidgets(2));
  });

  testWidgets('ein Modul lässt sich bis zum Abschluss durchgehen und wiederholen', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await CourseStore().save(
        const CourseProgress()
            .withCompletion('m1-welcome', DateTime(2026, 12, 17, 19))
            .withCompletion('m2-diary', DateTime(2026, 12, 17, 19, 30))
            .withCompletion(
          'm5-sleep-window',
          DateTime(2026, 12, 17, 20),
        ),
      );
      await SleepStore().saveEntries([
        _night(1, '2026-12-18'),
        _night(2, '2026-12-19'),
      ]);
    });
    final controller = await _pumpCourse(tester);

    final start = _button('Starten');
    await tester.scrollUntilVisible(start, 200);
    expect(start, findsOneWidget);
    await tester.ensureVisible(start);
    await tester.pump();
    await tester.tap(start);
    await _settle(tester);

    // Durch Folien und Fragen: beantworten, wo nötig, sonst weiter.
    for (var guard = 0; guard < 60; guard++) {
      if (find.text('Modul abschließen').evaluate().isNotEmpty) break;
      final next = _button('Weiter').last;
      if (tester.widget<ButtonStyleButton>(next).enabled) {
        await tester.tap(next);
      } else {
        final answer = find.byWidgetPredicate(
          (widget) => widget.runtimeType.toString() == '_AnswerTile',
        );
        await tester.ensureVisible(answer.first);
        await tester.pump();
        await tester.tap(answer.first);
      }
      await _settle(tester);
    }
    expect(find.text('Das nimmst du mit'), findsOneWidget);

    await tester.runAsync(() async {
      await tester.tap(find.text('Modul abschließen'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await _settle(tester);

    expect(controller.progress.isCompleted('m6-bed-and-sleep'), isTrue);
    expect(controller.evaluation!.completedCount, 4);
    await tester.scrollUntilVisible(find.text('MODUL 6'), 200);
    expect(_button('Wiederholen'), findsWidgets);
    expect(_button('Starten'), findsNothing);
  });
}

// Elli atmet dauerhaft (Endlos-Animation), daher kein pumpAndSettle.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
}
