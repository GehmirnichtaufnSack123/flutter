import 'package:material_ui/material_ui.dart';

import '../../app_theme.dart';
import '../activity_frame.dart';
import '../knowledge_model.dart';
import '../soft_transitions.dart';

class SortActivityView extends StatefulWidget {
  const SortActivityView({
    super.key,
    required this.activity,
    required this.onCompleted,
  });

  final SortActivity activity;
  final VoidCallback onCompleted;

  @override
  State<SortActivityView> createState() => _SortActivityViewState();
}

class _SortActivityViewState extends State<SortActivityView> {
  late List<SortCategory?> _choices;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _choices = _emptyChoices();
  }

  @override
  void didUpdateWidget(SortActivityView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.activity, widget.activity)) {
      _choices = _emptyChoices();
      _completed = false;
    }
  }

  List<SortCategory?> _emptyChoices() {
    return List<SortCategory?>.filled(widget.activity.items.length, null);
  }

  void _choose(int index, SortCategory category) {
    if (_choices[index] == category) return;
    setState(() => _choices[index] = category);
    if (!_completed && _choices.every((choice) => choice != null)) {
      _completed = true;
      widget.onCompleted();
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.activity.items;
    return ActivityFrame(
      title: widget.activity.title,
      instruction: widget.activity.instruction,
      learningGoal: widget.activity.learningGoal,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            _SortCard(
              item: items[i],
              choice: _choices[i],
              onChoose: (category) => _choose(i, category),
            ),
          ],
        ],
      ),
    );
  }
}

String _categoryLabel(SortCategory category) {
  return switch (category) {
    SortCategory.helps => 'Hilft meistens',
    SortCategory.hurts => 'Stört meistens',
    SortCategory.depends => 'Kommt drauf an',
  };
}

String _verdictSentence(SortCategory category) {
  return switch (category) {
    SortCategory.helps => 'Das hilft meistens.',
    SortCategory.hurts => 'Das stört meistens.',
    SortCategory.depends => 'Das kommt darauf an.',
  };
}

class _SortCard extends StatelessWidget {
  const _SortCard({
    required this.item,
    required this.choice,
    required this.onChoose,
  });

  final SortItem item;
  final SortCategory? choice;
  final ValueChanged<SortCategory> onChoose;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final theme = Theme.of(context);
    final selected = choice;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.surfaceRaised,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: selected == null
              ? palette.violet.withValues(alpha: 0.2)
              : palette.accent.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            item.label,
            style: theme.textTheme.titleSmall?.copyWith(
              color: palette.text,
              fontWeight: FontWeight.w700,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final category in SortCategory.values)
                ChoiceChip(
                  label: Text(_categoryLabel(category)),
                  selected: selected == category,
                  onSelected: (_) => onChoose(category),
                  showCheckmark: true,
                  checkmarkColor: palette.accent,
                  selectedColor: palette.accent.withValues(alpha: 0.18),
                  backgroundColor: palette.surface,
                  side: BorderSide(
                    color: selected == category
                        ? palette.accent
                        : palette.violet.withValues(alpha: 0.35),
                  ),
                  labelStyle: theme.textTheme.labelLarge?.copyWith(
                    color: palette.text,
                  ),
                ),
            ],
          ),
          SoftSwitcher(
            child: selected == null
                ? const SizedBox.shrink(key: ValueKey('none'))
                : _Feedback(
                    key: const ValueKey('feedback'),
                    item: item,
                    choice: selected,
                  ),
          ),
        ],
      ),
    );
  }
}

class _Feedback extends StatelessWidget {
  const _Feedback({super.key, required this.item, required this.choice});

  final SortItem item;
  final SortCategory choice;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final theme = Theme.of(context);
    final matches = choice == item.category;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Semantics(
        container: true,
        liveRegion: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              item.explanation,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: palette.text,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 8),
            SoftSwitcher(
              child: Column(
                key: ValueKey(choice),
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (matches)
                    Text(
                      'So sieht es die Forschung auch.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: palette.accent,
                        fontWeight: FontWeight.w700,
                        height: 1.4,
                      ),
                    )
                  else ...[
                    Text(
                      'Die Forschung sieht das so:',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: palette.textMuted,
                        fontWeight: FontWeight.w600,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _verdictSentence(item.category),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: palette.text,
                        fontWeight: FontWeight.w700,
                        height: 1.4,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
