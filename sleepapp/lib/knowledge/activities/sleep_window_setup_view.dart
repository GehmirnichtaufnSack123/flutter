import 'package:material_ui/material_ui.dart';

import '../../app_theme.dart';
import '../../sleep_entry.dart';
import '../activity_frame.dart';
import '../course/course_progress.dart';
import '../course_session.dart';
import '../knowledge_model.dart';
import '../safety_texts.dart';
import '../sleep_window/clock_time_field.dart';
import '../sleep_window/sleep_window_plan.dart';
import '../soft_transitions.dart';
import 'safety_check_view.dart';

enum _Stage { safety, wakeTime, target, done }

/// Assistent für das Schlaffenster in M5:
/// 1. Sicherheitsfragen. Bei einem Ja empfiehlt Elli ärztliche Rücksprache
///    und bietet den Weg ohne Schlaffenster an.
/// 2. Feste Aufstehzeit, auch am Wochenende.
/// 3. Vorschlag für das Bettzeit-Ziel aus der Ausgangswoche. Länger geht,
///    kürzer nicht. Gestartet wird nur nach ausdrücklicher Bestätigung.
///
/// Die Antworten auf die Sicherheitsfragen werden nicht gespeichert.
class SleepWindowSetupView extends StatefulWidget {
  const SleepWindowSetupView({
    super.key,
    required this.activity,
    required this.session,
    required this.onCompleted,
  });

  final SleepWindowSetupActivity activity;
  final CourseSession session;
  final VoidCallback onCompleted;

  @override
  State<SleepWindowSetupView> createState() => _SleepWindowSetupViewState();
}

class _SleepWindowSetupViewState extends State<SleepWindowSetupView> {
  late _Stage _stage;
  late final BaselineWeek? _baseline = BaselineWeek.fromEntries(
    widget.session.entries,
    widget.session.now(),
  );
  final Map<int, bool> _answers = {};

  /// Mit Schlaffenster (sonst: weiter mit fester Aufstehzeit).
  bool _withWindow = true;
  late String _wakeTime =
      widget.session.sleepWindow.wakeTime ?? _baseline?.suggestedWakeTime ?? '07:00';
  late int _target = _baseline?.suggestedTargetMinutes ?? minimumBedTargetMinutes;
  bool _saving = false;

  List<SafetyItem> get _items => widget.activity.safetyItems;
  bool get _answered => _answers.length == _items.length;
  bool get _concern => _answers.values.any((yes) => yes);
  SleepWindowState get _window => widget.session.sleepWindow;

  @override
  void initState() {
    super.initState();
    final status = _window.status;
    final running =
        status == SleepWindowStatus.active || status == SleepWindowStatus.paused;
    _stage = running ? _Stage.done : _Stage.safety;
    if (running) _completeAfterFrame();
  }

