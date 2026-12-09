import 'package:material_ui/material_ui.dart';

import '../../app_theme.dart';
import '../../sleep_entry.dart';
import '../activity_frame.dart';
import '../knowledge_model.dart';

/// Geführter Probe-Eintrag. Er rechnet mit `calculateSleep` und
/// `validateSleepEntry` aus dem Tagebuch, damit die Übung genau das zeigt,
/// was später mit den eigenen Einträgen passiert. Nichts wird gespeichert.
class DiaryPracticeActivityView extends StatefulWidget {
  const DiaryPracticeActivityView({
    super.key,
    required this.activity,
    required this.onCompleted,
  });

  final DiaryPracticeActivity activity;
  final VoidCallback onCompleted;

  @override
  State<DiaryPracticeActivityView> createState() =>
      _DiaryPracticeActivityViewState();
}

class _DiaryPracticeActivityViewState extends State<DiaryPracticeActivityView> {
  static const int _timeStep = 15;
  static const int _minuteStep = 5;
  static const int _maximumMinutes = 180;

  late String _bed = widget.activity.sample.bedTime;
  late String _lightsOut = widget.activity.sample.lightsOutTime;
  late int _latency = widget.activity.sample.sleepLatencyMinutes;
  late int _waso = widget.activity.sample.wakeAfterSleepOnsetMinutes;
  late String _finalWake = widget.activity.sample.finalWakeTime;
  late String _outOfBed = widget.activity.sample.outOfBedTime;

  SleepEntry get _entry => practiceEntry(
    PracticeNight(
      bedTime: _bed,
      lightsOutTime: _lightsOut,
      sleepLatencyMinutes: _latency,
      wakeAfterSleepOnsetMinutes: _waso,
      finalWakeTime: _finalWake,
      outOfBedTime: _outOfBed,
    ),
  );

  void _change(VoidCallback update) {
    setState(update);
    widget.onCompleted();
  }

  static String _shift(String time, int minutes) {
    final parts = time.split(':');
    final total =
        (int.parse(parts[0]) * 60 + int.parse(parts[1]) + minutes) % 1440;
    String two(int value) => value.toString().padLeft(2, '0');
    return '${two(total ~/ 60)}:${two(total % 60)}';
  }

  Widget _control(PracticeField field) {
    switch (field.kind) {
      case PracticeFieldKind.bedTime:
        return _TimeControl(
          field: field,
          value: _bed,
          onShift: (delta) => _change(() => _bed = _shift(_bed, delta)),
          step: _timeStep,
        );
      case PracticeFieldKind.lightsOut:
        return _TimeControl(
          field: field,
          value: _lightsOut,
          onShift: (delta) =>
              _change(() => _lightsOut = _shift(_lightsOut, delta)),
          step: _timeStep,
        );
      case PracticeFieldKind.finalWake:
        return _TimeControl(
          field: field,
          value: _finalWake,
          onShift: (delta) =>
              _change(() => _finalWake = _shift(_finalWake, delta)),
          step: _timeStep,
        );
      case PracticeFieldKind.outOfBed:
        return _TimeControl(
          field: field,
          value: _outOfBed,
          onShift: (delta) =>
              _change(() => _outOfBed = _shift(_outOfBed, delta)),
          step: _timeStep,
        );
      case PracticeFieldKind.sleepLatency:
        return _MinuteControl(
          field: field,
          value: _latency,
          maximum: _maximumMinutes,
          step: _minuteStep,
          onChanged: (value) => _change(() => _latency = value),
        );
      case PracticeFieldKind.wakeAfterSleepOnset:
        return _MinuteControl(
          field: field,
          value: _waso,
          maximum: _maximumMinutes,
          step: _minuteStep,
          onChanged: (value) => _change(() => _waso = value),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final activity = widget.activity;
    final entry = _entry;
    final problems = validateSleepEntry(entry);
    return ActivityFrame(
      title: activity.title,
      instruction: activity.instruction,
      learningGoal: activity.learningGoal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final field in activity.fields) ...[
            _control(field),
            const SizedBox(height: 14),
          ],
          if (problems.isEmpty)
            _PracticeResult(calculation: calculateSleep(entry))
          else
            Semantics(
              liveRegion: true,
              child: Text(
                '${problems.first} Ändere einen Wert, dann rechnet die Übung weiter.',
                style: TextStyle(color: context.sleepPalette.awake, height: 1.45),
              ),
            ),
        ],
      ),
    );
  }
}

class _TimeControl extends StatelessWidget {
  const _TimeControl({
    required this.field,
    required this.value,
    required this.onShift,
    required this.step,
  });

