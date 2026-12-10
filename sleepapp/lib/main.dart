import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'app_shell.dart';
import 'app_theme.dart';
import 'knowledge/course/course_controller.dart';
import 'knowledge/sleep_window/sleep_window_actions.dart';
import 'sleep_entry.dart';
import 'sleep_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('de_DE');
  runApp(const SleepTrackerApp());
}

class SleepTrackerApp extends StatefulWidget {
  const SleepTrackerApp({super.key});

  @override
  State<SleepTrackerApp> createState() => _SleepTrackerAppState();
}

class _SleepTrackerAppState extends State<SleepTrackerApp> {
  final SleepStore _settingsStore = SleepStore();
  final GlobalKey<ScaffoldMessengerState> _messengerKey =
      GlobalKey<ScaffoldMessengerState>();
  ThemeMode _themeMode = ThemeMode.light;

  @override
  void initState() {
    super.initState();
    _restoreThemeMode();
  }

  Future<void> _restoreThemeMode() async {
    try {
      final savedMode = await _settingsStore.loadThemeMode();
      if (!mounted) return;
      if (savedMode == 'dark') {
        setState(() => _themeMode = ThemeMode.dark);
      }
    } on Object catch (error) {
      if (!mounted) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _messengerKey.currentState?.showSnackBar(
          SnackBar(
            content: Text('Einstellungen konnten nicht geladen werden: $error'),
            action: SnackBarAction(
              label: 'Erneut versuchen',
              onPressed: _restoreThemeMode,
            ),
          ),
        );
      });
    }
  }

  Future<void> _setThemeMode(ThemeMode mode) async {
    final previousMode = _themeMode;
    setState(() => _themeMode = mode);
    try {
      await _settingsStore.saveThemeMode(mode.name);
    } on Object {
      if (mounted) setState(() => _themeMode = previousMode);
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SleepAI',
      scaffoldMessengerKey: _messengerKey,
      debugShowCheckedModeBanner: false,
      locale: const Locale('de'),
      supportedLocales: const [Locale('de')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: buildSleepTheme(Brightness.light),
      darkTheme: buildSleepTheme(Brightness.dark),
      themeMode: _themeMode,
      home: AppShell(
        trackerPage: (course) => SleepTrackerPage(course: course),
        themeMode: _themeMode,
        onThemeModeChanged: _setThemeMode,
      ),
    );
  }
}

class SleepTrackerPage extends StatefulWidget {
  const SleepTrackerPage({super.key, this.course});

  /// Quelle für das Bettzeit-Ziel. Ohne Kurs (etwa in Tests) gibt es keins.
  final CourseController? course;

  @override
  State<SleepTrackerPage> createState() => _SleepTrackerPageState();
}

