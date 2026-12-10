import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_theme.dart';
import '../knowledge_model.dart';
import '../checkin/check_in_content.dart';
import '../checkin/check_in_history_page.dart';
import '../checkin/check_in_model.dart';
import '../checkin/check_in_page.dart';
import '../activities/final_quiz_view.dart';
import '../activities/notes_view.dart';
import '../module_player.dart';
import '../modules/m11_staying_on_track_module.dart';
import '../modules/m12_my_path_module.dart';
import '../owl_avatar.dart';
import '../sleep_window/sleep_window_actions.dart';
import 'course_controller.dart';
import 'course_evaluation.dart';
import 'course_model.dart';
import 'course_progress.dart';
import 'sleep_focus.dart';

/// Kursübersicht: alle Schritte in Reihenfolge. Gesperrte Schritte bleiben
/// sichtbar, mit Vorschau und einem freundlichen Hinweis, was noch fehlt.
class CoursePage extends StatefulWidget {
  const CoursePage({
    super.key,
    required this.controller,
    required this.active,
  });

  final CourseController controller;

  /// Ob die Seite gerade angezeigt wird. Beim Sichtbarwerden werden Tagebuch
  /// und Fortschritt neu geladen, damit neue Einträge sofort zählen.
  final bool active;

  @override
  State<CoursePage> createState() => _CoursePageState();
}

class _CoursePageState extends State<CoursePage> {
  @override
  void initState() {
    super.initState();
    if (widget.active) _reloadAfterBuild();
  }

  @override
  void didUpdateWidget(CoursePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active) _reloadAfterBuild();
  }

  // Laden meldet sofort „lädt“ an die Zuhörer; das darf nicht mitten im
  // Aufbau passieren (initState/didUpdateWidget laufen während des Builds).
  void _reloadAfterBuild() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.controller.load();
    });
  }

  Future<void> _open(CourseStep step) async {
    switch (step) {
      case ModuleStep(:final module?):
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (context) => ModulePlayerPage(
              module: module,
              session: widget.controller,
              onFinished: () => widget.controller.completeStep(step.id),
            ),
          ),
        );
      case CheckInStep():
        final definition = checkInForStep(step.id);
        if (definition == null) return;
        // Wiederholen ist selbst gestartet und zählt nicht als neuer
        // Abschluss, sonst verschöbe sich der nächste Wochen-Check-in. Der
        // wiederkehrende Wochen-Check-in ist immer ein neuer Abschluss.
        final recurring =
            step.id == widget.controller.definition.recurringWeeklyCheckIn.id;
        final repeat =
            !recurring && widget.controller.progress.isCompleted(step.id);
        await _startCheckIn(
          definition,
          stepId: repeat ? null : step.id,
          userStarted: repeat,
        );
      case ModuleStep():
        return;
    }
  }

  Future<void> _startCheckIn(
    CheckInDefinition definition, {
    required bool userStarted,
    String? stepId,
  }) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => CheckInPage(
          controller: widget.controller,
          definition: definition,
          stepId: stepId,
          userStarted: userStarted,
        ),
      ),
    );
  }

  void _openHistory() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) =>
            CheckInHistoryPage(records: widget.controller.progress.checkIns),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final controller = widget.controller;
        final evaluation = controller.evaluation;
        if (evaluation == null) {
          final error = controller.error;
          return Center(
            child: error == null
                ? const CircularProgressIndicator()
                : Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Der Kurs konnte nicht geladen werden: $error',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: controller.load,
                          child: const Text('Erneut versuchen'),
                        ),
                      ],
                    ),
                  ),
          );
        }
        return _CourseOverview(
          evaluation: evaluation,
          completedAt: controller.progress.completedAt,
          unlockAll: controller.unlockAll,
          onOpen: _open,
          offerWelcomeBack: controller.offerWelcomeBack,
          onWelcomeBack: () =>
              _startCheckIn(welcomeBackCheckIn, userStarted: false),
          onManualCheckIn: () =>
              _startCheckIn(manualCheckIn, userStarted: true),
          checkInCount: controller.progress.checkIns.length,
          onHistory: _openHistory,
          windowCard: _SleepWindowCard.shows(controller.sleepWindow)
              ? _SleepWindowCard(controller: controller)
              : null,
          extraCards: _keepsakeCards(controller.progress),
          focusStepIds: {
            for (final focus in sleepFocuses(controller.profileSelection))
              ...focus.stepIds,
          },
        );
      },
    );
  }
}

class _CourseOverview extends StatelessWidget {
  const _CourseOverview({
    required this.evaluation,
    required this.completedAt,
    required this.unlockAll,
    required this.onOpen,
    required this.offerWelcomeBack,
    required this.onWelcomeBack,
    required this.onManualCheckIn,
    required this.checkInCount,
    required this.onHistory,
    this.windowCard,
    this.extraCards = const [],
    this.focusStepIds = const {},
  });

  final CourseEvaluation evaluation;

