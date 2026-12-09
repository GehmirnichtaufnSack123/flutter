import 'package:material_ui/material_ui.dart';

import '../../app_theme.dart';
import '../activity_frame.dart';
import '../knowledge_model.dart';
import '../safety_texts.dart';
import '../soft_transitions.dart';

/// Warnzeichen mit Ja/Nein. Bei „Ja“ steht sofort, warum das wichtig ist;
/// bei Krisen-Fragen erscheinen die Krisenhinweise ohne Umweg. Die Antworten
/// bleiben nur auf dieser Seite und werden nicht gespeichert.
class SafetyCheckActivityView extends StatefulWidget {
  const SafetyCheckActivityView({
    super.key,
    required this.activity,
    required this.onCompleted,
  });

  final SafetyCheckActivity activity;
  final VoidCallback onCompleted;

  @override
  State<SafetyCheckActivityView> createState() =>
      _SafetyCheckActivityViewState();
}

class _SafetyCheckActivityViewState extends State<SafetyCheckActivityView> {
  final Map<int, bool> _answers = {};

  List<SafetyItem> get _items => widget.activity.items;
  bool get _complete => _answers.length == _items.length;
  bool get _anyYes => _answers.values.any((yes) => yes);
  bool get _crisis =>
      _answers.entries.any((answer) => answer.value && _items[answer.key].crisis);

  void _answer(int index, bool yes) {
    setState(() => _answers[index] = yes);
    if (_complete) widget.onCompleted();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final activity = widget.activity;
    return ActivityFrame(
      title: activity.title,
      instruction: activity.instruction,
      learningGoal: activity.learningGoal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < _items.length; i++) ...[
            SafetyQuestionTile(
              item: _items[i],
              answer: _answers[i],
              onAnswer: (yes) => _answer(i, yes),
            ),
            if (i < _items.length - 1)
              Divider(color: palette.violet.withValues(alpha: 0.2), height: 20),
          ],
          SoftSize(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_crisis)
                  SafetyResultCard(
                    icon: Icons.support_agent_outlined,
                    title: crisisNoticeTitle,
                    body: crisisNotice,
                    color: palette.awake,
                  ),
                if (_complete)
                  Semantics(
                    liveRegion: true,
                    child: SafetyResultCard(
                      icon: _anyYes
                          ? Icons.health_and_safety_outlined
                          : Icons.check_circle_outline,
                      title: _anyYes
                          ? 'Sprich mit deiner Ärztin oder deinem Arzt'
                          : 'Gut, dass du hingeschaut hast',
                      body: _anyYes ? activity.concern : activity.allClear,
                      color: _anyYes ? palette.awake : palette.accent,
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

class SafetyQuestionTile extends StatelessWidget {
  const SafetyQuestionTile({
    super.key,
    required this.item,
    required this.answer,
    required this.onAnswer,
  });

  final SafetyItem item;
  final bool? answer;
  final ValueChanged<bool> onAnswer;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(item.question, style: TextStyle(color: palette.text, height: 1.45)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Nein'),
              selected: answer == false,
              onSelected: (_) => onAnswer(false),
            ),
            ChoiceChip(
              label: const Text('Ja'),
              selected: answer == true,
              onSelected: (_) => onAnswer(true),
            ),
          ],
        ),
        SoftSize(
          child: answer == true
              ? Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    item.reason,
                    style: TextStyle(color: palette.textMuted, height: 1.45),
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

class SafetyResultCard extends StatelessWidget {
  const SafetyResultCard({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String body;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(color: palette.text, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(body, style: TextStyle(color: palette.text, height: 1.45)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
