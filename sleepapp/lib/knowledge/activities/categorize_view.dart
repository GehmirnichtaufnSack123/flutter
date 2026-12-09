import 'package:material_ui/material_ui.dart';

import '../../app_theme.dart';
import '../activity_frame.dart';
import '../knowledge_model.dart';
import '../soft_transitions.dart';

/// Ordnet Aussagen Kategorien zu, etwa Mythos oder belegt. Jede Wahl zeigt
/// die Erklärung; erledigt ist die Übung, wenn alles einmal zugeordnet ist.
class CategorizeActivityView extends StatefulWidget {
  const CategorizeActivityView({
    super.key,
    required this.activity,
    required this.onCompleted,
  });

  final CategorizeActivity activity;
  final VoidCallback onCompleted;

  @override
  State<CategorizeActivityView> createState() => _CategorizeActivityViewState();
}

class _CategorizeActivityViewState extends State<CategorizeActivityView> {
  late List<int?> _choices;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _choices = List<int?>.filled(widget.activity.items.length, null);
  }

  @override
  void didUpdateWidget(CategorizeActivityView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.activity, widget.activity)) {
      _choices = List<int?>.filled(widget.activity.items.length, null);
      _completed = false;
    }
  }

  void _choose(int index, int category) {
    if (_choices[index] == category) return;
    setState(() => _choices[index] = category);
    if (!_completed && _choices.every((choice) => choice != null)) {
      _completed = true;
      widget.onCompleted();
    }
  }

  @override
  Widget build(BuildContext context) {
    final activity = widget.activity;
    return ActivityFrame(
      title: activity.title,
      instruction: activity.instruction,
      learningGoal: activity.learningGoal,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < activity.items.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            _CategorizeCard(
              item: activity.items[i],
              categories: activity.categories,
              choice: _choices[i],
              onChoose: (category) => _choose(i, category),
            ),
          ],
        ],
      ),
    );
  }
}

class _CategorizeCard extends StatelessWidget {
  const _CategorizeCard({
    required this.item,
    required this.categories,
    required this.choice,
    required this.onChoose,
  });

  final CategorizeItem item;
  final List<CategoryLabel> categories;
  final int? choice;
  final ValueChanged<int> onChoose;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final theme = Theme.of(context);
    final selected = choice;
    return Container(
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
              for (var c = 0; c < categories.length; c++)
                ChoiceChip(
                  label: Text(categories[c].label),
                  selected: selected == c,
                  onSelected: (_) => onChoose(c),
                  showCheckmark: true,
                  checkmarkColor: palette.accent,
                  selectedColor: palette.accent.withValues(alpha: 0.18),
                  backgroundColor: palette.surface,
                  side: BorderSide(
                    color: selected == c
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
                : Padding(
                    key: ValueKey(selected),
                    padding: const EdgeInsets.only(top: 12),
                    child: Semantics(
                      container: true,
                      liveRegion: true,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            selected == item.category
                                ? 'So sieht es die Forschung auch.'
                                : 'Die Forschung sieht das so: '
                                      '${categories[item.category].verdict}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: selected == item.category
                                  ? palette.accent
                                  : palette.text,
                              fontWeight: FontWeight.w700,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            item.explanation,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: palette.text,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
