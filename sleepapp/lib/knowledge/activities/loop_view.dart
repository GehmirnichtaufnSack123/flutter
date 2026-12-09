import 'package:material_ui/material_ui.dart';

import '../../app_theme.dart';
import '../activity_frame.dart';
import '../knowledge_model.dart';
import '../soft_transitions.dart';

/// Zeigt einen Kreislauf als Kette von Stationen. Erst lassen sich die
/// Stationen öffnen, dann wählt man eine Stelle, an der man ihn unterbricht.
/// Die Kette ist als Liste aufgebaut; der Rückpfeil am Ende macht den Kreis
/// sichtbar, ohne dass eine Grafik die einzige Information trägt.
class LoopActivityView extends StatefulWidget {
  const LoopActivityView({
    super.key,
    required this.activity,
    required this.onCompleted,
  });

  final LoopActivity activity;
  final VoidCallback onCompleted;

  @override
  State<LoopActivityView> createState() => _LoopActivityViewState();
}

class _LoopActivityViewState extends State<LoopActivityView> {
  final Set<int> _openNodes = {};
  int? _selectedBreak;
  bool _completed = false;

  @override
  void didUpdateWidget(LoopActivityView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.activity, widget.activity)) {
      _openNodes.clear();
      _selectedBreak = null;
      _completed = false;
    }
  }

  void _toggleNode(int index) {
    setState(() {
      if (!_openNodes.remove(index)) _openNodes.add(index);
    });
  }

  void _chooseBreak(int index) {
    if (_selectedBreak == index) return;
    setState(() => _selectedBreak = index);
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
    final selectedBreak = _selectedBreak;
    final brokenNode = selectedBreak == null
        ? null
        : activity.breaks[selectedBreak].nodeIndex;
    return ActivityFrame(
      title: activity.title,
      instruction: activity.instruction,
      learningGoal: activity.learningGoal,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < activity.nodes.length; i++) ...[
            _NodeTile(
              index: i,
              node: activity.nodes[i],
              open: _openNodes.contains(i),
              broken: brokenNode == i,
              onTap: () => _toggleNode(i),
            ),
            _Connector(
              label: i == activity.nodes.length - 1
                  ? 'Und wieder zurück zu „${activity.nodes.first.label}“'
                  : null,
              broken: brokenNode == i,
            ),
          ],
          if (activity.breaks.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Wo möchtest du den Kreislauf unterbrechen?',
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
                for (var i = 0; i < activity.breaks.length; i++)
                  ChoiceChip(
                    label: Text(activity.breaks[i].idea),
                    selected: selectedBreak == i,
                    onSelected: (_) => _chooseBreak(i),
                    showCheckmark: true,
                    checkmarkColor: palette.accent,
                    selectedColor: palette.accent.withValues(alpha: 0.18),
                    backgroundColor: palette.surface,
                    side: BorderSide(
                      color: selectedBreak == i
                          ? palette.accent
                          : palette.violet.withValues(alpha: 0.35),
                    ),
                    labelStyle: theme.textTheme.labelLarge?.copyWith(
                      color: palette.text,
                    ),
                  ),
              ],
            ),
            SoftSize(
              child: selectedBreak == null
                  ? const SizedBox(width: double.infinity)
                  : _BreakCard(
                      key: ValueKey(selectedBreak),
                      loopBreak: activity.breaks[selectedBreak],
                      nodeLabel: _nodeLabel(
                        activity,
                        activity.breaks[selectedBreak].nodeIndex,
                      ),
                    ),
            ),
          ],
        ],
      ),
    );
  }

  String? _nodeLabel(LoopActivity activity, int index) {
    if (index < 0 || index >= activity.nodes.length) return null;
    return activity.nodes[index].label;
  }
}

class _NodeTile extends StatelessWidget {
  const _NodeTile({
    required this.index,
    required this.node,
    required this.open,
    required this.broken,
    required this.onTap,
  });

  final int index;
  final LoopNode node;
  final bool open;
  final bool broken;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final theme = Theme.of(context);
    final borderColor = broken
        ? palette.accent
        : palette.violet.withValues(alpha: open ? 0.5 : 0.3);
    return Semantics(
      container: true,
      button: true,
      expanded: open,
      hint: broken ? 'Hier unterbrichst du den Kreislauf.' : null,
      child: Material(
        color: broken
            ? palette.accent.withValues(alpha: 0.12)
            : palette.surfaceRaised,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
          side: BorderSide(color: borderColor, width: broken ? 1.5 : 1),
        ),
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 13,
                        backgroundColor: palette.violet.withValues(alpha: 0.18),
                        child: Text(
                          '${index + 1}',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: palette.text,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          node.label,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: palette.text,
                            fontWeight: FontWeight.w700,
                            height: 1.4,
                          ),
                        ),
                      ),
                      if (broken)
                        Icon(Icons.content_cut, size: 20, color: palette.accent)
                      else
                        Icon(
                          open ? Icons.expand_less : Icons.expand_more,
                          size: 22,
                          color: palette.textMuted,
                        ),
                    ],
                  ),
                  SoftSize(
                    child: open
                        ? Padding(
                            padding: const EdgeInsets.only(top: 8, left: 38),
                            child: Text(
                              node.explanation,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: palette.textMuted,
                                height: 1.45,
                              ),
                            ),
                          )
                        : const SizedBox(width: double.infinity),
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

class _Connector extends StatelessWidget {
  const _Connector({required this.label, required this.broken});

  final String? label;
  final bool broken;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final theme = Theme.of(context);
    final text = label;
    final color = broken
        ? palette.accent
        : palette.violet.withValues(alpha: 0.6);
    // Die Pfeile sind rein visuell; die Reihenfolge ergibt sich aus den Nummern.
    return ExcludeSemantics(
      excluding: text == null,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            const SizedBox(width: 22),
            Icon(
              broken
                  ? Icons.link_off
                  : text == null
                  ? Icons.arrow_downward
                  : Icons.replay,
              size: 18,
              color: color,
            ),
            if (text != null) ...[
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  text,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: palette.textMuted,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BreakCard extends StatelessWidget {
  const _BreakCard({
    super.key,
    required this.loopBreak,
    required this.nodeLabel,
  });

  final LoopBreak loopBreak;
  final String? nodeLabel;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final theme = Theme.of(context);
    final label = nodeLabel;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Semantics(
        container: true,
        liveRegion: true,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: palette.surfaceRaised,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: palette.accent.withValues(alpha: 0.5)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (label != null) ...[
                Text(
                  'Unterbrochen bei: $label',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: palette.accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
              ],
              Text(
                loopBreak.explanation,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: palette.text,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
