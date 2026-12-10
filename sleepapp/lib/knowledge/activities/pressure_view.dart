import 'package:material_ui/material_ui.dart';

import '../../app_theme.dart';
import '../activity_frame.dart';
import '../knowledge_model.dart';
import '../soft_transitions.dart';

class PressureActivityView extends StatefulWidget {
  const PressureActivityView({
    super.key,
    required this.activity,
    required this.onCompleted,
  });

  final PressureActivity activity;
  final VoidCallback onCompleted;

  @override
  State<PressureActivityView> createState() => _PressureActivityViewState();
}

class _PressureActivityViewState extends State<PressureActivityView> {
  late List<int?> _choices;
  int? _lastGroup;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _choices = _emptyChoices();
  }

  @override
  void didUpdateWidget(PressureActivityView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.activity, widget.activity)) {
      _choices = _emptyChoices();
      _lastGroup = null;
      _completed = false;
    }
  }

  List<int?> _emptyChoices() {
    return List<int?>.filled(widget.activity.groups.length, null);
  }

  // The vessel follows the most recent answer and starts at the middle.
  PressureChange _currentLevel() {
    final group = _lastGroup;
    if (group == null) return PressureChange.keeps;
    final choice = _choices[group];
    if (choice == null) return PressureChange.keeps;
    return widget.activity.groups[group].options[choice].effect;
  }

  void _choose(int group, int option) {
    if (_choices[group] == option && _lastGroup == group) return;
    setState(() {
      _choices[group] = option;
      _lastGroup = group;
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            activity.scenario,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: palette.text,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          _Vessel(level: _currentLevel()),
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

class _Vessel extends StatelessWidget {
  const _Vessel({required this.level});

  final PressureChange level;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final theme = Theme.of(context);
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final target = switch (level) {
      PressureChange.lowers => 0.22,
      PressureChange.keeps => 0.5,
      PressureChange.raises => 0.8,
    };
    final description = switch (level) {
      PressureChange.lowers => 'niedrig',
      PressureChange.keeps => 'mittel',
      PressureChange.raises => 'hoch',
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          label: 'Gefäß für den Schlafdruck, Füllstand $description.',
          image: true,
          child: SizedBox(
            height: 140,
            width: double.infinity,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(end: target),
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 900),
              curve: Curves.easeInOut,
              builder: (context, value, _) {
                return CustomPaint(
                  painter: _VesselPainter(level: value, palette: palette),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Vereinfachtes Modell, keine Messung',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(color: palette.textMuted),
        ),
      ],
    );
  }
}

class _VesselPainter extends CustomPainter {
  const _VesselPainter({required this.level, required this.palette});

  final double level;
  final SleepPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    const inset = 4.0;
    final vesselWidth = size.width < 120 ? size.width : 120.0;
    final left = (size.width - vesselWidth) / 2;
    final right = left + vesselWidth;
    final bottom = size.height - inset;
    final glass = RRect.fromLTRBAndCorners(
      left,
      inset,
      right,
      bottom,
      topLeft: const Radius.circular(8),
      topRight: const Radius.circular(8),
      bottomLeft: const Radius.circular(36),
      bottomRight: const Radius.circular(36),
    );

    canvas.drawRRect(glass, Paint()..color = palette.surfaceRaised);

    final surfaceY = bottom - (bottom - inset) * level;
    canvas.save();
    canvas.clipRRect(glass);
    canvas.drawRect(
      Rect.fromLTRB(left, surfaceY, right, bottom),
      Paint()..color = palette.sleep.withValues(alpha: 0.6),
    );
    canvas.drawLine(
      Offset(left, surfaceY),
      Offset(right, surfaceY),
      Paint()
        ..color = palette.sleep
        ..strokeWidth = 2,
    );
    canvas.restore();

    canvas.drawRRect(
      glass,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = palette.violet,
    );
  }

  @override
  bool shouldRepaint(_VesselPainter oldDelegate) {
    return oldDelegate.level != level ||
        !identical(oldDelegate.palette, palette);
  }
}

class _GroupBlock extends StatelessWidget {
  const _GroupBlock({
    required this.group,
    required this.selected,
    required this.onSelected,
  });

  final ChoiceGroup<PressureChange> group;
  final int? selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final theme = Theme.of(context);
    final selectedIndex = selected;
    final answerIndex = group.options.indexWhere(
      (option) => option.effect == group.answer,
    );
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
            note: selectedIndex != null && i == answerIndex
                ? 'Sicht der Forschung'
                : null,
            onTap: () => onSelected(i),
          ),
        ],
        SoftSwitcher(
          child: selectedIndex == null
              ? const SizedBox.shrink(key: ValueKey('none'))
              : _Explanation(
                  key: ValueKey(selectedIndex),
                  chosen: group.options[selectedIndex],
                  researchView:
                      answerIndex >= 0 &&
                          group.options[selectedIndex].effect != group.answer
                      ? group.options[answerIndex]
                      : null,
                ),
        ),
      ],
    );
  }
}

class _Explanation extends StatelessWidget {
  const _Explanation({
    super.key,
    required this.chosen,
    required this.researchView,
  });

  final ChoiceOption<PressureChange> chosen;
  final ChoiceOption<PressureChange>? researchView;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final theme = Theme.of(context);
    final research = researchView;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: palette.surfaceRaised,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: palette.violet.withValues(alpha: 0.25)),
        ),
        child: Semantics(
          container: true,
          liveRegion: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                research == null
                    ? 'Genau. ${chosen.explanation}'
                    : chosen.explanation,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: palette.text,
                  height: 1.5,
                ),
              ),
              if (research != null) ...[
                const SizedBox(height: 12),
                Text(
                  'Richtig ist: „${research.text}“',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: palette.textMuted,
                    fontWeight: FontWeight.w700,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  research.explanation,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: palette.text,
                    height: 1.5,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.selected,
    required this.onTap,
    this.note,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final theme = Theme.of(context);
    final noteText = note;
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
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    top: 0,
                    child: Icon(
                      selected
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      size: 21,
                      color: selected ? palette.accent : palette.textMuted,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: palette.text,
                            height: 1.4,
                          ),
                        ),
                        if (noteText != null) ...[
                          const SizedBox(height: 6),
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 6,
                            children: [
                              Icon(
                                Icons.menu_book_outlined,
                                size: 16,
                                color: palette.accent,
                              ),
                              Text(
                                noteText,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: palette.accent,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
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
