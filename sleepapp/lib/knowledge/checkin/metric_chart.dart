import 'package:material_ui/material_ui.dart';

import '../../app_theme.dart';
import 'diary_metrics.dart';

const List<String> _weekdays = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];

/// „Mo“ für die Nacht, die am Montagabend beginnt.
String nightWeekday(String date) {
  final day = DateTime.tryParse(date);
  return day == null ? '' : _weekdays[day.weekday - 1];
}

/// „Nacht vom Mo, 8.12.“
String nightLabel(String date) {
  final day = DateTime.tryParse(date);
  if (day == null) return date;
  return 'Nacht vom ${_weekdays[day.weekday - 1]}, ${day.day}.${day.month}.';
}

/// Kleines Balkendiagramm einer Kennzahl: ein Balken je Nacht, eine Linie
/// für den Durchschnitt der Vergleichswoche. Eine Datenreihe, deshalb ohne
/// Legende; der Titel benennt sie. Jeder Balken hat einen Tooltip, das
/// ganze Diagramm eine Textfassung, und die Werte lassen sich als Liste
/// zeigen.
class MetricChart extends StatefulWidget {
  const MetricChart({super.key, required this.comparison, required this.sentence});

  final MetricComparison comparison;

  /// Ellis Satz zur Kennzahl; steht sichtbar unter dem Diagramm.
  final String sentence;

  @override
  State<MetricChart> createState() => _MetricChartState();
}

class _MetricChartState extends State<MetricChart> {
  bool _asList = false;

  double get _scaleMax {
    final comparison = widget.comparison;
    return switch (comparison.metric) {
      DiaryMetric.efficiency => 100,
      DiaryMetric.quality => 5,
      _ => [
            ...comparison.nights.map((night) => night.value),
            ?comparison.baselineAverage,
            30,
          ].reduce((a, b) => a > b ? a : b) *
          1.15,
    };
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final comparison = widget.comparison;
    final metric = comparison.metric;
    final baseline = comparison.baselineAverage;
    final values = [
      for (final night in comparison.nights)
        '${nightWeekday(night.date)} ${formatMetric(metric, night.value)}',
    ].join(', ');
    final description =
        '${metric.label}, letzte ${comparison.nights.length} Nächte: $values. '
        'Durchschnitt ${formatMetric(metric, comparison.recentAverage)}'
        '${baseline == null ? '' : ', zu Beginn ${formatMetric(metric, baseline)}'}.';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.surfaceRaised,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  metric.label,
                  style: TextStyle(color: palette.text, fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                'Ø ${formatMetric(metric, comparison.recentAverage)}',
                style: TextStyle(color: palette.text, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (_asList)
            _ValueList(comparison: comparison)
          else
            Semantics(
              label: description,
              excludeSemantics: true,
              child: _Bars(comparison: comparison, scaleMax: _scaleMax),
            ),
          const SizedBox(height: 8),
          Text(widget.sentence, style: TextStyle(color: palette.text, height: 1.45)),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => setState(() => _asList = !_asList),
              child: Text(_asList ? 'Als Diagramm zeigen' : 'Werte als Liste'),
            ),
          ),
        ],
      ),
    );
  }
}

class _Bars extends StatelessWidget {
  const _Bars({required this.comparison, required this.scaleMax});

  final MetricComparison comparison;
  final double scaleMax;

  static const double _height = 88;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final metric = comparison.metric;
    final baseline = comparison.baselineAverage;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: _height,
          child: Stack(
            children: [
              // Recessive Grundlinie.
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(height: 1, color: palette.textMuted.withValues(alpha: 0.35)),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final night in comparison.nights)
                    Expanded(
                      child: Tooltip(
                        message: '${nightLabel(night.date)}: ${formatMetric(metric, night.value)}',
                        child: Padding(
                          // 2 px Abstand zwischen den Balken.
                          padding: const EdgeInsets.symmetric(horizontal: 1),
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: FractionallySizedBox(
                              widthFactor: 0.6,
                              child: Container(
                                height: (night.value / scaleMax * _height)
                                    .clamp(2, _height)
                                    .toDouble(),
                                decoration: BoxDecoration(
                                  color: palette.accent,
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(4),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              if (baseline != null)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: (baseline / scaleMax * _height).clamp(0, _height - 2),
                  child: IgnorePointer(
                    child: Container(height: 2, color: palette.text.withValues(alpha: 0.55)),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            for (final night in comparison.nights)
              Expanded(
                child: Text(
                  nightWeekday(night.date),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: palette.textMuted, fontSize: 11),
                ),
              ),
          ],
        ),
        if (baseline != null) ...[
          const SizedBox(height: 4),
          Row(
            children: [
              Container(width: 14, height: 2, color: palette.text.withValues(alpha: 0.55)),
              const SizedBox(width: 6),
              Text(
                'Zu Beginn Ø ${formatMetric(metric, baseline)}',
                style: TextStyle(color: palette.textMuted, fontSize: 12),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _ValueList extends StatelessWidget {
  const _ValueList({required this.comparison});

  final MetricComparison comparison;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final metric = comparison.metric;
    final baseline = comparison.baselineAverage;
    TextStyle style([bool strong = false]) => TextStyle(
      color: palette.text,
      fontWeight: strong ? FontWeight.w700 : FontWeight.normal,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final night in comparison.nights)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              children: [
                Expanded(child: Text(nightLabel(night.date), style: style())),
                Text(formatMetric(metric, night.value), style: style()),
              ],
            ),
          ),
        if (baseline != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                Expanded(child: Text('Zu Beginn (Durchschnitt)', style: style(true))),
                Text(formatMetric(metric, baseline), style: style(true)),
              ],
            ),
          ),
      ],
    );
  }
}
