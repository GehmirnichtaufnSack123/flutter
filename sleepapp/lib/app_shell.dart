import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

import 'app_theme.dart';
import 'sleep_entry.dart';
import 'knowledge/course/course_controller.dart';
import 'knowledge/course/course_page.dart';
import 'knowledge/course/course_plan.dart';
import 'knowledge/owl_voice.dart';
import 'knowledge/voice/speech_pace.dart';
import 'knowledge/voice/voice_script.dart';
import 'knowledge/safety_texts.dart';
import 'sleep_report.dart';
import 'sleep_store.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    required this.trackerPage,
    required this.themeMode,
    required this.onThemeModeChanged,
    super.key,
  });

  /// Baut das Schlaftagebuch; es bekommt den Kurs für das Bettzeit-Ziel.
  final Widget Function(CourseController course) trackerPage;
  final ThemeMode themeMode;
  final Future<void> Function(ThemeMode mode) onThemeModeChanged;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedDestination = 0;
  int _dataRevision = 0;
  final CourseController _course = CourseController();

  static const _destinations = [
    _Destination('Start', Icons.home_outlined),
    _Destination('Schlaftagebuch', Icons.nights_stay_outlined),
    _Destination('Schlafkurs', Icons.menu_book_outlined),
    _Destination('Einstellungen', Icons.settings_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Menü öffnen',
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
          icon: const Icon(Icons.menu),
        ),
        title: Text(
          _destinations[_selectedDestination].label,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 16, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.nights_stay_rounded,
                      color: palette.accent,
                      size: 30,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'SleepAI',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: palette.text,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Schlaf neu erleben',
                      style: TextStyle(color: palette.textMuted),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  itemCount: _destinations.length,
                  itemBuilder: (context, index) {
                    final destination = _destinations[index];
                    return ListTile(
                      leading: Icon(destination.icon),
                      title: Text(destination.label),
                      selected: index == _selectedDestination,
                      onTap: () => _selectDestination(index),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      body: IndexedStack(
        sizing: StackFit.expand,
        index: _selectedDestination,
        children: [
          _HomePage(
            onOpenTracker: () => _selectDestination(1),
            onOpenKnowledge: () => _selectDestination(2),
          ),
          KeyedSubtree(
            key: ValueKey(_dataRevision),
            child: widget.trackerPage(_course),
          ),
          CoursePage(
            controller: _course,
            active: _selectedDestination == 2,
          ),
          _SettingsPage(
            themeMode: widget.themeMode,
            onThemeModeChanged: widget.onThemeModeChanged,
            course: _course,
            onSleepDataDeleted: () {
              setState(() => _dataRevision++);
              _course.load();
            },
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _course.dispose();
    super.dispose();
  }

  void _selectDestination(int index) {
    _scaffoldKey.currentState?.closeDrawer();
    setState(() => _selectedDestination = index);
  }
}

class _HomePage extends StatelessWidget {
  const _HomePage({
    required this.onOpenTracker,
    required this.onOpenKnowledge,
  });

  final VoidCallback onOpenTracker;
  final VoidCallback onOpenKnowledge;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;

    return _PageLayout(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                palette.accent.withValues(alpha: 0.18),
                palette.surface.withValues(alpha: 0.96),
              ],
            ),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: palette.violet.withValues(alpha: 0.22)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.nights_stay_rounded, color: palette.accent, size: 32),
              const SizedBox(height: 16),
              Text(
                'SleepAI',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: palette.text,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'Schlaf neu erleben',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: palette.accent,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Finde Orientierung für erholsame Nächte: halte deinen Schlaf '
                'fest, lerne die Grundlagen kennen und entdecke kleine '
                'Anregungen für deinen Alltag.',
                style: TextStyle(color: palette.textMuted, height: 1.5),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: onOpenTracker,
                icon: const Icon(Icons.edit_calendar_outlined),
                label: const Text('Schlaftagebuch öffnen'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _HomeLinkCard(
          icon: Icons.menu_book_outlined,
          title: 'Dein Schlafkurs',
          description:
              'Elli begleitet dich Schritt für Schritt durch die kognitive '
              'Verhaltenstherapie bei Schlafstörungen – in deinem Tempo.',
          onTap: onOpenKnowledge,
        ),
        const SizedBox(height: 12),
        const _InformationCard(
          icon: Icons.health_and_safety_outlined,
          title: 'Wann ärztliche Abklärung sinnvoll ist',
          body:
              'Sprich mit einer Ärztin oder einem Arzt, wenn du tagsüber stark '
              'müde bist, im Schlaf Atemaussetzer vermutest, einen unangenehmen '
              'Bewegungsdrang in den Beinen spürst, depressive Symptome bemerkst '
              'oder deine Schlafprobleme trotz eigener Schritte länger als drei '
              'Monate anhalten.',
        ),
        const SizedBox(height: 12),
        const _InformationCard(
          icon: Icons.support_agent_outlined,
          title: crisisNoticeTitle,
          body: crisisNotice,
        ),
      ],
    );
  }
}

class _SettingsPage extends StatefulWidget {
  const _SettingsPage({
    required this.themeMode,
    required this.onThemeModeChanged,
    required this.course,
    required this.onSleepDataDeleted,
  });

  final ThemeMode themeMode;
  final Future<void> Function(ThemeMode mode) onThemeModeChanged;
  final CourseController course;
  final VoidCallback onSleepDataDeleted;

  @override
  State<_SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<_SettingsPage> {
  final SleepStore _store = SleepStore();
  bool _working = false;

  @override
  void initState() {
    super.initState();
    // Für den Vorlese-Schalter muss der Kursstand geladen sein.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.course.ensureLoaded();
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;

    return _PageLayout(
      children: [
        const _PageHeading(
          icon: Icons.settings_outlined,
          title: 'Einstellungen',
          subtitle: 'Passe SleepAI an deine Vorlieben an.',
        ),
        const SizedBox(height: 16),
        Material(
          color: palette.surface.withValues(alpha: 0.96),
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: SwitchListTile(
            value: widget.themeMode == ThemeMode.dark,
            onChanged: (enabled) => _changeTheme(
              context,
              enabled ? ThemeMode.dark : ThemeMode.light,
            ),
            secondary: Icon(
              widget.themeMode == ThemeMode.dark
                  ? Icons.dark_mode_outlined
                  : Icons.light_mode_outlined,
              color: palette.accent,
            ),
            title: const Text('Abendmodus'),
            subtitle: const Text(
              'Augenfreundliches, dunkles Lavendel-Design. Standardmäßig '
              'ist das helle Design aktiviert.',
            ),
          ),
        ),
        const SizedBox(height: 12),
        Material(
          color: palette.surface.withValues(alpha: 0.96),
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: ListenableBuilder(
            listenable: widget.course,
            builder: (context, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SwitchListTile(
                  value: widget.course.readAloud,
                  onChanged: widget.course.setReadAloud,
                  secondary: Icon(
                    widget.course.readAloud
                        ? Icons.volume_up_outlined
                        : Icons.volume_off_outlined,
                    color: palette.accent,
                  ),
                  title: const Text('Elli liest vor'),
                  subtitle: const Text(
                    'Elli liest ihre Sätze im Schlafkurs vor. Der Text bleibt '
                    'immer sichtbar. Ihre Stimme ist in der App gespeichert '
                    'oder kommt von der Sprachausgabe deines Geräts; SleepAI '
                    'sendet dabei keine Daten.',
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                  child: _SpeechPaceSelector(course: widget.course),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        const _InformationCard(
          icon: Icons.lock_outline,
          title: 'Deine Schlafdaten',
          body:
              'Tagebucheinträge, Bettzeit-Ziel, Lernfortschritt, deine '
              'Angaben zu deinem Schlaf und Kursnotizen werden nur lokal auf diesem '
              'Gerät gespeichert. SleepAI enthält keine Werbung, kein '
              'Tracking und keine Analysewerkzeuge von Drittanbietern. Die lokale '
              'Speicherung ist nicht mit einer Geräteverschlüsselung '
              'gleichzusetzen.',
        ),
        const SizedBox(height: 12),
        _SettingsActionCard(
          icon: Icons.ios_share_outlined,
          title: 'Schlafbericht exportieren',
          description:
              'Erstelle einen PDF-Bericht für ein Gespräch mit einer '
              'Fachperson. Du entscheidest über Zeitraum und Notizen.',
          onTap: _working ? null : _exportReport,
        ),
        const SizedBox(height: 12),
        _SettingsActionCard(
          icon: Icons.delete_outline,
          title: 'Schlafdaten löschen',
          description:
              'Entfernt Tagebucheinträge, Bettzeit-Ziel, Lernfortschritt, '
              'deine Angaben zu deinem Schlaf und Kursnotizen von diesem Gerät. Der Anzeigemodus bleibt.',
          destructive: true,
          onTap: _working ? null : _confirmDelete,
        ),
        if (kDebugMode) ...[
          const SizedBox(height: 12),
          Material(
            color: palette.surface.withValues(alpha: 0.96),
            borderRadius: BorderRadius.circular(18),
            clipBehavior: Clip.antiAlias,
            child: ListenableBuilder(
              listenable: widget.course,
              builder: (context, _) => SwitchListTile(
                value: widget.course.unlockAll,
                onChanged: widget.course.setUnlockAll,
                secondary: Icon(Icons.lock_open_outlined, color: palette.warning),
                title: const Text('Alle Kursschritte freischalten'),
                subtitle: const Text(
                  'Nur im Debug-Build sichtbar, zum Testen. Ändert den '
                  'gespeicherten Fortschritt nicht.',
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _exportReport() async {
    setState(() => _working = true);
    try {
      final stored = await _store.load();
      if (!mounted) return;
      if (stored.entries.isEmpty) {
        _showMessage('Es gibt noch keine Schlafdaten zum Exportieren.');
        return;
      }
      await widget.course.ensureLoaded();
      if (!mounted) return;
      final checkIns = widget.course.progress.checkIns;
      final planNotes = coursePlanNotes(widget.course.progress);

      final options = await showDialog<_ReportOptions>(
        context: context,
        builder: (context) =>
            _buildReportOptionsDialog(
              context,
              stored.entries,
              planNotes,
              checkIns.length,
            ),
      );
      if (options == null || !mounted) return;

      final entries = _entriesForPeriod(stored.entries, options.period);
      final bytes = await createSleepReportPdf(
        entries,
        includeComments: options.includeComments,
        planNotes: options.includePlan ? planNotes : const [],
        checkIns: options.includeCheckIns ? checkIns : const [],
        generatedAt: DateTime.now(),
      );
      await Printing.sharePdf(
        bytes: bytes,
        filename: 'SleepAI-Schlafprotokoll.pdf',
      );
    } on Object catch (error) {
      if (!mounted) return;
      _showMessage(
        'Bericht konnte nicht erstellt oder geteilt werden: $error',
        onRetry: () {
          if (mounted) _exportReport();
        },
      );
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Widget _buildReportOptionsDialog(
    BuildContext context,
    List<SleepEntry> entries,
    List<PlanNote> planNotes,
    int checkInCount,
  ) {
    var period = _ReportPeriod.lastSeven;
    var includeComments = false;
    var includePlan = false;
    // Check-in-Ergebnisse sind persönliche Selbstauskünfte: nur auf Wunsch.
    var includeCheckIns = false;

    return StatefulBuilder(
      builder: (context, setDialogState) {
        final selected = _entriesForPeriod(entries, period);
        final commentsCount = selected
            .where((entry) => entry.comment.trim().isNotEmpty)
            .length;

        return AlertDialog(
          title: const Text('Bericht vorbereiten'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Zeitraum'),
                RadioGroup<_ReportPeriod>(
                  groupValue: period,
                  onChanged: (value) {
                    if (value != null) setDialogState(() => period = value);
                  },
                  child: Column(
                    children: [
                      for (final option in _ReportPeriod.values)
                        RadioListTile<_ReportPeriod>(
                          contentPadding: EdgeInsets.zero,
                          title: Text(option.label),
                          subtitle: Text(
                            '${_entriesForPeriod(entries, option).length} '
                            '${_entriesForPeriod(entries, option).length == 1 ? 'Nacht' : 'Nächte'}',
                          ),
                          value: option,
                        ),
                    ],
                  ),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: includeComments,
                  title: const Text('Eigene Notizen einfügen'),
                  subtitle: Text('$commentsCount Notizen im Zeitraum'),
                  onChanged: (value) =>
                      setDialogState(() => includeComments = value ?? false),
                ),
                if (planNotes.isNotEmpty)
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: includePlan,
                    title: const Text('Persönlichen Plan aus dem Kurs einfügen'),
                    subtitle: const Text('Erste-Hilfe-Karte, Pufferzeit und Grübelzeit'),
                    onChanged: (value) =>
                        setDialogState(() => includePlan = value ?? false),
                  ),
                if (checkInCount > 0)
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: includeCheckIns,
                    title: const Text('Check-in-Ergebnisse einfügen'),
                    subtitle: const Text(
                      'Befinden, Antworten und Tipps aus dem Zeitraum',
                    ),
                    onChanged: (value) =>
                        setDialogState(() => includeCheckIns = value ?? false),
                  ),
                const SizedBox(height: 8),
                const Text(
                  'Der Bericht enthält Datum, eingetragene Uhrzeiten, '
                  'Bettzeit-Ziel und daraus berechnete Schlafwerte. '
                  'Notizen, Plan und Check-ins werden nur mit deiner '
                  'Auswahl aufgenommen. '
                  'Danach öffnet sich die Teilen-/Speichern-Funktion deines '
                  'Geräts; es wird nichts automatisch versendet.',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Abbrechen'),
            ),
            FilledButton.icon(
              onPressed: () => Navigator.pop(
                context,
                _ReportOptions(
                  period: period,
                  includeComments: includeComments,
                  includePlan: includePlan,
                  includeCheckIns: includeCheckIns,
                ),
              ),
              icon: const Icon(Icons.picture_as_pdf_outlined),
              label: const Text('PDF erstellen'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Schlafdaten löschen?'),
        content: const Text(
          'Alle gespeicherten Schlafnächte, das Bettzeit-Ziel, dein '
          'Kursfortschritt und deine Kursnotizen werden dauerhaft '
          'von diesem Gerät '
          'entfernt. Deine Theme-Einstellung bleibt erhalten. Dieser Schritt '
          'kann nicht rückgängig gemacht werden.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Abbrechen'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Daten löschen'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _deleteSleepData();
  }

  Future<void> _deleteSleepData() async {
    setState(() => _working = true);
    try {
      await _store.clearSleepData();
      if (!mounted) return;
      widget.onSleepDataDeleted();
      _showMessage('Schlafdaten und Bettzeit-Ziel wurden gelöscht.');
    } on Object catch (error) {
      if (!mounted) return;
      _showMessage(
        'Schlafdaten konnten nicht vollständig gelöscht werden: $error',
        onRetry: () {
          if (mounted) _deleteSleepData();
        },
      );
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  void _showMessage(String message, {VoidCallback? onRetry}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: onRetry == null
              ? null
              : SnackBarAction(label: 'Erneut versuchen', onPressed: onRetry),
        ),
      );
  }

  Future<void> _changeTheme(BuildContext context, ThemeMode mode) async {
    try {
      await widget.onThemeModeChanged(mode);
    } on Object catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Einstellung konnte nicht gespeichert werden: $error',
            ),
            action: SnackBarAction(
              label: 'Erneut versuchen',
              onPressed: () => _changeTheme(context, mode),
            ),
          ),
        );
    }
  }
}

enum _ReportPeriod {
  lastSeven('Letzte 7 Nächte', 7),
  lastThirty('Letzte 30 Nächte', 30),
  all('Alle Nächte', null);

  const _ReportPeriod(this.label, this.nightCount);

  final String label;
  final int? nightCount;
}

/// Sprechtempo für Elli, mit Hörprobe.
class _SpeechPaceSelector extends StatefulWidget {
  const _SpeechPaceSelector({required this.course});

  final CourseController course;

  @override
  State<_SpeechPaceSelector> createState() => _SpeechPaceSelectorState();
}

class _SpeechPaceSelectorState extends State<_SpeechPaceSelector> {
  OwlVoice? _voice;

  @override
  void dispose() {
    _voice?.dispose();
    super.dispose();
  }

  Future<void> _choose(SpeechPace pace) async {
    await widget.course.setSpeechPace(pace);
    await _voice?.stop();
  }

  void _preview() {
    final voice = _voice ??= OwlVoice(pace: () => widget.course.speechPace);
    unawaited(voice.speak(voiceSampleText));
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Sprechtempo',
          style: TextStyle(color: palette.text, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<SpeechPace>(
            showSelectedIcon: false,
            segments: [
              for (final pace in SpeechPace.values)
                ButtonSegment(value: pace, label: Text(pace.label)),
            ],
            selected: {widget.course.speechPace},
            onSelectionChanged: (selection) =>
                unawaited(_choose(selection.single)),
          ),
        ),
        const SizedBox(height: 4),
        TextButton.icon(
          onPressed: _preview,
          icon: const Icon(Icons.play_circle_outline),
          label: const Text('Probe hören'),
        ),
      ],
    );
  }
}

class _ReportOptions {
  const _ReportOptions({
    required this.period,
    required this.includeComments,
    required this.includePlan,
    required this.includeCheckIns,
  });

  final _ReportPeriod period;
  final bool includeComments;
  final bool includePlan;
  final bool includeCheckIns;
}

List<SleepEntry> _entriesForPeriod(
  List<SleepEntry> entries,
  _ReportPeriod period,
) {
  final count = period.nightCount;
  return count == null ? entries : entries.take(count).toList();
}

class _SettingsActionCard extends StatelessWidget {
  const _SettingsActionCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
    this.destructive = false,
  });

  final IconData icon;
  final String title;
  final String description;
  final VoidCallback? onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;

    return Material(
      color: palette.surface.withValues(alpha: 0.96),
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        leading: Icon(
          icon,
          color: destructive ? palette.danger : palette.accent,
        ),
        title: Text(title),
        subtitle: Text(description),
        trailing: const Icon(Icons.chevron_right),
        isThreeLine: true,
      ),
    );
  }
}

class _PageLayout extends StatelessWidget {
  const _PageLayout({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 30),
            children: children,
          ),
        ),
      ),
    );
  }
}

class _PageHeading extends StatelessWidget {
  const _PageHeading({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: palette.accent, size: 27),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: palette.text,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(color: palette.textMuted, height: 1.45),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HomeLinkCard extends StatelessWidget {
  const _HomeLinkCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;

    return Material(
      color: palette.surface.withValues(alpha: 0.96),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(17),
          child: Row(
            children: [
              Icon(icon, color: palette.accent, size: 24),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: palette.text,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: TextStyle(
                        color: palette.textMuted,
                        height: 1.4,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                color: palette.textMuted,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InformationCard extends StatelessWidget {
  const _InformationCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.surface.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.violet.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: palette.accent, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: palette.text,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(body, style: TextStyle(color: palette.textMuted, height: 1.55)),
        ],
      ),
    );
  }
}

class _Destination {
  const _Destination(this.label, this.icon);

  final String label;
  final IconData icon;
}
