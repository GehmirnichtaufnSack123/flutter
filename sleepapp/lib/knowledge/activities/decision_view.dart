import 'package:material_ui/material_ui.dart';

import '../../app_theme.dart';
import '../activity_frame.dart';
import '../knowledge_model.dart';
import '../soft_transitions.dart';
import '../owl_avatar.dart';

class DecisionActivityView extends StatefulWidget {
  const DecisionActivityView({
    super.key,
    required this.activity,
    required this.onCompleted,
  });

  final DecisionActivity activity;
  final VoidCallback onCompleted;

  @override
  State<DecisionActivityView> createState() => _DecisionActivityViewState();
}

class _DecisionActivityViewState extends State<DecisionActivityView> {
  late List<int?> _choices;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _choices = _emptyChoices();
  }

  @override
  void didUpdateWidget(DecisionActivityView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.activity, widget.activity)) {
      _choices = _emptyChoices();
      _completed = false;
    }
  }

  List<int?> _emptyChoices() {
    return List<int?>.filled(widget.activity.steps.length, null);
  }

  void _choose(int step, int option) {
    if (_choices[step] == option) return;
    setState(() => _choices[step] = option);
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
            activity.situation,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: palette.text,
              height: 1.5,
            ),
          ),
          for (var i = 0; i < activity.steps.length; i++) ...[
            const SizedBox(height: 20),
            _StepBlock(
              step: activity.steps[i],
              selected: _choices[i],
              onSelected: (option) => _choose(i, option),
            ),
          ],
        ],
      ),
    );
  }
}

class _StepBlock extends StatelessWidget {
  const _StepBlock({
    required this.step,
    required this.selected,
    required this.onSelected,
  });

  final DecisionStep step;
  final int? selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final theme = Theme.of(context);
    final selectedIndex = selected;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          step.prompt,
          style: theme.textTheme.titleSmall?.copyWith(
            color: palette.text,
            fontWeight: FontWeight.w700,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 10),
        for (var i = 0; i < step.options.length; i++) ...[
          if (i > 0) const SizedBox(height: 8),
          _OptionTile(
            label: step.options[i].text,
            selected: selectedIndex == i,
            note: selectedIndex != null && step.options[i].isRecommended
                ? 'Das empfiehlt die Forschung'
                : null,
            onTap: () => onSelected(i),
          ),
        ],
        SoftSwitcher(
          child: selectedIndex == null
              ? const SizedBox.shrink(key: ValueKey('none'))
              : _ConsequenceCard(
                  key: const ValueKey('consequence'),
                  option: step.options[selectedIndex],
                  optionIndex: selectedIndex,
                ),
        ),
      ],
    );
  }
}

class _ConsequenceCard extends StatelessWidget {
  const _ConsequenceCard({
    super.key,
    required this.option,
    required this.optionIndex,
  });

  final DecisionOption option;
  final int optionIndex;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final theme = Theme.of(context);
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
        child: Stack(
          children: [
            Positioned(
              left: 0,
              top: 0,
              child: OwlAvatar(mood: option.mood, speaking: false, size: 64),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 76),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 64),
                child: SoftSwitcher(
                  child: Semantics(
                    key: ValueKey(optionIndex),
                    container: true,
                    liveRegion: true,
                    child: Text(
                      option.consequence,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: palette.text,
                        height: 1.5,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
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
