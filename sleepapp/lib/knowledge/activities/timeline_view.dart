import 'package:material_ui/material_ui.dart';

import '../../app_theme.dart';
import '../activity_frame.dart';
import '../knowledge_model.dart';

class TimelineActivityView extends StatefulWidget {
  const TimelineActivityView({
    super.key,
    required this.activity,
    required this.onCompleted,
  });

  final TimelineActivity activity;
  final VoidCallback onCompleted;

  @override
  State<TimelineActivityView> createState() => _TimelineActivityViewState();
}

class _TimelineActivityViewState extends State<TimelineActivityView> {
  late int _revealed;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _revealed = _initialReveal();
  }

  @override
  void didUpdateWidget(TimelineActivityView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.activity, widget.activity)) {
      _revealed = _initialReveal();
      _completed = false;
    }
  }

  int _initialReveal() => widget.activity.phases.isEmpty ? 0 : 1;

  // The last phase stays visible until the next tap completes the activity.
  void _next() {
    if (_revealed < widget.activity.phases.length) {
      setState(() {
        _revealed++;
      });
      return;
    }
    _complete();
  }

  void _complete() {
    if (_completed) return;
    _completed = true;
    widget.onCompleted();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final theme = Theme.of(context);
    final activity = widget.activity;
    final total = activity.phases.length;
    return ActivityFrame(
      title: activity.title,
      instruction: activity.instruction,
      learningGoal: activity.learningGoal,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (total > 0) ...[
            Text(
              'Phase $_revealed von $total',
              style: theme.textTheme.bodySmall?.copyWith(
                color: palette.textMuted,
              ),
            ),
            for (var i = 0; i < _revealed; i++) ...[
              const SizedBox(height: 12),
              _PhaseCard(
                key: ValueKey(i),
                number: i + 1,
                phase: activity.phases[i],
              ),
            ],
            const SizedBox(height: 16),
          ],
          FilledButton(
            onPressed: _next,
            child: const Text('Nächster Schritt', textAlign: TextAlign.center),
          ),
        ],
      ),
    );
  }
}

class _PhaseCard extends StatelessWidget {
  const _PhaseCard({super.key, required this.number, required this.phase});

  final int number;
  final TimelinePhase phase;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final theme = Theme.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: reduceMotion ? 1 : 0, end: 1),
      duration: const Duration(milliseconds: 500),
      builder: (context, opacity, child) =>
          Opacity(opacity: opacity, child: child),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: palette.surfaceRaised,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: palette.violet.withValues(alpha: 0.25)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: palette.accent.withValues(alpha: 0.15),
                    ),
                    child: SizedBox(
                      width: 28,
                      height: 28,
                      child: Center(
                        child: Text(
                          '$number',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: palette.accent,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      phase.label,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: palette.text,
                        fontWeight: FontWeight.w700,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                phase.explanation,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: palette.text,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 10),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Beispiel',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: palette.accent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        phase.example,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: palette.textMuted,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
