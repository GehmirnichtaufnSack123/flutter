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

    expect(find.text('SleepAI'), findsOneWidget);
    expect(find.text('Reset your sleep'), findsOneWidget);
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

  testWidgets('öffnet die interaktive CBT-I-Erklärung', (tester) async {
    await tester.pumpWidget(const SleepTrackerApp());
    await tester.pump(const Duration(seconds: 1));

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
