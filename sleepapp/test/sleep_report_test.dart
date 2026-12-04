import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:schlaf_tracker/sleep_entry.dart';
import 'package:schlaf_tracker/sleep_report.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('de_DE');
  });

  test('erstellt ein PDF aus protokollierten Nächten', () async {
    final pdf = await createSleepReportPdf(
      [
        const SleepEntry(
          id: 1,
          date: '2026-01-01',
          bedTime: '23:00',
          sleepTime: '23:20',
          wakeTime: '07:00',
          awakePeriods: [10],
          comment: 'Testnotiz',
          bedTargetAtEntry: 360,
        ),
      ],
      includeComments: true,
      generatedAt: DateTime(2026, 1, 2),
    );

    expect(String.fromCharCodes(pdf.take(4)), '%PDF');
    expect(pdf.length, greaterThan(500));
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
