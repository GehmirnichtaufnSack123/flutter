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
        'Noch zu wenig Daten für Statistiken.\nErfasse ein paar Nächte.',
      ),
      findsOneWidget,
    );
  });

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
