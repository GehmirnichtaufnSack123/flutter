import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app_theme.dart';
import '../activity_frame.dart';
import '../course_session.dart';
import '../knowledge_model.dart';
import '../sleep_window/clock_time_field.dart';
import '../sleep_window/sleep_window_plan.dart';

/// Stunden zwischen zwei Uhrzeiten; liegt [to] früher am Tag als [from],
/// zählt sie zum nächsten Tag.
double hoursBetween(String from, String to) {
  final start = clockMinutes(from) ?? 0;
  final end = clockMinutes(to) ?? 0;
  return ((end - start) % (24 * 60)) / 60;
}

/// Was nach [hours] Stunden von [milligrams] Koffein noch übrig ist, bei
/// einfacher Halbwertszeit-Rechnung. Aufnahme und Verteilung im Körper sind
/// vereinfacht; es geht um die Größenordnung.
double remainingCaffeine(int milligrams, double hours, double halfLifeHours) =>
    milligrams * math.pow(0.5, hours / halfLifeHours).toDouble();

/// Koffein-Rechner: Getränk, Uhrzeit und Zubettgehen wählen, dann zeigt er,
/// wie viel beim Zubettgehen vermutlich noch wirkt – als Spanne, weil die
/// Halbwertszeit von Mensch zu Mensch sehr verschieden ist.
class CaffeineCalcActivityView extends StatefulWidget {
  const CaffeineCalcActivityView({
    super.key,
    required this.activity,
    required this.session,
    required this.onCompleted,
  });

  final CaffeineCalcActivity activity;
  final CourseSession session;
  final VoidCallback onCompleted;

  @override
  State<CaffeineCalcActivityView> createState() =>
      _CaffeineCalcActivityViewState();
}

class _CaffeineCalcActivityViewState extends State<CaffeineCalcActivityView> {
  int _drink = 0;
  String _drinkTime = '15:00';
  late String _bedTime = _defaultBedTime();
  bool _completed = false;

  // Mit laufendem Schlaffenster gilt die früheste Bettzeit, sonst 23:00.
  String _defaultBedTime() {
    final window = widget.session.sleepWindow;
    final target = window.activeTarget;
    final wake = window.wakeTime;
    if (target != null && wake != null) return earliestBedTime(wake, target);
    return '23:00';
  }

  void _changed(VoidCallback change) {
    setState(change);
    if (!_completed) {
      _completed = true;
      widget.onCompleted();
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final theme = Theme.of(context);
    final activity = widget.activity;
    final drink = activity.drinks[_drink];
    final hours = hoursBetween(_drinkTime, _bedTime);
    final low = remainingCaffeine(
      drink.milligrams,
      hours,
      activity.halfLifeShortHours,
    ).round();
    final high = remainingCaffeine(
      drink.milligrams,
      hours,
      activity.halfLifeLongHours,
    ).round();
    final hoursText = hours.toStringAsFixed(hours % 1 == 0 ? 0 : 1).replaceAll('.', ',');
    final summary =
        'Beim Zubettgehen um $_bedTime Uhr, $hoursText Stunden nach dem '
        'Getränk, sind vermutlich noch etwa $low bis $high mg von '
        '${drink.milligrams} mg Koffein im Körper.';
    return ActivityFrame(
      title: activity.title,
      instruction: activity.instruction,
      learningGoal: activity.learningGoal,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < activity.drinks.length; i++)
                ChoiceChip(
                  label: Text(
                    '${activity.drinks[i].label} · ~${activity.drinks[i].milligrams} mg',
                  ),
                  selected: _drink == i,
                  onSelected: (_) => _changed(() => _drink = i),
                  selectedColor: palette.accent.withValues(alpha: 0.18),
                  backgroundColor: palette.surface,
                  labelStyle: theme.textTheme.labelLarge?.copyWith(
                    color: palette.text,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          ClockTimeField(
            label: 'Getrunken um',
            value: _drinkTime,
            onChanged: (value) => _changed(() => _drinkTime = value),
          ),
          const SizedBox(height: 12),
          ClockTimeField(
            label: 'Zubettgehen',
            value: _bedTime,
            onChanged: (value) => _changed(() => _bedTime = value),
          ),
          const SizedBox(height: 16),
          Semantics(
            label: summary,
            excludeSemantics: true,
            liveRegion: true,
            child: _RangeBar(
              total: drink.milligrams,
              low: low,
              high: high,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            summary,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: palette.text,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Die Spanne kommt von der Halbwertszeit: Bei manchen Menschen ist '
            'nach etwa ${_hours(activity.halfLifeShortHours)} Stunden die '
            'Hälfte abgebaut, bei anderen erst nach '
            '${_hours(activity.halfLifeLongHours)} Stunden oder später.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: palette.textMuted,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

String _hours(double value) =>
    value.toStringAsFixed(value % 1 == 0 ? 0 : 1).replaceAll('.', ',');

/// Ein Balken für die getrunkene Menge; der markierte Teil ist die Spanne,
/// die beim Zubettgehen vermutlich noch wirkt.
class _RangeBar extends StatelessWidget {
  const _RangeBar({required this.total, required this.low, required this.high});

  final int total;
  final int low;
  final int high;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final theme = Theme.of(context);
    final lowShare = total == 0 ? 0.0 : (low / total).clamp(0.0, 1.0);
    final highShare = total == 0 ? 0.0 : (high / total).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            return SizedBox(
              height: 18,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: palette.bed.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                  ),
                  // Sicher noch vorhanden: bis zur unteren Grenze kräftig.
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    width: width * lowShare,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: palette.warning,
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                  ),
                  // Spanne zwischen kurzer und langer Halbwertszeit: heller.
                  Positioned(
                    left: width * lowShare,
                    top: 0,
                    bottom: 0,
                    width: width * (highShare - lowShare),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: palette.warning.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '0 mg',
              style: theme.textTheme.bodySmall?.copyWith(color: palette.textMuted),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '$total mg getrunken',
                textAlign: TextAlign.end,
                style: theme.textTheme.bodySmall?.copyWith(color: palette.textMuted),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
