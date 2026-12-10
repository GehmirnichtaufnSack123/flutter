import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import 'activity_view.dart';
import 'course_session.dart';
import 'knowledge_model.dart';
import 'owl_guide.dart';
import 'owl_voice.dart';
import 'slide_talk_view.dart';

/// Spielt ein Modul ab: Wissensfolien mit Übungen, Verständnisfragen und
/// eine Zusammenfassung. Weiter geht es nur auf Knopfdruck; nichts springt
/// automatisch weiter. Ein laufendes Modul beginnt beim erneuten Öffnen von
/// vorn.
///
/// Die Seite besitzt Ellis Stimme: Sie stoppt beim Blättern, beim Schließen
/// und wenn die App in den Hintergrund geht, damit Elli nur spricht, solange
/// ihre Seite sichtbar ist.
class ModulePlayerPage extends StatefulWidget {
  const ModulePlayerPage({
    super.key,
    required this.module,
    required this.session,
    required this.onFinished,
    this.voice,
    this.clock = DateTime.now,
  });

  final KnowledgeModule module;
  final CourseSession session;

  /// Wird beim Abschließen aufgerufen, bevor die Seite geschlossen wird.
  final Future<void> Function() onFinished;

  /// Für Tests; sonst legt die Seite eine eigene Stimme an.
  final OwlVoice? voice;
  final DateTime Function() clock;

  @override
  State<ModulePlayerPage> createState() => _ModulePlayerPageState();
}

class _ModulePlayerPageState extends State<ModulePlayerPage> {
  int _page = 0;
  late List<int?> _answers;
  bool _finishing = false;
  late final OwlVoice _voice =
      widget.voice ?? OwlVoice(pace: () => widget.session.speechPace);
  late final AppLifecycleListener _lifecycle;

  KnowledgeModule get _module => widget.module;
  CourseSession get _session => widget.session;
  int get _slideCount => _module.slides.length;
  int get _questionCount => _module.questions.length;
  int get _pageCount => _slideCount + _questionCount + 1;
  bool get _isSummary => _page == _pageCount - 1;

  int? get _questionIndex {
    final index = _page - _slideCount;
    return index >= 0 && index < _questionCount ? index : null;
  }

  @override
  void initState() {
    super.initState();
    _answers = List<int?>.filled(_questionCount, null);
    _lifecycle = AppLifecycleListener(onHide: _stopVoice, onPause: _stopVoice);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    if (widget.voice == null) {
      _voice.dispose();
    } else {
      unawaited(_voice.stop());
    }
    super.dispose();
  }

  void _stopVoice() => unawaited(_voice.stop());

  bool get _canGoForward {
    final question = _questionIndex;
    return question == null || _answers[question] != null;
  }

  void _go(int delta) {
    _stopVoice();
    setState(() => _page = (_page + delta).clamp(0, _pageCount - 1));
  }

