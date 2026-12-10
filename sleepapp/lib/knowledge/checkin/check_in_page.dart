import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../app_theme.dart';
import '../../sleep_entry.dart';
import '../course/check_in_record.dart';
import '../course/course_controller.dart';
import '../course/course_evaluation.dart';
import '../course/course_progress.dart';
import '../course/sleep_focus.dart';
import '../knowledge_model.dart';
import '../owl_guide.dart';
import '../owl_voice.dart';
import '../safety_texts.dart';
import '../sleep_window/sleep_window_plan.dart';
import 'check_in_content.dart';
import 'check_in_model.dart';
import 'diary_metrics.dart';
import 'metric_chart.dart';
import 'tips.dart';

enum _Part { mood, metrics, questions, window, tips, warnings, outlook }

/// Ein Check-in mit Elli in festen Schritten: Befinden, Kennzahlen, Fragen,
/// Tipps, Warnzeichen (nur bei Bedarf), Ausblick. Weiter geht es nur auf
/// Knopfdruck; jede Frage darf unbeantwortet bleiben. Gespeichert wird erst
/// beim Abschließen.
class CheckInPage extends StatefulWidget {
  const CheckInPage({
    super.key,
    required this.controller,
    required this.definition,
    required this.userStarted,
    this.stepId,
    this.voice,
  });

  final CourseController controller;
  final CheckInDefinition definition;

  /// Selbst gestartet (zählt nicht zur Drei-Tage-Grenze).
  final bool userStarted;

  /// Kursschritt, den der Check-in abschließt.
  final String? stepId;

  /// Für Tests; sonst legt die Seite eine eigene Stimme an.
  final OwlVoice? voice;

  @override
  State<CheckInPage> createState() => _CheckInPageState();
}

class _CheckInPageState extends State<CheckInPage> {
  late final OwlVoice _voice =
      widget.voice ?? OwlVoice(pace: () => widget.controller.speechPace);
  late final AppLifecycleListener _lifecycle;
  late final DateTime _now = widget.controller.now();
  late final SleepWindowState _windowBefore = widget.controller.sleepWindow;
  late final DiaryComparison _comparison = compareToBaseline(
    widget.controller.entries,
    _now,
    baselineFrom: _windowBefore.baselineFrom,
    baselineTo: _windowBefore.baselineTo,
  );
  late final List<MetricComparison> _shownMetrics = selectMetrics(
    _comparison,
    nightTypes: widget.controller.progress.nightTypes,
  );
  final Map<String, Set<String>> _answers = {};
  int _page = 0;
  bool _saving = false;

  /// Gewähltes Bettzeit-Ziel im Teil zum Schlaffenster; null heißt: so lassen.
  int? _chosenTarget;

  CourseController get _controller => widget.controller;

  List<CheckInQuestion> get _questions => [
    for (final question in widget.definition.questions)
      if (question.askWhen.applies(_controller.progress)) question,
  ];

  Map<String, double> get _metricAverages => {
    for (final entry in _comparison.metrics.entries)
      entry.key.name: entry.value.recentAverage,
  };

  List<CheckInWarning> get _warnings => checkInWarnings(
    answers: _answers,
    metrics: _metricAverages,
    previous: _controller.progress.lastCheckIn,
    now: _now,
  );

  TipContext get _tipContext => TipContext(
    nights: [
      for (final entry in _controller.entries)
        if (_inRecentWindow(entry.date)) entry,
    ],
    answers: _answers,
    nightTypes: _controller.progress.nightTypes.toSet(),
    focuses: _focuses.toSet(),
  );

  // Schwerpunkt ------------------------------------------------------------

  /// Was im Tagebuch am meisten auffällt, nur im „Ersten Blick“.
  late final SleepFocus? _diaryFocus =
      widget.definition.id == firstLookCheckIn.id
      ? focusFromDiary(
          sleepLatency:
              _comparison.metrics[DiaryMetric.sleepLatency]?.recentAverage,
          wakeAfterSleepOnset: _comparison
              .metrics[DiaryMetric.wakeAfterSleepOnset]
              ?.recentAverage,
        )
      : null;

  /// Ob der Schwerpunkt aus dem Tagebuch übernommen wird; null, solange
  /// nichts entschieden ist. Gespeichert wird beim Abschließen.
  bool? _takeDiaryFocus;

