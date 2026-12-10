import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app_theme.dart';
import '../activity_frame.dart';
import '../knowledge_model.dart';

class CircadianActivityView extends StatefulWidget {
  const CircadianActivityView({
    super.key,
    required this.activity,
    required this.onCompleted,
  });

  final CircadianActivity activity;
  final VoidCallback onCompleted;

  @override
  State<CircadianActivityView> createState() => _CircadianActivityViewState();
}

class _CircadianActivityViewState extends State<CircadianActivityView> {
  late List<int?> _choices;
  // Der Bogen folgt der zuletzt gewählten Antwort.
  ClockShift? _lastShift;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _choices = _emptyChoices();
  }

  @override
  void didUpdateWidget(CircadianActivityView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.activity, widget.activity)) {
      _choices = _emptyChoices();
      _lastShift = null;
      _completed = false;
    }
  }

  List<int?> _emptyChoices() {
    return List<int?>.filled(widget.activity.groups.length, null);
  }

  void _choose(int group, int option) {
    if (_choices[group] == option) return;
    final effect = widget.activity.groups[group].options[option].effect;
    setState(() {
      _choices[group] = option;
      _lastShift = effect;
    });
    if (!_completed && _choices.every((choice) => choice != null)) {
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
          Center(child: _ClockFace(shiftHours: _shiftHours(_lastShift))),
          const SizedBox(height: 8),
          Text(
            'Vereinfachte Darstellung. Oben ist Mitternacht, die Zeit läuft im Uhrzeigersinn.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: palette.textMuted,
              height: 1.4,
            ),
          ),
          for (var i = 0; i < activity.groups.length; i++) ...[
            const SizedBox(height: 20),
            _GroupBlock(
              group: activity.groups[i],
              selected: _choices[i],
              onSelected: (option) => _choose(i, option),
            ),
          ],
        ],
      ),
    );
  }
}

int _shiftHours(ClockShift? shift) {
  return switch (shift) {
    ClockShift.earlier => -1,
    ClockShift.later => 1,
    _ => 0,
  };
}

String _describeClock(int shiftHours) {
  final start = (23 + shiftHours) % 24;
  final end = (7 + shiftHours) % 24;
  return 'Schlafphase ungefähr von $start bis $end Uhr';
}

ChoiceOption<ClockShift>? _answerOption(ChoiceGroup<ClockShift> group) {
  for (final option in group.options) {
    if (option.effect == group.answer) return option;
  }
  return null;
}

class _ClockFace extends StatelessWidget {
  const _ClockFace({required this.shiftHours});

  final int shiftHours;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return Semantics(
      image: true,
      label: _describeClock(shiftHours),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: shiftHours.toDouble()),
        duration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 800),
        curve: Curves.easeInOut,
        builder: (context, value, _) {
          return CustomPaint(
            size: const Size.square(180),
            painter: _ClockPainter(
              shiftHours: value,
              faceColor: palette.surfaceRaised,
              tickColor: palette.textMuted,
              sleepColor: palette.sleep,
              markerColor: palette.accent,
            ),
          );
        },
      ),
    );
  }
}

class _ClockPainter extends CustomPainter {
  const _ClockPainter({
    required this.shiftHours,
    required this.faceColor,
    required this.tickColor,
    required this.sleepColor,
    required this.markerColor,
  });

  final double shiftHours;
  final Color faceColor;
  final Color tickColor;
  final Color sleepColor;
  final Color markerColor;

  static const double _sleepStartHour = 23;
  static const double _sleepLengthHours = 8;

  static double _angleFor(double hour) {
    return -math.pi / 2 + 2 * math.pi * hour / 24;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - 14;

    canvas.drawCircle(center, radius, Paint()..color = faceColor);

    final tick = Paint()
      ..color = tickColor
      ..strokeWidth = 2;
    for (var hour = 0; hour < 24; hour += 6) {
      final direction = Offset.fromDirection(_angleFor(hour.toDouble()));
      canvas.drawLine(
        center + direction * (radius - 18),
        center + direction * (radius - 10),
        tick,
      );
    }

    final sleepStart = _angleFor(_sleepStartHour + shiftHours);
    final sleepArc = Paint()
      ..color = sleepColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      sleepStart,
      2 * math.pi * _sleepLengthHours / 24,
      false,
      sleepArc,
    );

    final marker = center + Offset.fromDirection(sleepStart, radius);
    canvas.drawCircle(marker, 7, Paint()..color = markerColor);
  }

  @override
  bool shouldRepaint(_ClockPainter oldDelegate) {
    return oldDelegate.shiftHours != shiftHours ||
        oldDelegate.faceColor != faceColor ||
        oldDelegate.tickColor != tickColor ||
        oldDelegate.sleepColor != sleepColor ||
        oldDelegate.markerColor != markerColor;
  }
}

class _GroupBlock extends StatelessWidget {
  const _GroupBlock({
    required this.group,
    required this.selected,
    required this.onSelected,
  });

  final ChoiceGroup<ClockShift> group;
  final int? selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final theme = Theme.of(context);
    final selectedIndex = selected;
    final chosen = selectedIndex == null ? null : group.options[selectedIndex];
    final answer = _answerOption(group);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          group.prompt,
          style: theme.textTheme.titleSmall?.copyWith(
            color: palette.text,
            fontWeight: FontWeight.w700,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 10),
        for (var i = 0; i < group.options.length; i++) ...[
          if (i > 0) const SizedBox(height: 8),
          _OptionTile(
            label: group.options[i].text,
            selected: selectedIndex == i,
            onTap: () => onSelected(i),
          ),
        ],
        if (chosen != null) ...[
          const SizedBox(height: 12),
          _NoteCard(
            text: chosen.effect == group.answer
                ? 'Genau. ${chosen.explanation}'
                : chosen.explanation,
          ),
        ],
        if (chosen != null &&
            answer != null &&
            chosen.effect != group.answer) ...[
          const SizedBox(height: 8),
          _NoteCard(
            heading: 'Richtig ist: „${answer.text}“',
            text: answer.explanation,
          ),
        ],
      ],
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final theme = Theme.of(context);
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      child: Material(
        color: selected
            ? palette.accent.withValues(alpha: 0.12)
            : palette.surfaceRaised,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
          side: BorderSide(
            color: selected
                ? palette.accent
                : palette.violet.withValues(alpha: 0.3),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    selected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    size: 21,
                    color: selected ? palette.accent : palette.textMuted,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      label,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: palette.text,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({this.heading, required this.text});

  final String? heading;
  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final theme = Theme.of(context);
    final headingText = heading;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: palette.surfaceRaised,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.violet.withValues(alpha: 0.25)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (headingText != null) ...[
            Text(
              headingText,
              style: theme.textTheme.bodySmall?.copyWith(
                color: palette.accent,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
          ],
          Text(
            text,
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
