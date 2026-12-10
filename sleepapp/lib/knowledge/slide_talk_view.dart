import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import 'activity_view.dart';
import 'course_session.dart';
import 'knowledge_model.dart';
import 'owl_avatar.dart';
import 'owl_guide.dart';
import 'owl_voice.dart';
import 'soft_transitions.dart';
import 'talk_player.dart';

/// Eine Folie, die Elli vorträgt.
///
/// Zum Anhören steht nur die Kernaussage auf dem Bildschirm, zum Lesen der
/// volle Text. Welche Fassung gilt, ist dieselbe Einstellung wie „Elli liest
/// vor“ und bleibt gespeichert. Ohne Stimme erscheint immer der Text.
class SlideTalkView extends StatefulWidget {
  const SlideTalkView({
    super.key,
    required this.slide,
    required this.talk,
    required this.session,
    required this.voice,
    required this.example,
    this.clock = DateTime.now,
  });

  final KnowledgeSlide slide;
  final SlideTalk talk;
  final CourseSession session;
  final OwlVoice voice;

  /// Die Beispielkarte für die Lesefassung.
  final Widget? example;
  final DateTime Function() clock;

  @override
  State<SlideTalkView> createState() => _SlideTalkViewState();
}

class _SlideTalkViewState extends State<SlideTalkView> {
  late final List<ResolvedOwlLine> _lines = [
    for (final section in widget.talk.sections)
      resolveOwlLine(section.line, widget.session.data),
    // Ellis Frage gehört ans Ende des Vortrags.
    if (_spokenAsk case final ask?)
      resolveOwlLine(ask.prompt, widget.session.data),
  ];
  late final List<String> _keyPoints = [
    for (final section in widget.talk.sections) section.keyPoint,
    if (_spokenAsk != null) _lines.last.text,
  ];
  late final ResolvedOwlLine _simpler = resolveOwlLine(
    widget.talk.simpler,
    widget.session.data,
  );
  late final TalkPlayer _player = TalkPlayer(
    voice: widget.voice,
    sections: _lines,
  );
  late bool _listening = widget.session.readAloud;
  bool _showSimpler = false;
  int? _choice;

  @override
  void initState() {
    super.initState();
    // Erst nach dem Aufbau, damit die vorige Seite ihre Stimme angehalten hat.
    WidgetsBinding.instance.addPostFrameCallback((_) => _autoplay());
  }

