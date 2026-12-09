import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_theme.dart';
import '../course/check_in_record.dart';
import 'check_in_content.dart';

/// Kursverlauf: alle abgeschlossenen Check-ins, neueste zuerst.
class CheckInHistoryPage extends StatelessWidget {
  const CheckInHistoryPage({super.key, required this.records});

  final List<CheckInRecord> records;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final newestFirst = records.reversed.toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Deine Check-ins')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: newestFirst.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'Noch keine Check-ins. Sie erscheinen hier, sobald du einen abgeschlossen hast.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: palette.textMuted),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 30),
                    itemCount: newestFirst.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) =>
                        CheckInRecordCard(record: newestFirst[index]),
                  ),
          ),
        ),
      ),
    );
  }
}

class CheckInRecordCard extends StatelessWidget {
  const CheckInRecordCard({super.key, required this.record});

  final CheckInRecord record;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final lines = describeCheckIn(record);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.surfaceRaised,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            checkInTitle(record.definitionId),
            style: TextStyle(color: palette.text, fontWeight: FontWeight.w700),
          ),
          Text(
            DateFormat('EEEE, d. MMMM yyyy', 'de_DE').format(record.at),
            style: TextStyle(color: palette.textMuted, fontSize: 12),
          ),
          for (final line in lines) ...[
            const SizedBox(height: 6),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${line.label}: ',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  TextSpan(text: line.value),
                ],
              ),
              style: TextStyle(color: palette.text, height: 1.4),
            ),
          ],
        ],
      ),
    );
  }
}