  Future<void> _finish() async {
    _stopVoice();
    setState(() => _finishing = true);
    try {
      await widget.onFinished();
      if (mounted) Navigator.of(context).pop();
    } on Object catch (error) {
      if (!mounted) return;
      setState(() => _finishing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Abschluss konnte nicht gespeichert werden: $error'),
        ),
      );
    }
  }

  OwlGuide _guide(OwlLine line, {OwlAsk? ask, String? hint, Key? key}) {
    return OwlGuide(
      key: key,
      line: line,
      ask: ask,
      hint: hint,
      voice: _voice,
      data: _session.data,
      readAloud: _session.readAloud,
      onReadAloudChanged: (value) => unawaited(_session.setReadAloud(value)),
      onEffect: (effect) =>
          unawaited(_session.setReadAloud(effect == OwlEffect.readAloudOn)),
      clock: widget.clock,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _session,
      builder: (context, _) => _build(context),
    );
  }

  Widget _build(BuildContext context) {
    final palette = context.sleepPalette;
    final question = _questionIndex;
    final slide = _page < _slideCount ? _module.slides[_page] : null;
    final talk = slide?.talk;
    final Widget content = slide != null && talk != null
        ? SlideTalkView(
            key: ValueKey(_page),
            slide: slide,
            talk: talk,
            session: _session,
            voice: _voice,
            example: slide.example == null
                ? null
                : _ExampleCard(example: slide.example!),
            clock: widget.clock,
          )
        : slide != null
        ? _SlideView(slide: slide, guide: _guide, session: _session)
        : question != null
        ? _QuestionView(
            question: _module.questions[question],
            number: question + 1,
            total: _questionCount,
            selected: _answers[question],
            guide: _guide,
            onSelected: (option) {
              _stopVoice();
              setState(() => _answers[question] = option);
            },
          )
        : _SummaryView(module: _module, guide: _guide);

    return Scaffold(
      appBar: AppBar(
        title: Text(_module.title),
        leading: IconButton(
          tooltip: 'Modul schließen',
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
                  child: Semantics(
                    label: 'Teil ${_page + 1} von $_pageCount',
                    child: ExcludeSemantics(
                      child: Row(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: (_page + 1) / _pageCount,
                                minHeight: 5,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            '${_page + 1} / $_pageCount',
                            style: TextStyle(
                              color: palette.textMuted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    key: ValueKey(_page),
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
                    child: content,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 14),
                  child: SizedBox(
                    width: double.infinity,
                    // Bei großer Schrift rutschen die Knöpfe untereinander.
                    child: Wrap(
                      alignment: _page > 0
                          ? WrapAlignment.spaceBetween
                          : WrapAlignment.end,
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        if (_page > 0)
                          TextButton.icon(
                            onPressed: () => _go(-1),
                            icon: const Icon(Icons.arrow_back),
                            label: const Text('Zurück'),
                          ),
                        if (_isSummary)
                          FilledButton.icon(
                            onPressed: _finishing ? null : _finish,
                            icon: const Icon(Icons.check),
                            label: const Text('Modul abschließen'),
                          )
                        else
                          FilledButton.icon(
                            onPressed: _canGoForward ? () => _go(1) : null,
                            icon: const Icon(Icons.arrow_forward),
                            label: const Text('Weiter'),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

typedef _GuideBuilder = OwlGuide Function(
  OwlLine line, {
  OwlAsk? ask,
  String? hint,
  Key? key,
});

class _SlideView extends StatelessWidget {
  const _SlideView({
    required this.slide,
    required this.guide,
    required this.session,
  });

  final KnowledgeSlide slide;
  final _GuideBuilder guide;
  final CourseSession session;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final theme = Theme.of(context);
    final example = slide.example;
    final activity = slide.activity;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          slide.title,
          style: theme.textTheme.headlineSmall?.copyWith(
            color: palette.text,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        guide(slide.owl, ask: slide.ask, hint: activity?.hint),
        const SizedBox(height: 14),
        for (final paragraph in slide.paragraphs) ...[
          Text(
            paragraph,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: palette.text,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (example != null) ...[
          _ExampleCard(example: example),
          const SizedBox(height: 12),
        ],
        if (activity != null)
          ActivityView(
            activity: activity,
            session: session,
            onCompleted: () {},
          ),
      ],
    );
  }
}

class _ExampleCard extends StatelessWidget {
  const _ExampleCard({required this.example});

  final KnowledgeExample example;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.violet.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Beispiel',
            style: TextStyle(
              color: palette.accent,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            example.situation,
            style: TextStyle(color: palette.text, height: 1.5),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < example.solutionSteps.length; i++)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '${i + 1}. ${example.solutionSteps[i]}',
                style: TextStyle(color: palette.text, height: 1.45),
              ),
            ),
        ],
      ),
    );
  }
}

class _QuestionView extends StatelessWidget {
  const _QuestionView({
    required this.question,
    required this.number,
    required this.total,
    required this.selected,
    required this.guide,
    required this.onSelected,
  });

  final KnowledgeQuestion question;
  final int number;
  final int total;
  final int? selected;
  final _GuideBuilder guide;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final theme = Theme.of(context);
    final choice = selected;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Frage $number von $total',
          style: TextStyle(color: palette.textMuted, fontSize: 12),
        ),
        const SizedBox(height: 6),
        Text(
          question.prompt,
          style: theme.textTheme.titleLarge?.copyWith(
            color: palette.text,
            fontWeight: FontWeight.w700,
            height: 1.35,
          ),
        ),
        const SizedBox(height: 14),
        for (var i = 0; i < question.options.length; i++) ...[
          _AnswerTile(
            text: question.options[i].text,
            selected: choice == i,
            onTap: () => onSelected(i),
          ),
          const SizedBox(height: 8),
        ],
        if (choice != null) ...[
          const SizedBox(height: 6),
          Semantics(
            liveRegion: true,
            // Ein neuer Schlüssel je Antwort: Elli reagiert auf jede Wahl neu.
            child: guide(
              key: ValueKey(choice),
              OwlLine(
                quizReply(question.options[choice]),
                mood: question.options[choice].mood,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _AnswerTile extends StatelessWidget {
  const _AnswerTile({
    required this.text,
    required this.selected,
    required this.onTap,
  });

  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected
            ? palette.accent.withValues(alpha: 0.12)
            : palette.surfaceRaised,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: selected
                ? palette.accent
                : palette.violet.withValues(alpha: 0.3),
            width: selected ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  size: 21,
                  color: selected ? palette.accent : palette.textMuted,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    text,
                    style: TextStyle(color: palette.text, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryView extends StatelessWidget {
  const _SummaryView({required this.module, required this.guide});

  final KnowledgeModule module;
  final _GuideBuilder guide;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final theme = Theme.of(context);
    TextStyle heading() => theme.textTheme.titleMedium!.copyWith(
      color: palette.text,
      fontWeight: FontWeight.w700,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        guide(
          moduleClosingLine(module),
        ),
        const SizedBox(height: 16),
        Text('Das nimmst du mit', style: heading()),
        const SizedBox(height: 8),
        for (final takeaway in module.takeaways)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.check, size: 18, color: palette.accent),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    takeaway,
                    style: TextStyle(color: palette.text, height: 1.45),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: palette.accent.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Für heute: ${module.dailyTask.title}', style: heading()),
              const SizedBox(height: 6),
              Text(
                module.dailyTask.instruction,
                style: TextStyle(color: palette.text, height: 1.45),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text('Quellen', style: heading()),
        const SizedBox(height: 6),
        for (final source in module.sources)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: SelectableText(
              '${source.citation}\n${source.url}',
              style: TextStyle(
                color: palette.textMuted,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ),
      ],
    );
  }
}
