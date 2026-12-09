import 'package:material_ui/material_ui.dart';

import '../../app_theme.dart';
import '../activity_frame.dart';
import '../course_session.dart';
import '../knowledge_model.dart';
import '../soft_transitions.dart';

/// Abschlussquiz: alle Fragen auf einer Seite, Rückmeldung nach jeder Wahl.
/// „Auswerten“ speichert das Ergebnis; ab der Bestehensgrenze gibt es den
/// Lernnachweis. Erledigt ist die Übung nach dem Auswerten, unabhängig vom
/// Ergebnis – wiederholen geht jederzeit.
class FinalQuizActivityView extends StatefulWidget {
  const FinalQuizActivityView({
    super.key,
    required this.activity,
    required this.session,
    required this.onCompleted,
  });

  final FinalQuizActivity activity;
  final CourseSession session;
  final VoidCallback onCompleted;

  @override
  State<FinalQuizActivityView> createState() => _FinalQuizActivityViewState();
}

class _FinalQuizActivityViewState extends State<FinalQuizActivityView> {
  late List<int?> _answers;
  int? _score;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _answers = List<int?>.filled(widget.activity.questions.length, null);
  }

  @override
  void didUpdateWidget(FinalQuizActivityView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.activity, widget.activity)) {
      _answers = List<int?>.filled(widget.activity.questions.length, null);
      _score = null;
      _completed = false;
    }
  }

  Future<void> _evaluate() async {
    final questions = widget.activity.questions;
    var score = 0;
    for (var i = 0; i < questions.length; i++) {
      final answer = _answers[i];
      if (answer != null && questions[i].options[answer].isCorrect) score++;
    }
    await widget.session.saveQuizResult(
      score: score,
      passed: score >= widget.activity.passingScore,
    );
    if (!mounted) return;
    setState(() => _score = score);
    if (!_completed) {
      _completed = true;
      widget.onCompleted();
    }
  }

  void _retry() {
    setState(() {
      _answers = List<int?>.filled(widget.activity.questions.length, null);
      _score = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final theme = Theme.of(context);
    final activity = widget.activity;
    final questions = activity.questions;
    final answered = _answers.where((answer) => answer != null).length;
    final score = _score;
    final certificate = widget.session.certificateDate;
    return ActivityFrame(
      title: activity.title,
      instruction: activity.instruction,
      learningGoal: activity.learningGoal,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var q = 0; q < questions.length; q++) ...[
            if (q > 0) const SizedBox(height: 18),
            _QuizQuestion(
              number: q + 1,
              total: questions.length,
              question: questions[q],
              answer: _answers[q],
              locked: score != null,
              onAnswer: (option) => setState(() => _answers[q] = option),
            ),
          ],
          const SizedBox(height: 18),
          SoftSwitcher(
            child: score == null
                ? Column(
                    key: const ValueKey('open'),
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Beantwortet: $answered von ${questions.length}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: palette.textMuted,
                        ),
                      ),
                      const SizedBox(height: 8),
                      FilledButton(
                        onPressed: answered == questions.length ? _evaluate : null,
                        child: const Text('Auswerten'),
                      ),
                    ],
                  )
                : Column(
                    key: ValueKey('score-$score'),
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          score >= activity.passingScore
                              ? '$score von ${questions.length} richtig. Du kennst die '
                                    'wichtigsten Werkzeuge aus dem Kurs.'
                              : '$score von ${questions.length} richtig. Die Erklärungen '
                                    'oben zeigen, was hinter den Antworten steckt. '
                                    'Du kannst es jederzeit noch einmal versuchen.',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: palette.text,
                            fontWeight: FontWeight.w600,
                            height: 1.45,
                          ),
                        ),
                      ),
                      if (certificate != null) ...[
                        const SizedBox(height: 14),
                        LearningCertificateCard(
                          date: certificate,
                          score: widget.session.latestQuizScore ?? score,
                          total: questions.length,
                        ),
                      ],
                      const SizedBox(height: 10),
                      OutlinedButton(
                        onPressed: _retry,
                        child: const Text('Noch einmal versuchen'),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _QuizQuestion extends StatelessWidget {
  const _QuizQuestion({
    required this.number,
    required this.total,
    required this.question,
    required this.answer,
    required this.locked,
    required this.onAnswer,
  });

  final int number;
  final int total;
  final KnowledgeQuestion question;
  final int? answer;
  final bool locked;
  final ValueChanged<int> onAnswer;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final theme = Theme.of(context);
    final chosen = answer;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Frage $number von $total',
          style: theme.textTheme.bodySmall?.copyWith(color: palette.textMuted),
        ),
        const SizedBox(height: 4),
        Text(
          question.prompt,
          style: theme.textTheme.titleSmall?.copyWith(
            color: palette.text,
            fontWeight: FontWeight.w700,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 6),
        // Eigenes Material, damit die Kacheln im farbigen Rahmen der Übung
        // ihre Tipp-Rückmeldung zeigen.
        Material(
          type: MaterialType.transparency,
          child: RadioGroup<int>(
            groupValue: chosen,
            onChanged: (value) {
              if (value != null && !locked) onAnswer(value);
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < question.options.length; i++)
                  RadioListTile<int>(
                    value: i,
                    enabled: !locked,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      question.options[i].text,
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
        SoftSwitcher(
          child: chosen == null
              ? const SizedBox.shrink(key: ValueKey('none'))
              : Semantics(
                  key: ValueKey(chosen),
                  container: true,
                  liveRegion: true,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: palette.surfaceRaised,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${question.options[chosen].isCorrect ? 'Genau. ' : 'Nicht ganz. '}'
                      '${question.options[chosen].feedback}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: palette.text,
                        height: 1.45,
                      ),
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

/// Persönlicher Lernnachweis nach bestandenem Abschlussquiz. Wird im Quiz
/// und in der Kursübersicht gezeigt.
class LearningCertificateCard extends StatelessWidget {
  const LearningCertificateCard({
    super.key,
    required this.date,
    required this.score,
    required this.total,
  });

  final DateTime date;
  final int score;
  final int total;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final theme = Theme.of(context);
    return Semantics(
      container: true,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: palette.accent.withValues(alpha: 0.45)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.workspace_premium, color: palette.accent, size: 44),
            const SizedBox(height: 8),
            Text(
              'SleepAI · Lernnachweis',
              style: TextStyle(color: palette.accent, fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              'Schlafkurs nach KVT-I abgeschlossen',
              style: theme.textTheme.titleMedium?.copyWith(
                color: palette.text,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Abschlussquiz bestanden am ${formatCertificateDate(date)}\n'
              'Letzter Versuch: $score von $total Fragen richtig',
              style: TextStyle(color: palette.textMuted, height: 1.5),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              'Persönlicher Lernnachweis – kein Therapie- oder '
              'Qualifikationsnachweis.',
              style: TextStyle(color: palette.textMuted, fontSize: 12, height: 1.45),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

String formatCertificateDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}.'
    '${date.month.toString().padLeft(2, '0')}.${date.year}';
