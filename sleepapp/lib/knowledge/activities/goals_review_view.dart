import 'package:material_ui/material_ui.dart';

import '../../app_theme.dart';
import '../activity_frame.dart';
import '../course_session.dart';
import '../knowledge_model.dart';
import '../soft_transitions.dart';

/// Blick zurück auf die Ziele aus M1. Die Antworten bleiben auf der Seite.
class GoalsReviewActivityView extends StatefulWidget {
  const GoalsReviewActivityView({
    super.key,
    required this.activity,
    required this.session,
    required this.onCompleted,
  });

  final GoalsReviewActivity activity;
  final CourseSession session;
  final VoidCallback onCompleted;

  @override
  State<GoalsReviewActivityView> createState() =>
      _GoalsReviewActivityViewState();
}

class _GoalsReviewActivityViewState extends State<GoalsReviewActivityView> {
  final Map<String, int> _answers = {};
  bool _completed = false;

  List<ProfileOption> get _goals {
    final chosen = widget.session.profileSelection(ProfileKind.goals).toSet();
    final mine = [
      for (final goal in widget.activity.goals)
        if (chosen.contains(goal.id)) goal,
    ];
    return mine.isEmpty ? widget.activity.goals : mine;
  }

  bool get _hasOwnGoals =>
      widget.session.profileSelection(ProfileKind.goals).isNotEmpty;

  void _answer(String goalId, int answer) {
    setState(() => _answers[goalId] = answer);
    // Ohne eigene Ziele reicht eine Antwort; sonst eine je Ziel.
    final needed = _hasOwnGoals ? _goals.length : 1;
    if (!_completed && _answers.length >= needed) {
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
          Text(
            _hasOwnGoals
                ? 'Deine Ziele vom Kursbeginn:'
                : 'Am Anfang hast du keine Ziele gewählt. Such dir eines aus, '
                      'das dir heute wichtig ist:',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: palette.textMuted,
              height: 1.45,
            ),
          ),
          for (final goal in _goals) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: palette.surfaceRaised,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    goal.label,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: palette.text,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (var a = 0; a < activity.answers.length; a++)
                        ChoiceChip(
                          label: Text(activity.answers[a].label),
                          selected: _answers[goal.id] == a,
                          onSelected: (_) => _answer(goal.id, a),
                          selectedColor: palette.accent.withValues(alpha: 0.18),
                          backgroundColor: palette.surface,
                          labelStyle: theme.textTheme.labelLarge?.copyWith(
                            color: palette.text,
                          ),
                        ),
                    ],
                  ),
                  SoftSwitcher(
                    child: _answers[goal.id] == null
                        ? const SizedBox.shrink(key: ValueKey('none'))
                        : Padding(
                            key: ValueKey(_answers[goal.id]),
                            padding: const EdgeInsets.only(top: 10),
                            child: Semantics(
                              liveRegion: true,
                              child: Text(
                                activity.answers[_answers[goal.id]!].reply,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: palette.text,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
