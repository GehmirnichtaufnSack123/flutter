import 'package:material_ui/material_ui.dart';

import '../../app_theme.dart';
import '../../sleep_entry.dart';
import '../activity_frame.dart';
import '../checkin/diary_insights.dart';
import '../checkin/diary_metrics.dart';
import '../checkin/metric_chart.dart';
import '../course_session.dart';
import '../knowledge_model.dart';
import '../sleep_window/sleep_window_plan.dart';

/// Auswertung eigener Tagebuchdaten. Ohne genügend Nächte erscheint ein
/// Hinweis, und die Übung gilt trotzdem als erledigt: Niemand soll an einer
/// fehlenden Nacht hängen bleiben.
class DiaryInsightActivityView extends StatefulWidget {
  const DiaryInsightActivityView({
    super.key,
    required this.activity,
    required this.session,
    required this.onCompleted,
  });

  final DiaryInsightActivity activity;
  final CourseSession session;
  final VoidCallback onCompleted;

  @override
  State<DiaryInsightActivityView> createState() =>
      _DiaryInsightActivityViewState();
}

class _DiaryInsightActivityViewState extends State<DiaryInsightActivityView> {
  @override
  void initState() {
    super.initState();
    // Reines Ansehen: erledigt, sobald die Auswertung zu sehen ist.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onCompleted();
    });
  }

  @override
  Widget build(BuildContext context) {
    final activity = widget.activity;
    return ActivityFrame(
      title: activity.title,
      instruction: activity.instruction,
      learningGoal: activity.learningGoal,
      child: switch (activity.kind) {
        DiaryInsightKind.baselineWeek => _BaselineWeekView(
          baseline: BaselineWeek.fromEntries(
            widget.session.entries,
            widget.session.now(),
          ),
          fallback: activity.fallback,
        ),
        DiaryInsightKind.restAfterShortNights => _RestView(
          comparison: compareRestAfterShortNights(widget.session.entries),
          fallback: activity.fallback,
        ),
        DiaryInsightKind.ownTimeline => _TimelineView(
          weeks: weeklyTimeline(widget.session.entries),
          windowStart: widget.session.sleepWindow.startNight,
          fallback: activity.fallback,
        ),
        DiaryInsightKind.beforeAfter => _BeforeAfterView(
          comparison: compareToBaseline(
            widget.session.entries,
            widget.session.now(),
            baselineFrom: widget.session.sleepWindow.baselineFrom,
            baselineTo: widget.session.sleepWindow.baselineTo,
          ),
          fallback: activity.fallback,
        ),
      },
    );
  }
}

/// Je Nacht ein Balken: die ganze Länge ist die Zeit im Bett, der gefüllte
/// Teil die Schlafdauer. Die Werte stehen als Text daneben und dienen
/// zugleich als Textalternative.
class _BaselineWeekView extends StatelessWidget {
  const _BaselineWeekView({required this.baseline, required this.fallback});

  final BaselineWeek? baseline;
  final String fallback;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final week = baseline;
    if (week == null) {
      return Text(fallback, style: TextStyle(color: palette.text, height: 1.45));
    }
    final longest = week.nights
        .map((night) => night.bedMinutes)
        .reduce((a, b) => a > b ? a : b);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _Legend(palette: palette),
        const SizedBox(height: 10),
        for (final night in week.nights) ...[
          _NightBar(night: night, longest: longest),
          const SizedBox(height: 8),
        ],
        const SizedBox(height: 6),
        Semantics(
          container: true,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: palette.accent.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Im Schnitt deiner Ausgangswoche',
                  style: TextStyle(color: palette.text, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                for (final line in [
                  'Im Bett: ${formatDuration(week.averageBedMinutes)}',
                  'Geschlafen: ${formatDuration(week.averageSleepMinutes)}',
                  'Wach im Bett: ${formatDuration(week.averageAwakeInBedMinutes)}',
                  'Schlafeffizienz: ${week.averageEfficiency} %',
                ])
                  Text(line, style: TextStyle(color: palette.text, height: 1.5)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.palette});

  final SleepPalette palette;

  @override
  Widget build(BuildContext context) {
    Widget item(Color color, String label) => Row(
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
        Text(label, style: TextStyle(color: palette.textMuted, fontSize: 12)),
      ],
    );
    return ExcludeSemantics(
      child: Wrap(
        spacing: 16,
        runSpacing: 4,
        children: [
          item(palette.sleep, 'Geschlafen'),
          item(palette.bed.withValues(alpha: 0.45), 'Wach im Bett'),
        ],
      ),
    );
  }
}