class _SleepTrackerPageState extends State<SleepTrackerPage> {
  final SleepStore _store = SleepStore();
  List<SleepEntry> _entries = [];
  int _selectedTab = 0;
  // Eintrag, der im Formular bearbeitet werden soll. Die Zahl ändert sich bei
  // jeder Anfrage, damit auch derselbe Eintrag erneut geladen werden kann.
  ({SleepEntry entry, int request})? _editRequest;
  bool _loading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadData();
    // Nach dem ersten Frame laden, damit der Kurs nicht während des Aufbaus
    // benachrichtigt.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.course?.ensureLoaded();
    });
  }

  /// Das Ziel gilt nur bei laufendem Schlaffenster.
  int? get _bedTarget => widget.course?.sleepWindow.activeTarget;

  Future<void> _loadData() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final stored = await _store.load();
      if (!mounted) return;
      setState(() {
        _entries = stored.entries;
        _loading = false;
      });
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = 'Gespeicherte Daten konnten nicht geladen werden: $error';
        _loading = false;
      });
    }
  }

  Future<void> _saveEntry(SleepEntry entry) async {
    final updated = [..._entries];
    final index = updated.indexWhere((saved) => saved.date == entry.date);
    if (index >= 0) {
      updated[index] = entry;
    } else {
      updated.add(entry);
    }
    updated.sort((a, b) => b.date.compareTo(a.date));
    await _store.saveEntries(updated);
    if (!mounted) return;
    setState(() => _entries = updated);
  }

  void _editEntry(SleepEntry entry) {
    setState(() {
      _editRequest = (entry: entry, request: (_editRequest?.request ?? 0) + 1);
      _selectedTab = 0;
    });
  }

  Future<void> _deleteEntry(SleepEntry entry) async {
    final updated = _entries.where((saved) => saved.id != entry.id).toList();
    await _store.saveEntries(updated);
    if (!mounted) return;
    setState(() => _entries = updated);
    _showMessage('Eintrag gelöscht');
  }

  Future<void> _saveComment(SleepEntry updatedEntry) async {
    final updated = _entries
        .map((entry) => entry.id == updatedEntry.id ? updatedEntry : entry)
        .toList();
    await _store.saveEntries(updated);
    if (!mounted) return;
    setState(() => _entries = updated);
    _showMessage('Kommentar gespeichert');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _showError(String message, {VoidCallback? onRetry}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: context.sleepPalette.danger,
          action: onRetry == null
              ? null
              : SnackBarAction(label: 'Erneut versuchen', onPressed: onRetry),
        ),
      );
  }

  void _showSleepEducation() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: context.sleepPalette.surfaceRaised,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => const _SleepEducationSheet(),
    );
  }

  // Ändert sich das Schlaffenster im Kurs, zeigen Panel und Formular das
  // neue Ziel.
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.course ?? Listenable.merge(const <Listenable>[]),
      builder: (context, _) => _buildPage(context),
    );
  }

  Widget _buildPage(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _loadError != null
                  ? _LoadErrorView(message: _loadError!, onRetry: _loadData)
                  : LayoutBuilder(
                      builder: (context, constraints) => Column(
                        children: [
                          const SizedBox(height: 10),
                          // Bei großer Schrift oder kleinem Bildschirm würde
                          // das Ziel-Panel sonst die Tabs verdrängen: es
                          // bekommt höchstens 40 % der Höhe und scrollt dann
                          // selbst.
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              maxHeight: constraints.maxHeight * 0.4,
                            ),
                            child: SingleChildScrollView(
                              child: _BedTargetPanel(
                                course: widget.course,
                                onExplain: _showSleepEducation,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          _TabSelector(
                            selectedIndex: _selectedTab,
                            onSelected: (index) {
                              setState(() => _selectedTab = index);
                            },
                          ),
                          const SizedBox(height: 10),
                          Expanded(
                            child: IndexedStack(
                              index: _selectedTab,
                              children: [
                                _SleepEntryForm(
                                  entries: _entries,
                                  bedTarget: _bedTarget,
                                  editRequest: _editRequest,
                                  onSave: _saveEntry,
                                  onError: _showError,
                                ),
                                _HistoryTab(
                                  entries: _entries,
                                  onEdit: _editEntry,
                                  onDelete: _deleteEntry,
                                  onSaveComment: _saveComment,
                                  onError: _showError,
                                ),
                                _StatsTab(
                                  entries: _entries,
                                  onOpenEntry: (entry) =>
                                      _showEntryDetails(entry),
                                  onExplain: _showSleepEducation,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showEntryDetails(SleepEntry entry) {
    return showDialog<void>(
      context: context,
      builder: (context) =>
          _EntryDetailsDialog(entry: entry, onSaveComment: _saveComment),
    );
  }
}

class _SleepEducationSheet extends StatelessWidget {
  const _SleepEducationSheet();

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(Icons.spa_outlined, color: palette.accent, size: 25),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'CBT-I & Bettzeitrestriktion',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: palette.text,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Schließen',
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Die kognitive Verhaltenstherapie bei Insomnie (CBT-I) ist ein '
            'wissenschaftlich gut untersuchtes Verfahren für anhaltende '
            'Schlafprobleme. Sie verbindet Schlafwissen mit einem '
            'hilfreichen Umgang mit belastenden Gedanken und mit Gewohnheiten '
            'rund ums Bett. Die Bettzeitrestriktion ist einer ihrer Bausteine: '
            'Die Zeit im Bett wird anhand des Schlaftagebuchs an den '
            'tatsächlichen Schlaf angepasst. SleepAI stellt einzelne Ideen '
            'daraus vor und hilft dir, deinen Schlaf zu beobachten.',
            style: TextStyle(color: palette.textMuted, height: 1.55),
          ),
          const SizedBox(height: 20),
          const _EducationTip(
            icon: Icons.schedule_rounded,
            title: 'Dein Bettzeit-Ziel',
            body:
                'Dein Bettzeit-Ziel legt fest, wie viel Zeit du im Bett '
                'verbringst. Du legst es im Kurs gemeinsam mit Elli fest, '
                'sobald du eine Woche Schlaftagebuch geführt hast. Der Vorschlag '
                'entspricht deiner durchschnittlichen Schlafdauer, mindestens '
                'aber fünf Stunden. Die Schlafeffizienz zeigt, welchen Anteil '
                'deiner Zeit im Bett du tatsächlich geschlafen hast. Im '
                'wöchentlichen Check-in schlägt Elli vor: Liegt der Schnitt '
                'bei mindestens 90 %, kannst du das Ziel um 15 Minuten '
                'verlängern. Deutlich unter 85 % gibt es nur einen Hinweis. '
                'Die App ändert das Ziel nie von allein, du entscheidest. '
                'Die Werte 90 % und 85 % sind Richtwerte aus Studien. Die '
                'Methode beruht auf der Bettzeitrestriktion, einem Baustein der '
                'CBT-I (KVT-I).',
          ),
          const SizedBox(height: 14),
          const _EducationTip(
            icon: Icons.wb_sunny_outlined,
            title: 'Sanfte Orientierung für den Alltag',
            body:
                'Ein möglichst regelmäßiger Aufstehzeitpunkt kann deinem '
                'Tagesrhythmus Halt geben. Geh ins Bett, wenn du schläfrig '
                'bist. Wenn du länger wach und zunehmend angespannt bist '
                'und sicher aufstehen kannst, mach bei gedämpftem Licht '
                'eine ruhige Pause außerhalb des Betts. Geh zurück, wenn '
                'du wieder schläfrig wirst. Häufiges Nachsehen auf die Uhr '
                'kann zusätzlichen Druck erzeugen.',
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: palette.warning.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: palette.warning.withValues(alpha: 0.28),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.health_and_safety_outlined, color: palette.warning),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Ein kürzeres Bettzeit-Ziel kann am Anfang müder machen. '
                    'Sprich vorher mit deiner Ärztin oder deinem Arzt, wenn du '
                    'starke Tagesschläfrigkeit spürst oder an eine Schlafapnoe '
                    'denkst. Bei bipolarer Störung mit Manie oder Hypomanie und '
                    'bei schlecht eingestellter Epilepsie kläre vorher mit '
                    'deiner Ärztin oder deinem Arzt, ob eine Verkürzung der '
                    'Bettzeit passt. SleepAI setzt das Bettzeit-Ziel nie unter '
                    'fünf Stunden. Wenn du sehr müde bist, fahre nicht Auto.',
                    style: TextStyle(
                      color: palette.text,
                      height: 1.5,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Verstanden'),
            ),
          ),
        ],
      ),
    );
  }
}

class _EducationTip extends StatelessWidget {
  const _EducationTip({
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

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: palette.accent, size: 21),
        const SizedBox(width: 11),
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
                body,
                style: TextStyle(color: palette.textMuted, height: 1.5),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LoadErrorView extends StatelessWidget {
  const _LoadErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, color: palette.danger, size: 36),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onRetry,
              child: const Text('Erneut versuchen'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Zeigt das Bettzeit-Ziel nur an. Festgelegt wird es im Kurs (Modul 5),
/// angepasst nur im Wochen-Check-in; die App ändert es nie von selbst. Hier
/// lässt sich das Schlaffenster pausieren und fortsetzen.
class _BedTargetPanel extends StatelessWidget {
  const _BedTargetPanel({required this.course, required this.onExplain});

  final CourseController? course;
  final VoidCallback onExplain;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final controller = course;
    final window = controller?.sleepWindow;
    final description = window == null ? null : describeSleepWindow(window);
    final headline = description?.headline ?? 'noch kein Ziel';
    final hasTarget = window?.activeTarget != null;
    final detail =
        description?.detail ??
        'Dein Ziel planst du im Kurs, sobald du eine Woche Schlaftagebuch geführt hast.';

    return _Panel(
      color: palette.surfaceRaised.withValues(alpha: 0.95),
      borderColor: palette.accent.withValues(alpha: 0.24),
      padding: const EdgeInsets.fromLTRB(16, 13, 16, 12),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.bedtime_outlined, color: palette.accent, size: 16),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  'BETTZEIT-ZIEL',
                  style: TextStyle(
                    color: palette.accent,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            headline,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: palette.text,
              fontSize: hasTarget ? 23 : 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            detail,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: palette.textMuted,
              fontSize: 12,
              height: 1.35,
            ),
          ),
          if (hasTarget) ...[
            const SizedBox(height: 4),
            Text(
              'Anpassungen besprichst du mit Elli im Wochen-Check-in.',
              textAlign: TextAlign.center,
              style: TextStyle(color: palette.textMuted, fontSize: 12),
            ),
          ],
          Wrap(
            alignment: WrapAlignment.center,
            children: [
              if (controller != null)
                SleepWindowActions(controller: controller),
              TextButton.icon(
                onPressed: onExplain,
                icon: const Icon(Icons.info_outline, size: 16),
                label: const Text('CBT-I & Bettzeitrestriktion verstehen'),
                style: TextButton.styleFrom(
                  foregroundColor: palette.accent,
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TabSelector extends StatelessWidget {
  const _TabSelector({required this.selectedIndex, required this.onSelected});

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;

    const labels = ['Eintragen', 'Historie', 'Statistik'];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border.all(color: palette.violet.withValues(alpha: 0.16)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: List.generate(labels.length, (index) {
          final selected = selectedIndex == index;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: Material(
                color: selected
                    ? palette.accent.withValues(alpha: 0.2)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => onSelected(index),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Text(
                      labels[index],
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: selected ? palette.accent : palette.textMuted,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

typedef _ErrorReporter = void Function(String message, {VoidCallback? onRetry});

class _SleepEntryForm extends StatefulWidget {
  const _SleepEntryForm({
    required this.entries,
    required this.bedTarget,
    required this.editRequest,
    required this.onSave,
    required this.onError,
  });

  final List<SleepEntry> entries;
  final int? bedTarget;
  final ({SleepEntry entry, int request})? editRequest;
  final Future<void> Function(SleepEntry) onSave;
  final _ErrorReporter onError;

  @override
  State<_SleepEntryForm> createState() => _SleepEntryFormState();
}

/// Erfasst eine Nacht mit den Kernfragen des Consensus Sleep Diary
/// (Carney et al. 2012). Ziel ist ein Eintrag in unter einer Minute:
/// Vorbelegung mit dem letzten Eintrag, Schätzwerte über Plus/Minus und
/// Schnellwahl, optionale Angaben eingeklappt.
class _SleepEntryFormState extends State<_SleepEntryForm> {
  final _commentController = TextEditingController();
  late DateTime _date;
  TimeOfDay _bedTime = const TimeOfDay(hour: 23, minute: 0);
  TimeOfDay _lightsOut = const TimeOfDay(hour: 23, minute: 15);
  TimeOfDay _finalWake = const TimeOfDay(hour: 6, minute: 45);
  TimeOfDay _outOfBed = const TimeOfDay(hour: 7, minute: 0);

  /// „Licht aus“ folgt dem Zubettgehen und „Aufgestanden“ dem Aufwachen,
  /// bis man das Feld in diesem Eintrag selbst einstellt.
  bool _lightsOutFollows = true;
  bool _outOfBedFollows = true;
  int _latency = 15;
  int _awakenings = 0;
  int _waso = 0;
  int? _quality;
  int? _restedness;
  int _napMinutes = 0;
  bool _caffeine = false;
  bool _alcohol = false;
  bool _optionalOpen = false;

  /// Vorhandener Eintrag, der gerade bearbeitet wird.
  SleepEntry? _existing;
  SleepEntry? _preview;
  List<String> _problems = const [];
  bool _saving = false;

  DateTime get _today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  @override
  void initState() {
    super.initState();
    _selectNight(_today.subtract(const Duration(days: 1)));
    final request = widget.editRequest;
    if (request != null) _load(request.entry);
  }

  @override
  void didUpdateWidget(_SleepEntryForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    final request = widget.editRequest;
    if (request != null && request.request != oldWidget.editRequest?.request) {
      setState(() => _load(request.entry));
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  SleepEntry? _entryFor(DateTime date) {
    final key = DateFormat('yyyy-MM-dd').format(date);
    return widget.entries.where((entry) => entry.date == key).firstOrNull;
  }

  void _selectNight(DateTime date) {
    _problems = const [];
    final existing = _entryFor(date);
    if (existing != null) {
      _load(existing);
      return;
    }
    _date = date;
    _existing = null;
    _lightsOutFollows = true;
    _outOfBedFollows = true;
    // Vorbelegung mit dem jüngsten Eintrag; Bewertungen und optionale
    // Angaben beginnen leer, weil sie sich von Nacht zu Nacht ändern.
    final latest = widget.entries.firstOrNull;
    if (latest != null) {
      _bedTime = _parseTime(latest.bedTime);
      _lightsOut = _parseTime(latest.lightsOutTime);
      _finalWake = _parseTime(latest.finalWakeTime);
      _outOfBed = _parseTime(latest.outOfBedTime);
      _latency = latest.sleepLatencyMinutes;
      _awakenings = latest.awakeningCount;
      _waso = latest.wakeAfterSleepOnsetMinutes;
    }
    _quality = null;
    _restedness = null;
    _napMinutes = 0;
    _caffeine = false;
    _alcohol = false;
    _commentController.text = '';
  }

  void _load(SleepEntry entry) {
    _problems = const [];
    _existing = entry;
    _date = DateTime.parse(entry.date);
    _bedTime = _parseTime(entry.bedTime);
    _lightsOut = _parseTime(entry.lightsOutTime);
    _finalWake = _parseTime(entry.finalWakeTime);
    _outOfBed = _parseTime(entry.outOfBedTime);
    // Unterschiedliche Zeiten wurden bewusst so eingetragen.
    _lightsOutFollows = _lightsOut == _bedTime;
    _outOfBedFollows = _outOfBed == _finalWake;
    _latency = entry.sleepLatencyMinutes;
    _awakenings = entry.awakeningCount;
    _waso = entry.wakeAfterSleepOnsetMinutes;
    _quality = entry.quality;
    _restedness = entry.restedness;
    _napMinutes = entry.napMinutes ?? 0;
    _caffeine = entry.caffeineAfter14 ?? false;
    _alcohol = entry.alcoholEvening ?? false;
    _commentController.text = entry.comment;
    _optionalOpen =
        _napMinutes > 0 || _caffeine || _alcohol || entry.comment.isNotEmpty;
  }

  Future<TimeOfDay?> _chooseTime(TimeOfDay initial) {
    return showTimePicker(
      context: context,
      initialTime: initial,
      initialEntryMode: TimePickerEntryMode.input,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
      helpText: 'Uhrzeit auswählen',
    );
  }

  Future<void> _pickTime(
    TimeOfDay current,
    void Function(TimeOfDay) assign,
  ) async {
    final chosen = await _chooseTime(current);
    if (chosen != null) setState(() => assign(chosen));
  }

  void _setBedTime(TimeOfDay time) {
    _bedTime = time;
    if (_lightsOutFollows) _lightsOut = time;
  }

  void _setLightsOut(TimeOfDay time) {
    _lightsOut = time;
    _lightsOutFollows = false;
  }

  void _setFinalWake(TimeOfDay time) {
    _finalWake = time;
    if (_outOfBedFollows) _outOfBed = time;
  }

  void _setOutOfBed(TimeOfDay time) {
    _outOfBed = time;
    _outOfBedFollows = false;
  }

  SleepEntry _buildEntry() {
    final existing = _existing;
    return SleepEntry(
      id: existing?.id ?? DateTime.now().microsecondsSinceEpoch,
      date: DateFormat('yyyy-MM-dd').format(_date),
      bedTime: _timeLabel(_bedTime),
      lightsOutTime: _timeLabel(_lightsOut),
      sleepLatencyMinutes: _latency,
      awakeningCount: _awakenings,
      wakeAfterSleepOnsetMinutes: _waso,
      finalWakeTime: _timeLabel(_finalWake),
      outOfBedTime: _timeLabel(_outOfBed),
      quality: _quality,
      restedness: _restedness,
      napMinutes: _optionalOpen || existing?.napMinutes != null
          ? _napMinutes
          : null,
      caffeineAfter14: _optionalOpen || existing?.caffeineAfter14 != null
          ? _caffeine
          : null,
      alcoholEvening: _optionalOpen || existing?.alcoholEvening != null
          ? _alcohol
          : null,
      comment: _commentController.text.trim(),
      bedTargetAtEntry: existing != null
          ? existing.bedTargetAtEntry
          : widget.bedTarget,
    );
  }

  Future<void> _submit() async {
    final entry = _buildEntry();
    final problems = [
      if (_quality == null || _restedness == null)
        'Bitte wähle Schlafqualität und Erholung.',
      ...validateSleepEntry(entry),
    ];
    if (problems.isNotEmpty) {
      setState(() => _problems = problems);
      return;
    }

    setState(() {
      _saving = true;
      _problems = const [];
    });
    try {
      await widget.onSave(entry);
      if (!mounted) return;
      setState(() {
        _preview = entry;
        _existing = entry;
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Nacht gespeichert')));
    } on Object catch (error) {
      widget.onError(
        'Nacht konnte nicht gespeichert werden: $error',
        onRetry: () {
          if (mounted) _submit();
        },
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _setAwakenings(int value) {
    setState(() {
      _awakenings = value;
      if (value == 0) _waso = 0;
    });
  }

  void _setWaso(int value) {
    setState(() {
      _waso = value;
      // Wachzeit ohne Wachphase wäre widersprüchlich; eine Phase reicht dann.
      if (value > 0 && _awakenings == 0) _awakenings = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final existing = _existing;
    final openNights = [
      for (var back = 1; back <= diaryBackfillNights; back++)
        _today.subtract(Duration(days: back)),
    ];
    final editingOlderNight =
        existing != null && !isNightOpenForNewEntry(_date, _today);

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        _Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionTitle(
                existing == null ? 'Neue Nacht erfassen' : 'Nacht bearbeiten',
              ),
              const SizedBox(height: 6),
              Text(
                'Schätzen reicht. Schau nachts nicht auf die Uhr – ungefähre '
                'Werte am Morgen genügen.',
                style: TextStyle(color: palette.textMuted, height: 1.4),
              ),
              const SizedBox(height: 14),
              const _FieldLabel('Welche Nacht?'),
              const SizedBox(height: 6),
              if (editingOlderNight)
                Row(
                  children: [
                    Expanded(child: Text(_nightLabel(_date))),
                    TextButton(
                      onPressed: () =>
                          setState(() => _selectNight(openNights.first)),
                      child: const Text('Neue Nacht'),
                    ),
                  ],
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final night in openNights)
                      ChoiceChip(
                        label: Text(
                          '${_nightLabel(night)}'
                          '${_entryFor(night) != null ? ' ✓' : ''}',
                        ),
                        tooltip: _entryFor(night) != null
                            ? 'Schon eingetragen, wird bearbeitet'
                            : null,
                        selected: DateUtils.isSameDay(night, _date),
                        onSelected: (_) => setState(() => _selectNight(night)),
                      ),
                  ],
                ),
              const SizedBox(height: 6),
              Text(
                'Nachtragen geht bis $diaryBackfillNights Nächte zurück. '
                'Ältere Nächte kannst du in der Historie bearbeiten.',
                style: TextStyle(color: palette.textMuted, fontSize: 12),
              ),
              const SizedBox(height: 16),
              Text(
                'Uhrzeit im 24-Stunden-Format. „Licht aus“ und „Aufgestanden“ '
                'passen sich an, bis du sie selbst einstellst.',
                style: TextStyle(color: palette.textMuted, fontSize: 12),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _TimePicker(
                      label: 'Ins Bett gegangen',
                      value: _bedTime,
                      onTap: () => _pickTime(_bedTime, _setBedTime),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _TimePicker(
                      label: 'Licht aus',
                      value: _lightsOut,
                      onTap: () => _pickTime(_lightsOut, _setLightsOut),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _MinuteField(
                label: 'Bis zum Einschlafen (geschätzt)',
                value: _latency,
                presets: const [5, 15, 30, 60],
                onChanged: (value) => setState(() => _latency = value),
              ),
              const SizedBox(height: 14),
              _CountField(
                label: 'Wie oft warst du nachts wach?',
                value: _awakenings,
                onChanged: _setAwakenings,
              ),
              const SizedBox(height: 14),
              _MinuteField(
                label: 'Wach in der Nacht, insgesamt (geschätzt)',
                value: _waso,
                presets: const [0, 15, 30, 60],
                onChanged: _setWaso,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _TimePicker(
                      label: 'Endgültig aufgewacht',
                      value: _finalWake,
                      onTap: () => _pickTime(_finalWake, _setFinalWake),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _TimePicker(
                      label: 'Aufgestanden',
                      value: _outOfBed,
                      onTap: () => _pickTime(_outOfBed, _setOutOfBed),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _RatingField(
                label: 'Wie war dein Schlaf?',
                value: _quality,
                lowLabel: 'sehr schlecht',
                highLabel: 'sehr gut',
                onChanged: (value) => setState(() => _quality = value),
              ),
              const SizedBox(height: 14),
              _RatingField(
                label: 'Wie erholt fühlst du dich?',
                value: _restedness,
                lowLabel: 'gar nicht',
                highLabel: 'sehr erholt',
                onChanged: (value) => setState(() => _restedness = value),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () => setState(() => _optionalOpen = !_optionalOpen),
                icon: Icon(
                  _optionalOpen ? Icons.expand_less : Icons.expand_more,
                ),
                label: const Text('Weitere Angaben (optional)'),
              ),
              if (_optionalOpen) ...[
                _MinuteField(
                  label: 'Nickerchen am Tag davor, insgesamt',
                  value: _napMinutes,
                  presets: const [0, 20, 45, 90],
                  onChanged: (value) => setState(() => _napMinutes = value),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Koffein nach 14 Uhr'),
                  subtitle: const Text(
                    'Kaffee, schwarzer Tee, Cola, Energydrink',
                  ),
                  value: _caffeine,
                  onChanged: (value) => setState(() => _caffeine = value),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Alkohol am Abend'),
                  value: _alcohol,
                  onChanged: (value) => setState(() => _alcohol = value),
                ),
                const SizedBox(height: 6),
                const _FieldLabel('Notiz'),
                const SizedBox(height: 6),
                TextField(
                  controller: _commentController,
                  maxLines: 3,
                  minLines: 2,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    hintText: 'z. B. unruhige Nacht, Termin am Morgen …',
                  ),
                ),
              ],
              if (_problems.isNotEmpty) ...[
                const SizedBox(height: 12),
                Semantics(
                  liveRegion: true,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: palette.warning.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: palette.warning.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final problem in _problems)
                          Text(problem, style: TextStyle(color: palette.text)),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _saving ? null : _submit,
                  icon: _saving
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.nights_stay_outlined),
                  label: Text(
                    _saving ? 'Speichert …' : 'Speichern & berechnen',
                  ),
                ),
              ),
            ],
          ),
        ),
        if (_preview != null) ...[
          const SizedBox(height: 12),
          _EntrySummary(entry: _preview!, title: 'Ergebnis der Nacht'),
        ],
      ],
    );
  }
}

/// Schätzwert in Minuten: Plus/Minus in 5-Minuten-Schritten und Schnellwahl.
class _MinuteField extends StatelessWidget {
  const _MinuteField({
    required this.label,
    required this.value,
    required this.presets,
    required this.onChanged,
  });

  final String label;
  final int value;
  final List<int> presets;
  final ValueChanged<int> onChanged;

  static const _step = 5;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FieldLabel(label),
        const SizedBox(height: 4),
        Row(
          children: [
            IconButton(
              tooltip: '$label: 5 Minuten weniger',
              onPressed: value > 0
                  ? () => onChanged((value - _step).clamp(0, value))
                  : null,
              icon: const Icon(Icons.remove_circle_outline),
            ),
            SizedBox(
              width: 92,
              child: Semantics(
                label: '$label: ${formatDuration(value)}',
                excludeSemantics: true,
                child: Text(
                  formatDuration(value),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: palette.text,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: '$label: 5 Minuten mehr',
              onPressed: value < maximumEstimateMinutes
                  ? () => onChanged(
                      (value + _step).clamp(0, maximumEstimateMinutes),
                    )
                  : null,
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
        Wrap(
          spacing: 6,
          children: [
            for (final preset in presets)
              ChoiceChip(
                label: Text(formatDuration(preset)),
                selected: value == preset,
                visualDensity: VisualDensity.compact,
                onSelected: (_) => onChanged(preset),
              ),
          ],
        ),
      ],
    );
  }
}

class _CountField extends StatelessWidget {
  const _CountField({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FieldLabel(label),
        const SizedBox(height: 4),
        Row(
          children: [
            IconButton(
              tooltip: 'Eine Wachphase weniger',
              onPressed: value > 0 ? () => onChanged(value - 1) : null,
              icon: const Icon(Icons.remove_circle_outline),
            ),
            SizedBox(
              width: 92,
              child: Semantics(
                label: '$label: $value',
                excludeSemantics: true,
                child: Text(
                  value == 0 ? 'gar nicht' : '$value-mal',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: palette.text,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: 'Eine Wachphase mehr',
              onPressed: value < maximumAwakenings
                  ? () => onChanged(value + 1)
                  : null,
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
      ],
    );
  }
}

/// Bewertung von 1 bis 5 mit beschrifteten Enden.
class _RatingField extends StatelessWidget {
  const _RatingField({
    required this.label,
    required this.value,
    required this.lowLabel,
    required this.highLabel,
    required this.onChanged,
  });

  final String label;
  final int? value;
  final String lowLabel;
  final String highLabel;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FieldLabel(label),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          children: [
            for (var rating = 1; rating <= 5; rating++)
              Semantics(
                label:
                    '$label: $rating von 5'
                    '${rating == 1 ? ', $lowLabel' : ''}'
                    '${rating == 5 ? ', $highLabel' : ''}',
                child: ChoiceChip(
                  label: Text('$rating'),
                  selected: value == rating,
                  onSelected: (_) => onChanged(rating),
                ),
              ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          '1 = $lowLabel · 5 = $highLabel',
          style: TextStyle(color: palette.textMuted, fontSize: 11),
        ),
      ],
    );
  }
}

TimeOfDay _parseTime(String time) {
  final parts = time.split(':');
  return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
}

String _timeLabel(TimeOfDay time) =>
    '${time.hour.toString().padLeft(2, '0')}:'
    '${time.minute.toString().padLeft(2, '0')}';

/// „Nacht vom 8. auf 9. Dez.“ – die Nacht beginnt am Abend von [date].
String _nightLabel(DateTime date) {
  final next = DateTime(date.year, date.month, date.day + 1);
  return '${DateFormat('d.', 'de_DE').format(date)} auf '
      '${DateFormat('d. MMM', 'de_DE').format(next)}';
}

class _TimePicker extends StatelessWidget {
  const _TimePicker({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final TimeOfDay value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FieldLabel(label),
        const SizedBox(height: 6),
        _PickerField(
          icon: Icons.schedule,
          label:
              '${value.hour.toString().padLeft(2, '0')}:'
              '${value.minute.toString().padLeft(2, '0')}',
          onTap: onTap,
        ),
      ],
    );
  }
}

class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;

    return Material(
      color: palette.background,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.symmetric(horizontal: 13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: palette.violet.withValues(alpha: 0.22)),
          ),
          child: Row(
            children: [
              Icon(icon, size: 18, color: palette.textMuted),
              const SizedBox(width: 10),
              Expanded(child: Text(label)),
              Icon(Icons.expand_more, color: palette.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

class _HistoryTab extends StatelessWidget {
  const _HistoryTab({
    required this.entries,
    required this.onEdit,
    required this.onDelete,
    required this.onSaveComment,
    required this.onError,
  });

  final List<SleepEntry> entries;
  final ValueChanged<SleepEntry> onEdit;
  final Future<void> Function(SleepEntry) onDelete;
  final Future<void> Function(SleepEntry) onSaveComment;
  final _ErrorReporter onError;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;

    if (entries.isEmpty) {
      return const _EmptyState(
        icon: Icons.history,
        message: 'Noch keine Nächte erfasst.\nDeine Einträge erscheinen hier.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: entries.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final entry = entries[index];
        final calculation = entry.calculation;
        final bedTarget = entry.bedTargetAtEntry;
        final statusColor = bedTarget == null
            ? palette.textMuted
            : entry.bedTargetExceeded
            ? palette.danger
            : palette.success;
        final status = bedTarget == null
            ? 'Noch kein Bettzeit-Ziel'
            : entry.bedTargetExceeded
            ? 'Bettzeit überzogen · Ziel ${formatBedTarget(bedTarget)}'
            : 'Bettzeit eingehalten · Ziel ${formatBedTarget(bedTarget)}';

        return _Panel(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              InkWell(
                onTap: () => showDialog<void>(
                  context: context,
                  builder: (context) => _EntryDetailsDialog(
                    entry: entry,
                    onSaveComment: onSaveComment,
                  ),
                ),
                borderRadius: BorderRadius.circular(17),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(15, 14, 15, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              _dateLabel(DateTime.parse(entry.date)),
                              style: TextStyle(
                                color: palette.text,
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          Text(
                            '${calculation.efficiency}%',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 18,
                              color: _efficiencyColor(
                                calculation.efficiency,
                                palette,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 16,
                        runSpacing: 5,
                        children: [
                          _MetaText(
                            icon: Icons.bed_outlined,
                            text: formatDuration(calculation.timeInBed),
                          ),
                          _MetaText(
                            icon: Icons.nights_stay_outlined,
                            text: formatDuration(calculation.sleepDuration),
                          ),
                          _MetaText(
                            icon: Icons.hourglass_bottom,
                            text: formatDuration(calculation.sleepLatency),
                          ),
                          _MetaText(
                            icon: Icons.visibility_outlined,
                            text: entry.awakeningCount == 0
                                ? 'nachts nicht wach'
                                : '${entry.awakeningCount}× wach · '
                                      '${formatDuration(calculation.midNightAwake)}',
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        status,
                        style: TextStyle(color: statusColor, fontSize: 12),
                      ),
                      if (entry.comment.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          entry.comment,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: palette.textMuted,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              Divider(height: 1, color: palette.violet.withValues(alpha: 0.18)),
              Wrap(
                alignment: WrapAlignment.end,
                children: [
                  TextButton.icon(
                    onPressed: () => onEdit(entry),
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: const Text('Bearbeiten'),
                  ),
                  TextButton.icon(
                    onPressed: () async {
                      final shouldDelete = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Eintrag löschen?'),
                          content: Text(
                            'Die Nacht vom ${_dateLabel(DateTime.parse(entry.date))} '
                            'wird dauerhaft gelöscht.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Abbrechen'),
                            ),
                            FilledButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text('Löschen'),
                            ),
                          ],
                        ),
                      );
                      if (shouldDelete != true) return;
                      try {
                        await onDelete(entry);
                      } on Object catch (error) {
                        onError(
                          'Eintrag konnte nicht gelöscht werden: $error',
                          onRetry: () => onDelete(entry),
                        );
                      }
                    },
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: const Text('Löschen'),
                    style: TextButton.styleFrom(
                      foregroundColor: palette.danger,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _EntryDetailsDialog extends StatefulWidget {
  const _EntryDetailsDialog({required this.entry, required this.onSaveComment});

  final SleepEntry entry;
  final Future<void> Function(SleepEntry) onSaveComment;

  @override
  State<_EntryDetailsDialog> createState() => _EntryDetailsDialogState();
}

class _EntryDetailsDialogState extends State<_EntryDetailsDialog> {
  late final TextEditingController _commentController;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _commentController = TextEditingController(text: widget.entry.comment);
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSaveComment(
        widget.entry.copyWith(comment: _commentController.text.trim()),
      );
      if (mounted) Navigator.pop(context);
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _error = 'Kommentar konnte nicht gespeichert werden: $error';
        });
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    return AlertDialog(
      title: Text(_dateLabel(DateTime.parse(entry.date))),
      content: SingleChildScrollView(
        child: SizedBox(
          width: 460,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _EntrySummary(entry: entry, showTitle: false),
              const SizedBox(height: 15),
              for (final line in describeSleepEntry(entry))
                Text('${line.label}: ${line.value}'),
              if (entry.bedTargetExceeded)
                const Text('Bettzeit-Ziel überzogen'),
              if (entry.isLegacy) ...[
                const SizedBox(height: 6),
                Text(
                  'Aus der früheren Tagebuch-Version übernommen. '
                  '„$notRecordedLabel“ heißt: Diese Angabe gab es damals noch '
                  'nicht.',
                  style: TextStyle(
                    color: context.sleepPalette.textMuted,
                    fontSize: 12,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              const _FieldLabel('Kommentar'),
              const SizedBox(height: 6),
              TextField(
                controller: _commentController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Kommentar hinzufügen oder ändern …',
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(
                  _error!,
                  style: TextStyle(color: context.sleepPalette.danger),
                ),
                TextButton(
                  onPressed: _saving ? null : _save,
                  child: const Text('Erneut versuchen'),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('Schließen'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(_saving ? 'Speichert …' : 'Kommentar speichern'),
        ),
      ],
    );
  }
}

class _EntrySummary extends StatelessWidget {
  const _EntrySummary({required this.entry, this.title, this.showTitle = true});

  final SleepEntry entry;
  final String? title;
  final bool showTitle;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final calculation = entry.calculation;
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showTitle) ...[
            _SectionTitle(title ?? 'Ergebnis der Nacht'),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              Expanded(
                child: _SummaryMetric(
                  label: 'Bettzeit',
                  value: formatDuration(calculation.timeInBed),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SummaryMetric(
                  label: 'Schlafzeit',
                  value: formatDuration(calculation.sleepDuration),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _SummaryMetric(
            label: 'Schlafeffizienz',
            value: '${calculation.efficiency}%',
            valueColor: _efficiencyColor(calculation.efficiency, palette),
          ),
          const SizedBox(height: 12),
          _SleepTimeline(entry: entry),
          const SizedBox(height: 5),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(entry.bedTime, style: TextStyle(color: palette.textMuted)),
              Text(
                entry.outOfBedTime,
                style: TextStyle(color: palette.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              _LegendItem(color: palette.sleep, label: 'Schlaf'),
              _LegendItem(color: palette.awake, label: 'Wach'),
              _LegendItem(color: palette.bed, label: 'Im Bett (wach)'),
            ],
          ),
        ],
      ),
    );
  }
}

/// Die Nacht als Abfolge: wach im Bett bis zum Einschlafen, Schlaf, die
/// nächtliche Wachzeit (als ein Block in der Mitte, weil nur die Summe
/// geschätzt wird), Schlaf, wach im Bett bis zum Aufstehen.
class _SleepTimeline extends StatelessWidget {
  const _SleepTimeline({required this.entry});

  final SleepEntry entry;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final calculation = entry.calculation;
    if (calculation.timeInBed == 0) return const SizedBox.shrink();

    final firstSleep = calculation.sleepDuration ~/ 2;
    final segments = <(int, Color)>[
      (
        calculation.beforeLightsOut + calculation.sleepLatency,
        palette.bed.withValues(alpha: 0.35),
      ),
      (firstSleep, palette.sleep),
      (calculation.midNightAwake, palette.awake),
      (calculation.sleepDuration - firstSleep, palette.sleep),
      (calculation.afterFinalWake, palette.bed.withValues(alpha: 0.35)),
    ].where((segment) => segment.$1 > 0).toList();

    return Semantics(
      image: true,
      label:
          'Zeitleiste der Nacht: ${formatDuration(calculation.timeInBed)} im '
          'Bett, davon ${formatDuration(calculation.sleepDuration)} Schlaf und '
          '${formatDuration(calculation.awakeInBed)} wach.',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          height: 18,
          child: Row(
            children: [
              for (final (minutes, color) in segments)
                Expanded(
                  flex: minutes,
                  child: ColoredBox(color: color),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(label, style: TextStyle(color: palette.textMuted, fontSize: 11)),
      ],
    );
  }
}

class _StatsTab extends StatefulWidget {
  const _StatsTab({
    required this.entries,
    required this.onOpenEntry,
    required this.onExplain,
  });

  final List<SleepEntry> entries;
  final ValueChanged<SleepEntry> onOpenEntry;
  final VoidCallback onExplain;

  @override
  State<_StatsTab> createState() => _StatsTabState();
}

class _StatsTabState extends State<_StatsTab> {
  int _periodOffset = 0;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final entries = widget.entries;
    if (entries.isEmpty) {
      return const _EmptyState(
        icon: Icons.insights_outlined,
        message:
            'Noch keine Daten für deinen Wochenrückblick.\n'
            'Erfasse eine Nacht, um zu beginnen.',
      );
    }

    const periodSize = 7;
    final maxOffset = (entries.length - 1) ~/ periodSize;
    final offset = _periodOffset.clamp(0, maxOffset);
    final start = offset * periodSize;
    final periodEntries = entries.skip(start).take(periodSize).toList();
    final chronological = periodEntries.reversed.toList();
    final averageEfficiency = _average(
      periodEntries.map((entry) => entry.calculation.efficiency),
    );
    final averageSleep = _average(
      periodEntries.map((entry) => entry.calculation.sleepDuration),
    );
    final averageLatency = _average(
      periodEntries.map((entry) => entry.calculation.sleepLatency),
    );
    final averageNightAwake = _average(
      periodEntries.map((entry) => entry.calculation.midNightAwake),
    );
    final mixesVersions =
        periodEntries.any((entry) => entry.isLegacy) &&
        periodEntries.any((entry) => !entry.isLegacy);

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        _Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SectionTitle('Wochenrückblick'),
              const SizedBox(height: 4),
              Text(
                'Eine übersichtliche Zusammenfassung deiner zuletzt erfassten '
                'Nächte – ohne zusätzliche Schlafscores.',
                style: TextStyle(color: palette.textMuted, height: 1.4),
              ),
              const SizedBox(height: 12),
              _PeriodNavigator(
                entries: chronological,
                offset: offset,
                canGoOlder: offset < maxOffset,
                canGoNewer: offset > 0,
                onOlder: () => setState(() => _periodOffset++),
                onNewer: () => setState(() => _periodOffset--),
              ),
              const SizedBox(height: 16),
              Center(
                child: Column(
                  children: [
                    Text(
                      '$averageEfficiency%',
                      style: TextStyle(
                        color: palette.accent,
                        fontSize: 42,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'durchschnittliche Schlafeffizienz · '
                      '${_nightCountLabel(periodEntries.length)}',
                      style: TextStyle(color: palette.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _CompactMetric(
                      label: 'Ø geschätzte Schlafdauer',
                      value: formatDuration(averageSleep),
                    ),
                  ),
                  Expanded(
                    child: _CompactMetric(
                      label: 'Ø Einschlafdauer',
                      value: formatDuration(averageLatency),
                    ),
                  ),
                  Expanded(
                    child: _CompactMetric(
                      label: 'Ø nachts wach',
                      value: formatDuration(averageNightAwake),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                _sleepInsight(
                  averageEfficiency,
                  averageLatency,
                  averageSleep,
                  periodEntries.length,
                ),
                style: TextStyle(height: 1.5, color: palette.text),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: widget.onExplain,
                icon: const Icon(Icons.info_outline),
                label: const Text('CBT-I kurz erklärt'),
              ),
              Text(
                'Die angezeigte Periode umfasst bis zu sieben erfasste Nächte, '
                'nicht zwingend eine Kalenderwoche.',
                style: TextStyle(color: palette.textMuted, fontSize: 11),
              ),
              if (mixesVersions) ...[
                const SizedBox(height: 6),
                Text(
                  _diaryVersionNote,
                  style: TextStyle(color: palette.textMuted, fontSize: 11),
                ),
              ],
            ],
          ),
        ),
        if (chronological.length > 1) ...[
          const SizedBox(height: 10),
          _Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SectionTitle('Schlafeffizienz je Nacht'),
                const SizedBox(height: 4),
                Text(
                  'Tippe auf einen Balken, um den Eintrag zu öffnen.',
                  style: TextStyle(color: palette.textMuted, fontSize: 12),
                ),
                const SizedBox(height: 10),
                _BarChart(
                  entries: chronological,
                  valueFor: (entry) => entry.calculation.efficiency,
                  maximum: 100,
                  colorFor: (_) => palette.accent,
                  valueLabel: (entry) => '${entry.calculation.efficiency}%',
                  onTap: widget.onOpenEntry,
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _PeriodNavigator extends StatelessWidget {
  const _PeriodNavigator({
    required this.entries,
    required this.offset,
    required this.canGoOlder,
    required this.canGoNewer,
    required this.onOlder,
    required this.onNewer,
  });

  final List<SleepEntry> entries;
  final int offset;
  final bool canGoOlder;
  final bool canGoNewer;
  final VoidCallback onOlder;
  final VoidCallback onNewer;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final periodLabel = offset == 0
        ? entries.length < 7
              ? 'Aktuelle Periode · ${_nightCountLabel(entries.length)}'
              : 'Aktuelle Periode · letzte 7 Nächte'
        : 'Periode −$offset · ${_nightCountLabel(entries.length)}';
    final range = entries.length == 1
        ? _dateLabel(DateTime.parse(entries.first.date))
        : '${_dateLabel(DateTime.parse(entries.first.date), short: true)} – '
              '${_dateLabel(DateTime.parse(entries.last.date), short: true)}';

    return Row(
      children: [
        IconButton(
          onPressed: canGoOlder ? onOlder : null,
          tooltip: 'Ältere Periode',
          icon: const Icon(Icons.chevron_left),
        ),
        Expanded(
          child: Column(
            children: [
              Text(
                periodLabel,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              Text(
                range,
                style: TextStyle(color: palette.textMuted, fontSize: 11),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: canGoNewer ? onNewer : null,
          tooltip: 'Neuere Periode',
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}

class _BarChart extends StatelessWidget {
  const _BarChart({
    required this.entries,
    required this.valueFor,
    required this.maximum,
    required this.colorFor,
    required this.valueLabel,
    required this.onTap,
  });

  final List<SleepEntry> entries;
  final int Function(SleepEntry) valueFor;
  final int maximum;
  final Color Function(SleepEntry) colorFor;
  final String Function(SleepEntry) valueLabel;
  final ValueChanged<SleepEntry> onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final safeMaximum = maximum <= 0 ? 1 : maximum;
    return SizedBox(
      height: 132,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: entries.map((entry) {
          final value = valueFor(entry);
          final fraction = (value / safeMaximum).clamp(0.06, 1.0).toDouble();
          return Expanded(
            child: InkWell(
              onTap: () => onTap(entry),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Column(
                  children: [
                    SizedBox(
                      height: 20,
                      child: FittedBox(
                        child: Text(
                          valueLabel(entry),
                          style: TextStyle(
                            fontSize: 10,
                            color: palette.textMuted,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: FractionallySizedBox(
                          heightFactor: fraction,
                          child: Container(
                            width: 20,
                            decoration: BoxDecoration(
                              color: colorFor(entry),
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(5),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      DateFormat(
                        'd.M.',
                        'de_DE',
                      ).format(DateTime.parse(entry.date)),
                      style: TextStyle(fontSize: 9, color: palette.textMuted),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _CompactMetric extends StatelessWidget {
  const _CompactMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;

    return Column(
      children: [
        FittedBox(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(color: palette.textMuted, fontSize: 11),
        ),
      ],
    );
  }
}

class _MetaText extends StatelessWidget {
  const _MetaText({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: palette.textMuted),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            style: TextStyle(color: palette.textMuted, fontSize: 12),
          ),
        ),
      ],
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;

    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: palette.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(label, style: TextStyle(color: palette.textMuted, fontSize: 11)),
        ],
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? palette.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: borderColor ?? palette.violet.withValues(alpha: 0.16),
        ),
        boxShadow: [
          BoxShadow(
            color: palette.violet.withValues(alpha: 0.035),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;

    return Text(
      text,
      style: TextStyle(
        color: palette.text,
        fontSize: 16,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;

    return Text(
      text,
      style: TextStyle(
        color: palette.textMuted,
        fontWeight: FontWeight.w600,
        fontSize: 13,
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: palette.accent, size: 38),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: palette.textMuted, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}

Color _efficiencyColor(int efficiency, SleepPalette palette) {
  if (efficiency >= 90) return palette.success;
  if (efficiency >= 80) return palette.textMuted;
  return palette.warning;
}

String _dateLabel(DateTime date, {bool short = false}) {
  return DateFormat(
    short ? 'd. MMM' : 'EEE, d. MMM yyyy',
    'de_DE',
  ).format(date);
}

// Neue Einträge zählen die Zeit vor „Licht aus“ und nach dem Aufwachen zur
// Bettzeit, aber nicht zum Schlaf. Ältere Einträge kannten diese Angaben nicht.
const String _diaryVersionNote =
    'Diese Periode enthält Nächte aus der früheren Tagebuch-Version. Neue '
    'Einträge zählen auch die Zeit vor „Licht aus“ und nach dem Aufwachen '
    'zur Bettzeit; die Schlafeffizienz fällt dadurch oft etwas niedriger aus.';

String _nightCountLabel(int count) => count == 1 ? '1 Nacht' : '$count Nächte';

int _average(Iterable<int> values) {
  final list = values.toList();
  if (list.isEmpty) return 0;
  return (list.reduce((a, b) => a + b) / list.length).round();
}

String _sleepInsight(
  int efficiency,
  int latency,
  int sleepDuration,
  int nights,
) {
  return 'Aus ${_nightCountLabel(nights)}: Im Schnitt warst du $efficiency % '
      'der Zeit im Bett tatsächlich geschlafen. Du hast ungefähr '
      '${formatDuration(sleepDuration)} geschlafen und brauchtest '
      '${formatDuration(latency)} zum Einschlafen. Als Orientierung für das '
      'Bettzeit-Ziel gilt: Ab 90 % im Schnitt kann eine Verlängerung helfen. '
      'Darunter hilft es meist, die Grundregeln für Bett und Schlaf '
      'beizubehalten. Anpassungen besprichst du im Wochen-Check-in.';
}
