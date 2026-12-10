import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../app_theme.dart';
import '../../sleep_entry.dart';
import '../activities/sleep_window_setup_view.dart';
import '../checkin/check_in_content.dart';
import '../checkin/check_in_page.dart';
import '../course/course_controller.dart';
import '../course/course_progress.dart';
import '../knowledge_model.dart';
import '../modules/m5_sleep_window_module.dart';
import '../owl_guide.dart';
import '../owl_voice.dart';
import 'sleep_window_plan.dart';

/// Fragt nach und pausiert dann das Schlaffenster.
Future<void> confirmPauseSleepWindow(
  BuildContext context,
  CourseController controller,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Schlaffenster pausieren?'),
      content: const Text(
        'Das ist sinnvoll bei Krankheit, auf Reisen oder in sehr belastenden '
        'Phasen. Während der Pause gilt kein Bettzeit-Ziel, und die '
        'Wochen-Check-ins warten. Fortsetzen kannst du jederzeit mit einem '
        'kurzen Check-in.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Abbrechen'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Pausieren'),
        ),
      ],
    ),
  );
  if (confirmed == true) await controller.pauseSleepWindow();
}

/// Fortsetzen geht über einen kurzen Check-in, der das Fenster neu bestätigt.
Future<void> openResumeCheckIn(
  BuildContext context,
  CourseController controller, {
  OwlVoice? voice,
}) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (_) => CheckInPage(
      controller: controller,
      definition: resumeCheckIn,
      userStarted: true,
      voice: voice,
    ),
  ),
);

/// Startet den Assistenten außerhalb von M5, etwa wenn man zunächst ohne
/// Schlaffenster weitergemacht hat.
Future<void> openSleepWindowSetup(
  BuildContext context,
  CourseController controller, {
  OwlVoice? voice,
}) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (_) => SleepWindowSetupPage(controller: controller, voice: voice),
  ),
);

/// Das Einrichten aus M5 als eigene Seite.
class SleepWindowSetupPage extends StatefulWidget {
  const SleepWindowSetupPage({super.key, required this.controller, this.voice});

  final CourseController controller;
  final OwlVoice? voice;

  @override
  State<SleepWindowSetupPage> createState() => _SleepWindowSetupPageState();
}

class _SleepWindowSetupPageState extends State<SleepWindowSetupPage> {
  late final OwlVoice _voice =
      widget.voice ?? OwlVoice(pace: () => widget.controller.speechPace);
  bool _done = false;

  static final SleepWindowSetupActivity _activity = () {
    for (final slide in sleepWindowModule.slides) {
      if (slide.activity case final SleepWindowSetupActivity activity) {
        return activity;
      }
    }
    throw StateError('M5 enthält keinen Schlaffenster-Assistenten.');
  }();

  @override
  void dispose() {
    if (widget.voice == null) {
      _voice.dispose();
    } else {
      unawaited(_voice.stop());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Schlaffenster planen'),
        leading: IconButton(
          tooltip: 'Schließen',
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListenableBuilder(
              listenable: controller,
              builder: (context, _) => ListView(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
                children: [
                  OwlGuide(
                    line: const OwlLine(
                      'Schön, dass du dein Schlaffenster jetzt angehen möchtest. Wir gehen es Schritt für Schritt durch.',
                      mood: OwlMood.encouraging,
                    ),
                    voice: _voice,
                    data: controller.data,
                    readAloud: controller.readAloud,
                    onReadAloudChanged: (value) =>
                        unawaited(controller.setReadAloud(value)),
                    clock: controller.now,
                  ),
                  const SizedBox(height: 16),
                  SleepWindowSetupView(
                    activity: _activity,
                    session: controller,
                    onCompleted: () => setState(() => _done = true),
                  ),
                  if (_done) ...[
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Fertig'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Kurzbeschreibung des Schlaffensters für Schlaftagebuch und Kurs.
({String headline, String detail}) describeSleepWindow(SleepWindowState window) {
  final wake = window.wakeTime;
  final target = window.targetMinutes;
  return switch (window.status) {
    SleepWindowStatus.active when target != null && wake != null => (
      headline: formatBedTarget(target),
      detail:
          'Aufstehen um $wake Uhr · frühestens ins Bett um '
          '${earliestBedTime(wake, target)} Uhr',
    ),
    SleepWindowStatus.paused => (
      headline: 'pausiert',
      detail: target == null
          ? 'Fortsetzen kannst du jederzeit.'
          : 'Zuletzt ${formatBedTarget(target)}. Fortsetzen kannst du jederzeit.',
    ),
    SleepWindowStatus.declined => (
      headline: 'ohne Schlaffenster',
      detail: wake == null
          ? 'Starten kannst du es jederzeit im Kurs.'
          : 'Feste Aufstehzeit $wake Uhr. Starten kannst du es jederzeit im Kurs.',
    ),
    _ => (
      headline: 'noch kein Ziel',
      detail: 'Dein Ziel planst du im Kurs in Modul 5, sobald du eine Woche '
          'Schlaftagebuch geführt hast.',
    ),
  };
}

/// Aktionen passend zum Zustand: pausieren, fortsetzen oder starten.
class SleepWindowActions extends StatelessWidget {
  const SleepWindowActions({super.key, required this.controller});

  final CourseController controller;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final window = controller.sleepWindow;
    final moduleDone = controller.progress.isCompleted(controller.definition.sleepWindowStepId);
    final style = TextButton.styleFrom(
      foregroundColor: palette.accent,
      visualDensity: VisualDensity.compact,
    );
    return switch (window.status) {
      SleepWindowStatus.active => TextButton.icon(
        style: style,
        onPressed: () => confirmPauseSleepWindow(context, controller),
        icon: const Icon(Icons.pause_circle_outline, size: 18),
        label: const Text('Schlaffenster pausieren'),
      ),
      SleepWindowStatus.paused => TextButton.icon(
        style: style,
        onPressed: () => openResumeCheckIn(context, controller),
        icon: const Icon(Icons.play_circle_outline, size: 18),
        label: const Text('Schlaffenster fortsetzen'),
      ),
      SleepWindowStatus.declined when moduleDone => TextButton.icon(
        style: style,
        onPressed: () => openSleepWindowSetup(context, controller),
        icon: const Icon(Icons.bedtime_outlined, size: 18),
        label: const Text('Schlaffenster jetzt planen'),
      ),
      _ => const SizedBox.shrink(),
    };
  }
}