class _NightBar extends StatelessWidget {
  const _NightBar({required this.night, required this.longest});

  final BaselineNight night;
  final int longest;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final label = nightLabel(night.date);
    final summary =
        '${formatDuration(night.sleepMinutes)} von ${formatDuration(night.bedMinutes)}';
    final sleepShare = night.bedMinutes == 0
        ? 0.0
        : (night.sleepMinutes / night.bedMinutes).clamp(0.0, 1.0);
    return Semantics(
      label: '$label: $summary im Bett geschlafen, ${night.efficiency} Prozent',
      excludeSemantics: true,
      child: Tooltip(
        message: '$label: $summary geschlafen (${night.efficiency} %)',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(color: palette.textMuted, fontSize: 12),
                  ),
                ),
                Text(
                  summary,
                  style: TextStyle(color: palette.text, fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 3),
            LayoutBuilder(
              builder: (context, constraints) {
                final full = constraints.maxWidth * night.bedMinutes / longest;
                return Align(
                  alignment: Alignment.centerLeft,
                  child: SizedBox(
                    width: full,
                    height: 12,
                    child: Row(
                      children: [
                        Expanded(
                          flex: (sleepShare * 1000).round(),
                          child: Container(
                            decoration: BoxDecoration(
                              color: palette.sleep,
                              borderRadius: const BorderRadius.horizontal(
                                left: Radius.circular(4),
                              ),
                            ),
                          ),
                        ),
                        if (sleepShare < 1) ...[
                          const SizedBox(width: 2),
                          Expanded(
                            flex: ((1 - sleepShare) * 1000).round(),
                            child: Container(
                              decoration: BoxDecoration(
                                color: palette.bed.withValues(alpha: 0.45),
                                borderRadius: const BorderRadius.horizontal(
                                  right: Radius.circular(4),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

String _decimal(double value) => value.toStringAsFixed(1).replaceAll('.', ',');

TextStyle _bodyStyle(SleepPalette palette) =>
    TextStyle(color: palette.text, height: 1.45);

/// Ein waagrechter Balken mit Beschriftung links und Wert rechts. Die
/// Beschriftung dient zugleich als Textalternative.
class _ValueBar extends StatelessWidget {
  const _ValueBar({
    required this.label,
    required this.valueText,
    required this.share,
    required this.color,
    required this.semantics,
  });

  final String label;
  final String valueText;
  final double share;
  final Color color;
  final String semantics;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    return Semantics(
      label: semantics,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(color: palette.textMuted, fontSize: 12),
                ),
              ),
              Text(valueText, style: TextStyle(color: palette.text, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 3),
          LayoutBuilder(
            builder: (context, constraints) => Stack(
              children: [
                Container(
                  height: 12,
                  decoration: BoxDecoration(
                    color: palette.bed.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                Container(
                  width: constraints.maxWidth * share.clamp(0.0, 1.0),
                  height: 12,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(4),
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

class _RestView extends StatelessWidget {
  const _RestView({required this.comparison, required this.fallback});

  final RestComparison? comparison;
  final String fallback;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final rest = comparison;
    if (rest == null) return Text(fallback, style: _bodyStyle(palette));
    final difference = (rest.longRest - rest.shortRest).abs();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _ValueBar(
          label:
              'Nach deinen ${rest.shortNights} kürzeren Nächten '
              '(Ø ${formatDuration(rest.shortSleepMinutes)})',
          valueText: '${_decimal(rest.shortRest)} von 5',
          share: rest.shortRest / 5,
          color: palette.awake,
          semantics:
              'Nach deinen ${rest.shortNights} kürzeren Nächten: Erholung '
              '${_decimal(rest.shortRest)} von 5',
        ),
        const SizedBox(height: 10),
        _ValueBar(
          label:
              'Nach deinen ${rest.longNights} längeren Nächten '
              '(Ø ${formatDuration(rest.longSleepMinutes)})',
          valueText: '${_decimal(rest.longRest)} von 5',
          share: rest.longRest / 5,
          color: palette.sleep,
          semantics:
              'Nach deinen ${rest.longNights} längeren Nächten: Erholung '
              '${_decimal(rest.longRest)} von 5',
        ),
        const SizedBox(height: 12),
        Text(
          // TODO(fachlich): Schwelle von einem Punkt für „deutlicher
          // Unterschied“ prüfen.
          difference < 1
              ? 'Der Unterschied liegt bei ${_decimal(difference)} Punkten. '
                    'Nach kürzeren Nächten ging es dir im Schnitt also nicht '
                    'viel schlechter als nach längeren.'
              : 'Der Unterschied liegt bei ${_decimal(difference)} Punkten. '
                    'Kürzere Nächte spürst du, und das ist verständlich. '
                    'Trotzdem hast du diese Tage geschafft.',
          style: _bodyStyle(palette),
        ),
      ],
    );
  }
}

class _TimelineView extends StatelessWidget {
  const _TimelineView({
    required this.weeks,
    required this.windowStart,
    required this.fallback,
  });

  final List<WeekSummary> weeks;
  final String? windowStart;
  final String fallback;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    if (weeks.length < 2) return Text(fallback, style: _bodyStyle(palette));
    final start = windowStart;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Schlafeffizienz je Woche',
          style: TextStyle(color: palette.text, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        for (var i = 0; i < weeks.length; i++) ...[
          if (start != null &&
              weeks[i].from.compareTo(start) >= 0 &&
              (i == 0 || weeks[i - 1].from.compareTo(start) < 0)) ...[
            Row(
              children: [
                Icon(Icons.flag_outlined, size: 14, color: palette.accent),
                const SizedBox(width: 4),
                Text(
                  'Schlaffenster gestartet',
                  style: TextStyle(color: palette.accent, fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 4),
          ],
          _ValueBar(
            label: 'Woche ${i + 1} ab ${nightLabel(weeks[i].from)}',
            valueText:
                '${weeks[i].efficiency} % · ${formatDuration(weeks[i].sleepMinutes)}',
            share: weeks[i].efficiency / 100,
            color: palette.sleep,
            semantics:
                'Woche ${i + 1} ab ${nightLabel(weeks[i].from)}: '
                'Schlafeffizienz ${weeks[i].efficiency} Prozent, Schlafdauer '
                '${formatDuration(weeks[i].sleepMinutes)}, ${weeks[i].nights} Nächte',
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _BeforeAfterView extends StatelessWidget {
  const _BeforeAfterView({required this.comparison, required this.fallback});

  final DiaryComparison comparison;
  final String fallback;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final rows = [
      for (final metric in DiaryMetric.values)
        if (comparison.metrics[metric] case final MetricComparison row?
            when row.baselineAverage != null)
          row,
    ];
    if (rows.isEmpty) return Text(fallback, style: _bodyStyle(palette));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final row in rows) ...[
          Semantics(
            label:
                '${row.metric.label}: vorher ${formatMetric(row.metric, row.baselineAverage!)}, '
                'jetzt ${formatMetric(row.metric, row.recentAverage)}',
            excludeSemantics: true,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: palette.surfaceRaised,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      row.metric.label,
                      style: TextStyle(color: palette.text, fontWeight: FontWeight.w600),
                    ),
                  ),
                  Text(
                    formatMetric(row.metric, row.baselineAverage!),
                    style: TextStyle(color: palette.textMuted),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Icon(Icons.arrow_forward, size: 16, color: palette.textMuted),
                  ),
                  Text(
                    formatMetric(row.metric, row.recentAverage),
                    style: TextStyle(
                      color: row.isNotable && (row.improvement ?? 0) > 0
                          ? palette.accent
                          : palette.text,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
        Text(
          'Links deine Ausgangswoche, rechts die letzten sieben Nächte.',
          style: TextStyle(color: palette.textMuted, fontSize: 12),
        ),
      ],
    );
  }
}
