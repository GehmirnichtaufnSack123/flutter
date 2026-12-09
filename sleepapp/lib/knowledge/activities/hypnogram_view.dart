import 'package:material_ui/material_ui.dart';

import '../../app_theme.dart';
import '../activity_frame.dart';
import '../knowledge_model.dart';
import '../soft_transitions.dart';

const double _labelWidth = 84;
const double _laneHeight = 48;
const double _plotRightInset = 6;
const List<SleepStage> _lanes = [
  SleepStage.awake,
  SleepStage.rem,
  SleepStage.light,
  SleepStage.deep,
];

class HypnogramActivityView extends StatefulWidget {
  const HypnogramActivityView({
    super.key,
    required this.activity,
    required this.onCompleted,
  });

  final HypnogramActivity activity;
  final VoidCallback onCompleted;

  @override
  State<HypnogramActivityView> createState() => _HypnogramActivityViewState();
}

class _HypnogramActivityViewState extends State<HypnogramActivityView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  final Set<int> _open = <int>{};
  final Set<int> _seen = <int>{};
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _controller.stop();
    }
  }

  @override
  void didUpdateWidget(HypnogramActivityView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.activity, widget.activity)) {
      _controller.stop();
      _controller.value = 0;
      _open.clear();
      _seen.clear();
      _completed = false;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _play() {
    if (_controller.value >= 1) {
      _controller.forward(from: 0);
    } else {
      _controller.forward();
    }
    setState(() {});
  }

  void _pause() {
    _controller.stop();
    setState(() {});
  }

  void _replay() {
    _controller.forward(from: 0);
    setState(() {});
  }

  void _toggle(int index) {
    setState(() {
      if (!_open.remove(index)) {
        _open.add(index);
        _seen.add(index);
      }
    });
    if (!_completed && _seen.length >= widget.activity.stageNotes.length) {
      _completed = true;
      widget.onCompleted();
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final theme = Theme.of(context);
    final activity = widget.activity;
    final notes = activity.stageNotes;
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final summary = _nightSummary(activity.nightStages);
    var highlightMask = 0;
    for (final index in _open) {
      highlightMask |= 1 << notes[index].stage.index;
    }
    return ActivityFrame(
      title: activity.title,
      instruction: activity.instruction,
      learningGoal: activity.learningGoal,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final playing = _controller.isAnimating;
              final started = playing || _controller.value > 0;
              return _NightPanel(
                stages: activity.nightStages,
                summary: summary,
                markerFraction: reduceMotion || !started
                    ? null
                    : _controller.value,
                highlightMask: highlightMask,
                playing: playing,
                atEnd: _controller.value >= 1,
                reduceMotion: reduceMotion,
                onPlay: _play,
                onPause: _pause,
                onReplay: _replay,
              );
            },
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < notes.length; i++)
                FilterChip(
                  label: Text(notes[i].title),
                  selected: _open.contains(i),
                  onSelected: (_) => _toggle(i),
                  showCheckmark: true,
                  checkmarkColor: palette.accent,
                  selectedColor: palette.accent.withValues(alpha: 0.18),
                  backgroundColor: palette.surface,
                  side: BorderSide(
                    color: _open.contains(i)
                        ? palette.accent
                        : palette.violet.withValues(alpha: 0.35),
                  ),
                  labelStyle: theme.textTheme.labelLarge?.copyWith(
                    color: palette.text,
                  ),
                ),
            ],
          ),
          SoftSize(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < notes.length; i++)
                  if (_open.contains(i))
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: _NoteCard(
                        note: notes[i],
                        color: _stageColor(palette, notes[i].stage),
                      ),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _stageName(SleepStage stage) {
  return switch (stage) {
    SleepStage.awake => 'Wach',
    SleepStage.light => 'Leichtschlaf',
    SleepStage.deep => 'Tiefschlaf',
    SleepStage.rem => 'REM-Schlaf',
  };
}

// Follows the enum order of the stages: awake, sleep, bed, accent.
Color _stageColor(SleepPalette palette, SleepStage stage) {
  return switch (stage) {
    SleepStage.awake => palette.awake,
    SleepStage.light => palette.sleep,
    SleepStage.deep => palette.bed,
    SleepStage.rem => palette.accent,
  };
}

bool _isHighlighted(int mask, SleepStage stage) {
  return (mask & (1 << stage.index)) != 0;
}

int _columnAt(double fraction, int count) {
  final column = (fraction * count).floor();
  return column >= count ? count - 1 : column;
}

class _StageRun {
  const _StageRun(this.stage, this.start, this.end);

  final SleepStage stage;
  final int start;
  final int end;
}

