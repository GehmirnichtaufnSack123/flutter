import 'package:material_ui/material_ui.dart';

import '../../app_theme.dart';
import '../../sleep_entry.dart';
import '../activity_frame.dart';
import '../knowledge_model.dart';
import '../sleep_window_diary.dart';

/// Zeigt, wie sich die Schlafeffizienz verändert, wenn die Zeit im Bett näher
/// an die tatsächliche Schlafdauer rückt. Liegt ein [diary] mit eigenen
/// Nächten vor, kann man zwischen Beispiel und eigenen Daten wechseln.
///
/// Vereinfachung für die Übung: Die Schlafdauer bleibt beim Verkürzen gleich,
/// solange sie ins Fenster passt. In der Praxis wird Schlaf meist erst nach
/// einigen Tagen dichter (AWMF S3 Insomnie 2025, Kap. Bettzeitrestriktion).
// TODO(fachlich): Didaktische Vereinfachung prüfen lassen.
class SleepWindowActivityView extends StatefulWidget {
  const SleepWindowActivityView({
    super.key,
    required this.activity,
    required this.onCompleted,
    this.diary,
  });

  final SleepWindowActivity activity;
  final VoidCallback onCompleted;
  final SleepWindowDiary? diary;

  @override
  State<SleepWindowActivityView> createState() =>
      _SleepWindowActivityViewState();
}

class _SleepWindowActivityViewState extends State<SleepWindowActivityView> {
  late bool _useOwnData;
  late int _window;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _reset();
  }

  @override
  void didUpdateWidget(SleepWindowActivityView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.activity, widget.activity)) {
      _reset();
      _completed = false;
    } else if (widget.diary == null && _useOwnData) {
      _useOwnData = false;
      _window = _initialWindow();
    }
  }

  void _reset() {
    _useOwnData = widget.diary != null;
    _window = _initialWindow();
  }

  int get _bedMinutes => _useOwnData
      ? widget.diary!.averageBedMinutes
      : widget.activity.bedMinutes;

  int get _sleepMinutes => _useOwnData
      ? widget.diary!.averageSleepMinutes
      : widget.activity.sleepMinutes;

  int get _minWindow => minimumBedTargetMinutes;

  // Obergrenze ist die bisherige Bettzeit, aufgerundet auf 15 Minuten,
  // mindestens ein Schritt über der Untergrenze, damit der Regler bedienbar ist.
  int get _maxWindow {
    final rounded =
        ((_bedMinutes + bedTargetStepMinutes - 1) ~/ bedTargetStepMinutes) *
        bedTargetStepMinutes;
    return rounded > _minWindow ? rounded : _minWindow + bedTargetStepMinutes;
  }

  int _initialWindow() => _maxWindow;

  int get _suggestedWindow => sleepWindowStartFor(_sleepMinutes);

  void _setWindow(double value) {
    final snapped =
        (value / bedTargetStepMinutes).round() * bedTargetStepMinutes;
    if (snapped == _window) return;
    setState(() => _window = snapped);
    if (!_completed) {
      _completed = true;
      widget.onCompleted();
    }
  }

  void _setSource(bool own) {
    if (own == _useOwnData) return;
    setState(() {
      _useOwnData = own;
      _window = _initialWindow();
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final theme = Theme.of(context);
    final activity = widget.activity;
    final window = _window.clamp(_minWindow, _maxWindow);
    final sleep = _sleepMinutes < window ? _sleepMinutes : window;
    final efficiency = window > 0 ? (sleep / window * 100).round() : 0;
    final awakeInBed = window - sleep;
    final suggested = _suggestedWindow;
    final steps = (_maxWindow - _minWindow) ~/ bedTargetStepMinutes;
    return ActivityFrame(
      title: activity.title,
      instruction: activity.instruction,
      learningGoal: activity.learningGoal,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.diary != null) ...[
            SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: false, label: Text('Beispiel')),
                ButtonSegment(value: true, label: Text('Meine Nächte')),
              ],
              selected: {_useOwnData},
              onSelectionChanged: (selection) => _setSource(selection.first),
            ),
            const SizedBox(height: 14),
          ],
          Text(
            _useOwnData
                ? 'In deinen letzten ${widget.diary!.nights} Nächten lagst du '
                      'im Schnitt ${formatDuration(_bedMinutes)} im Bett und '
                      'hast etwa ${formatDuration(_sleepMinutes)} geschlafen.'
                : activity.scenario,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: palette.text,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          _WindowBars(
            window: window,
            sleep: sleep,
            maxMinutes: _maxWindow,
          ),
          const SizedBox(height: 12),
          Semantics(
            liveRegion: true,
            child: Text(
              'Zeit im Bett: ${formatDuration(window)} · '
              'Schlaf: ${formatDuration(sleep)} · '
              'wach im Bett: ${formatDuration(awakeInBed)}\n'
              'Schlafeffizienz: $efficiency %',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: palette.text,
                fontWeight: FontWeight.w600,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Slider(
            value: window.toDouble(),
            min: _minWindow.toDouble(),
            max: _maxWindow.toDouble(),
            divisions: steps,
            label: formatBedTarget(window),
            semanticFormatterCallback: (value) =>
                'Zeit im Bett ${formatBedTarget(value.round())}',
            onChanged: _setWindow,
          ),
          // Flexibel, damit große Schrift nicht überläuft.
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Flexible(
                child: Text(
                  formatBedTarget(_minWindow),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: palette.textMuted,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  formatBedTarget(_maxWindow),
                  textAlign: TextAlign.end,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: palette.textMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: palette.surfaceRaised,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: palette.violet.withValues(alpha: 0.25)),
            ),
            child: Text(
              'Ein möglicher Start für das Schlaffenster wäre '
              '${formatBedTarget(suggested)}: die durchschnittliche '
              'Schlafdauer, auf 15 Minuten gerundet. Weniger als '
              '${formatBedTarget(minimumBedTargetMinutes)} sind es nie. '
              'Das Ziel legst du selbst fest; SleepAI ändert es nicht von '
              'allein.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: palette.text,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Zwei Balken: Zeit im Bett und darin enthaltener Schlaf. Die Werte stehen
/// zusätzlich als Text unter den Balken; die Grafik ist für Screenreader
/// mit einer Beschreibung versehen.
class _WindowBars extends StatelessWidget {
  const _WindowBars({
    required this.window,
    required this.sleep,
    required this.maxMinutes,
  });

  final int window;
  final int sleep;
  final int maxMinutes;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final duration = MediaQuery.of(context).disableAnimations
        ? Duration.zero
        : const Duration(milliseconds: 400);
    final windowShare = maxMinutes > 0 ? window / maxMinutes : 0.0;
    final sleepShare = window > 0 ? sleep / window : 0.0;
    return Semantics(
      image: true,
      label:
          'Balken: ${formatDuration(window)} im Bett, davon '
          '${formatDuration(sleep)} Schlaf.',
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final full = constraints.maxWidth;
                return AnimatedContainer(
                  duration: duration,
                  curve: Curves.easeInOut,
                  height: 34,
                  width: full * windowShare,
                  decoration: BoxDecoration(
                    color: palette.bed.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: sleepShare,
                    heightFactor: 1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: palette.sleep,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 14,
              children: [
                _Legend(color: palette.sleep, label: 'Schlaf'),
                _Legend(
                  color: palette.bed.withValues(alpha: 0.35),
                  label: 'wach im Bett',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(color: palette.textMuted),
          ),
        ),
      ],
    );
  }
}
