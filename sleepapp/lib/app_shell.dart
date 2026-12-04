import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

import 'app_theme.dart';
import 'forest_background.dart';
import 'sleep_entry.dart';
import 'sleep_knowledge.dart';
import 'sleep_report.dart';
import 'sleep_store.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    required this.trackerPage,
    required this.themeMode,
    required this.onThemeModeChanged,
    super.key,
  });

  final Widget trackerPage;
  final ThemeMode themeMode;
  final Future<void> Function(ThemeMode mode) onThemeModeChanged;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedDestination = 0;
  int _dataRevision = 0;

  static const _destinations = [
    _Destination('Home', Icons.home_outlined),
    _Destination('Schlaftracker', Icons.nights_stay_outlined),
    _Destination('Schlafwissen', Icons.menu_book_outlined),
    _Destination('Praktische Tipps', Icons.lightbulb_outline),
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
                      'Reset your sleep',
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
      body: Stack(
        fit: StackFit.expand,
        children: [
          const AnimatedForestBackground(),
          IndexedStack(
            index: _selectedDestination,
            children: [
              _HomePage(
                onOpenTracker: () => _selectDestination(1),
                onOpenKnowledge: () => _selectDestination(2),
                onOpenTips: () => _selectDestination(3),
              ),
              KeyedSubtree(
                key: ValueKey(_dataRevision),
                child: widget.trackerPage,
              ),
              SleepKnowledgePage(key: ValueKey(_dataRevision)),
              const _PracticalTipsPage(),
              _SettingsPage(
                themeMode: widget.themeMode,
                onThemeModeChanged: widget.onThemeModeChanged,
                onSleepDataDeleted: () {
                  setState(() => _dataRevision++);
                },
              ),
            ],
          ),
        ],
      ),
    );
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
    required this.onOpenTips,
  });

  final VoidCallback onOpenTracker;
  final VoidCallback onOpenKnowledge;
  final VoidCallback onOpenTips;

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
                'Reset your sleep',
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
                label: const Text('Schlaftracker öffnen'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _HomeLinkCard(
          icon: Icons.menu_book_outlined,
          title: 'Schlafwissen',
          description:
              'Lerne mehr über Schlafprotokolle und CBT-I – verständlich und '
              'ohne Fachjargon.',
          onTap: onOpenKnowledge,
        ),
        const SizedBox(height: 12),
        _HomeLinkCard(
          icon: Icons.lightbulb_outline,
          title: 'Praktische Tipps',
          description:
              'Entdecke sanfte, alltagstaugliche Ideen rund um Schlaf und '
              'Entspannung.',
          onTap: onOpenTips,
        ),
        const SizedBox(height: 16),
        Text(
          'SleepAI unterstützt dich beim Beobachten deiner Schlafmuster. '
          'Die App ersetzt keine medizinische Beratung oder Behandlung.',
          style: TextStyle(color: palette.textMuted, fontSize: 12, height: 1.5),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _PracticalTipsPage extends StatelessWidget {
  const _PracticalTipsPage();

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;

    return _PageLayout(
      children: [
        const _PageHeading(
          icon: Icons.lightbulb_outline,
          title: 'Praktische Tipps',
          subtitle: 'Kleine Anregungen – finde heraus, was dir guttut.',
        ),
        const SizedBox(height: 16),
        const _InformationCard(
          icon: Icons.wb_sunny_outlined,
          title: 'Halte einen regelmäßigen Rhythmus',
          body:
              'Ein möglichst gleichbleibender Aufstehzeitpunkt kann deinem '
              'Tagesablauf Struktur geben. Wähle eine Routine, die zu deinem '
              'Leben passt, statt nach einer einzelnen Nacht alles umzustellen.',
        ),
        const SizedBox(height: 12),
        const _InformationCard(
          icon: Icons.self_improvement_outlined,
          title: 'Gestalte den Abend ruhiger',
          body:
              'Plane eine kurze Übergangszeit vor dem Schlafengehen. '
              'Gedämpftes Licht, eine ruhige Tätigkeit oder langsames Atmen '
              'können beim Entspannen helfen. Es gibt keine einzelne Methode, '
              'die für alle funktioniert.',
        ),
        const SizedBox(height: 12),
        const _InformationCard(
          icon: Icons.bedtime_outlined,
          title: 'Achte auf deine Schläfrigkeit',
          body:
              'Geh ins Bett, wenn du schläfrig bist. Wenn du länger wach und '
              'zunehmend angespannt bist, kann eine ruhige Tätigkeit bei '
              'gedämpftem Licht außerhalb des Betts eine hilfreiche '
              'Orientierung sein. Kehre zurück, wenn du wieder schläfrig bist.',
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: palette.warning.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: palette.warning.withValues(alpha: 0.3)),
          ),
          child: Text(
            'Sicherheit geht vor: Bei ausgeprägter Tagesschläfrigkeit, '
            'beim Fahren oder bei anderen aufmerksamkeitskritischen Aufgaben '
            'hat Wachheit Vorrang. CBT-I-Schritte und Änderungen der Bettzeit '
            'sollten bei gesundheitlichen Risiken mit einer Fachperson '
            'besprochen werden.',
            style: TextStyle(color: palette.text, height: 1.5),
          ),
        ),
      ],
    );
  }
}