// Merges neighbouring columns with the same stage; `end` is exclusive.
List<_StageRun> _runsOf(List<SleepStage> stages) {
  final runs = <_StageRun>[];
  var start = 0;
  for (var i = 1; i <= stages.length; i++) {
    if (i == stages.length || stages[i] != stages[start]) {
      runs.add(_StageRun(stages[start], start, i));
      start = i;
    }
  }
  return runs;
}

String _nightSummary(List<SleepStage> stages) {
  if (stages.isEmpty) return 'Für diese Nacht liegen keine Daten vor.';
  final names = [for (final run in _runsOf(stages)) _stageName(run.stage)];
  final changes = names.length - 1;
  if (changes == 0) {
    return 'Die Nacht hat keinen Stufenwechsel; sie bleibt bei ${names.first}.';
  }
  final changeText = changes == 1
      ? 'einen Stufenwechsel'
      : '$changes Stufenwechsel';
  final beginning = names.length <= 7
      ? names.sublist(0, names.length - 1)
      : names.sublist(0, 6);
  return 'Die Nacht hat $changeText; sie beginnt mit '
      '${beginning.join(', ')} und endet mit ${names.last}.';
}

class _NightPanel extends StatelessWidget {
  const _NightPanel({
    required this.stages,
    required this.summary,
    required this.markerFraction,
    required this.highlightMask,
    required this.playing,
    required this.atEnd,
    required this.reduceMotion,
    required this.onPlay,
    required this.onPause,
    required this.onReplay,
  });

