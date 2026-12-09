import 'dart:convert';

import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:schlaf_tracker/sleep_entry.dart';
import 'package:schlaf_tracker/sleep_report.dart';

void main() {
  // Die Schrift für den Bericht kommt aus den App-Assets.
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initializeDateFormatting('de_DE');
  });

  test('erstellt ein PDF aus geschätzten Nächten', () async {
    final pdf = await createSleepReportPdf(
      [
        const SleepEntry(
          id: 1,
          date: '2026-01-01',
          bedTime: '23:00',
          lightsOutTime: '23:10',
          sleepLatencyMinutes: 20,
          awakeningCount: 1,
          wakeAfterSleepOnsetMinutes: 10,
          finalWakeTime: '06:50',
          outOfBedTime: '07:00',
          quality: 3,
          restedness: 4,
          napMinutes: 0,
          caffeineAfter14: false,
          comment: 'Testnotiz',
          bedTargetAtEntry: 360,
        ),
        // Aus Version 1 übernommen: Angaben erscheinen als „nicht erfasst“.
        SleepEntry.fromV1Json({
          'date': '2026-01-02',
          'bedTime': '23:00',
          'sleepTime': '23:20',
          'wakeTime': '07:00',
          'awakePeriods': [10],
        }),
      ],
      includeComments: true,
      generatedAt: DateTime(2026, 1, 2),
      planNotes: const [
        (
          section: 'Erste-Hilfe-Karte',
          label: 'Meine ersten Schritte',
          text: 'Aufstehzeit halten – auch am „Wochenende“',
        ),
      ],
    );

    expect(String.fromCharCodes(pdf.take(4)), '%PDF');
    expect(pdf.length, greaterThan(500));
    // Die eingebettete Schrift kennt „…“ und Gedankenstriche; die
    // PDF-Standardschrift Helvetica kennt sie nicht.
    final raw = latin1.decode(pdf);
    expect(raw, contains('Roboto'));
    expect(raw, isNot(contains('/Helvetica')));
  });

  test('weist einen leeren Bericht zurück', () async {
    await expectLater(
      createSleepReportPdf(
        const [],
        includeComments: false,
        generatedAt: DateTime(2026, 1, 2),
      ),
      throwsArgumentError,
    );
  });
}
