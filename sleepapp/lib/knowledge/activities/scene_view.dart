import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app_theme.dart';
import '../activity_frame.dart';
import '../knowledge_model.dart';

class SceneActivityView extends StatefulWidget {
  const SceneActivityView({
    super.key,
    required this.activity,
    required this.onCompleted,
  });

  final SceneActivity activity;
  final VoidCallback onCompleted;

  @override
  State<SceneActivityView> createState() => _SceneActivityViewState();
}

class _SceneActivityViewState extends State<SceneActivityView> {
  int _index = 0;
  int _revision = 0;
  bool _completed = false;

  @override
  void didUpdateWidget(SceneActivityView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.activity, widget.activity)) {
      _index = 0;
      _revision++;
      _completed = false;
    }
  }

  void _next() {
    if (_index + 1 < widget.activity.beats.length) {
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

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final theme = Theme.of(context);
    final activity = widget.activity;
    final total = activity.beats.length;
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
              'Szene ${_index + 1} von $total',
              style: theme.textTheme.bodySmall?.copyWith(
                color: palette.textMuted,
              ),
            ),
            const SizedBox(height: 10),
            _SceneBeatView(
              key: ValueKey(_revision),
              beat: activity.beats[_index],
            ),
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

class _SceneBeatView extends StatelessWidget {
  const _SceneBeatView({super.key, required this.beat});

  final SceneBeat beat;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final theme = Theme.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final clockTime = beat.clockTime;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: reduceMotion ? 1 : 0, end: 1),
      duration: const Duration(milliseconds: 500),
      builder: (context, opacity, child) =>
          Opacity(opacity: opacity, child: child),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ScenePicture(place: beat.place),
          if (clockTime != null) ...[
            const SizedBox(height: 12),
            Text(
              clockTime,
              style: theme.textTheme.titleMedium?.copyWith(
                color: palette.accent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Text(
            beat.narration,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: palette.text,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _ScenePicture extends StatelessWidget {
  const _ScenePicture({required this.place});

  final ScenePlace place;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    return ExcludeSemantics(
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: palette.surfaceRaised,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: palette.violet.withValues(alpha: 0.25)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: CustomPaint(
              painter: _ScenePainter(place: place, palette: palette),
            ),
          ),
        ),
      ),
    );
  }
}

class _ScenePainter extends CustomPainter {
  const _ScenePainter({required this.place, required this.palette});

  final ScenePlace place;
  final SleepPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    switch (place) {
      case ScenePlace.bedAwake:
        _paintBed(canvas, size);
        canvas.drawCircle(
          Offset(w * 0.8, h * 0.26),
          h * 0.12,
          Paint()..color = palette.awake.withValues(alpha: 0.7),
        );
        break;
      case ScenePlace.bedSleepy:
        _paintBed(canvas, size);
        canvas.drawArc(
          Rect.fromCircle(center: Offset(w * 0.8, h * 0.3), radius: h * 0.14),
          math.pi,
          math.pi,
          true,
          Paint()..color = palette.sleep.withValues(alpha: 0.45),
        );
        break;
      case ScenePlace.bedAsleep:
        _paintBed(canvas, size);
        _paintCrescent(canvas, Offset(w * 0.8, h * 0.28), h * 0.14);
        break;
      case ScenePlace.chairDimLight:
        _paintChair(canvas, size);
        break;
    }
  }

  void _paintBed(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.12, h * 0.58, w * 0.76, h * 0.16),
        Radius.circular(h * 0.05),
      ),
      Paint()..color = palette.bed,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.2, h * 0.46, w * 0.22, h * 0.12),
        Radius.circular(h * 0.06),
      ),
      Paint()..color = palette.textMuted.withValues(alpha: 0.3),
    );
  }

  void _paintCrescent(Canvas canvas, Offset center, double radius) {
    final outer = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius));
    final inner = Path()
      ..addOval(
        Rect.fromCircle(
          center: center.translate(radius * 0.45, -radius * 0.3),
          radius: radius * 0.85,
        ),
      );
    canvas.drawPath(
      Path.combine(PathOperation.difference, outer, inner),
      Paint()..color = palette.sleep.withValues(alpha: 0.8),
    );
  }

  void _paintChair(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final lamp = Offset(w * 0.2, h * 0.24);
    canvas.drawCircle(
      lamp,
      h * 0.3,
      Paint()..color = palette.warning.withValues(alpha: 0.12),
    );
    canvas.drawCircle(
      lamp,
      h * 0.08,
      Paint()..color = palette.warning.withValues(alpha: 0.6),
    );
    final chair = Paint()..color = palette.bed;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.38, h * 0.3, w * 0.09, h * 0.42),
        Radius.circular(h * 0.04),
      ),
      chair,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.38, h * 0.6, w * 0.3, h * 0.1),
        Radius.circular(h * 0.04),
      ),
      chair,
    );
    canvas
      ..drawRect(Rect.fromLTWH(w * 0.41, h * 0.7, w * 0.04, h * 0.2), chair)
      ..drawRect(Rect.fromLTWH(w * 0.63, h * 0.7, w * 0.04, h * 0.2), chair);
  }

  @override
  bool shouldRepaint(covariant _ScenePainter oldDelegate) =>
      oldDelegate.place != place || oldDelegate.palette != palette;
}