  final List<SleepStage> stages;
  final String summary;
  final double? markerFraction;
  final int highlightMask;
  final bool playing;
  final bool atEnd;
  final bool reduceMotion;
  final VoidCallback onPlay;
  final VoidCallback onPause;
  final VoidCallback onReplay;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final theme = Theme.of(context);
    final fraction = markerFraction;
    final axisStyle = theme.textTheme.bodySmall?.copyWith(
      color: palette.textMuted,
    );
    final statusText = fraction == null || stages.isEmpty
        ? 'Tippe auf „Nacht abspielen“, um die Markierung langsam über die Nacht wandern zu lassen.'
        : 'Aktuelle Stufe: ${_stageName(stages[_columnAt(fraction, stages.length)])}';
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _HypnogramChart(
          stages: stages,
          summary: summary,
          markerFraction: fraction,
          highlightMask: highlightMask,
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.only(left: _labelWidth),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 12,
            runSpacing: 2,
            children: [
              Text('Anfang der Nacht', style: axisStyle),
              Text('Ende der Nacht', style: axisStyle),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (reduceMotion)
          ExcludeSemantics(
            child: Text(
              summary,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: palette.text,
                height: 1.5,
              ),
            ),
          )
        else ...[
          Text(
            statusText,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: fraction == null ? palette.textMuted : palette.text,
              fontWeight: fraction == null ? FontWeight.w400 : FontWeight.w600,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: playing || atEnd ? null : onPlay,
                icon: const Icon(Icons.play_arrow),
                label: const Text('Nacht abspielen'),
              ),
              OutlinedButton.icon(
                onPressed: playing ? onPause : null,
                icon: const Icon(Icons.pause),
                label: const Text('Pause'),
              ),
              OutlinedButton.icon(
                onPressed: fraction == null ? null : onReplay,
                icon: const Icon(Icons.replay),
                label: const Text('Wiederholen'),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _HypnogramChart extends StatelessWidget {
  const _HypnogramChart({
    required this.stages,
    required this.summary,
    required this.markerFraction,
    required this.highlightMask,
  });

  final List<SleepStage> stages;
  final String summary;
  final double? markerFraction;
  final int highlightMask;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    return Semantics(
      label: summary,
      image: true,
      child: ExcludeSemantics(
        child: SizedBox(
          height: _laneHeight * 4,
          width: double.infinity,
          child: Stack(
            children: [
              Positioned.fill(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _HypnogramPainter(
                      stages: stages,
                      palette: palette,
                      markerFraction: markerFraction,
                      highlightMask: highlightMask,
                    ),
                  ),
                ),
              ),
              for (var lane = 0; lane < _lanes.length; lane++)
                Positioned(
                  left: 0,
                  top: lane * _laneHeight,
                  width: _labelWidth - _plotRightInset,
                  height: _laneHeight,
                  child: _LaneLabel(
                    stage: _lanes[lane],
                    highlighted: _isHighlighted(highlightMask, _lanes[lane]),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LaneLabel extends StatelessWidget {
  const _LaneLabel({required this.stage, required this.highlighted});

  final SleepStage stage;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final theme = Theme.of(context);
    return Align(
      alignment: Alignment.centerLeft,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          _stageName(stage),
          style: theme.textTheme.bodySmall?.copyWith(
            color: highlighted ? palette.text : palette.textMuted,
            fontWeight: highlighted ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _HypnogramPainter extends CustomPainter {
  const _HypnogramPainter({
    required this.stages,
    required this.palette,
    required this.markerFraction,
    required this.highlightMask,
  });

  final List<SleepStage> stages;
  final SleepPalette palette;
  final double? markerFraction;
  final int highlightMask;

  @override
  void paint(Canvas canvas, Size size) {
    const plotLeft = _labelWidth;
    final plotRight = size.width - _plotRightInset;
    final plotWidth = plotRight - plotLeft;
    if (stages.isEmpty || plotWidth <= 0) return;

    final laneHeight = size.height / _lanes.length;
    final columnWidth = plotWidth / stages.length;
    double laneCenter(SleepStage stage) {
      return _lanes.indexOf(stage) * laneHeight + laneHeight / 2;
    }

    for (var lane = 0; lane < _lanes.length; lane++) {
      final stage = _lanes[lane];
      if (_isHighlighted(highlightMask, stage)) {
        canvas.drawRect(
          Rect.fromLTWH(0, lane * laneHeight, size.width, laneHeight),
          Paint()..color = _stageColor(palette, stage).withValues(alpha: 0.14),
        );
      }
    }

    final separator = Paint()
      ..color = palette.violet.withValues(alpha: 0.15)
      ..strokeWidth = 1;
    for (var lane = 1; lane < _lanes.length; lane++) {
      final y = lane * laneHeight;
      canvas.drawLine(Offset(plotLeft, y), Offset(plotRight, y), separator);
    }

    final runs = _runsOf(stages);
    final connector = Paint()
      ..color = palette.textMuted.withValues(alpha: 0.55)
      ..strokeWidth = 1.5;
    for (var i = 1; i < runs.length; i++) {
      final x = plotLeft + runs[i].start * columnWidth;
      canvas.drawLine(
        Offset(x, laneCenter(runs[i - 1].stage)),
        Offset(x, laneCenter(runs[i].stage)),
        connector,
      );
    }

    final segment = Paint()
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;
    for (final run in runs) {
      segment.color = _stageColor(palette, run.stage);
      final y = laneCenter(run.stage);
      final startX = plotLeft + run.start * columnWidth + 3.5;
      final endX = plotLeft + run.end * columnWidth - 3.5;
      if (endX > startX) {
        canvas.drawLine(Offset(startX, y), Offset(endX, y), segment);
      } else {
        canvas.drawCircle(Offset((startX + endX) / 2, y), 3.5, segment);
      }
    }

    final axis = Paint()
      ..color = palette.textMuted.withValues(alpha: 0.6)
      ..strokeWidth = 1.5;
    final axisY = size.height - 1;
    canvas.drawLine(Offset(plotLeft, axisY), Offset(plotRight, axisY), axis);
    canvas.drawLine(Offset(plotLeft, axisY - 6), Offset(plotLeft, axisY), axis);
    canvas.drawLine(
      Offset(plotRight, axisY - 6),
      Offset(plotRight, axisY),
      axis,
    );

    final fraction = markerFraction;
    if (fraction == null) return;
    final column = _columnAt(fraction, stages.length);
    final x = plotLeft + fraction * plotWidth;
    canvas.drawRect(
      Rect.fromLTRB(
        plotLeft + column * columnWidth,
        0,
        plotLeft + (column + 1) * columnWidth,
        size.height,
      ),
      Paint()..color = palette.accent.withValues(alpha: 0.12),
    );
    canvas.drawLine(
      Offset(x, 0),
      Offset(x, size.height),
      Paint()
        ..color = palette.text.withValues(alpha: 0.7)
        ..strokeWidth = 2,
    );
    final dot = Offset(x, laneCenter(stages[column]));
    canvas.drawCircle(dot, 7, Paint()..color = palette.surface);
    canvas.drawCircle(
      dot,
      7,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = palette.text,
    );
  }

  @override
  bool shouldRepaint(_HypnogramPainter oldDelegate) {
    return oldDelegate.stages != stages ||
        !identical(oldDelegate.palette, palette) ||
        oldDelegate.markerFraction != markerFraction ||
        oldDelegate.highlightMask != highlightMask;
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({required this.note, required this.color});

  final StageNote note;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final theme = Theme.of(context);
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: palette.surfaceRaised,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.6)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                Text(
                  note.title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: palette.text,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              note.explanation,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: palette.text,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
