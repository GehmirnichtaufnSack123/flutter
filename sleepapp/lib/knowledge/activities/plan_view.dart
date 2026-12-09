import 'package:material_ui/material_ui.dart';

import '../../app_theme.dart';
import '../activity_frame.dart';
import '../knowledge_model.dart';

class PlanActivityView extends StatefulWidget {
  const PlanActivityView({
    super.key,
    required this.activity,
    required this.onCompleted,
  });

  final PlanActivity activity;
  final VoidCallback onCompleted;

  @override
  State<PlanActivityView> createState() => _PlanActivityViewState();
}

class _PlanActivityViewState extends State<PlanActivityView> {
  final Set<int> _checked = {};
  // Completion counts items tapped at least once, regardless of their state.
  final Set<int> _touched = {};
  bool _completed = false;

  @override
  void didUpdateWidget(PlanActivityView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.activity, widget.activity)) {
      _checked.clear();
      _touched.clear();
      _completed = false;
    }
  }

  void _toggle(int index) {
    setState(() {
      if (_checked.contains(index)) {
        _checked.remove(index);
      } else {
        _checked.add(index);
      }
      _touched.add(index);
    });
    if (_touched.length == widget.activity.items.length) _complete();
  }

  void _complete() {
    if (_completed) return;
    _completed = true;
    widget.onCompleted();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final theme = Theme.of(context);
    final items = widget.activity.items;
    return ActivityFrame(
      title: widget.activity.title,
      instruction: widget.activity.instruction,
      learningGoal: widget.activity.learningGoal,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (items.isEmpty)
            FilledButton(
              onPressed: _complete,
              child: const Text('Verstanden', textAlign: TextAlign.center),
            )
          else
            Text(
              'Durchgesehen: ${_touched.length} von ${items.length}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: palette.textMuted,
              ),
            ),
          for (var i = 0; i < items.length; i++) ...[
            const SizedBox(height: 10),
            _PlanTile(
              item: items[i],
              checked: _checked.contains(i),
              onTap: () => _toggle(i),
            ),
          ],
        ],
      ),
    );
  }
}

class _PlanTile extends StatelessWidget {
  const _PlanTile({
    required this.item,
    required this.checked,
    required this.onTap,
  });

  final PlanItem item;
  final bool checked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final theme = Theme.of(context);
    return MergeSemantics(
      child: Semantics(
        checked: checked,
        child: Material(
          color: checked
              ? palette.accent.withValues(alpha: 0.12)
              : palette.surfaceRaised,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
            side: BorderSide(
              color: checked
                  ? palette.accent
                  : palette.violet.withValues(alpha: 0.3),
              width: checked ? 1.5 : 1,
            ),
          ),
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    checked ? Icons.check_box : Icons.check_box_outline_blank,
                    size: 22,
                    color: checked ? palette.accent : palette.textMuted,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          item.label,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: palette.text,
                            fontWeight: FontWeight.w700,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.explanation,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: palette.textMuted,
                            height: 1.45,
                          ),
                        ),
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
