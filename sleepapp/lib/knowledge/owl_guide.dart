import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import 'course_session.dart';
import 'knowledge_model.dart';
import 'owl_avatar.dart';
import 'owl_voice.dart';

/// Elli als Begleitung: Avatar, Sprechblase mit vollständigem Text,
/// Lautsprecher-Button und optional eine Frage mit Antwort-Chips.
///
/// Vorgelesen wird nur, wenn [readAloud] an ist, und nur beim ersten
/// Erscheinen, bei einer Antwort oder auf Wunsch. Stoppen beim Blättern und
/// Verlassen übernimmt die Seite, die die [voice] besitzt: Würde jede
/// Begleitung beim Abbauen stoppen, könnte sie die Stimme der nächsten
/// Seite abschneiden.
class OwlGuide extends StatefulWidget {
  const OwlGuide({
    super.key,
    required this.line,
    required this.voice,
    required this.readAloud,
    required this.onReadAloudChanged,
    required this.data,
    this.ask,
    this.hint,
    this.onEffect,
    this.onChoice,
    this.initialChoice,
    this.clock = DateTime.now,
    this.avatarSize = 64,
    this.showControls = true,
  });

  final OwlLine line;
  final OwlVoice voice;
  final bool readAloud;
  final ValueChanged<bool> onReadAloudChanged;
  final CourseDataContext data;
  final OwlAsk? ask;

  /// Hinweis zur Übung auf derselben Seite, falls die Zeile keine
  /// einfachere Fassung hat.
  final String? hint;
  final ValueChanged<OwlEffect>? onEffect;

  /// Meldet die gewählte Antwort (Index in [ask]).
  final ValueChanged<int>? onChoice;

  /// Bereits gewählte Antwort, etwa nach dem Zurückblättern.
  final int? initialChoice;
  final DateTime Function() clock;
  final double avatarSize;

  /// Lautsprecher-Knopf und Hilfe unter der Sprechblase. Folien mit Vortrag
  /// haben dafür eigene Bedienelemente.
  final bool showControls;

  @override
  State<OwlGuide> createState() => _OwlGuideState();
}

class _OwlGuideState extends State<OwlGuide> {
  late int? _choice = widget.initialChoice;
  bool _showHelp = false;

  ResolvedOwlLine get _line => resolveOwlLine(widget.line, widget.data);

  ResolvedOwlLine? get _prompt {
    final ask = widget.ask;
    return ask == null ? null : resolveOwlLine(ask.prompt, widget.data);
  }

  ResolvedOwlLine? get _reply {
    final ask = widget.ask;
    final choice = _choice;
    if (ask == null || choice == null) return null;
    return resolveOwlLine(ask.choices[choice].reply, widget.data);
  }

  ResolvedOwlLine? get _help {
    final simpler = widget.line.simpler;
    if (simpler != null) return resolveOwlLine(simpler, widget.data);
    final hint = widget.hint;
    if (hint == null) return null;
    return ResolvedOwlLine(
      text: hint,
      spoken: spokenFallback(hint),
      mood: OwlMood.curious,
    );
  }