  List<SleepFocus> get _savedFocuses =>
      sleepFocuses(_controller.profileSelection);

  List<SleepFocus> get _focuses => sleepFocuses(
    (kind) => kind == ProfileKind.diaryFocus && _takeDiaryFocus == true
        ? [_diaryFocus!.name]
        : _controller.profileSelection(kind),
  );

  List<CourseTip> get _tips => selectTips(
    tipLibrary,
    _tipContext,
    recentlyShown: {...?_controller.progress.lastCheckIn?.tipIds},
  );

  List<_Part> get _parts => [
    _Part.mood,
    _Part.metrics,
    _Part.questions,
    if (_hasWindowPart) _Part.window,
    _Part.tips,
    if (_warnings.isNotEmpty) _Part.warnings,
    _Part.outlook,
  ];

  // Schlaffenster ----------------------------------------------------------

  bool get _hasWindowPart => switch (widget.definition.windowPart) {
    CheckInWindowPart.none => false,
    CheckInWindowPart.adjust =>
      _windowBefore.isActive && _windowBefore.targetMinutes != null,
    CheckInWindowPart.resume =>
      _windowBefore.status == SleepWindowStatus.paused,
  };

  int get _currentTarget =>
      _windowBefore.targetMinutes ?? minimumBedTargetMinutes;

  bool get _dangerousSleepiness =>
      _answers[sleepinessQuestionId]?.contains(yesOptionId) ?? false;

  AdjustmentSuggestion get _suggestion => suggestAdjustment(
    currentTarget: _currentTarget,
    weekNights: windowWeekNights(_controller.entries, _windowBefore, _now),
    dangerousSleepiness: _dangerousSleepiness,
  );

  int get _targetAfter => _chosenTarget ?? _currentTarget;

  /// Der neue Zustand des Schlaffensters; null, wenn sich nichts ändert.
  SleepWindowState? get _windowAfter {
    if (!_hasWindowPart) return null;
    return switch (widget.definition.windowPart) {
      CheckInWindowPart.none => null,
      CheckInWindowPart.adjust =>
        _targetAfter == _currentTarget
            ? null
            : adjustedWindow(_windowBefore, _targetAfter),
      CheckInWindowPart.resume => resumedWindow(
        _windowBefore,
        targetMinutes: _targetAfter,
        now: _controller.now(),
      ),
    };
  }

  bool _inRecentWindow(String date) {
    final today = DateTime(_now.year, _now.month, _now.day);
    final start = today.subtract(const Duration(days: recentWindowNights));
    final night = DateTime.tryParse(date);
    return night != null && !night.isBefore(start);
  }

