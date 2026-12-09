import 'package:material_ui/material_ui.dart';

import '../../app_theme.dart';
import '../activity_frame.dart';
import '../knowledge_model.dart';

const _fallbackSeconds = 4;
const _minCircleScale = 0.55;
const _maxCircleWidth = 200.0;

class GuidedExerciseActivityView extends StatefulWidget {
  const GuidedExerciseActivityView({
    super.key,
    required this.activity,
    required this.onCompleted,
  });

  final GuidedExerciseActivity activity;
  final VoidCallback onCompleted;

  @override
  State<GuidedExerciseActivityView> createState() =>
      _GuidedExerciseActivityViewState();
}

class _GuidedExerciseActivityViewState
    extends State<GuidedExerciseActivityView> {
  int _index = 0;
  int _revision = 0;
  bool _completed = false;

  @override
  void didUpdateWidget(GuidedExerciseActivityView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.activity, widget.activity)) {
      _index = 0;
      _revision++;
      _completed = false;
    }
  }

  int get _rounds => widget.activity.rounds < 1 ? 1 : widget.activity.rounds;

  // Each round repeats the whole step sequence.
  List<GuidedStep> _sequence() {
    final steps = widget.activity.steps;
    return [for (var round = 0; round < _rounds; round++) ...steps];
  }

  void _next(int length) {
    if (_index + 1 < length) {
      setState(() {
        _index++;
        _revision++;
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

  String _progressLabel(int stepsPerRound) {
    final stepText = 'Schritt ${_index % stepsPerRound + 1} von $stepsPerRound';
    if (_rounds < 2) return stepText;
    final round = _index ~/ stepsPerRound + 1;
    return 'Runde $round von $_rounds · $stepText';
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final theme = Theme.of(context);
    final activity = widget.activity;
    final sequence = _sequence();
    final step = sequence.isEmpty ? null : sequence[_index];
    return ActivityFrame(
      title: activity.title,
      instruction: activity.instruction,
      learningGoal: activity.learningGoal,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (step != null) ...[
            Text(
              _progressLabel(activity.steps.length),
              style: theme.textTheme.bodySmall?.copyWith(
                color: palette.textMuted,
              ),
            ),
            const SizedBox(height: 16),
            if (step.motion != BreathMotion.none) ...[
              _BreathCircle(
                key: ValueKey(_revision),
                motion: step.motion,
                seconds: step.seconds,
              ),
              const SizedBox(height: 16),
            ],
            Text(
              step.label,
              style: theme.textTheme.titleSmall?.copyWith(
                color: palette.text,
                fontWeight: FontWeight.w700,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              step.instruction,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: palette.text,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
          ],
          FilledButton(
            onPressed: () => _next(sequence.length),
            child: const Text('Nächster Schritt', textAlign: TextAlign.center),
          ),
        ],
      ),
    );
  }
}

class _BreathCircle extends StatelessWidget {
  const _BreathCircle({super.key, required this.motion, required this.seconds});

  final BreathMotion motion;
  final int seconds;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final expanding = motion == BreathMotion.expand;
    final endScale = expanding ? 1.0 : _minCircleScale;
    final startScale = expanding ? _minCircleScale : 1.0;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return ExcludeSemantics(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxCircleWidth),
          child: AspectRatio(
            aspectRatio: 1,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(
                begin: reduceMotion ? endScale : startScale,
                end: endScale,
              ),
              duration: Duration(
                seconds: seconds > 0 ? seconds : _fallbackSeconds,
              ),
              builder: (context, scale, child) =>
                  Transform.scale(scale: scale, child: child),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: palette.sleep.withValues(alpha: 0.2),
                  border: Border.all(color: palette.sleep, width: 2),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
