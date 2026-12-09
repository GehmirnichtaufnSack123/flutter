import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'knowledge/checkin/check_in_content.dart';
import 'knowledge/course/check_in_record.dart';
import 'knowledge/course/course_plan.dart';
import 'sleep_entry.dart';

Future<Uint8List> createSleepReportPdf(
  List<SleepEntry> entries, {
  required bool includeComments,
  required DateTime generatedAt,
  List<PlanNote> planNotes = const [],
  List<CheckInRecord> checkIns = const [],
}) async {
  if (entries.isEmpty) {
    throw ArgumentError.value(entries, 'entries', 'Darf nicht leer sein.');
  }

  final chronological = [...entries]
    ..sort((left, right) => left.date.compareTo(right.date));
  final efficiency = _average(
    chronological.map((entry) => entry.calculation.efficiency),
  );
  final averageSleep = _average(
    chronological.map((entry) => entry.calculation.sleepDuration),
  );
  final averageLatency = _average(
    chronological.map((entry) => entry.calculation.sleepLatency),
  );
  final averageNightAwake = _average(
    chronological.map((entry) => entry.calculation.midNightAwake),
  );
  final dateFormat = DateFormat('dd.MM.yyyy', 'de_DE');
  // Nur Check-ins ab der ersten Nacht des gewählten Zeitraums, damit der
  // Bericht zum Zeitraum passt.
  final periodStart = DateTime.parse(chronological.first.date);
  final periodCheckIns = [
    for (final record in checkIns)
      if (!record.at.isBefore(periodStart)) record,
  ]..sort((left, right) => left.at.compareTo(right.at));
  final document = pw.Document();
  final theme = await _reportTheme();

  document.addPage(
    pw.MultiPage(
      theme: theme,
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(36),
      build: (context) => [
        pw.Text(
          'SleepAI – Schlafbericht',
          style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 6),
        pw.Text(
          'Zeitraum: ${dateFormat.format(DateTime.parse(chronological.first.date))}'
          ' bis ${dateFormat.format(DateTime.parse(chronological.last.date))}',
        ),
        pw.Text(
          'Erstellt: ${DateFormat('dd.MM.yyyy HH:mm', 'de_DE').format(generatedAt)}',
        ),
        pw.SizedBox(height: 16),
        pw.Text(
          'Zusammenfassung aus ${chronological.length} erfassten '
          '${chronological.length == 1 ? 'Nacht' : 'Nächten'}',
          style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 6),
        pw.Text('Durchschnittliche Schlafeffizienz: $efficiency %'),
        pw.Text(
          'Durchschnittliche geschätzte Schlafdauer: ${formatDuration(averageSleep)}',
        ),
        pw.Text(
          'Durchschnittliche Einschlafdauer: ${formatDuration(averageLatency)}',
        ),
        pw.Text(
          'Durchschnittliche Wachzeit in der Nacht: '
          '${formatDuration(averageNightAwake)}',
        ),
        pw.Text(
          'Grundlage: Schlaftagebuch nach den Kernfragen des Consensus Sleep '
          'Diary. Schlafeffizienz = geschätzte Schlafdauer / Zeit vom '
          'Zubettgehen bis zum Aufstehen.',
          style: const pw.TextStyle(fontSize: 9),
        ),
        if (chronological.any((entry) => entry.isLegacy))
          pw.Text(
            'Nächte mit „$notRecordedLabel“ stammen aus einer früheren '
            'App-Version ohne Angaben zu „Licht aus“ und Aufstehzeit. Für '
            'sie gilt: Zeit im Bett = Zubettgehen bis Aufwachen.',
            style: const pw.TextStyle(fontSize: 9),
          ),
        if (planNotes.isNotEmpty) ...[
          pw.SizedBox(height: 10),
          pw.Text(
            'Persönlicher Plan aus dem Schlafkurs',
            style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
          ),
          for (final note in planNotes)
            pw.Padding(
              padding: const pw.EdgeInsets.only(top: 4),
              child: pw.Text(
                '${note.section} – ${note.label}: ${note.text}',
                style: const pw.TextStyle(fontSize: 9),
              ),
            ),
        ],
        if (periodCheckIns.isNotEmpty) ...[
          pw.SizedBox(height: 10),
          pw.Text(
            'Check-ins aus dem Schlafkurs',
            style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
          ),
          pw.Text(
            'Selbstauskünfte aus kurzen Rückblicken in der App.',
            style: const pw.TextStyle(fontSize: 9),
          ),
          for (final record in periodCheckIns) ...[
            pw.SizedBox(height: 4),
            pw.Text(
              '${dateFormat.format(record.at)} - '
              '${checkInTitle(record.definitionId)}',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
            for (final line in describeCheckIn(record))
              pw.Text(
                '${line.label}: ${line.value}',
                style: const pw.TextStyle(fontSize: 9),
              ),
          ],
        ],
        pw.SizedBox(height: 10),
        pw.Text(
          'Die Werte beruhen auf deinen Einträgen und sind Schätzungen, keine '
          'Diagnose oder medizinische Bewertung.',
          style: const pw.TextStyle(fontSize: 9),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          'Sicherheitshinweis',
          style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
        ),
        pw.Text(sleepSafetyNotice, style: const pw.TextStyle(fontSize: 9)),
        pw.SizedBox(height: 18),
        ...chronological.map((entry) {
          final calculation = entry.calculation;
          return pw.Container(
            margin: const pw.EdgeInsets.only(bottom: 12),
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey400),
              borderRadius: pw.BorderRadius.circular(5),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  '${dateFormat.format(DateTime.parse(entry.date))} · '
                  'Schlafeffizienz ${calculation.efficiency} %',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                ),
                pw.SizedBox(height: 4),
                pw.Wrap(
                  spacing: 14,
                  runSpacing: 2,
                  children: [
                    for (final line in describeSleepEntry(entry))
                      pw.Text(
                        '${line.label}: ${line.value}',
                        style: const pw.TextStyle(fontSize: 9),
                      ),
                  ],
                ),
                if (includeComments && entry.comment.trim().isNotEmpty) ...[
                  pw.SizedBox(height: 4),
                  pw.Text('Notiz: ${entry.comment.trim()}'),
                ],
              ],
            ),
          );
        }),
      ],
    ),
  );

  return document.save();
}

int _average(Iterable<int> values) {
  final list = values.toList();
  return (list.reduce((left, right) => left + right) / list.length).round();
}

/// Roboto statt der eingebauten PDF-Standardschrift: Diese kennt nur
/// westeuropäische Zeichen, und Anführungszeichen wie „…“, Gedankenstriche
/// oder Zeichen in eigenen Notizen fehlten sonst im Bericht. Die Schrift
/// liegt in der App (Apache-Lizenz), es wird nichts nachgeladen.
Future<pw.ThemeData> _reportTheme() async {
  final regular = pw.Font.ttf(
    await rootBundle.load('assets/fonts/Roboto-Regular.ttf'),
  );
  final bold = pw.Font.ttf(await rootBundle.load('assets/fonts/Roboto-Bold.ttf'));
  return pw.ThemeData.withFont(
    base: regular,
    bold: bold,
    italic: regular,
    boldItalic: bold,
  );
}