class _SettingsPage extends StatefulWidget {
  const _SettingsPage({
    required this.themeMode,
    required this.onThemeModeChanged,
    required this.onSleepDataDeleted,
  });

  final ThemeMode themeMode;
  final Future<void> Function(ThemeMode mode) onThemeModeChanged;
  final VoidCallback onSleepDataDeleted;

  @override
  State<_SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<_SettingsPage> {
  final SleepStore _store = SleepStore();
  bool _working = false;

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
            title: const Text('Nachtmodus'),
            subtitle: const Text(
              'Dunkles Lavendel-Design verwenden. Standardmäßig ist das '
              'helle, freundliche Design aktiviert.',
            ),
          ),
        ),
        const SizedBox(height: 14),
        const _InformationCard(
          icon: Icons.lock_outline,
          title: 'Deine Schlafdaten',
          body:
              'Schlafprotokolle und Bettzeit-Ziel werden lokal auf diesem '
              'Gerät gespeichert. SleepAI enthält keine Werbung und überträgt '
              'deine Daten nicht automatisch. Die lokale Speicherung ist '
              'nicht mit einer Geräteverschlüsselung gleichzusetzen.',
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
              'Entfernt Schlafprotokolle, Bettzeit-Ziel und Lernfortschritt '
              'von diesem Gerät. Der Anzeigemodus bleibt erhalten.',
          destructive: true,
          onTap: _working ? null : _confirmDelete,
        ),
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

      final options = await showDialog<_ReportOptions>(
        context: context,
        builder: (context) =>
            _buildReportOptionsDialog(context, stored.entries),
      );
      if (options == null || !mounted) return;

      final entries = _entriesForPeriod(stored.entries, options.period);
      final bytes = await createSleepReportPdf(
        entries,
        includeComments: options.includeComments,
        generatedAt: DateTime.now(),
      );
      await Printing.sharePdf(
        bytes: bytes,
        filename: 'SleepAI-Schlafprotokoll.pdf',
      );
    } on Object catch (error) {
      if (!mounted) return;
      _showMessage('Bericht konnte nicht erstellt oder geteilt werden: $error');
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Widget _buildReportOptionsDialog(
    BuildContext context,
    List<SleepEntry> entries,
  ) {
    var period = _ReportPeriod.lastSeven;
    var includeComments = false;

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
                const SizedBox(height: 8),
                const Text(
                  'Der Bericht enthält Datum, eingetragene Uhrzeiten, '
                  'Bettzeit-Ziel und daraus berechnete Schlafwerte. '
                  'Kommentare werden nur mit deiner Auswahl aufgenommen. '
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
          'Alle gespeicherten Schlafnächte, das Bettzeit-Ziel und dein '
          'Lernfortschritt im Schlafwissen werden dauerhaft von diesem Gerät '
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
      );
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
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

class _ReportOptions {
  const _ReportOptions({required this.period, required this.includeComments});

  final _ReportPeriod period;
  final bool includeComments;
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