  void _completeAfterFrame() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onCompleted();
    });
  }

  void _goTo(_Stage stage, {bool? withWindow}) {
    setState(() {
      _stage = stage;
      if (withWindow != null) _withWindow = withWindow;
    });
  }

  Future<void> _save(Future<void> Function() action) async {
    setState(() => _saving = true);
    try {
      await action();
      if (!mounted) return;
      setState(() {
        _saving = false;
        _stage = _Stage.done;
      });
      widget.onCompleted();
    } on Object catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Das konnte nicht gespeichert werden: $error')),
      );
    }
  }

  Future<void> _start() {
    final baseline = _baseline!;
    return _save(
      () => widget.session.startSleepWindow(
        targetMinutes: _target,
        wakeTime: _wakeTime,
        baseline: baseline,
      ),
    );
  }

  Future<void> _decline() =>
      _save(() => widget.session.declineSleepWindow(wakeTime: _wakeTime));

  @override
  Widget build(BuildContext context) {
    final activity = widget.activity;
    return ActivityFrame(
      title: activity.title,
      instruction: activity.instruction,
      learningGoal: activity.learningGoal,
      child: SoftSize(
        child: KeyedSubtree(
          key: ValueKey(_stage),
          child: switch (_stage) {
            _Stage.safety => _safetyStage(),
            _Stage.wakeTime => _wakeTimeStage(),
            _Stage.target => _targetStage(),
            _Stage.done => _doneStage(),
          },
        ),
      ),
    );
  }

  // 1. Sicherheitsfragen ----------------------------------------------------

  Widget _safetyStage() {
    final palette = context.sleepPalette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _StageLabel('Schritt 1 von 3: Kurz zur Sicherheit'),
        for (var i = 0; i < _items.length; i++) ...[
          SafetyQuestionTile(
            item: _items[i],
            answer: _answers[i],
            onAnswer: (yes) => setState(() => _answers[i] = yes),
          ),
          if (i < _items.length - 1)
            Divider(color: palette.violet.withValues(alpha: 0.2), height: 20),
        ],
        if (_answered && _concern) ...[
          Semantics(
            liveRegion: true,
            child: SafetyResultCard(
              icon: Icons.health_and_safety_outlined,
              title: 'Bitte sprich vorher mit deiner Ärztin oder deinem Arzt',
              body:
                  'Bei dem, was du angegeben hast, kann ein Schlaffenster '
                  'ungünstig sein, etwa weil die Müdigkeit anfangs zunimmt. '
                  'Du kannst den Kurs ohne Schlaffenster fortsetzen: mit einer '
                  'festen Aufstehzeit und den Regeln für Bett und Schlaf. Das '
                  'Schlaffenster kannst du später jederzeit starten.\n\n'
                  '$getUpRuleCaution',
              color: palette.awake,
            ),
          ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: () => _goTo(_Stage.wakeTime, withWindow: false),
            child: const Text('Ohne Schlaffenster weitermachen'),
          ),
          const SizedBox(height: 6),
          // TODO(fachlich): Prüfen, ob ein Start nach ärztlicher Rücksprache
          // in der App angeboten werden soll (derzeit mit Bestätigung).
          TextButton(
            onPressed: _baseline == null
                ? null
                : () => _goTo(_Stage.wakeTime, withWindow: true),
            child: const Text('Ich habe das ärztlich abgeklärt und möchte starten'),
          ),
        ],
        if (_answered && !_concern) ...[
          Semantics(
            liveRegion: true,
            child: SafetyResultCard(
              icon: Icons.check_circle_outline,
              title: 'Nichts spricht dagegen',
              body:
                  'Danke fürs Beantworten. Als Nächstes wählst du deine feste '
                  'Aufstehzeit.',
              color: palette.accent,
            ),
          ),
          const SizedBox(height: 14),
          if (_baseline == null)
            _BaselineMissing(onDecline: () => _goTo(_Stage.wakeTime, withWindow: false))
          else ...[
            FilledButton(
              onPressed: () => _goTo(_Stage.wakeTime, withWindow: true),
              child: const Text('Weiter zur Aufstehzeit'),
            ),
            TextButton(
              onPressed: () => _goTo(_Stage.wakeTime, withWindow: false),
              child: const Text('Ich möchte erst mal ohne Schlaffenster weitermachen'),
            ),
          ],
        ],
      ],
    );
  }

  // 2. Aufstehzeit ----------------------------------------------------------

  Widget _wakeTimeStage() {
    final palette = context.sleepPalette;
    final suggestion = _baseline?.suggestedWakeTime;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _StageLabel(
          _withWindow ? 'Schritt 2 von 3: Deine Aufstehzeit' : 'Deine feste Aufstehzeit',
        ),
        Text(
          'Wähle eine Uhrzeit, zu der du an allen sieben Tagen aufstehen kannst, '
          'auch am Wochenende. Eine feste Aufstehzeit stabilisiert deine innere '
          'Uhr, auch nach einer schlechten Nacht.',
          style: TextStyle(color: palette.text, height: 1.45),
        ),
        if (suggestion != null) ...[
          const SizedBox(height: 6),
          Text(
            'In deiner Ausgangswoche bist du im Schnitt um $suggestion Uhr aufgestanden.',
            style: TextStyle(color: palette.textMuted, height: 1.45),
          ),
        ],
        const SizedBox(height: 14),
        ClockTimeField(
          label: 'Aufstehzeit',
          value: _wakeTime,
          onChanged: (value) => setState(() => _wakeTime = value),
        ),
        const SizedBox(height: 16),
        if (_withWindow)
          FilledButton(
            onPressed: () => _goTo(_Stage.target),
            child: const Text('Weiter zum Bettzeit-Ziel'),
          )
        else
          FilledButton(
            onPressed: _saving ? null : _decline,
            child: const Text('Mit dieser Aufstehzeit weitermachen'),
          ),
        TextButton(
          onPressed: () => _goTo(_Stage.safety),
          child: const Text('Zurück'),
        ),
      ],
    );
  }

  // 3. Bettzeit-Ziel --------------------------------------------------------

  Widget _targetStage() {
    final palette = context.sleepPalette;
    final baseline = _baseline!;
    final suggestion = baseline.suggestedTargetMinutes;
    final legacy = _window.legacyTargetMinutes;
    final bedTime = earliestBedTime(_wakeTime, _target);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _StageLabel('Schritt 3 von 3: Dein Bettzeit-Ziel'),
        Text(
          'In deiner Ausgangswoche hast du im Schnitt '
          '${formatDuration(baseline.averageSleepMinutes)} geschlafen. Mein '
          'Vorschlag ist deshalb ein Bettzeit-Ziel von '
          '${formatBedTarget(suggestion)}: deine Schlafdauer, auf 15 Minuten '
          'gerundet und nie unter 5 Stunden.',
          style: TextStyle(color: palette.text, height: 1.45),
        ),
        const SizedBox(height: 14),
        Semantics(
          container: true,
          liveRegion: true,
          label:
              'Bettzeit-Ziel ${formatBedTarget(_target)}. Aufstehen um $_wakeTime Uhr, '
              'frühestens ins Bett um $bedTime Uhr.',
          child: ExcludeSemantics(
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: palette.accent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'Kürzer geht nicht',
                        onPressed: _target > suggestion
                            ? () => setState(() => _target -= bedTargetStepMinutes)
                            : null,
                        icon: const Icon(Icons.remove),
                      ),
                      Expanded(
                        child: Text(
                          formatBedTarget(_target),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: palette.text,
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: '15 Minuten mehr',
                        onPressed: _target < maximumBedTargetMinutes
                            ? () => setState(() => _target += bedTargetStepMinutes)
                            : null,
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Aufstehen um $_wakeTime Uhr · frühestens ins Bett um $bedTime Uhr',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: palette.text),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Du kannst etwas mehr Zeit wählen, aber nicht weniger als den Vorschlag. '
          'Ins Bett gehst du frühestens zur genannten Uhrzeit und erst, wenn du '
          'schläfrig bist.',
          style: TextStyle(color: palette.textMuted, fontSize: 13, height: 1.4),
        ),
        if (legacy != null) ...[
          const SizedBox(height: 10),
          if (legacy >= suggestion)
            OutlinedButton(
              onPressed: () => setState(() => _target = normalizeBedTargetMinutes(legacy)),
              child: Text('Früheres Ziel übernehmen (${formatBedTarget(legacy)})'),
            )
          else
            Text(
              'Dein früheres Ziel von ${formatBedTarget(legacy)} liegt unter dem '
              'Vorschlag aus deiner Ausgangswoche. Wir starten deshalb mit dem '
              'Vorschlag.',
              style: TextStyle(color: palette.textMuted, fontSize: 13, height: 1.4),
            ),
        ],
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _saving ? null : _start,
          icon: const Icon(Icons.bedtime_outlined),
          label: const Text('Schlaffenster ab heute Abend starten'),
        ),
        TextButton(
          onPressed: _saving ? null : _decline,
          child: const Text('Doch ohne Schlaffenster weitermachen'),
        ),
        TextButton(
          onPressed: () => _goTo(_Stage.wakeTime),
          child: const Text('Zurück'),
        ),
      ],
    );
  }

  // Ergebnis ----------------------------------------------------------------

  Widget _doneStage() {
    final palette = context.sleepPalette;
    final window = _window;
    final wake = window.wakeTime;
    final (title, body) = switch (window.status) {
      SleepWindowStatus.active => (
        'Dein Schlaffenster steht',
        'Bettzeit-Ziel ${formatBedTarget(window.targetMinutes ?? minimumBedTargetMinutes)}. '
            'Aufstehen um $wake Uhr, frühestens ins Bett um '
            '${earliestBedTime(wake ?? '07:00', window.targetMinutes ?? minimumBedTargetMinutes)} Uhr. '
            'Anpassungen besprichst du mit Elli im Wochen-Check-in.',
      ),
      SleepWindowStatus.paused => (
        'Dein Schlaffenster ist pausiert',
        'Fortsetzen kannst du über das Bettzeit-Ziel im Schlaftagebuch oder im Kurs.',
      ),
      _ => (
        'Weiter ohne Schlaffenster',
        '${wake == null ? '' : 'Deine feste Aufstehzeit: $wake Uhr. '}'
            'Der Kurs setzt jetzt auf die feste Aufstehzeit und die Regeln '
            'für Bett und Schlaf. Das Schlaffenster kannst du später '
            'jederzeit im Kurs starten.',
      ),
    };
    return Semantics(
      liveRegion: true,
      child: SafetyResultCard(
        icon: window.status == SleepWindowStatus.active
            ? Icons.bedtime_outlined
            : Icons.check_circle_outline,
        title: title,
        body: body,
        color: palette.accent,
      ),
    );
  }
}

class _StageLabel extends StatelessWidget {
  const _StageLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: TextStyle(
          color: palette.accent,
          fontWeight: FontWeight.w700,
          fontSize: 13,
        ),
      ),
    );
  }
}

class _BaselineMissing extends StatelessWidget {
  const _BaselineMissing({required this.onDecline});

  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Für den Vorschlag brauche ich eine Ausgangswoche: mindestens '
          '$baselineWeekNights eingetragene Nächte aus den letzten '
          '$baselineWithinDays Tagen. Sobald sie da ist, kannst du das '
          'Schlaffenster im Kurs starten.',
          style: TextStyle(color: palette.text, height: 1.45),
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          onPressed: onDecline,
          child: const Text('Bis dahin ohne Schlaffenster weitermachen'),
        ),
      ],
    );
  }
}