  final PracticeField field;
  final String value;
  final ValueChanged<int> onShift;
  final int step;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    return _FieldShell(
      field: field,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: '${field.label}: $step Minuten früher',
            onPressed: () => onShift(-step),
            icon: const Icon(Icons.remove_circle_outline),
          ),
          Semantics(
            label: '${field.label}: $value Uhr',
            excludeSemantics: true,
            child: Text(
              value,
              style: TextStyle(
                color: palette.text,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          IconButton(
            tooltip: '${field.label}: $step Minuten später',
            onPressed: () => onShift(step),
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
    );
  }
}

class _MinuteControl extends StatelessWidget {
  const _MinuteControl({
    required this.field,
    required this.value,
    required this.maximum,
    required this.step,
    required this.onChanged,
  });

  final PracticeField field;
  final int value;
  final int maximum;
  final int step;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    return _FieldShell(
      field: field,
      trailing: Text(
        formatDuration(value),
        style: TextStyle(color: palette.text, fontWeight: FontWeight.w700),
      ),
      below: Slider(
        value: value.toDouble(),
        max: maximum.toDouble(),
        divisions: maximum ~/ step,
        label: formatDuration(value),
        semanticFormatterCallback: (_) => formatDuration(value),
        onChanged: (next) => onChanged(next.round()),
      ),
    );
  }
}

class _FieldShell extends StatelessWidget {
  const _FieldShell({required this.field, required this.trailing, this.below});

  final PracticeField field;
  final Widget trailing;
  final Widget? below;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final extra = below;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                field.label,
                style: TextStyle(color: palette.text, fontWeight: FontWeight.w700),
              ),
            ),
            trailing,
          ],
        ),
        ?extra,
        Text(
          field.explanation,
          style: TextStyle(color: palette.textMuted, fontSize: 13, height: 1.4),
        ),
      ],
    );
  }
}

/// Kennzahlen mit Balken: geschlafen gegen wach im Bett. Der Balken hat
/// dieselbe Aussage als Text, für Screenreader und zum Nachlesen.
class _PracticeResult extends StatelessWidget {
  const _PracticeResult({required this.calculation});

  final SleepCalculation calculation;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final c = calculation;
    final awakeParts = [
      if (c.beforeLightsOut > 0) 'vor „Licht aus“ ${formatDuration(c.beforeLightsOut)}',
      if (c.sleepLatency > 0) 'beim Einschlafen ${formatDuration(c.sleepLatency)}',
      if (c.midNightAwake > 0) 'in der Nacht ${formatDuration(c.midNightAwake)}',
      if (c.afterFinalWake > 0) 'nach dem Aufwachen ${formatDuration(c.afterFinalWake)}',
    ];
    final summary =
        'Von ${formatDuration(c.timeInBed)} im Bett hast du '
        '${formatDuration(c.sleepDuration)} geschlafen und '
        '${formatDuration(c.awakeInBed)} wach gelegen. '
        'Schlafeffizienz ${c.efficiency} %.';
    return Semantics(
      liveRegion: true,
      label: summary,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: palette.surfaceRaised,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                _Metric(label: 'Bettzeit', value: formatDuration(c.timeInBed)),
                _Metric(label: 'Schlafdauer', value: formatDuration(c.sleepDuration)),
                _Metric(label: 'Schlafeffizienz', value: '${c.efficiency} %'),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: SizedBox(
                height: 14,
                child: Row(
                  children: [
                    if (c.sleepDuration > 0)
                      Expanded(
                        flex: c.sleepDuration,
                        child: ColoredBox(color: palette.accent),
                      ),
                    if (c.awakeInBed > 0)
                      Expanded(
                        flex: c.awakeInBed,
                        child: ColoredBox(color: palette.awake),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              summary,
              style: TextStyle(color: palette.text, height: 1.45),
            ),
            if (awakeParts.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                'Wach im Bett: ${awakeParts.join(', ')}.',
                style: TextStyle(color: palette.textMuted, fontSize: 13, height: 1.4),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              color: palette.text,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(color: palette.textMuted, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

/// Macht aus einer Übungsnacht einen Tagebucheintrag, damit die Übung mit
/// denselben Funktionen rechnet und prüft wie das Tagebuch. Ein Wintertag
/// ohne Zeitumstellung, denn die Uhrzeiten der Übung sind fiktiv.
SleepEntry practiceEntry(PracticeNight night) => SleepEntry(
  id: 0,
  date: '2026-01-14',
  bedTime: night.bedTime,
  lightsOutTime: night.lightsOutTime,
  sleepLatencyMinutes: night.sleepLatencyMinutes,
  awakeningCount: night.wakeAfterSleepOnsetMinutes > 0 ? 1 : 0,
  wakeAfterSleepOnsetMinutes: night.wakeAfterSleepOnsetMinutes,
  finalWakeTime: night.finalWakeTime,
  outOfBedTime: night.outOfBedTime,
);
