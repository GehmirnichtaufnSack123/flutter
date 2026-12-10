import 'package:material_ui/material_ui.dart';

import '../../app_theme.dart';
import '../../sleep_entry.dart';
import '../activity_frame.dart';
import '../knowledge_model.dart';
import '../soft_transitions.dart';

/// Nächte aus mehreren Stationen untereinander auf einer Zeitachse. Frühere
/// Nächte bleiben stehen, damit man vergleichen kann. Schlaf und Wachzeit
/// unterscheiden sich auch in der Höhe, nicht nur in der Farbe.
class NightStagesActivityView extends StatefulWidget {
  const NightStagesActivityView({
    super.key,
    required this.activity,
    required this.onCompleted,
  });

  final NightStagesActivity activity;
  final VoidCallback onCompleted;

  @override
  State<NightStagesActivityView> createState() =>
      _NightStagesActivityViewState();
}

class _NightStagesActivityViewState extends State<NightStagesActivityView> {
  int _revealed = 1;

  List<NightStage> get _stages => widget.activity.stages;

  void _next() {
    setState(() => _revealed++);
    if (_revealed == _stages.length) widget.onCompleted();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final activity = widget.activity;
    final (start, end) = nightStagesAxis(_stages);
    final current = _stages[_revealed - 1];
    return ActivityFrame(
      title: activity.title,
      instruction: activity.instruction,
      learningGoal: activity.learningGoal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            spacing: 16,
            runSpacing: 4,
            children: [
              _LegendItem(color: palette.sleep, height: 16, label: 'Schlaf'),
              _LegendItem(
                color: palette.awake,
                height: 6,
                label: 'wach im Bett',
              ),
              Text(
                'Beispielwerte',
                style: TextStyle(color: palette.textMuted, fontSize: 12),
              ),
            ],
          ),
          SoftSize(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final stage in _stages.take(_revealed))
                  _StageRow(stage: stage, axisStart: start, axisEnd: end),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Semantics(
            liveRegion: true,
            child: SoftSwitcher(
              child: Text(
                current.explanation,
                key: ValueKey(current.label),
                style: TextStyle(color: palette.text, height: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerLeft,
            child: _revealed < _stages.length
                ? FilledButton.tonalIcon(
                    onPressed: _next,
                    icon: const Icon(Icons.arrow_forward, size: 18),
                    label: Text('Weiter zu: ${_stages[_revealed].label}'),
                  )
                : TextButton.icon(
                    onPressed: () => setState(() => _revealed = 1),
                    icon: const Icon(Icons.replay, size: 18),
                    label: const Text('Noch einmal von vorn'),
                  ),
          ),
        ],
      ),
    );
  }
}

/// Minuten seit Mittag, damit Zeiten vor und nach Mitternacht auf einer
/// Achse liegen.
int _minutesSinceNoon(String time) {
  final parts = time.split(':');
  return (int.parse(parts[0]) * 60 + int.parse(parts[1]) - 720) % 1440;
}

String _clock(int minutesSinceNoon) {
  final minutes = (minutesSinceNoon + 720) % 1440;
  String two(int value) => value.toString().padLeft(2, '0');
  return '${minutes ~/ 60}:${two(minutes % 60)}';
}

/// Gemeinsame Zeitachse aller Stationen: frühestes Zubettgehen bis spätestes
/// Aufstehen.
@visibleForTesting
(int, int) nightStagesAxis(List<NightStage> stages) {
  var start = 1440;
  var end = 0;
  for (final stage in stages) {
    final from = _minutesSinceNoon(stage.bedTime);
    final to = from + stage.minutesInBed;
    if (from < start) start = from;
    if (to > end) end = to;
  }
  return (start, end);
}

class _StageRow extends StatelessWidget {
  const _StageRow({
    required this.stage,
    required this.axisStart,
    required this.axisEnd,
  });

  final NightStage stage;
  final int axisStart;
  final int axisEnd;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final from = _minutesSinceNoon(stage.bedTime);
    final to = from + stage.minutesInBed;
    final asleep = formatDuration(stage.minutesAsleep);
    final awake = formatDuration(stage.minutesInBed - stage.minutesAsleep);
    final times = '${_clock(from)} bis ${_clock(to)} Uhr';
    return Semantics(
      container: true,
      label:
          '${stage.label}: im Bett von $times, $asleep Schlaf, $awake wach im Bett',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.only(top: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 12,
              children: [
                Text(
                  stage.label,
                  style: TextStyle(
                    color: palette.text,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  times,
                  style: TextStyle(color: palette.textMuted, fontSize: 13),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Container(
              height: 34,
              decoration: BoxDecoration(
                color: palette.surfaceRaised,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  if (from > axisStart) Spacer(flex: from - axisStart),
                  for (final (i, minutes) in stage.segments.indexed)
                    if (minutes > 0)
                      Expanded(
                        flex: minutes,
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 1),
                          height: i.isOdd ? 26 : 8,
                          decoration: BoxDecoration(
                            color: i.isOdd ? palette.sleep : palette.awake,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                  if (to < axisEnd) Spacer(flex: axisEnd - to),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '$asleep Schlaf · $awake wach im Bett',
              style: TextStyle(color: palette.text, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.color,
    required this.height,
    required this.label,
  });

  final Color color;
  final double height;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Container(
              width: 18,
              height: height,
              margin: const EdgeInsets.only(right: 6),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          TextSpan(text: label),
        ],
      ),
      style: TextStyle(color: context.sleepPalette.textMuted, fontSize: 12),
    );
  }
}
