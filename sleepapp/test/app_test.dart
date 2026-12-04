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

  testWidgets('wechselt zwischen Eintragen und Statistik', (tester) async {
    await tester.pumpWidget(const SleepTrackerApp());
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('SleepAI'), findsOneWidget);
    expect(
      find.textContaining('Finde Orientierung für erholsame Nächte'),
      findsOneWidget,
    );

    await _openDestination(tester, 'Schlaftracker');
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
      await _openDestination(tester, 'Schlaftracker');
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
      expect(find.text('CBT-I & Schlafrestriktion'), findsOneWidget);
    },
  );

  testWidgets('Menü öffnet Schlafwissen, Tipps und Einstellungen', (
    tester,
  ) async {
    await tester.pumpWidget(const SleepTrackerApp());
    await tester.pump(const Duration(seconds: 1));

    await _openDestination(tester, 'Schlafwissen');
    expect(find.text('Was ist CBT-I?'), findsOneWidget);

    await _openDestination(tester, 'Praktische Tipps');
    expect(find.text('Gestalte den Abend ruhiger'), findsOneWidget);

    await _openDestination(tester, 'Einstellungen');
    expect(find.text('Nachtmodus'), findsOneWidget);
    expect(find.text('Schlafbericht exportieren'), findsOneWidget);
    expect(find.text('Schlafdaten löschen'), findsOneWidget);
    expect(find.textContaining('keine Werbung'), findsOneWidget);
  });

  testWidgets('Exportdialog zeigt Zeitraum und optionale Notizen', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'sleepEntries':
          '[{"id":1,"date":"2026-01-01","bedTime":"23:00",'
          '"sleepTime":"23:20","wakeTime":"07:00","awakePeriods":[10],'
          '"comment":"Testnotiz","bedTargetAtEntry":360}]',
    });
    await tester.pumpWidget(const SleepTrackerApp());
    await tester.pump(const Duration(seconds: 1));
    await _openDestination(tester, 'Einstellungen');

    await tester.ensureVisible(find.text('Schlafbericht exportieren'));
    await tester.pump();
    await tester.tap(find.text('Schlafbericht exportieren'));
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Bericht vorbereiten'), findsOneWidget);
    expect(find.text('Letzte 7 Nächte'), findsOneWidget);
    expect(find.text('Letzte 30 Nächte'), findsOneWidget);
    expect(find.text('Alle Nächte'), findsOneWidget);
    expect(find.text('Eigene Notizen einfügen'), findsOneWidget);
    expect(find.textContaining('nichts automatisch versendet'), findsOneWidget);

    await tester.tap(find.text('Abbrechen'));
    await tester.pump(const Duration(milliseconds: 600));
  });

  testWidgets('Löschen muss bestätigt werden und aktualisiert den Tracker', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'sleepThemeMode': 'dark',
      'sleepEntries':
          '[{"id":1,"date":"2026-01-01","bedTime":"23:00",'
          '"sleepTime":"23:20","wakeTime":"07:00","awakePeriods":[10],'
          '"comment":"","bedTargetAtEntry":360}]',
      'sleepBedTargetState': '{"minutes":375,"lastIncreaseDate":"2026-01-01"}',
      'sleepKnowledgeCompletedModules': ['start'],
      'sleepKnowledgeCertificateDate': '2026-01-01T10:00:00.000',
      'sleepKnowledgeLatestScore': 8,
    });
    await tester.pumpWidget(const SleepTrackerApp());
    await tester.pump(const Duration(seconds: 1));
    await _openDestination(tester, 'Einstellungen');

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
    expect(preferences.getStringList('sleepKnowledgeCompletedModules'), isNull);
    expect(preferences.getString('sleepKnowledgeCertificateDate'), isNull);
    expect(preferences.getInt('sleepKnowledgeLatestScore'), isNull);
    expect(preferences.getString('sleepThemeMode'), 'dark');

    await _openDestination(tester, 'Schlaftracker');
    expect(find.text('Neue Nacht erfassen'), findsOneWidget);
    await _openDestination(tester, 'Schlafwissen');
    expect(find.text('0 von 11 Modulen abgeschlossen'), findsOneWidget);
  });

  testWidgets('Nachtmodus wird umgeschaltet und gespeichert', (tester) async {
    await tester.pumpWidget(const SleepTrackerApp());
    await tester.pump(const Duration(seconds: 1));
    await _openDestination(tester, 'Einstellungen');

    expect(
      Theme.of(tester.element(find.text('Nachtmodus'))).brightness,
      Brightness.light,
    );
    await tester.tap(find.byType(Switch));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(
      Theme.of(tester.element(find.text('Nachtmodus'))).brightness,
      Brightness.dark,
    );
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('sleepThemeMode'), 'dark');
  });

  testWidgets('stellt den gespeicherten Nachtmodus wieder her', (tester) async {
    SharedPreferences.setMockInitialValues({'sleepThemeMode': 'dark'});
    await tester.pumpWidget(const SleepTrackerApp());
    await tester.pump(const Duration(seconds: 1));
    await _openDestination(tester, 'Einstellungen');

    expect(
      Theme.of(tester.element(find.text('Nachtmodus'))).brightness,
      Brightness.dark,
    );
  });

  testWidgets('öffnet die interaktive CBT-I-Erklärung', (tester) async {
    await tester.pumpWidget(const SleepTrackerApp());
    await tester.pump(const Duration(seconds: 1));

    await _openDestination(tester, 'Schlaftracker');
    await tester.tap(find.text('CBT-I & Schlafrestriktion verstehen'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('CBT-I & Schlafrestriktion'), findsOneWidget);
    expect(find.text('Dein Schlafzeitfenster'), findsOneWidget);
    expect(find.text('Verstanden'), findsOneWidget);
  });

  testWidgets('Schlafwissen schaltet ein Modul erst nach einer Antwort frei', (
    tester,
  ) async {
    await tester.pumpWidget(const SleepTrackerApp());
    await tester.pump(const Duration(seconds: 1));
    await _openDestination(tester, 'Schlafwissen');

    final firstLesson = find.text('1. Willkommen bei SleepAI');
    await tester.ensureVisible(firstLesson);
    await tester.pump();
    final lessonTile = find.ancestor(
      of: firstLesson,
      matching: find.byType(ListTile),
    );
    expect(tester.widget<ListTile>(lessonTile).onTap, isNotNull);
    await tester.tap(lessonTile);
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Lernmodul · Einführung'), findsOneWidget);
    expect(find.text('Lernmodul abschließen'), findsNothing);
    final incorrectAnswer = find.text(
      'Alle Inhalte heute Nacht durcharbeiten.',
    );
    await tester.ensureVisible(incorrectAnswer);
    await tester.pump();
    await tester.tap(incorrectAnswer);
    await tester.pump();
    expect(
      find.textContaining('Ein ruhiger, schrittweiser Einstieg'),
      findsOneWidget,
    );
    final finishLesson = find.text('Lernmodul abschließen');
    await tester.ensureVisible(finishLesson);
    await tester.pump();
    expect(finishLesson, findsOneWidget);

    await tester.tap(finishLesson);
    await tester.pump(const Duration(milliseconds: 500));

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getStringList('sleepKnowledgeCompletedModules'), [
      'start',
    ]);
    expect(find.text('1 von 11 Modulen abgeschlossen'), findsOneWidget);
    final secondLesson = find.text('2. Schlaf verstehen');
    await tester.ensureVisible(secondLesson);
    await tester.pump();
    final secondLessonTile = find.ancestor(
      of: secondLesson,
      matching: find.byType(ListTile),
    );
    expect(tester.widget<ListTile>(secondLessonTile).onTap, isNotNull);
  });

  testWidgets('Abschlusstest zeigt nach Erfolg ein Lernzertifikat', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'sleepKnowledgeCompletedModules': [
        'start',
        'sleep-basics',
        'insomnia-cycle',
        'thoughts',
        'everyday-decisions',
        'journal',
        'sleep-behavior',
        'sleep-environment',
        'relaxation',
        'sleep-window',
        'practice',
      ],
    });
    await tester.pumpWidget(const SleepTrackerApp());
    await tester.pump(const Duration(seconds: 1));
    await _openDestination(tester, 'Schlafwissen');
    expect(find.text('11 von 11 Modulen abgeschlossen'), findsOneWidget);
    final startQuiz = find.text('Abschlusstest starten');
    await tester.ensureVisible(startQuiz);
    await tester.pump();
    await tester.tap(startQuiz);
    await tester.pump(const Duration(milliseconds: 500));

    const correctAnswers = [
      'Eigene Schätzungen und mögliche Muster über mehrere Nächte.',
      'Etwas Ruhiges außerhalb des Betts tun und bei Schläfrigkeit zurückkehren.',
      'Gedanken, Anspannung, Tagesfolgen und Gewohnheiten können sich beeinflussen.',
      'Er ist kein vollständiges Bild; Schlaf kann von Nacht zu Nacht schwanken.',
      'Sie können von Mensch zu Mensch unterschiedlich sein.',
      'Als technische Bedingung für eine mögliche Erhöhung, nicht als Diagnose.',
      'Sanft und innerhalb der eigenen Grenzen; bei Beschwerden pausieren.',
      'Eine qualifizierte medizinische Fachperson ansprechen.',
    ];
    for (var index = 0; index < correctAnswers.length; index++) {
      final answer = find.text(correctAnswers[index]);
      await tester.ensureVisible(answer);
      await tester.pump();
      await tester.tap(answer);
      await tester.pump();
      final nextQuestion = find.text(
        index == correctAnswers.length - 1
            ? 'Auswertung ansehen'
            : 'Nächste Frage',
      );
      await tester.ensureVisible(nextQuestion);
      await tester.pump();
      await tester.tap(nextQuestion);
      await tester.pump();
    }

    expect(find.text('Geschafft!'), findsOneWidget);
    expect(find.text('SleepAI · Lernzertifikat'), findsOneWidget);
    final backToKnowledge = find.text('Zurück zu Schlafwissen');
    await tester.ensureVisible(backToKnowledge);
    await tester.pump();
    await tester.tap(backToKnowledge);
    await tester.pump(const Duration(milliseconds: 500));

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('sleepKnowledgeCertificateDate'), isNotNull);
    expect(preferences.getInt('sleepKnowledgeLatestScore'), 8);
  });

  testWidgets('Uhrzeit öffnet getrennte Stunden- und Minutenfelder', (
    tester,
  ) async {
    await tester.pumpWidget(const SleepTrackerApp());
    await tester.pump(const Duration(seconds: 1));

    await _openDestination(tester, 'Schlaftracker');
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