  @override
  void didUpdateWidget(SlideTalkView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final listening = widget.session.readAloud;
    if (listening == _listening) return;
    _listening = listening;
    // Nicht während des Aufbaus: Anhalten und Starten melden sich sofort.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_listening) {
        _autoplay();
      } else {
        _player.pause();
      }
    });
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  /// Mit Screenreader startet Elli nicht von selbst, damit nicht zwei
  /// Stimmen gleichzeitig sprechen.
  void _autoplay() {
    if (!mounted || !_listening) return;
    if (MediaQuery.of(context).accessibleNavigation) return;
    _player.play();
  }

  /// Die Frage, ob Elli vorlesen soll, erübrigt sich beim Zuhören.
  OwlAsk? get _spokenAsk {
    final ask = widget.slide.ask;
    final aboutVoice =
        ask?.choices.any((choice) => choice.effect != OwlEffect.none) ?? false;
    return aboutVoice ? null : ask;
  }

  void _setListening(bool value) =>
      unawaited(widget.session.setReadAloud(value));

  void _toggleSimpler({required bool speak}) {
    setState(() => _showSimpler = !_showSimpler);
    if (_showSimpler && speak) {
      _player.playAside(_simpler);
    } else {
      _player.closeAside();
    }
  }

  void _continue() {
    setState(() => _showSimpler = false);
    _player.play();
  }

  void _repeat() {
    setState(() => _showSimpler = false);
    _player.repeatSection();
  }

  void _choose(int index) {
    setState(() => _choice = index);
    final reply = _replyTo(index);
    _player.pause();
    if (_listening) {
      unawaited(widget.voice.speak(reply.spoken, parts: reply.spokenParts));
    }
  }

  ResolvedOwlLine _replyTo(int index) => resolveOwlLine(
    widget.slide.ask!.choices[index].reply,
    widget.session.data,
  );

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _player,
      builder: (context, _) {
        final silent = _player.status == TalkStatus.unavailable;
        final activity = widget.slide.activity;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => _setListening(!_listening),
                icon: Icon(
                  _listening ? Icons.article_outlined : Icons.headphones,
                ),
                label: Text(_listening ? 'Lieber lesen' : 'Lieber anhören'),
              ),
            ),
            Text(
              widget.slide.title,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: context.sleepPalette.text,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            if (_listening && !silent)
              ..._listen(context)
            else
              ..._read(context, silent: _listening && silent),
            if (activity != null) ...[
              const SizedBox(height: 16),
              ActivityView(
                activity: activity,
                session: widget.session,
                onCompleted: () {},
              ),
              if (activity.hint case final hint?) _ActivityHint(hint: hint),
            ],
          ],
        );
      },
    );
  }

  List<Widget> _listen(BuildContext context) {
    final palette = context.sleepPalette;
    final theme = Theme.of(context);
    final aside = _player.aside;
    final line = aside ?? _lines[_player.index];
    final choice = _choice;
    final shown = aside?.text ?? _keyPoints[_player.index];
    return [
      Center(
        child: ExcludeSemantics(
          child: ValueListenableBuilder<bool>(
            valueListenable: widget.voice.isSpeaking,
            builder: (context, speaking, _) => OwlAvatar(
              mood: owlMoodAt(line.mood, widget.clock()),
              speaking: speaking,
              size: 132,
            ),
          ),
        ),
      ),
      const SizedBox(height: 14),
      // Der Screenreader bekommt, was Elli sagt, nicht nur die Kernaussage.
      Semantics(
        container: true,
        label: 'Elli sagt: ${line.text}',
        excludeSemantics: true,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          decoration: BoxDecoration(
            color: palette.surfaceRaised,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: palette.accent.withValues(alpha: 0.3)),
          ),
          child: SoftSwitcher(
            child: SizedBox(
              key: ValueKey(shown),
              width: double.infinity,
              child: Text(
                shown,
                textAlign: TextAlign.center,
                style:
                    (aside == null
                            ? theme.textTheme.titleLarge
                            : theme.textTheme.bodyLarge)
                        ?.copyWith(
                          color: palette.text,
                          fontWeight: aside == null ? FontWeight.w600 : null,
                          height: 1.4,
                        ),
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: 8),
      Text(
        aside == null
            ? 'Abschnitt ${_player.index + 1} von ${_lines.length}'
            : 'Einfacher erklärt',
        textAlign: TextAlign.center,
        style: TextStyle(color: palette.textMuted, fontSize: 12),
      ),
      const SizedBox(height: 4),
      Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        children: [
          IconButton(
            tooltip: 'Abschnitt wiederholen',
            onPressed: _repeat,
            icon: const Icon(Icons.replay),
          ),
          IconButton.filled(
            iconSize: 32,
            tooltip: switch (_player.status) {
              TalkStatus.playing => 'Pause',
              TalkStatus.finished => 'Noch einmal von vorn anhören',
              _ => 'Anhören',
            },
            onPressed: _player.isPlaying ? _player.pause : _continue,
            icon: Icon(_player.isPlaying ? Icons.pause : Icons.play_arrow),
          ),
          TextButton(
            onPressed: () => _toggleSimpler(speak: true),
            child: Text(
              _showSimpler ? 'Zurück zum Vortrag' : "Erklär's mir einfacher",
            ),
          ),
        ],
      ),
      if (_spokenAsk case final ask?) ...[
        const SizedBox(height: 12),
        if (_player.index != _lines.length - 1) ...[
          OwlBubble(text: _lines.last.text),
          const SizedBox(height: 8),
        ],
        OwlAskChips(ask: ask, selected: choice, onSelected: _choose),
        if (choice != null) ...[
          const SizedBox(height: 10),
          Semantics(
            liveRegion: true,
            child: OwlBubble(text: _replyTo(choice).text),
          ),
        ],
      ],
    ];
  }

  List<Widget> _read(BuildContext context, {required bool silent}) {
    final palette = context.sleepPalette;
    final theme = Theme.of(context);
    return [
      if (silent) ...[
        Text(
          'Auf diesem Gerät ist keine deutsche Stimme eingerichtet. '
          'Hier ist der Text zum Lesen.',
          style: TextStyle(color: palette.textMuted, fontSize: 12),
        ),
        const SizedBox(height: 8),
      ],
      OwlGuide(
        line: widget.slide.owl,
        ask: widget.slide.ask,
        voice: widget.voice,
        data: widget.session.data,
        readAloud: false,
        onReadAloudChanged: _setListening,
        onEffect: (effect) => _setListening(effect == OwlEffect.readAloudOn),
        initialChoice: _choice,
        onChoice: (choice) => _choice = choice,
        clock: widget.clock,
        showControls: false,
      ),
      const SizedBox(height: 14),
      for (final paragraph in widget.slide.paragraphs) ...[
        Text(
          paragraph,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: palette.text,
            height: 1.55,
          ),
        ),
        const SizedBox(height: 12),
      ],
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: () => _toggleSimpler(speak: false),
          icon: const Icon(Icons.lightbulb_outline),
          label: Text(_showSimpler ? 'Ausblenden' : "Erklär's mir einfacher"),
        ),
      ),
      if (_showSimpler)
        Semantics(
          liveRegion: true,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: palette.accent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              _simpler.text,
              style: TextStyle(color: palette.text, height: 1.5),
            ),
          ),
        ),
      if (widget.example case final example?) ...[
        const SizedBox(height: 12),
        example,
      ],
    ];
  }
}

class _ActivityHint extends StatefulWidget {
  const _ActivityHint({required this.hint});

  final String hint;

  @override
  State<_ActivityHint> createState() => _ActivityHintState();
}

class _ActivityHintState extends State<_ActivityHint> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextButton(
          onPressed: () => setState(() => _open = !_open),
          child: Text(_open ? 'Hinweis ausblenden' : 'Hinweis zur Übung'),
        ),
        if (_open)
          Semantics(
            liveRegion: true,
            child: Text(
              widget.hint,
              style: TextStyle(color: context.sleepPalette.text, height: 1.45),
            ),
          ),
      ],
    );
  }
}
