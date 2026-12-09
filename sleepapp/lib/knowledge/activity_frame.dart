import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';

class ActivityFrame extends StatelessWidget {
  const ActivityFrame({
    super.key,
    required this.title,
    required this.instruction,
    required this.learningGoal,
    required this.child,
  });

  final String title;
  final String instruction;

  /// Steht sichtbar über der Übung, damit klar ist, wozu sie dient.
  final String learningGoal;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.violet.withValues(alpha: 0.2)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                color: palette.text,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Semantics(
              label: 'Lernziel: $learningGoal',
              excludeSemantics: true,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Icon(Icons.flag_outlined, size: 16, color: palette.accent),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      learningGoal,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: palette.accent,
                        fontWeight: FontWeight.w600,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              instruction,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: palette.textMuted,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}