  @override
  void initState() {
    super.initState();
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

  void _go(int delta) {
    _stopVoice();
    setState(() => _page = (_page + delta).clamp(0, _parts.length - 1));
  }

  void _answer(String questionId, String optionId, {required bool multiple}) {
    setState(() {
      final current = _answers[questionId] ?? <String>{};
      if (!multiple) {
        _answers[questionId] = {optionId};
      } else if (current.contains(optionId)) {
        current.remove(optionId);
        _answers[questionId] = current;
      } else {
        _answers[questionId] = {...current, optionId};
      }
      // Nach „nicht niedergeschlagen“ entfällt die Nachfrage samt Antwort.
      if (questionId == moodQuestionId && optionId != lowMoodOptionId) {
        _answers.remove(hopelessQuestionId);
      }
    });
  }

  Future<void> _finish() async {
    _stopVoice();
    setState(() => _saving = true);
    final record = CheckInRecord(
      definitionId: widget.definition.id,
      stepId: widget.stepId,
      at: _controller.now(),
      userStarted: widget.userStarted,
      answers: {
        for (final entry in _answers.entries)
          if (entry.value.isNotEmpty) entry.key: entry.value.toList(),
      },
      metrics: _metricAverages,
      baselineMetrics: {
        for (final entry in _comparison.metrics.entries)
          if (entry.value.baselineAverage case final double value)
            entry.key.name: value,
      },
      tipIds: [for (final tip in _tips) tip.id],
      warnings: [for (final warning in _warnings) warning.name],
      adjustment: _hasWindowPart &&
              widget.definition.windowPart == CheckInWindowPart.adjust
          ? _suggestion.kind.name
          : null,
      targetBefore: _hasWindowPart ? _currentTarget : null,
      targetAfter: _hasWindowPart ? _targetAfter : null,
    );
    try {
      if (_takeDiaryFocus == true) {
        await _controller.saveProfileSelection(ProfileKind.diaryFocus, [
          _diaryFocus!.name,
        ]);
      }
      await _controller.saveCheckIn(record, window: _windowAfter);
      if (mounted) Navigator.of(context).pop();
    } on Object catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Der Check-in konnte nicht gespeichert werden: $error')),
      );
    }
  }

  OwlGuide _guide(
    OwlLine line, {
    OwlAsk? ask,
    ValueChanged<int>? onChoice,
    int? initialChoice,
  }) => OwlGuide(
    line: line,
    ask: ask,
    onChoice: onChoice,
    initialChoice: initialChoice,
    voice: _voice,
    data: _controller.data,
    readAloud: _controller.readAloud,
    onReadAloudChanged: (value) => unawaited(_controller.setReadAloud(value)),
    clock: _controller.now,
  );

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) => _build(context),
    );
  }

  Widget _build(BuildContext context) {
    final palette = context.sleepPalette;
    final parts = _parts;
    final page = _page.clamp(0, parts.length - 1);
    final part = parts[page];
    final isLast = part == _Part.outlook;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.definition.title),
        leading: IconButton(
          tooltip: 'Check-in schließen',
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
                    label: 'Teil ${page + 1} von ${parts.length}',
                    child: ExcludeSemantics(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: (page + 1) / parts.length,
                          minHeight: 5,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    key: ValueKey(part),
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
                    child: switch (part) {
                      _Part.mood => _moodPart(),
                      _Part.metrics => _metricsPart(),
                      _Part.questions => _questionsPart(),
                      _Part.window => _windowPart(),
                      _Part.tips => _tipsPart(),
                      _Part.warnings => _warningsPart(),
                      _Part.outlook => _outlookPart(),
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 14),
                  child: Row(
                    children: [
                      if (page > 0)
                        TextButton.icon(
                          onPressed: () => _go(-1),
                          icon: const Icon(Icons.arrow_back),
                          label: const Text('Zurück'),
                        ),
                      const Spacer(),
                      // Flexible: auf schmalen Geräten und mit großer Schrift
                      // bricht die Beschriftung um, statt überzulaufen.
                      Flexible(
                        flex: 4,
                        child: isLast
                            ? FilledButton.icon(
                                onPressed: _saving ? null : _finish,
                                icon: const Icon(Icons.check),
                                label: const Text('Check-in abschließen'),
                              )
                            : FilledButton.icon(
                                onPressed: () => _go(1),
                                icon: const Icon(Icons.arrow_forward),
                                label: const Text('Weiter'),
                              ),
                      ),
                    ],
                  ),
                ),
                if (_saving) LinearProgressIndicator(color: palette.accent),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // 1. Befinden -------------------------------------------------------------

  Widget _moodPart() {
    final options = moodQuestion.options;
    final chosen = _answers[moodQuestionId]?.firstOrNull;
    final index = options.indexWhere((option) => option.id == chosen);
    final lowMood = chosen == lowMoodOptionId;
    final hopeless = _answers[hopelessQuestionId]?.contains(yesOptionId) ?? false;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _guide(
          widget.definition.greeting,
          ask: OwlAsk(
            prompt: OwlLine(moodQuestion.prompt, mood: OwlMood.curious),
            choices: [
              for (final option in options)
                OwlChoice(
                  label: option.label,
                  reply: option.reply ?? const OwlLine('Danke.'),
                ),
            ],
          ),
          initialChoice: index < 0 ? null : index,
          onChoice: (i) => _answer(moodQuestionId, options[i].id, multiple: false),
        ),
        if (lowMood) ...[
          const SizedBox(height: 18),
          _QuestionBlock(
            question: hopelessQuestion,
            selected: _answers[hopelessQuestionId] ?? const {},
            onSelected: (id) => _answer(hopelessQuestionId, id, multiple: false),
          ),
        ],
        if (hopeless) ...[
          const SizedBox(height: 12),
          const _NoticeCard(
            icon: Icons.support_agent_outlined,
            title: crisisNoticeTitle,
            body: crisisNotice,
            urgent: true,
          ),
        ],
      ],
    );
  }

  // 2. Kennzahlen -----------------------------------------------------------

  Widget _metricsPart() {
    if (_shownMetrics.isEmpty) {
      return _guide(
        const OwlLine(
          'Für Kennzahlen brauche ich mindestens drei eingetragene Nächte aus der letzten Woche. Sobald sie da sind, zeige ich dir hier deine Werte.',
          mood: OwlMood.thinking,
        ),
      );
    }
    final sentences = {
      for (final metric in _shownMetrics) metric.metric: describeMetric(metric),
    };
    final first = sentences[_shownMetrics.first.metric]!;
    final intro = _comparison.hasBaseline
        ? 'Ich habe deine letzten ${_comparison.recentNights} Nächte mit deinem Start verglichen.'
        : 'Das sind deine ersten Nächte. Noch gibt es keinen Vergleich, aber schon ein erstes Bild.';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _guide(
          OwlLine(
            '$intro ${first.text}',
            spokenText: '$intro ${first.spoken}',
            mood: OwlMood.thinking,
          ),
        ),
        for (final metric in _shownMetrics) ...[
          const SizedBox(height: 12),
          MetricChart(comparison: metric, sentence: sentences[metric.metric]!.text),
        ],
        if (widget.definition.id == firstLookCheckIn.id) ...[
          const SizedBox(height: 12),
          _FocusReview(
            saved: _savedFocuses,
            fromDiary: _diaryFocus,
            take: _takeDiaryFocus,
            onChanged: (take) => setState(() => _takeDiaryFocus = take),
          ),
        ],
        const SizedBox(height: 10),
        Text(
          'Alle Werte sind Schätzungen aus deinem Tagebuch und schwanken von Nacht zu Nacht.',
          style: TextStyle(color: context.sleepPalette.textMuted, fontSize: 12),
        ),
      ],
    );
  }

  // 3. Fragen ---------------------------------------------------------------

  Widget _questionsPart() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _guide(
          const OwlLine(
            'Ein paar kurze Fragen dazu, wie es dir mit der Umsetzung geht. Antworte, wie es für dich passt. Überspringen ist auch in Ordnung.',
            mood: OwlMood.curious,
          ),
        ),
        for (final question in _questions) ...[
          const SizedBox(height: 18),
          _QuestionBlock(
            question: question,
            selected: _answers[question.id] ?? const {},
            onSelected: (id) => _answer(question.id, id, multiple: question.multiple),
          ),
        ],
      ],
    );
  }

  // 3b. Schlaffenster -------------------------------------------------------

  /// Ellis Einordnung des Vorschlags. Der User entscheidet; ohne Auswahl
  /// bleibt das Ziel, wie es ist.
  OwlLine _adjustmentLine(AdjustmentSuggestion suggestion) {
    final efficiency = suggestion.efficiency;
    final current = formatBedTarget(suggestion.currentTarget);
    final proposed = formatBedTarget(suggestion.suggestedTarget);
    return switch (suggestion.kind) {
      AdjustmentKind.extendForSafety => OwlLine(
        'Du nickst tagsüber ungewollt ein. Das hat Vorrang: Ich schlage vor, dein Fenster auf $proposed zu verlängern. Bitte lass die Müdigkeit ärztlich abklären, und fahr bis dahin nicht Auto, wenn du müde bist.',
        mood: OwlMood.comforting,
      ),
      AdjustmentKind.keepLogging => OwlLine(
        'Diese Woche sind ${suggestion.nights} Nächte eingetragen. Für einen Vorschlag brauche ich mindestens $adjustmentMinimumNights. Lass dein Ziel deshalb erst mal bei $current und trag weiter ein, dann schauen wir nächste Woche.',
        mood: OwlMood.encouraging,
      ),
      AdjustmentKind.extend => OwlLine(
        'Deine Schlafeffizienz lag diese Woche bei $efficiency %. Dein Schlaf ist dichter geworden. Ich schlage vor, dein Fenster um 15 Minuten auf $proposed zu verlängern.',
        spokenText:
            'Deine Schlafeffizienz lag diese Woche bei $efficiency Prozent. Dein Schlaf ist dichter geworden. Ich schlage vor, dein Fenster um 15 Minuten zu verlängern.',
        mood: OwlMood.pleased,
      ),
      AdjustmentKind.atMaximum => OwlLine(
        'Deine Schlafeffizienz lag bei $efficiency %, und dein Fenster ist mit $current schon so lang, wie es hier geht. Es bleibt deshalb so.',
        spokenText:
            'Deine Schlafeffizienz lag bei $efficiency Prozent, und dein Fenster ist schon so lang, wie es hier geht.',
        mood: OwlMood.pleased,
      ),
      AdjustmentKind.keep => OwlLine(
        'Deine Schlafeffizienz lag bei $efficiency %. Das passt. Ich schlage vor, dein Ziel bei $current zu lassen.',
        spokenText:
            'Deine Schlafeffizienz lag bei $efficiency Prozent. Das passt. Ich schlage vor, dein Ziel so zu lassen.',
        mood: OwlMood.encouraging,
      ),
      AdjustmentKind.keepWithHint => OwlLine(
        'Deine Schlafeffizienz lag bei $efficiency %. Dein Schlaf braucht noch etwas Zeit, um dichter zu werden. Bleib bei $current und achte besonders auf die Grundregeln: erst schläfrig ins Bett, bei langem Wachliegen aufstehen.',
        spokenText:
            'Deine Schlafeffizienz lag bei $efficiency Prozent. Dein Schlaf braucht noch etwas Zeit, um dichter zu werden. Bleib bei deinem Ziel und achte besonders auf die Grundregeln.',
        mood: OwlMood.comforting,
      ),
    };
  }

  /// Wahlmöglichkeiten: so lassen, Vorschlag, etwas mehr; kürzer nur im
  /// Wochen-Check-in, ohne Tagesmüdigkeit und nie unter 5 Stunden.
  List<({int target, String label, String? note})> _targetOptions() {
    final current = _currentTarget;
    final resume = widget.definition.windowPart == CheckInWindowPart.resume;
    final suggested = resume ? current : _suggestion.suggestedTarget;
    final options = <({int target, String label, String? note})>[
      (
        target: current,
        label: resume
            ? 'So fortsetzen: ${formatBedTarget(current)}'
            : 'Ziel so lassen: ${formatBedTarget(current)}',
        note: null,
      ),
      if (suggested != current)
        (
          target: suggested,
          label: 'Vorschlag übernehmen: ${formatBedTarget(suggested)}',
          note: null,
        ),
      for (final extra in resume ? const [15, 30] : const [15])
        if (current + extra <= maximumBedTargetMinutes &&
            current + extra != suggested)
          (
            target: current + extra,
            label: '$extra Minuten mehr: ${formatBedTarget(current + extra)}',
            note: null,
          ),
      if (!resume &&
          !_dangerousSleepiness &&
          current - bedTargetStepMinutes >= minimumBedTargetMinutes)
        (
          target: current - bedTargetStepMinutes,
          label:
              '15 Minuten weniger: ${formatBedTarget(current - bedTargetStepMinutes)}',
          note: 'Nur, wenn du dich damit wohlfühlst. Nie unter 5 Stunden.',
        ),
    ];
    return options;
  }

  Widget _windowPart() {
    final palette = context.sleepPalette;
    final resume = widget.definition.windowPart == CheckInWindowPart.resume;
    final wake = _windowBefore.wakeTime ?? '07:00';
    final line = resume
        ? OwlLine(
            'Vor der Pause war dein Bettzeit-Ziel ${formatBedTarget(_currentTarget)}, mit Aufstehen um $wake Uhr. Möchtest du so weitermachen? Nach einer Pause darf es auch etwas mehr Zeit sein.',
            mood: OwlMood.curious,
          )
        : _adjustmentLine(_suggestion);
    final selected = _targetAfter;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _guide(line),
        if (resume && _dangerousSleepiness) ...[
          const SizedBox(height: 12),
          const _NoticeCard(
            icon: Icons.no_crash_outlined,
            title: 'Müdigkeit am Tag abklären',
            body:
                'Du nickst tagsüber ungewollt ein. Wähle lieber mehr Zeit im Bett und lass die Müdigkeit ärztlich abklären. Fahr bis dahin nicht Auto, wenn du müde bist.',
            urgent: true,
          ),
        ],
        const SizedBox(height: 14),
        Text(
          'Du entscheidest:',
          style: TextStyle(color: palette.text, fontWeight: FontWeight.w600),
        ),
        RadioGroup<int>(
          groupValue: selected,
          onChanged: (value) {
            if (value != null) {
              setState(() => _chosenTarget = value == _currentTarget ? null : value);
            }
          },
          child: Column(
            children: [
              for (final option in _targetOptions())
                RadioListTile<int>(
                  contentPadding: EdgeInsets.zero,
                  value: option.target,
                  title: Text(option.label),
                  subtitle: option.note == null ? null : Text(option.note!),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Semantics(
          liveRegion: true,
          child: Text(
            'Aufstehen um $wake Uhr · frühestens ins Bett um '
            '${earliestBedTime(wake, selected)} Uhr',
            style: TextStyle(color: palette.textMuted, fontSize: 13),
          ),
        ),
      ],
    );
  }

  // 4. Tipps ----------------------------------------------------------------

  Widget _tipsPart() {
    final tips = _tips;
    final context = _tipContext;
    final count = tips.length == 1 ? 'einen Tipp' : '${tips.length} Tipps';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _guide(
          OwlLine(
            'Passend zu deinen Nächten und Antworten habe ich $count für dich.',
            spokenText:
                'Passend zu deinen Nächten und Antworten habe ich $count für dich: '
                '${tips.map((tip) => tip.title).join(', ')}.',
            mood: OwlMood.encouraging,
          ),
        ),
        for (final tip in tips) ...[
          const SizedBox(height: 12),
          _TipCard(tip: tip, reason: tip.condition.reasonFor(context)),
        ],
      ],
    );
  }

  // 5. Warnzeichen ----------------------------------------------------------

  Widget _warningsPart() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _guide(
          const OwlLine(
            'Eine Sache ist mir wichtig, bevor wir abschließen. Bitte nimm sie ernst.',
            mood: OwlMood.comforting,
          ),
        ),
        for (final warning in _warnings) ...[
          const SizedBox(height: 12),
          switch (warning) {
            CheckInWarning.crisis => const _NoticeCard(
              icon: Icons.support_agent_outlined,
              title: crisisNoticeTitle,
              body: crisisNotice,
              urgent: true,
            ),
            CheckInWarning.lowMood => const _NoticeCard(
              icon: Icons.favorite_outline,
              title: 'Gedrückte Stimmung ernst nehmen',
              body:
                  'Schlafprobleme und gedrückte Stimmung hängen oft zusammen. Sprich mit deiner Hausärztin, deinem Hausarzt oder einer Psychotherapeutin darüber. Den Kurs kannst du trotzdem weitermachen.',
            ),
            CheckInWarning.daytimeSleepiness => const _NoticeCard(
              icon: Icons.no_crash_outlined,
              title: 'Müdigkeit am Tag abklären',
              body:
                  'Ungewolltes Einnicken am Tag sollte ärztlich abgeklärt werden. Bis dahin: Fahr nicht Auto und bediene keine gefährlichen Maschinen, wenn du müde bist.',
              urgent: true,
            ),
            CheckInWarning.persistentlyPoor => const _NoticeCard(
              icon: Icons.health_and_safety_outlined,
              title: 'Deine Werte sind seit Längerem sehr niedrig',
              body:
                  'Deine Schlafeffizienz und deine Schlafdauer waren jetzt in zwei Check-ins hintereinander sehr niedrig. Bitte lass das ärztlich abklären. Manchmal steckt eine andere Ursache dahinter, die sich gezielt behandeln lässt.',
            ),
          },
        ],
      ],
    );
  }

  // 6. Ausblick -------------------------------------------------------------

  String _outlookText() {
    final stepId = widget.stepId;
    final progress = stepId == null
        ? _controller.progress
        : _controller.progress.withCompletion(stepId, _now);
    final evaluation = evaluateCourse(
      _controller.definition,
      progress,
      _controller.entries,
      _now,
      unlockAll: _controller.unlockAll,
    );
    final next = evaluation.next;
    if (next != null) {
      return 'Als Nächstes wartet „${next.step.title}“ auf dich.';
    }
    for (final status in evaluation.steps) {
      if (status.state == CourseStepState.locked) {
        return 'Als Nächstes kommt „${status.step.title}“. ${status.hint ?? ''}'.trim();
      }
    }
    return 'Du hast alle Schritte des Kurses geschafft.';
  }

  Widget _outlookPart() {
    final next = _outlookText();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _guide(
          OwlLine(
            'Danke, dass du dir die Zeit genommen hast. $next Trag bis dahin einfach weiter jeden Morgen deine Nacht ein.',
            mood: OwlMood.pleased,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Deine Antworten und Tipps findest du später im Verlauf deiner Check-ins. '
          'Sie bleiben auf diesem Gerät.',
          style: TextStyle(color: context.sleepPalette.textMuted, fontSize: 13),
        ),
      ],
    );
  }
}

