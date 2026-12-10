import 'package:material_ui/material_ui.dart';

import '../../app_theme.dart';
import '../activity_frame.dart';
import '../course_session.dart';
import '../knowledge_model.dart';
import '../soft_transitions.dart';
import 'profile_choice_view.dart';

/// Die Anamnese: eine Frage nach der anderen. Jede darf man überspringen,
/// und weiter geht es nur auf Knopfdruck, damit man die Erklärung zur
/// eigenen Antwort lesen kann.
class IntakeActivityView extends StatefulWidget {
  const IntakeActivityView({
    super.key,
    required this.activity,
    required this.session,
    required this.onCompleted,
  });

  final IntakeActivity activity;
  final CourseSession session;
  final VoidCallback onCompleted;

  @override
  State<IntakeActivityView> createState() => _IntakeActivityViewState();
}

class _IntakeActivityViewState extends State<IntakeActivityView> {
  // Wer schon alles beantwortet hat, sieht beim Wiederholen die Übersicht.
  late int _index = _questions.every((q) => _answersTo(q).isNotEmpty)
      ? _questions.length
      : 0;

  List<IntakeQuestion> get _questions => widget.activity.questions;

  List<ProfileOption> _answersTo(IntakeQuestion question) {
    final ids = widget.session.profileSelection(question.kind).toSet();
    return [
      for (final option in question.options)
        if (ids.contains(option.id)) option,
    ];
  }

  void _goTo(int index) {
    setState(() => _index = index);
    if (index == _questions.length) widget.onCompleted();
  }

  @override
  Widget build(BuildContext context) {
    final activity = widget.activity;
    final index = _index;
    return ActivityFrame(
      title: activity.title,
      instruction: activity.instruction,
      learningGoal: activity.learningGoal,
      child: SoftSwitcher(
        child: KeyedSubtree(
          key: ValueKey(index),
          child: index < _questions.length ? _question(index) : _overview(),
        ),
      ),
    );
  }

  Widget _question(int index) {
    final palette = context.sleepPalette;
    final question = _questions[index];
    final answered = _answersTo(question).isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Frage ${index + 1} von ${_questions.length}',
          style: TextStyle(color: palette.textMuted, fontSize: 12),
        ),
        const SizedBox(height: 6),
        Text(
          question.prompt,
          style: TextStyle(
            color: palette.text,
            fontSize: 17,
            fontWeight: FontWeight.w600,
            height: 1.4,
          ),
        ),
        if (question.multiple) ...[
          const SizedBox(height: 2),
          Text(
            'Du kannst mehreres auswählen.',
            style: TextStyle(color: palette.textMuted, fontSize: 13),
          ),
        ],
        const SizedBox(height: 12),
        ProfileOptionPicker(
          kind: question.kind,
          options: question.options,
          multiple: question.multiple,
          session: widget.session,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 14),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 8,
          runSpacing: 4,
          children: [
            if (index > 0)
              TextButton(
                onPressed: () => _goTo(index - 1),
                child: const Text('Vorige Frage'),
              ),
            answered
                ? FilledButton.tonal(
                    onPressed: () => _goTo(index + 1),
                    child: Text(
                      index + 1 < _questions.length ? 'Nächste Frage' : 'Fertig',
                    ),
                  )
                : OutlinedButton(
                    onPressed: () => _goTo(index + 1),
                    child: const Text('Frage überspringen'),
                  ),
          ],
        ),
      ],
    );
  }

  Widget _overview() {
    final palette = context.sleepPalette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          liveRegion: true,
          child: Text(
            'Danke für deine Antworten',
            style: TextStyle(
              color: palette.text,
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        for (final question in _questions) ...[
          const SizedBox(height: 12),
          Text(
            question.prompt,
            style: TextStyle(color: palette.textMuted, fontSize: 13),
          ),
          const SizedBox(height: 2),
          Text(
            switch (_answersTo(question)) {
              [] => 'Übersprungen',
              final answers => answers.map((a) => a.label).join(' · '),
            },
            style: TextStyle(color: palette.text, height: 1.4),
          ),
        ],
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => _goTo(0),
            icon: const Icon(Icons.edit_outlined, size: 18),
            label: const Text('Antworten ändern'),
          ),
        ),
      ],
    );
  }
}
