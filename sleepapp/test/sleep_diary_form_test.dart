import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:schlaf_tracker/app_theme.dart';
import 'package:schlaf_tracker/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

String _dateDaysAgo(int days) {
  final now = DateTime.now();
  return DateFormat(
    'yyyy-MM-dd',
  ).format(DateTime(now.year, now.month, now.day - days));
}

Map<String, Object?> _storedNight(String date, {String bed = '22:30'}) => {
  'id': 1,
  'date': date,
  'bedTime': bed,
  'lightsOutTime': '22:50',
  'sleepLatencyMinutes': 25,
  'awakeningCount': 1,
  'wakeAfterSleepOnsetMinutes': 20,
  'finalWakeTime': '06:10',
  'outOfBedTime': '06:30',
  'quality': 2,
  'restedness': 3,
  'comment': '',
};

Future<void> _pumpTracker(WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: buildSleepTheme(Brightness.light),
      locale: const Locale('de'),
      supportedLocales: const [Locale('de')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const SleepTrackerPage(),
    ),
  );
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await tester.pump();
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await initializeDateFormatting('de_DE');
  });

  testWidgets('neue Nacht braucht Bewertungen und speichert alle Kernfragen', (
    tester,
  ) async {
    await _pumpTracker(tester);
    expect(find.text('Neue Nacht erfassen'), findsOneWidget);
    expect(find.textContaining('Schätzen reicht'), findsOneWidget);

    await _tap(tester, find.text('Speichern & berechnen'));
    expect(
      find.text('Bitte wähle Schlafqualität und Erholung.'),
      findsOneWidget,
    );
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('sleepDiary'), isNull);

    await _tap(tester, find.text('4').at(0));
    await _tap(tester, find.text('2').at(1));
    await _tap(tester, find.text('Speichern & berechnen'));
    await tester.pump(const Duration(milliseconds: 300));

    final saved =
        jsonDecode(preferences.getString('sleepDiary')!)
            as Map<String, dynamic>;
    final entry = (saved['entries'] as List).single as Map<String, dynamic>;
    expect(entry['date'], _dateDaysAgo(1));
    expect(entry['bedTime'], '23:00');
    expect(entry['lightsOutTime'], '23:15');
    expect(entry['sleepLatencyMinutes'], 15);
    expect(entry['finalWakeTime'], '06:45');
    expect(entry['outOfBedTime'], '07:00');
    expect(entry['quality'], 4);
    expect(entry['restedness'], 2);
    // Optionale Angaben bleiben „nicht angegeben“, solange sie zu sind.
    expect(entry['napMinutes'], isNull);
    expect(find.text('Ergebnis der Nacht'), findsOneWidget);
  });

  testWidgets('belegt eine neue Nacht mit dem letzten Eintrag vor', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'sleepDiary': jsonEncode({
        'schemaVersion': 2,
        'entries': [_storedNight(_dateDaysAgo(10))],
      }),
    });
    await _pumpTracker(tester);

    expect(find.text('Neue Nacht erfassen'), findsOneWidget);
    expect(find.text('22:30'), findsOneWidget);
    expect(find.text('25 Min'), findsWidgets);
    expect(find.text('1-mal'), findsOneWidget);
  });

  testWidgets('Wachzeit ohne Wachphase setzt eine Wachphase', (tester) async {
    await _pumpTracker(tester);
    expect(find.text('gar nicht'), findsOneWidget);

    await _tap(
      tester,
      find.byTooltip('Wach in der Nacht, insgesamt (geschätzt): 5 Minuten mehr'),
    );

    expect(find.text('1-mal'), findsOneWidget);
  });

  testWidgets('ältere Nächte lassen sich aus der Historie bearbeiten', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'sleepDiary': jsonEncode({
        'schemaVersion': 2,
        'entries': [_storedNight(_dateDaysAgo(9), bed: '21:45')],
      }),
    });
    await _pumpTracker(tester);

    await tester.tap(find.text('Historie'));
    await tester.pump(const Duration(milliseconds: 300));
    await _tap(tester, find.text('Bearbeiten'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Nacht bearbeiten'), findsOneWidget);
    expect(find.text('21:45'), findsOneWidget);
    expect(find.text('Neue Nacht'), findsOneWidget);
  });

  testWidgets('Detailansicht zeigt fehlende Angaben alter Einträge', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'sleepEntries':
          '[{"id":1,"date":"2026-01-01","bedTime":"23:00",'
          '"sleepTime":"23:20","wakeTime":"07:00","awakePeriods":[10],'
          '"comment":""}]',
    });
    await _pumpTracker(tester);

    await tester.tap(find.text('Historie'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.textContaining('2026'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Licht aus: nicht erfasst'), findsOneWidget);
    expect(find.text('Nachts wach: 1-mal, zusammen 10 Min'), findsOneWidget);
    expect(find.textContaining('früheren Tagebuch-Version'), findsOneWidget);
  });
}
