import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import 'course/course_model.dart';
import 'course/sleep_focus.dart';
import 'modules/sleep_course.dart';

/// Zeigt die Schwerpunkte und welche Module dafür besonders wichtig sind.
class FocusCard extends StatelessWidget {
  const FocusCard({super.key, required this.focuses});

  final List<SleepFocus> focuses;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.accent.withValues(alpha: 0.24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            focuses.length > 1 ? 'Deine Schwerpunkte' : 'Dein Schwerpunkt',
            style: TextStyle(
              color: palette.accent,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (focuses.isEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'Aus deinen Antworten ergibt sich noch kein Schwerpunkt. Das macht nichts: Der Kurs passt auch so, und nach deinen ersten Nächten schauen wir gemeinsam ins Tagebuch.',
              style: TextStyle(color: palette.text, height: 1.45),
            ),
          ],
          for (final focus in focuses) ...[
            const SizedBox(height: 10),
            Text(
              focus.label,
              style: TextStyle(
                color: palette.text,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              focus.description,
              style: TextStyle(color: palette.text, height: 1.45),
            ),
            const SizedBox(height: 4),
            Text(
              'Für dich besonders wichtig: ${_modules(focus)}.',
              style: TextStyle(color: palette.textMuted, height: 1.45),
            ),
          ],
        ],
      ),
    );
  }

  static String _modules(SleepFocus focus) => [
    for (final id in focus.stepIds)
      if (sleepCourse.stepById(id) case ModuleStep(:final number, :final title))
        'Modul $number „$title“',
  ].join(' und ');
}
