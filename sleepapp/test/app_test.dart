import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:schlaf_tracker/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await initializeDateFormatting('de_DE');
  });

  testWidgets(
    'große Schrift auf kleinem Bildschirm: Schlaftagebuch, Eintrag, Kurs, Einstellungen',
    (tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      SharedPreferences.setMockInitialValues({
        'sleepEntries':
            '[{"id":1,"date":"2026-01-01","bedTime":"23:00",'
            '"sleepTime":"23:20","wakeTime":"07:00","awakePeriods":[10],'
            '"comment":"","bedTargetAtEntry":360}]',
      });
      await tester.pumpWidget(const SleepTrackerApp());
      await tester.pump(const Duration(seconds: 1));

      Future<void> scrollThrough() async {
        for (var i = 0; i < 8; i++) {
          await tester.drag(find.byType(ListView).last, const Offset(0, -500));
          await tester.pump();
        }
      }

      // Startseite einmal ganz durchscrollen.
      await scrollThrough();

      // Schlaftagebuch: Statistik und Historie, dann das Formular für die neue Nacht.
      await _openDestination(tester, 'Schlaftagebuch');
      await tester.tap(find.text('Statistik'));
      await tester.pump(const Duration(milliseconds: 500));
      await scrollThrough();
      await tester.drag(find.byType(ListView).last, const Offset(0, 5000));
      await tester.pump();
      await tester.tap(find.text('Historie'));
      await tester.pump(const Duration(milliseconds: 500));
      await scrollThrough();
      await tester.drag(find.byType(ListView).last, const Offset(0, 5000));
      await tester.pump();
      await tester.tap(find.text('Eintragen'));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Neue Nacht erfassen'), findsOneWidget);
      await scrollThrough();

      await _openDestination(tester, 'Schlafkurs');
      await tester.pump(const Duration(milliseconds: 600));
      await _openDestination(tester, 'Einstellungen');
      await _scrollTo(tester, 'Schlafdaten löschen');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('wechselt zwischen Eintragen und Statistik', (tester) async {
    await tester.pumpWidget(const SleepTrackerApp());
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Start'), findsOneWidget);
    expect(find.text('SleepAI'), findsOneWidget);
    expect(
      find.textContaining('Finde Orientierung für erholsame Nächte'),
      findsOneWidget,
    );
    await tester.drag(find.byType(ListView).last, const Offset(0, -600));
    await tester.pump();
    expect(find.text('Wann ärztliche Abklärung sinnvoll ist'), findsOneWidget);
    expect(find.textContaining('Telefonseelsorge'), findsOneWidget);

    await _openDestination(tester, 'Schlaftagebuch');
    expect(find.text('Neue Nacht erfassen'), findsOneWidget);

    await tester.tap(find.text('Statistik'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(
      find.text(
        'Noch keine Daten für deinen Wochenrückblick.\n'
        'Erfasse eine Nacht, um zu beginnen.',
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    'Wochenrückblick fasst die letzten sieben Nächte verständlich zusammen',
    (tester) async {
      final entries = List.generate(8, (index) {
        final date = DateTime(2026, 1, 8).subtract(Duration(days: index));
        final dateString =
            '${date.year}-${date.month.toString().padLeft(2, '0')}-'
            '${date.day.toString().padLeft(2, '0')}';
        return {
          'id': index + 1,
          'date': dateString,
          'bedTime': '23:00',
          'sleepTime': '23:20',
          'wakeTime': '07:00',
          'awakePeriods': [10],
          'comment': '',
          'bedTargetAtEntry': 360,
        };
      });
      SharedPreferences.setMockInitialValues({
        'sleepEntries': jsonEncode(entries),
      });
      await tester.pumpWidget(const SleepTrackerApp());
      await tester.pump(const Duration(seconds: 1));
      await _openDestination(tester, 'Schlaftagebuch');
      await tester.tap(find.text('Statistik'));
      await tester.pump(const Duration(milliseconds: 600));

      expect(find.text('Wochenrückblick'), findsOneWidget);
      expect(
        find.text('durchschnittliche Schlafeffizienz · 7 Nächte'),
        findsOneWidget,
      );
      expect(find.text('Beste & schwächste Nacht'), findsNothing);
      await tester.ensureVisible(find.text('CBT-I kurz erklärt'));
      await tester.pump();
      await tester.tap(find.text('CBT-I kurz erklärt').hitTestable());
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('CBT-I & Bettzeitrestriktion'), findsOneWidget);
    },
  );

  testWidgets('Menü öffnet Schlafkurs und Einstellungen', (tester) async {
    await tester.pumpWidget(const SleepTrackerApp());
    await tester.pump(const Duration(seconds: 1));

    await _openDestination(tester, 'Schlafkurs');
    expect(find.text('Dein Schlafkurs'), findsWidgets);

    // „Praktische Tipps“ wurde durch den Schlafkurs ersetzt (M-G).
    expect(find.text('Praktische Tipps'), findsNothing);

    await _openDestination(tester, 'Einstellungen');
    expect(find.text('Abendmodus'), findsOneWidget);
    expect(find.text('Elli liest vor'), findsOneWidget);
    await _scrollTo(tester, 'Schlafbericht exportieren');
    expect(find.textContaining('keine Werbung'), findsOneWidget);
    await _scrollTo(tester, 'Schlafdaten löschen');
    expect(find.text('Schlafdaten löschen'), findsOneWidget);
  });

  testWidgets('Exportdialog zeigt Zeitraum und optionale Notizen', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'sleepEntries':
          '[{"id":1,"date":"2026-01-01","bedTime":"23:00",'
          '"sleepTime":"23:20","wakeTime":"07:00","awakePeriods":[10],'
          '"comment":"Testnotiz","bedTargetAtEntry":360}]',
      'course_progress': '{"schemaVersion":1,"notes":{"m11-first-steps":"Aufstehzeit halten"}}',
    });
    await tester.pumpWidget(const SleepTrackerApp());
    await tester.pump(const Duration(seconds: 1));
    await _openDestination(tester, 'Einstellungen');

    await _scrollTo(tester, 'Schlafbericht exportieren');
    await tester.pump();
    await tester.tap(find.text('Schlafbericht exportieren'));
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Bericht vorbereiten'), findsOneWidget);
    expect(find.text('Letzte 7 Nächte'), findsOneWidget);
    expect(find.text('Letzte 30 Nächte'), findsOneWidget);
    expect(find.text('Alle Nächte'), findsOneWidget);
    expect(find.text('Eigene Notizen einfügen'), findsOneWidget);
    expect(
      find.text('Persönlichen Plan aus dem Kurs einfügen'),
      findsOneWidget,
    );
    expect(find.textContaining('nichts automatisch versendet'), findsOneWidget);

    await tester.tap(find.text('Abbrechen'));
    await tester.pump(const Duration(milliseconds: 600));
  });

  testWidgets(
    'Löschen muss bestätigt werden und aktualisiert das Schlaftagebuch',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        'sleepThemeMode': 'dark',
        'sleepEntries':
            '[{"id":1,"date":"2026-01-01","bedTime":"23:00",'
            '"sleepTime":"23:20","wakeTime":"07:00","awakePeriods":[10],'
            '"comment":"","bedTargetAtEntry":360}]',
        'sleepBedTargetState':
            '{"minutes":375,"lastIncreaseDate":"2026-01-01"}',
        'sleepKnowledgeCompletedModules': ['start'],
        'sleepKnowledgePlanSteps': ['Die Uhr nachts außer Sicht stellen'],
        'sleepKnowledgeCertificateDate': '2026-01-01T10:00:00.000',
        'sleepKnowledgeLatestScore': 8,
      });
      await tester.pumpWidget(const SleepTrackerApp());
      await tester.pump(const Duration(seconds: 1));
      await _openDestination(tester, 'Einstellungen');

      await _scrollTo(tester, 'Schlafdaten löschen');
      await tester.ensureVisible(find.text('Schlafdaten löschen'));
      await tester.pump();
      await tester.tap(find.text('Schlafdaten löschen').hitTestable());
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Schlafdaten löschen?'), findsOneWidget);
      await tester.tap(find.text('Daten löschen'));
      await tester.pump(const Duration(milliseconds: 600));

      final preferences = await SharedPreferences.getInstance();
      expect(preferences.getString('sleepEntries'), isNull);
      expect(preferences.getString('sleepBedTargetState'), isNull);
      expect(
        preferences.getStringList('sleepKnowledgeCompletedModules'),
        isNull,
      );
      expect(preferences.getStringList('sleepKnowledgePlanSteps'), isNull);
      expect(preferences.getString('sleepKnowledgeCertificateDate'), isNull);
      expect(preferences.getInt('sleepKnowledgeLatestScore'), isNull);
      expect(preferences.getString('sleepThemeMode'), 'dark');

      await _openDestination(tester, 'Schlaftagebuch');
      expect(find.text('Neue Nacht erfassen'), findsOneWidget);
      await _openDestination(tester, 'Schlafkurs');
      expect(find.text('0 von 15 Schritten abgeschlossen'), findsOneWidget);
    },
  );

  testWidgets('Abendmodus wird umgeschaltet und gespeichert', (tester) async {
    await tester.pumpWidget(const SleepTrackerApp());
    await tester.pump(const Duration(seconds: 1));
    await _openDestination(tester, 'Einstellungen');

    expect(
      Theme.of(tester.element(find.text('Abendmodus'))).brightness,
      Brightness.light,
    );
    await tester.tap(find.byType(Switch).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(
      Theme.of(tester.element(find.text('Abendmodus'))).brightness,
      Brightness.dark,
    );
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('sleepThemeMode'), 'dark');
  });

  testWidgets('stellt den gespeicherten Abendmodus wieder her', (tester) async {
    SharedPreferences.setMockInitialValues({'sleepThemeMode': 'dark'});
    await tester.pumpWidget(const SleepTrackerApp());
    await tester.pump(const Duration(seconds: 1));
    await _openDestination(tester, 'Einstellungen');

    expect(
      Theme.of(tester.element(find.text('Abendmodus'))).brightness,
      Brightness.dark,
    );
  });

  testWidgets('öffnet die interaktive CBT-I-Erklärung', (tester) async {
    await tester.pumpWidget(const SleepTrackerApp());
    await tester.pump(const Duration(seconds: 1));

    await _openDestination(tester, 'Schlaftagebuch');
    await tester.tap(find.text('CBT-I & Bettzeitrestriktion verstehen'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('CBT-I & Bettzeitrestriktion'), findsOneWidget);
    expect(find.text('Dein Bettzeit-Ziel'), findsOneWidget);
    expect(find.text('Verstanden'), findsOneWidget);
  });

  testWidgets('Sprechtempo lässt sich einstellen und wird gespeichert', (
    tester,
  ) async {
    await tester.pumpWidget(const SleepTrackerApp());
    await tester.pump(const Duration(seconds: 1));
    await _openDestination(tester, 'Einstellungen');
    await _scrollTo(tester, 'Probe hören');

    await tester.ensureVisible(find.text('Zügiger'));
    await tester.pump();
    await tester.tap(find.text('Zügiger'));
    await tester.pump(const Duration(milliseconds: 300));

    final preferences = await SharedPreferences.getInstance();
    final progress = jsonDecode(
      preferences.getString('course_progress')!,
    ) as Map<String, dynamic>;
    expect(progress['speechPace'], 'brisk');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Uhrzeit öffnet getrennte Stunden- und Minutenfelder', (
    tester,
  ) async {
    await tester.pumpWidget(const SleepTrackerApp());
    await tester.pump(const Duration(seconds: 1));

    await _openDestination(tester, 'Schlaftagebuch');
    await tester.ensureVisible(find.text('23:00'));
    await tester.pump();
    await tester.tap(find.text('23:00'));
    await tester.pump(const Duration(milliseconds: 500));

    final timePicker = find.byType(TimePickerDialog);
    expect(timePicker, findsOneWidget);
    expect(
      find.descendant(of: timePicker, matching: find.byType(TextField)),
      findsNWidgets(2),
    );
  });
}

Future<void> _openDestination(WidgetTester tester, String label) async {
  await tester.tap(find.byTooltip('Menü öffnen'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
  expect(
    tester.state<ScaffoldState>(find.byType(Scaffold).first).isDrawerOpen,
    isTrue,
  );
  await tester.tap(find.text(label).last.hitTestable());
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

// Einstellungen sind eine lange, träge gebaute Liste: erst hinscrollen.
Future<void> _scrollTo(WidgetTester tester, String label) async {
  await tester.scrollUntilVisible(
    find.text(label),
    200,
    scrollable: find
        .descendant(
          of: find.byType(ListView).last,
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.pump();
}