  @override
  void initState() {
    super.initState();
    // Erst nach dem Aufbau sprechen, damit eine vorherige Seite ihre Stimme
    // schon angehalten hat.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _speakIntro();
    });
  }

  @override
  void didUpdateWidget(OwlGuide oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.line != oldWidget.line) {
      _choice = null;
      _showHelp = false;
      _speakIntro();
    }
  }

  void _speakIntro() {
    final prompt = _prompt;
    _speak(
      [_line.spoken, ?prompt?.spoken].join(' '),
      parts: [..._line.spokenParts, ...?prompt?.spokenParts],
    );
  }

  void _speak(String text, {List<String>? parts, bool force = false}) {
    if (!widget.readAloud && !force) return;
    unawaited(widget.voice.speak(text, parts: parts));
  }

  void _choose(int index) {
    final choice = widget.ask!.choices[index];
    setState(() => _choice = index);
    widget.onChoice?.call(index);
    final effect = choice.effect;
    // Zustimmung zum Vorlesen gilt sofort, auch für Ellis Antwort darauf.
    final speakNow = switch (effect) {
      OwlEffect.readAloudOn => true,
      OwlEffect.readAloudOff => false,
      OwlEffect.none => widget.readAloud,
    };
    if (effect == OwlEffect.readAloudOff) unawaited(widget.voice.stop());
    if (effect != OwlEffect.none) widget.onEffect?.call(effect);
    // Auf einer Vortragsfolie übernimmt nach der Zustimmung der Vortrag.
    if (speakNow && widget.showControls) {
      final reply = _reply!;
      _speak(reply.spoken, parts: reply.spokenParts, force: true);
    }
  }

  void _toggleHelp() {
    final help = _help;
    if (help == null) return;
    setState(() => _showHelp = !_showHelp);
    if (_showHelp) _speak(help.spoken, parts: help.spokenParts);
  }

  void _toggleReadAloud() {
    final next = !widget.readAloud;
    widget.onReadAloudChanged(next);
    if (next) {
      final line = _reply ?? _line;
      _speak(line.spoken, parts: line.spokenParts, force: true);
    } else {
      unawaited(widget.voice.stop());
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final line = _line;
    final prompt = _prompt;
    final reply = _reply;
    final help = _showHelp ? _help : null;
    final ask = widget.ask;
    final mood = owlMoodAt(
      help?.mood ?? reply?.mood ?? line.mood,
      widget.clock(),
    );
    final hasHelp =
        widget.showControls &&
        (widget.line.simpler != null || widget.hint != null);
    final helpLabel = widget.line.simpler != null
        ? 'Erklär\'s mir einfacher'
        : 'Hinweis zur Übung';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              button: hasHelp,
              label: hasHelp ? 'Elli antippen: $helpLabel' : null,
              excludeSemantics: true,
              child: GestureDetector(
                onTap: hasHelp ? _toggleHelp : null,
                child: ValueListenableBuilder<bool>(
                  valueListenable: widget.voice.isSpeaking,
                  builder: (context, speaking, _) => OwlAvatar(
                    mood: mood,
                    speaking: speaking,
                    size: widget.avatarSize,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OwlBubble(text: line.text),
                  if (prompt != null) ...[
                    const SizedBox(height: 6),
                    OwlBubble(text: prompt.text),
                  ],
                  if (help != null) ...[
                    const SizedBox(height: 6),
                    Semantics(
                      liveRegion: true,
                      child: OwlBubble(text: help.text, emphasis: true),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        if (widget.showControls)
          Padding(
            padding: EdgeInsets.only(left: widget.avatarSize + 4),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 4,
              children: [
                IconButton(
                  tooltip: widget.readAloud
                      ? 'Vorlesen ausschalten'
                      : 'Vorlesen einschalten',
                  isSelected: widget.readAloud,
                  onPressed: _toggleReadAloud,
                  icon: const Icon(Icons.volume_off_outlined),
                  selectedIcon: const Icon(Icons.volume_up),
                ),
                if (hasHelp)
                  TextButton(
                    onPressed: _toggleHelp,
                    child: Text(_showHelp ? 'Ausblenden' : helpLabel),
                  ),
              ],
            ),
          ),
        if (widget.readAloud)
          ValueListenableBuilder<bool?>(
            valueListenable: widget.voice.available,
            builder: (context, available, _) => available == false
                ? Padding(
                    padding: EdgeInsets.only(left: widget.avatarSize + 14),
                    child: Text(
                      'Auf diesem Gerät ist keine deutsche Stimme eingerichtet. '
                      'Elli bleibt deshalb beim Text.',
                      style: TextStyle(color: palette.textMuted, fontSize: 12),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        if (ask != null) ...[
          const SizedBox(height: 6),
          Padding(
            padding: EdgeInsets.only(left: widget.avatarSize + 10),
            child: OwlAskChips(
              ask: ask,
              selected: _choice,
              onSelected: _choose,
            ),
          ),
          if (reply != null) ...[
            const SizedBox(height: 10),
            Padding(
              padding: EdgeInsets.only(left: widget.avatarSize + 10),
              child: Semantics(
                liveRegion: true,
                child: OwlBubble(text: reply.text),
              ),
            ),
          ],
        ],
      ],
    );
  }
}

/// Ellis Sprechblase.
class OwlBubble extends StatelessWidget {
  const OwlBubble({required this.text, super.key, this.emphasis = false});

  final String text;
  final bool emphasis;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    return Semantics(
      label: 'Elli sagt: $text',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: emphasis
              ? palette.accent.withValues(alpha: 0.1)
              : palette.surfaceRaised,
          borderRadius: const BorderRadius.only(
            topRight: Radius.circular(16),
            bottomLeft: Radius.circular(16),
            bottomRight: Radius.circular(16),
            topLeft: Radius.circular(4),
          ),
          border: Border.all(color: palette.accent.withValues(alpha: 0.3)),
        ),
        child: Text(text, style: TextStyle(color: palette.text, height: 1.45)),
      ),
    );
  }
}

/// Die Antwort-Chips zu Ellis Frage.
class OwlAskChips extends StatelessWidget {
  const OwlAskChips({
    super.key,
    required this.ask,
    required this.selected,
    required this.onSelected,
  });

  final OwlAsk ask;
  final int? selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (var i = 0; i < ask.choices.length; i++)
        ChoiceChip(
          label: Text(ask.choices[i].label),
          selected: selected == i,
          onSelected: (_) => onSelected(i),
        ),
    ],
  );
}