/// Vergleicht den Schwerpunkt aus der Anamnese mit dem Tagebuch. Fällt dort
/// etwas anderes auf, entscheidet der User, ob es der neue Schwerpunkt wird.
class _FocusReview extends StatelessWidget {
  const _FocusReview({
    required this.saved,
    required this.fromDiary,
    required this.take,
    required this.onChanged,
  });

  final List<SleepFocus> saved;
  final SleepFocus? fromDiary;
  final bool? take;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final found = fromDiary;
    final labels = saved.map((focus) => '„${focus.label}“').join(' und ');
    final isNew = found != null && !saved.contains(found);
    final observation = switch (found) {
      SleepFocus.fallingAsleep =>
        'In deinem Tagebuch fällt vor allem das lange Einschlafen auf.',
      SleepFocus.stayingAsleep =>
        'In deinem Tagebuch fallen vor allem die Wachzeiten in der Nacht auf.',
      _ =>
        'In deinem Tagebuch sticht bisher weder das Einschlafen noch das Wachliegen in der Nacht heraus.',
    };
    final conclusion = isNew
        ? 'Möchtest du „${found.label}“ zu deinem Schwerpunkt machen?'
        : saved.isEmpty
        ? 'Wir gehen den Kurs einfach der Reihe nach durch.'
        : found == null
        ? 'Wir bleiben bei $labels.'
        : 'Das passt zu dem, was du mir am Anfang erzählt hast. Wir bleiben bei $labels.';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Dein Schwerpunkt',
            style: TextStyle(color: palette.text, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            '$observation $conclusion',
            style: TextStyle(color: palette.text, height: 1.45),
          ),
          if (isNew) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Ja, übernehmen'),
                  selected: take == true,
                  onSelected: (_) => onChanged(true),
                ),
                ChoiceChip(
                  label: const Text('Nein, so lassen'),
                  selected: take == false,
                  onSelected: (_) => onChanged(false),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _QuestionBlock extends StatelessWidget {
  const _QuestionBlock({
    required this.question,
    required this.selected,
    required this.onSelected,
  });

  final CheckInQuestion question;
  final Set<String> selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    CheckInOption? chosen;
    for (final option in question.options) {
      if (selected.contains(option.id) && option.reply != null) chosen = option;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          question.prompt,
          style: TextStyle(color: palette.text, fontWeight: FontWeight.w600, height: 1.4),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final option in question.options)
              question.multiple
                  ? FilterChip(
                      label: Text(option.label),
                      selected: selected.contains(option.id),
                      onSelected: (_) => onSelected(option.id),
                    )
                  : ChoiceChip(
                      label: Text(option.label),
                      selected: selected.contains(option.id),
                      onSelected: (_) => onSelected(option.id),
                    ),
          ],
        ),
        if (chosen?.reply case final OwlLine reply) ...[
          const SizedBox(height: 6),
          Text(reply.text, style: TextStyle(color: palette.textMuted, height: 1.4)),
        ],
      ],
    );
  }
}

class _TipCard extends StatelessWidget {
  const _TipCard({required this.tip, required this.reason});

  final CourseTip tip;
  final String? reason;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final why = reason;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lightbulb_outline, color: palette.accent, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  tip.title,
                  style: TextStyle(color: palette.text, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(tip.text, style: TextStyle(color: palette.text, height: 1.45)),
          if (why != null) ...[
            const SizedBox(height: 6),
            Text(
              'Warum dieser Tipp? $why',
              style: TextStyle(color: palette.textMuted, fontSize: 12, height: 1.4),
            ),
          ],
          const SizedBox(height: 4),
          Text(
            'Quelle: ${tip.source}',
            style: TextStyle(color: palette.textMuted, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _NoticeCard extends StatelessWidget {
  const _NoticeCard({
    required this.icon,
    required this.title,
    required this.body,
    this.urgent = false,
  });

  final IconData icon;
  final String title;
  final String body;
  final bool urgent;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final color = urgent ? palette.awake : palette.accent;
    return Semantics(
      liveRegion: true,
      child: Container(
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
      ),
    );
  }
}

