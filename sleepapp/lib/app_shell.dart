import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';
import 'forest_background.dart';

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
              widget.trackerPage,
              const _SleepKnowledgePage(),
              const _PracticalTipsPage(),
              _SettingsPage(
                themeMode: widget.themeMode,
                onThemeModeChanged: widget.onThemeModeChanged,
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

class _SleepKnowledgePage extends StatelessWidget {
  const _SleepKnowledgePage();

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;

    return _PageLayout(
      children: [
        _PageHeading(
          icon: Icons.menu_book_outlined,
          title: 'Schlafwissen',
          subtitle:
              'Ein verständlicher Einstieg in Schlafprotokolle und CBT-I.',
        ),
        const SizedBox(height: 16),
        const _InformationCard(
          icon: Icons.psychology_outlined,
          title: 'Was ist CBT-I?',
          body:
              'Die kognitive Verhaltenstherapie bei Insomnie (CBT-I) ist eine '
              'strukturierte Behandlung bei anhaltenden Ein- und '
              'Durchschlafproblemen. Sie kann mehrere Bausteine umfassen, '
              'darunter Informationen über Schlaf, Veränderungen von '
              'Gewohnheiten und Gedanken sowie Schlafrestriktion. Eine '
              'qualifizierte Fachperson kann passende Schritte individuell '
              'begleiten.',
        ),
        const SizedBox(height: 12),
        const _InformationCard(
          icon: Icons.edit_note_outlined,
          title: 'Warum ein Schlafprotokoll?',
          body:
              'Notiere möglichst zeitnah deine Bettzeit, Einschlafzeit, '
              'Wachphasen und Aufstehzeit. Einzelne Nächte schwanken oft; '
              'Einträge über mehrere Nächte helfen dabei, persönliche Muster '
              'statt nur eine besonders gute oder schlechte Nacht zu sehen.',
        ),
        const SizedBox(height: 12),
        const _InformationCard(
          icon: Icons.timelapse_outlined,
          title: 'Schlafeffizienz einordnen',
          body:
              'SleepAI berechnet einen Näherungswert aus geschätzter '
              'Schlafdauer und Zeit im Bett. Die 85-%-Marke ist in dieser App '
              'eine technische Voraussetzung für eine mögliche Erhöhung des '
              'Bettzeit-Ziels. Sie ist keine Diagnose und keine allgemeine '
              'Bewertung deiner Schlafgesundheit.',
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
            'Wichtig: Schlafrestriktion kann die Müdigkeit tagsüber zunächst '
            'verstärken. Ändere dein Schlafzeitfenster nicht allein, wenn du '
            'starke Tagesschläfrigkeit oder relevante gesundheitliche '
            'Besonderheiten hast. Lass dich im Zweifel medizinisch beraten.',
            style: TextStyle(color: palette.text, height: 1.5),
          ),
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

class _SettingsPage extends StatelessWidget {
  const _SettingsPage({
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  final ThemeMode themeMode;
  final Future<void> Function(ThemeMode mode) onThemeModeChanged;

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
            value: themeMode == ThemeMode.dark,
            onChanged: (enabled) => _changeTheme(
              context,
              enabled ? ThemeMode.dark : ThemeMode.light,
            ),
            secondary: Icon(
              themeMode == ThemeMode.dark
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
              'Schlafprotokolle und Einstellungen werden lokal auf diesem '
              'Gerät gespeichert.',
        ),
      ],
    );
  }

  Future<void> _changeTheme(BuildContext context, ThemeMode mode) async {
    try {
      await onThemeModeChanged(mode);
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
