import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'sleep_entry.dart';

Future<Uint8List> createSleepReportPdf(
  List<SleepEntry> entries, {
  required bool includeComments,
  required DateTime generatedAt,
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
  final dateFormat = DateFormat('dd.MM.yyyy', 'de_DE');
  final document = pw.Document();

  document.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(36),
      build: (context) => [
        pw.Text(
          'SleepAI - Schlafprotokoll',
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
          'Durchschnittliche protokollierte Schlafdauer: ${formatDuration(averageSleep)}',
        ),
        pw.Text(
          'Durchschnittliche Einschlafzeit: ${formatDuration(averageLatency)}',
        ),
        pw.SizedBox(height: 10),
        pw.Text(
          'Die Werte beruhen auf deinen Einträgen und sind Schätzungen, keine '
          'Diagnose oder medizinische Bewertung.',
          style: const pw.TextStyle(fontSize: 9),
        ),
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
                pw.Text(
                  'Zu Bett: ${entry.bedTime} · geschätzter Schlafbeginn: '
                  '${entry.sleepTime} · Aufgestanden: ${entry.wakeTime}',
                ),
                pw.Text(
                  'Zeit im Bett: ${formatDuration(calculation.timeInBed)} · '
                  'geschätzte Schlafdauer: ${formatDuration(calculation.sleepDuration)} · '
                  'Einschlafzeit: ${formatDuration(calculation.sleepLatency)}',
                ),
                pw.Text(
                  'Wachphasen: ${formatDuration(calculation.midNightAwake)} · '
                  'Bettzeit-Ziel: ${formatBedTarget(entry.bedTargetAtEntry)}',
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