  /// Stand des Schlaffensters, sobald es eingerichtet oder bewusst
  /// ausgelassen ist.
  final Widget? windowCard;

  /// Lernnachweis und Erste-Hilfe-Karte, sobald es sie gibt.
  final List<Widget> extraCards;

  /// Schritte, die zum eigenen Schwerpunkt gehören.
  final Set<String> focusStepIds;
  final DateTime? Function(String stepId) completedAt;
  final bool unlockAll;

  /// Nach einer Pause bietet Elli einen Kurz-Check-in an (höchstens einen
  /// angebotenen in drei Tagen).
  final bool offerWelcomeBack;
  final VoidCallback onWelcomeBack;

  /// Selbst gestartete Check-ins sind immer möglich.
  final VoidCallback onManualCheckIn;
  final int checkInCount;
  final VoidCallback onHistory;
  final ValueChanged<CourseStep> onOpen;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final theme = Theme.of(context);
    final total = evaluation.steps.length;
    final done = evaluation.completedCount;
    final recurring = evaluation.recurringWeekly;
    return SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 30),
            children: [
              Text(
                'Dein Schlafkurs',
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: palette.text,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Schritt für Schritt nach dem Vorgehen der kognitiven '
                'Verhaltenstherapie bei Schlafstörungen (KVT-I). Neue Schritte '
                'öffnen sich mit deinen Einträgen im Schlaftagebuch – in '
                'deinem Tempo.',
                style: TextStyle(color: palette.textMuted, height: 1.45),
              ),
              const SizedBox(height: 12),
              Semantics(
                label: '$done von $total Schritten abgeschlossen',
                child: ExcludeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$done von $total Schritten abgeschlossen',
                        style: TextStyle(
                          color: palette.text,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: total == 0 ? 0 : done / total,
                          minHeight: 8,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (unlockAll) ...[
                const SizedBox(height: 10),
                Text(
                  'Entwicklermodus: Alle Schritte sind freigeschaltet.',
                  style: TextStyle(color: palette.warning, fontSize: 12),
                ),
              ],
              if (evaluation.welcomeBack) ...[
                const SizedBox(height: 16),
                _OwlNote(
                  mood: OwlMood.pleased,
                  text:
                      'Schön, dass du wieder da bist. Pausen gehören dazu. '
                      'Trag einfach die nächste Nacht ein, dann machen wir '
                      'gemeinsam weiter.',
                  action: offerWelcomeBack
                      ? TextButton(
                          onPressed: onWelcomeBack,
                          child: const Text('Kurz-Check-in mit Elli'),
                        )
                      : null,
                ),
              ],
              if (windowCard case final Widget card) ...[
                const SizedBox(height: 16),
                card,
              ],
              for (final card in extraCards) ...[
                const SizedBox(height: 16),
                card,
              ],
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  OutlinedButton.icon(
                    onPressed: onManualCheckIn,
                    icon: const Icon(Icons.chat_bubble_outline, size: 18),
                    label: const Text('Check-in starten'),
                  ),
                  if (checkInCount > 0)
                    TextButton.icon(
                      onPressed: onHistory,
                      icon: const Icon(Icons.history, size: 18),
                      label: Text('Deine Check-ins ($checkInCount)'),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              for (final status in evaluation.steps) ...[
                _StepTile(
                  status: status,
                  completedAt: completedAt(status.step.id),
                  important: focusStepIds.contains(status.step.id),
                  onOpen: () => onOpen(status.step),
                ),
                const SizedBox(height: 10),
              ],
              if (recurring != null)
                _StepTile(
                  status: recurring,
                  completedAt: null,
                  onOpen: () => onOpen(recurring.step),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OwlNote extends StatelessWidget {
  const _OwlNote({required this.mood, required this.text, this.action});

  final OwlMood mood;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: palette.surfaceRaised,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.accent.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: OwlAvatar(mood: mood, speaking: false, size: 56),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  text,
                  style: TextStyle(color: palette.text, height: 1.45),
                ),
                ?action,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _stepLabel(CourseStep step) => switch (step) {
  ModuleStep(:final number) => 'Modul $number',
  CheckInStep(kind: CheckInKind.short) => 'Kurz-Check-in',
  CheckInStep(kind: CheckInKind.weekly) => 'Wochen-Check-in',
};

/// Ob der Inhalt des Schritts schon im neuen Format vorliegt. Check-ins
/// folgen in einem späteren Meilenstein.
bool _hasContent(CourseStep step) => switch (step) {
  ModuleStep(:final module) => module != null,
  CheckInStep() => checkInForStep(step.id) != null,
};

class _StepTile extends StatelessWidget {
  const _StepTile({
    required this.status,
    required this.completedAt,
    required this.onOpen,
    this.important = false,
  });

  /// Gehört zum eigenen Schwerpunkt.
  final bool important;
  final StepStatus status;
  final DateTime? completedAt;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final theme = Theme.of(context);
    final step = status.step;
    final state = status.state;
    final ready = _hasContent(step);
    final (icon, iconColor, borderColor) = switch (state) {
      CourseStepState.completed => (
        Icons.check_circle,
        palette.success,
        palette.success.withValues(alpha: 0.35),
      ),
      CourseStepState.available => (
        step is CheckInStep ? Icons.forum_outlined : Icons.play_circle_outline,
        palette.accent,
        palette.accent.withValues(alpha: 0.6),
      ),
      CourseStepState.locked => (
        Icons.lock_outline,
        palette.textMuted,
        palette.violet.withValues(alpha: 0.18),
      ),
    };
    final stateLabel = switch (state) {
      CourseStepState.completed => 'abgeschlossen',
      CourseStepState.available => 'frei',
      CourseStepState.locked => 'noch gesperrt',
    };
    final completed = completedAt;
    final hint = status.hint;
    final fraction = status.fraction;

    return Semantics(
      container: true,
      label:
          '${_stepLabel(step)}: ${step.title}, $stateLabel'
          '${important ? ', für dich wichtig' : ''}',
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(
          color: state == CourseStepState.locked
              ? palette.surface.withValues(alpha: 0.7)
              : palette.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: borderColor,
            width: state == CourseStepState.available ? 1.5 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(icon, color: iconColor, size: 26),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _stepLabel(step).toUpperCase(),
                    style: TextStyle(
                      color: palette.textMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    step.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: palette.text,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (important) ...[
                    const SizedBox(height: 4),
                    const _ImportantBadge(),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    step.preview,
                    style: TextStyle(color: palette.textMuted, height: 1.4),
                  ),
                  if (state == CourseStepState.locked && hint != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      hint,
                      style: TextStyle(color: palette.text, height: 1.4),
                    ),
                    if (fraction != null && fraction > 0) ...[
                      const SizedBox(height: 6),
                      ExcludeSemantics(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: fraction,
                            minHeight: 5,
                          ),
                        ),
                      ),
                    ],
                  ],
                  if (state == CourseStepState.completed && completed != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      'Abgeschlossen am '
                      '${DateFormat('d. MMMM', 'de_DE').format(completed)}',
                      style: TextStyle(color: palette.textMuted, fontSize: 12),
                    ),
                  ],
                  if (state != CourseStepState.locked) ...[
                    const SizedBox(height: 10),
                    if (ready)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: state == CourseStepState.completed
                            ? OutlinedButton.icon(
                                onPressed: onOpen,
                                icon: const Icon(Icons.replay, size: 18),
                                label: const Text('Wiederholen'),
                              )
                            : FilledButton.icon(
                                onPressed: onOpen,
                                icon: const Icon(Icons.arrow_forward, size: 18),
                                label: const Text('Starten'),
                              ),
                      )
                    else
                      Text(
                        'Dieser Schritt ist noch in Vorbereitung.',
                        style: TextStyle(
                          color: palette.textMuted,
                          fontSize: 12,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ImportantBadge extends StatelessWidget {
  const _ImportantBadge();

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    return ExcludeSemantics(
      child: Text.rich(
        TextSpan(
          children: [
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Icon(
                  Icons.star_outline_rounded,
                  size: 16,
                  color: palette.accent,
                ),
              ),
            ),
            const TextSpan(text: 'Für dich wichtig'),
          ],
        ),
        style: TextStyle(
          color: palette.accent,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Das Schlaffenster im Kurs: Ziel, Aufstehzeit und passende Aktion.
class _SleepWindowCard extends StatelessWidget {
  const _SleepWindowCard({required this.controller});

  final CourseController controller;

  static bool shows(SleepWindowState window) =>
      window.status != SleepWindowStatus.notStarted &&
      window.status != SleepWindowStatus.pendingLegacy;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final description = describeSleepWindow(controller.sleepWindow);
    return Semantics(
      container: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
        decoration: BoxDecoration(
          color: palette.accent.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: palette.accent.withValues(alpha: 0.24)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.bedtime_outlined, color: palette.accent, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Dein Schlaffenster: ${description.headline}',
                    style: TextStyle(color: palette.text, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              description.detail,
              style: TextStyle(color: palette.textMuted, height: 1.4),
            ),
            SleepWindowActions(controller: controller),
          ],
        ),
      ),
    );
  }
}

/// Was aus dem Kurs bleibt: die Erste-Hilfe-Karte aus M11 und der
/// Lernnachweis aus M12.
List<Widget> _keepsakeCards(CourseProgress progress) {
  final firstAid = [
    for (final prompt in firstAidPrompts)
      if (progress.notes[prompt.id] case final String text when text.isNotEmpty)
        (prompt.label, text),
  ];
  final certificate = progress.certificateDate;
  return [
    if (firstAid.isNotEmpty) NotesCard(title: firstAidTitle, entries: firstAid),
    if (certificate != null)
      LearningCertificateCard(
        date: certificate,
        score: progress.latestQuizScore ?? finalQuizPassingScore,
        total: finalQuizQuestions.length,
      ),
  ];
}
