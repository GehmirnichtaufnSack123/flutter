import 'package:material_ui/material_ui.dart';

import '../../app_theme.dart';
import '../activity_frame.dart';
import '../knowledge_model.dart';
import '../soft_transitions.dart';

/// Ein belastender Gedanke wird gezeigt, dann prüft man mögliche
/// Umformulierungen. Jede gewählte Antwort bleibt mit Erklärung sichtbar,
/// damit man auch die weniger hilfreichen Varianten vergleichen kann.
class ThoughtActivityView extends StatefulWidget {
  const ThoughtActivityView({
    super.key,
    required this.activity,
    required this.onCompleted,
  });

  final ThoughtActivity activity;
  final VoidCallback onCompleted;

  @override
  State<ThoughtActivityView> createState() => _ThoughtActivityViewState();
}

class _ThoughtActivityViewState extends State<ThoughtActivityView> {
  final Set<int> _revealed = {};
  bool _completed = false;

  @override
  void didUpdateWidget(ThoughtActivityView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.activity, widget.activity)) {
      _revealed.clear();
      _completed = false;
    }
  }

  void _reveal(int index) {
    if (_revealed.contains(index)) return;
    setState(() => _revealed.add(index));
    final reframes = widget.activity.reframes;
    // Abgeschlossen, sobald eine hilfreiche Fassung gefunden ist. Falls ein
    // Inhalt keine hilfreiche Fassung enthält, reicht es, alle anzusehen.
    final foundHelpful = _revealed.any((i) => reframes[i].isHelpful);
    if (!_completed && (foundHelpful || _revealed.length == reframes.length)) {
      _completed = true;
      widget.onCompleted();
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final theme = Theme.of(context);
    final activity = widget.activity;
    return ActivityFrame(
      title: activity.title,
      instruction: activity.instruction,
      learningGoal: activity.learningGoal,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            activity.situation,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: palette.text,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          Semantics(
            container: true,
            label: 'Belastender Gedanke',
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: palette.violet.withValues(alpha: 0.12),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(18),
                  topRight: Radius.circular(18),
                  bottomRight: Radius.circular(18),
                  bottomLeft: Radius.circular(4),
                ),
                border: Border.all(color: palette.violet.withValues(alpha: 0.3)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.cloud_outlined, size: 22, color: palette.violet),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '„${activity.thought}“',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: palette.text,
                        fontStyle: FontStyle.italic,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Welche Fassung hilft dir eher weiter?',
            style: theme.textTheme.titleSmall?.copyWith(
              color: palette.text,
              fontWeight: FontWeight.w700,
              height: 1.4,
            ),
          ),
          for (var i = 0; i < activity.reframes.length; i++) ...[
            const SizedBox(height: 10),
            _ReframeTile(
              reframe: activity.reframes[i],
              revealed: _revealed.contains(i),
              onTap: () => _reveal(i),
            ),
          ],
        ],
      ),
    );
  }
}

class _ReframeTile extends StatelessWidget {
  const _ReframeTile({
    required this.reframe,
    required this.revealed,
    required this.onTap,
  });

  final ThoughtReframe reframe;
  final bool revealed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final theme = Theme.of(context);
    final verdict = reframe.isHelpful
        ? 'Hilfreichere Sicht'
        : 'Hält das Grübeln eher am Laufen';
    final accent = reframe.isHelpful ? palette.accent : palette.warning;
    return Semantics(
      container: true,
      button: !revealed,
      child: Material(
        color: revealed ? accent.withValues(alpha: 0.1) : palette.surfaceRaised,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
          side: BorderSide(
            color: revealed ? accent : palette.violet.withValues(alpha: 0.3),
            width: revealed ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          onTap: revealed ? null : onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              child: SoftSize(
                duration: const Duration(milliseconds: 400),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      reframe.text,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: palette.text,
                        height: 1.4,
                      ),
                    ),
                    if (revealed) ...[
                      const SizedBox(height: 8),
                      Semantics(
                        liveRegion: true,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  reframe.isHelpful
                                      ? Icons.check_circle_outline
                                      : Icons.loop,
                                  size: 18,
                                  color: accent,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    verdict,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: palette.text,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              reframe.explanation,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: palette.textMuted,
                                height: 1.45,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
