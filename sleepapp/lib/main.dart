import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'forest_background.dart';
import 'sleep_entry.dart';
import 'sleep_store.dart';

const _background = Color(0xFF0D0A14);
const _surface = Color(0xFF191522);
const _surfaceRaised = Color(0xFF241D30);
const _text = Color(0xFFF0E6FF);
const _textMuted = Color(0xFFB4A9C3);
const _accent = Color(0xFFC5A7FF);
const _violet = Color(0xFFE2C7FF);
const _success = Color(0xFFA1D6B0);
const _warning = Color(0xFFE7C58A);
const _danger = Color(0xFFEFA5A5);
const _sleepColor = Color(0xFFB49AF2);
const _awakeColor = Color(0xFFE5B58D);
const _bedColor = Color(0xFF817092);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('de_DE');
  runApp(const SleepTrackerApp());
}

class SleepTrackerApp extends StatelessWidget {
  const SleepTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    final colors =
        ColorScheme.fromSeed(
          seedColor: _accent,
          brightness: Brightness.dark,
        ).copyWith(
          primary: _accent,
          secondary: _violet,
          surface: _surface,
          error: _danger,
        );

    return MaterialApp(
      title: 'SleepAI',
      debugShowCheckedModeBanner: false,
      locale: const Locale('de'),
      supportedLocales: const [Locale('de')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colors,
        scaffoldBackgroundColor: _background,
        dialogTheme: DialogThemeData(
          backgroundColor: _surfaceRaised,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: BorderSide(color: _violet.withValues(alpha: 0.12)),
          ),
        ),
        inputDecorationTheme: InputDecorationThemeData(
          filled: true,
          fillColor: _background,
          hintStyle: const TextStyle(color: _textMuted),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 14,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: _violet.withValues(alpha: 0.12)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: _violet.withValues(alpha: 0.12)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: _accent, width: 1.5),
          ),
        ),
        timePickerTheme: TimePickerThemeData(
          backgroundColor: _surfaceRaised,
          hourMinuteColor: _surface,
          hourMinuteTextColor: _accent,
          dialBackgroundColor: _surface,
          dialHandColor: _accent,
          entryModeIconColor: _accent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
        ),
        snackBarTheme: const SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
        ),
        textTheme: ThemeData.dark().textTheme.apply(
          bodyColor: const Color(0xFFF1F5F9),
          displayColor: const Color(0xFFF1F5F9),
        ),
      ),
      home: const SleepTrackerPage(),
    );
  }
}

class SleepTrackerPage extends StatefulWidget {
  const SleepTrackerPage({super.key});

  @override
  State<SleepTrackerPage> createState() => _SleepTrackerPageState();
}

class _SleepTrackerPageState extends State<SleepTrackerPage> {
  final SleepStore _store = SleepStore();
  List<SleepEntry> _entries = [];
  int _bedTarget = minimumBedTargetMinutes;
  String? _lastBedTargetIncreaseDate;
  int _selectedTab = 0;
  bool _updatingTarget = false;
  bool _loading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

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
        _bedTarget = stored.bedTargetMinutes;
        _lastBedTargetIncreaseDate = stored.bedTargetLastIncreaseDate;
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

  Future<void> _changeBedTarget(int amount) async {
    if (_updatingTarget) return;
    final newTarget = _bedTarget + amount;
    if (newTarget < minimumBedTargetMinutes) return;
    if (amount > 0 &&
        !canIncreaseBedTarget(
          _entries,
          afterDate: _lastBedTargetIncreaseDate,
        )) {
      final eligibleNights = _lastBedTargetIncreaseDate == null
          ? _entries.length
          : _entries
                .where(
                  (entry) =>
                      entry.date.compareTo(_lastBedTargetIncreaseDate!) > 0,
                )
                .length;
      final missingNights = 7 - eligibleNights;
      final periodDescription = _lastBedTargetIncreaseDate == null
          ? 'der letzten 7 Nächte'
          : 'der 7 neuen Nächte nach der letzten Erhöhung';
      final message = missingNights > 0
          ? 'Vor der nächsten Erhöhung müssen 7 neue Nächte erfasst werden '
                '(noch $missingNights).'
          : 'Der Durchschnitt $periodDescription muss über 85 % liegen.';
      _showMessage(message);
      return;
    }
    setState(() => _updatingTarget = true);
    try {
      final increaseDate = amount > 0
          ? _entries.first.date
          : _lastBedTargetIncreaseDate;
      await _store.saveBedTarget(newTarget, lastIncreaseDate: increaseDate);
      if (!mounted) return;
      setState(() {
        _bedTarget = newTarget;
        _lastBedTargetIncreaseDate = increaseDate;
      });
      _showMessage('Ziel-Bettzeit: ${formatBedTarget(newTarget)}');
    } on Object catch (error) {
      _showError('Ziel konnte nicht gespeichert werden: $error');
    } finally {
      if (mounted) setState(() => _updatingTarget = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), backgroundColor: _danger),
      );
  }

  void _showSleepEducation() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: _surfaceRaised,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => const _SleepEducationSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const AnimatedForestBackground(),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _loading
                      ? const Center(child: CircularProgressIndicator())
                      : _loadError != null
                      ? _LoadErrorView(message: _loadError!, onRetry: _loadData)
                      : Column(
                          children: [
                            const SizedBox(height: 18),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(17),
                                    gradient: const LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [_violet, _accent],
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.nights_stay_rounded,
                                    color: _background,
                                    size: 26,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                const Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'SleepAI',
                                      style: TextStyle(
                                        fontSize: 25,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: -0.7,
                                        color: Color(0xFFF0E6FF),
                                      ),
                                    ),
                                    Text(
                                      'Reset your sleep',
                                      style: TextStyle(
                                        color: _textMuted,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            _BedTargetPanel(
                              target: _bedTarget,
                              entries: _entries,
                              lastIncreaseDate: _lastBedTargetIncreaseDate,
                              updating: _updatingTarget,
                              onExplain: _showSleepEducation,
                              onDecrease: () =>
                                  _changeBedTarget(-bedTargetStepMinutes),
                              onIncrease: () =>
                                  _changeBedTarget(bedTargetStepMinutes),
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
                                    onSave: _saveEntry,
                                    onError: _showError,
                                  ),
                                  _HistoryTab(
                                    entries: _entries,
                                    onDelete: _deleteEntry,
                                    onSaveComment: _saveComment,
                                    onError: _showError,
                                  ),
                                  _StatsTab(
                                    entries: _entries,
                                    bedTarget: _bedTarget,
                                    onOpenEntry: (entry) =>
                                        _showEntryDetails(entry),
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
        ],
      ),
    );
  }

  Future<void> _showEntryDetails(SleepEntry entry) {
    return showDialog<void>(
      context: context,
      builder: (context) => _EntryDetailsDialog(
        entry: entry,
        onSaveComment: _saveComment,
        onError: _showError,
      ),
    );
  }
}

class _SleepEducationSheet extends StatelessWidget {
  const _SleepEducationSheet();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Icon(Icons.spa_outlined, color: _accent, size: 25),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'CBT-I & Schlafrestriktion',
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(color: _text, fontWeight: FontWeight.w700),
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
          const Text(
            'Die kognitive Verhaltenstherapie bei Insomnie (CBT-I) ist eine '
            'empfohlene Behandlung bei anhaltenden Schlafproblemen. '
            'Schlafrestriktion ist nur ein möglicher Baustein: Sie strukturiert '
            'die Zeit im Bett anhand des Schlafprotokolls. SleepAI erklärt '
            'Grundlagen und erfasst Schlafdaten, ersetzt aber keine Therapie.',
            style: TextStyle(color: _textMuted, height: 1.55),
          ),
          const SizedBox(height: 20),
          const _EducationTip(
            icon: Icons.schedule_rounded,
            title: 'Dein Schlafzeitfenster',
            body:
                'SleepAI zeigt ein persönliches Bettzeit-Ziel. Eine Erhöhung '
                'ist hier nur in 15-Minuten-Schritten möglich – frühestens '
                'nach sieben neu erfassten Nächten mit durchschnittlich mehr '
                'als 85 % Schlafeffizienz. Das ist eine vereinfachte App-Regel, '
                'keine individuelle Behandlungsempfehlung.',
          ),
          const SizedBox(height: 14),
          const _EducationTip(
            icon: Icons.wb_sunny_outlined,
            title: 'Sanfte Orientierung für den Alltag',
            body:
                'Ein möglichst regelmäßiger Aufstehzeitpunkt kann deinem '
                'Tagesrhythmus Halt geben. Geh ins Bett, wenn du schläfrig '
                'bist. Wenn du länger wach und zunehmend angespannt bist, '
                'steh kurz auf und mach bei gedämpftem Licht etwas Ruhiges; '
                'geh zurück, wenn du wieder schläfrig wirst. Vermeide nach '
                'Möglichkeit, nachts ständig auf die Uhr zu sehen.',
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _warning.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _warning.withValues(alpha: 0.28)),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.health_and_safety_outlined, color: _warning),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Ein verkürztes Schlaffenster kann vorübergehend müder '
                    'machen. Hol dir vor Änderungen fachlichen Rat, wenn du '
                    'starke Tagesschläfrigkeit, eine relevante Erkrankung '
                    '(z. B. bipolare Störung oder Anfallsleiden) hast oder '
                    'beruflich bzw. beim Fahren besonders wach sein musst. '
                    'Bei anhaltenden Beschwerden wende dich an medizinisches '
                    'Fachpersonal.',
                    style: TextStyle(color: _text, height: 1.5, fontSize: 13),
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
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: _accent, size: 21),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: _text,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                body,
                style: const TextStyle(color: _textMuted, height: 1.5),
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
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: _danger, size: 36),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Erneut laden')),
          ],
        ),
      ),
    );
  }
}

class _BedTargetPanel extends StatelessWidget {
  const _BedTargetPanel({
    required this.target,
    required this.entries,
    required this.lastIncreaseDate,
    required this.updating,
    required this.onExplain,
    required this.onDecrease,
    required this.onIncrease,
  });

  final int target;
  final List<SleepEntry> entries;
  final String? lastIncreaseDate;
  final bool updating;
  final VoidCallback onExplain;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  @override
  Widget build(BuildContext context) {
    final eligibleEntries = entries
        .where(
          (entry) =>
              lastIncreaseDate == null ||
              entry.date.compareTo(lastIncreaseDate!) > 0,
        )
        .toList();
    final recent = eligibleEntries.take(7).toList();
    final average = recent.isEmpty
        ? null
        : recent.fold<int>(
                0,
                (sum, entry) => sum + entry.calculation.efficiency,
              ) /
              recent.length;
    final averageLabel = average == null
        ? '–'
        : NumberFormat('0.#', 'de_DE').format(average);
    final canIncrease = canIncreaseBedTarget(
      entries,
      afterDate: lastIncreaseDate,
    );
    final periodDescription = lastIncreaseDate == null
        ? 'der letzten 7 Nächte'
        : 'der 7 neuen Nächte nach der letzten Erhöhung';
    final missingNights = 7 - eligibleEntries.length;
    final hint = missingNights > 0
        ? lastIncreaseDate == null
              ? 'Noch $missingNights ${missingNights == 1 ? 'Nacht' : 'Nächte'} '
                    'bis zur ersten Erhöhung.'
              : 'Noch $missingNights neue ${missingNights == 1 ? 'Nacht' : 'Nächte'} '
                    'bis zur nächsten Erhöhung.'
        : canIncrease
        ? 'Ø $periodDescription: $averageLabel % · Erhöhung um 15 Min möglich.'
        : 'Ø $periodDescription: $averageLabel % · Erhöhung erst über 85 %.';

    return _Panel(
      color: const Color(0xFF211A2D),
      borderColor: _accent.withValues(alpha: 0.24),
      padding: const EdgeInsets.fromLTRB(16, 13, 16, 12),
      child: Column(
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.bedtime_outlined, color: _accent, size: 16),
              SizedBox(width: 7),
              Text(
                'ZIEL-BETTZEIT',
                style: TextStyle(
                  color: _accent,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _TargetButton(
                label: '−',
                onPressed: updating || target <= minimumBedTargetMinutes
                    ? null
                    : onDecrease,
              ),
              SizedBox(
                width: 150,
                child: Text(
                  formatBedTarget(target),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFFF0E6FF),
                    fontSize: 23,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              _TargetButton(
                label: '+',
                onPressed: !updating && canIncrease ? onIncrease : null,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            hint,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: canIncrease ? _success : _textMuted,
              fontSize: 12,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 3),
          const Text(
            'Änderung in 15-Minuten-Schritten',
            style: TextStyle(color: _textMuted, fontSize: 11),
          ),
          TextButton.icon(
            onPressed: onExplain,
            icon: const Icon(Icons.info_outline, size: 16),
            label: const Text('CBT-I & Schlafrestriktion verstehen'),
            style: TextButton.styleFrom(
              foregroundColor: _accent,
              visualDensity: VisualDensity.compact,
            ),
          ),
        ],
      ),
    );
  }
}

class _TargetButton extends StatelessWidget {
  const _TargetButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 42,
      height: 42,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white,
          padding: EdgeInsets.zero,
          side: BorderSide(color: _bedColor.withValues(alpha: 0.35)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(label, style: const TextStyle(fontSize: 22)),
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
    const labels = ['Eintragen', 'Historie', 'Statistik'];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: _surface,
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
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
                    ? _accent.withValues(alpha: 0.2)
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
                        color: selected ? _accent : _textMuted,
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

class _SleepEntryForm extends StatefulWidget {
  const _SleepEntryForm({
    required this.entries,
    required this.bedTarget,
    required this.onSave,
    required this.onError,
  });

  final List<SleepEntry> entries;
  final int bedTarget;
  final Future<void> Function(SleepEntry) onSave;
  final ValueChanged<String> onError;

  @override
  State<_SleepEntryForm> createState() => _SleepEntryFormState();
}

class _SleepEntryFormState extends State<_SleepEntryForm> {
  final _formKey = GlobalKey<FormState>();
  final _commentController = TextEditingController();
  final List<TextEditingController> _awakeControllers = [];
  DateTime _date = DateTime.now().subtract(const Duration(days: 1));
  TimeOfDay _bedTime = const TimeOfDay(hour: 23, minute: 0);
  TimeOfDay _sleepTime = const TimeOfDay(hour: 23, minute: 30);
  TimeOfDay _wakeTime = const TimeOfDay(hour: 7, minute: 0);
  SleepEntry? _preview;
  bool _saving = false;

  @override
  void dispose() {
    _commentController.dispose();
    for (final controller in _awakeControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _chooseDate() async {
    final chosen = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      helpText: 'Nacht auswählen',
    );
    if (chosen != null) setState(() => _date = chosen);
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

  String _timeLabel(TimeOfDay time) =>
      '${time.hour.toString().padLeft(2, '0')}:'
      '${time.minute.toString().padLeft(2, '0')}';

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final date = DateFormat('yyyy-MM-dd').format(_date);
    final oldEntry = widget.entries
        .where((entry) => entry.date == date)
        .firstOrNull;
    final entry = SleepEntry(
      id: oldEntry?.id ?? DateTime.now().microsecondsSinceEpoch,
      date: date,
      bedTime: _timeLabel(_bedTime),
      sleepTime: _timeLabel(_sleepTime),
      wakeTime: _timeLabel(_wakeTime),
      awakePeriods: _awakeControllers
          .map((controller) => int.parse(controller.text))
          .toList(),
      comment: _commentController.text.trim(),
      bedTargetAtEntry: oldEntry?.bedTargetAtEntry ?? widget.bedTarget,
    );

    setState(() => _saving = true);
    try {
      await widget.onSave(entry);
      if (!mounted) return;
      setState(() => _preview = entry);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Nacht gespeichert')));
    } on Object catch (error) {
      widget.onError('Nacht konnte nicht gespeichert werden: $error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        _Panel(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SectionTitle('Neue Nacht erfassen'),
                const SizedBox(height: 14),
                const _FieldLabel('Datum der Nacht'),
                const SizedBox(height: 6),
                _PickerField(
                  icon: Icons.calendar_today_outlined,
                  label: _dateLabel(_date),
                  onTap: _chooseDate,
                ),
                const SizedBox(height: 14),
                const Text(
                  'Uhrzeit im 24-Stunden-Format · Stunde und Minute separat eingeben',
                  style: TextStyle(color: _textMuted, fontSize: 12),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _TimePicker(
                        label: 'Ins Bett',
                        value: _bedTime,
                        onTap: () async {
                          final chosen = await _chooseTime(_bedTime);
                          if (chosen != null) setState(() => _bedTime = chosen);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _TimePicker(
                        label: 'Eingeschlafen',
                        value: _sleepTime,
                        onTap: () async {
                          final chosen = await _chooseTime(_sleepTime);
                          if (chosen != null) {
                            setState(() => _sleepTime = chosen);
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _TimePicker(
                  label: 'Aufgestanden',
                  value: _wakeTime,
                  onTap: () async {
                    final chosen = await _chooseTime(_wakeTime);
                    if (chosen != null) setState(() => _wakeTime = chosen);
                  },
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    const Expanded(child: _FieldLabel('Wachphasen nachts')),
                    TextButton.icon(
                      onPressed: () {
                        setState(() {
                          _awakeControllers.add(
                            TextEditingController(text: '15'),
                          );
                        });
                      },
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Hinzufügen'),
                    ),
                  ],
                ),
                if (_awakeControllers.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 8),
                    child: Text(
                      'Keine Wachphasen hinzugefügt',
                      style: TextStyle(color: _textMuted, fontSize: 13),
                    ),
                  ),
                for (var index = 0; index < _awakeControllers.length; index++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _awakeControllers[index],
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Wachphase ${index + 1} · Minuten',
                            ),
                            validator: (value) {
                              final minutes = int.tryParse(value ?? '');
                              if (minutes == null ||
                                  minutes < 1 ||
                                  minutes > 600) {
                                return '1 bis 600 Minuten eingeben';
                              }
                              return null;
                            },
                          ),
                        ),
                        IconButton(
                          tooltip: 'Wachphase entfernen',
                          onPressed: () {
                            setState(() {
                              _awakeControllers.removeAt(index).dispose();
                            });
                          },
                          icon: const Icon(Icons.close, color: _textMuted),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 8),
                const _FieldLabel('Kommentar (optional)'),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _commentController,
                  maxLines: 3,
                  minLines: 2,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    hintText: 'z. B. unruhige Nacht, spätes Koffein …',
                  ),
                ),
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
        ),
        if (_preview != null) ...[
          const SizedBox(height: 12),
          _EntrySummary(entry: _preview!, title: 'Ergebnis der Nacht'),
        ],
      ],
    );
  }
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
    return Material(
      color: _background,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.symmetric(horizontal: 13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
          ),
          child: Row(
            children: [
              Icon(icon, size: 18, color: _textMuted),
              const SizedBox(width: 10),
              Expanded(child: Text(label)),
              const Icon(Icons.expand_more, color: _textMuted),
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
    required this.onDelete,
    required this.onSaveComment,
    required this.onError,
  });

  final List<SleepEntry> entries;
  final Future<void> Function(SleepEntry) onDelete;
  final Future<void> Function(SleepEntry) onSaveComment;
  final ValueChanged<String> onError;

  @override
  Widget build(BuildContext context) {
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
        final statusColor = entry.bedTargetExceeded ? _danger : _success;
        final status = entry.bedTargetExceeded
            ? 'Bettzeit überzogen · Ziel ${formatBedTarget(entry.bedTargetAtEntry)}'
            : 'Bettzeit eingehalten · Ziel ${formatBedTarget(entry.bedTargetAtEntry)}';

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
                    onError: onError,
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
                              style: const TextStyle(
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
                              color: _efficiencyColor(calculation.efficiency),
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
                          style: const TextStyle(
                            color: _textMuted,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const Divider(height: 1, color: Color(0x1FFFFFFF)),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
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
                      onError('Eintrag konnte nicht gelöscht werden: $error');
                    }
                  },
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: const Text('Löschen'),
                  style: TextButton.styleFrom(foregroundColor: _danger),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _EntryDetailsDialog extends StatefulWidget {
  const _EntryDetailsDialog({
    required this.entry,
    required this.onSaveComment,
    required this.onError,
  });

  final SleepEntry entry;
  final Future<void> Function(SleepEntry) onSaveComment;
  final ValueChanged<String> onError;

  @override
  State<_EntryDetailsDialog> createState() => _EntryDetailsDialogState();
}

class _EntryDetailsDialogState extends State<_EntryDetailsDialog> {
  late final TextEditingController _commentController;
  bool _saving = false;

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
    setState(() => _saving = true);
    try {
      await widget.onSaveComment(
        widget.entry.copyWith(comment: _commentController.text.trim()),
      );
      if (mounted) Navigator.pop(context);
    } on Object catch (error) {
      widget.onError('Kommentar konnte nicht gespeichert werden: $error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    final calculation = entry.calculation;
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
              Text('Ins Bett: ${entry.bedTime}'),
              Text('Eingeschlafen: ${entry.sleepTime}'),
              Text('Aufgestanden: ${entry.wakeTime}'),
              Text(
                'Einschlafzeit: ${formatDuration(calculation.sleepLatency)}',
              ),
              if (entry.awakePeriods.isNotEmpty)
                Text(
                  'Wachphasen: ${entry.awakePeriods.map(formatDuration).join(', ')}'
                  ' (gesamt ${formatDuration(calculation.midNightAwake)})',
                ),
              Text(
                'Ziel damals: ${formatBedTarget(entry.bedTargetAtEntry)}'
                '${entry.bedTargetExceeded ? ' · überzogen' : ''}',
              ),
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
            valueColor: _efficiencyColor(calculation.efficiency),
          ),
          const SizedBox(height: 12),
          _SleepTimeline(entry: entry),
          const SizedBox(height: 5),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(entry.bedTime, style: const TextStyle(color: _textMuted)),
              Text(entry.wakeTime, style: const TextStyle(color: _textMuted)),
            ],
          ),
          const SizedBox(height: 8),
          const Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              _LegendItem(color: _sleepColor, label: 'Schlaf'),
              _LegendItem(color: _awakeColor, label: 'Wach'),
              _LegendItem(color: _bedColor, label: 'Im Bett (wach)'),
            ],
          ),
        ],
      ),
    );
  }
}

class _SleepTimeline extends StatelessWidget {
  const _SleepTimeline({required this.entry});

  final SleepEntry entry;

  @override
  Widget build(BuildContext context) {
    final calculation = entry.calculation;
    if (calculation.timeInBed == 0) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final scale = width / calculation.timeInBed;
        final sleepStart = calculation.sleepLatency * scale;
        final sleepWidth = calculation.sleepDuration * scale;
        final awakeWidth = (calculation.midNightAwake * scale)
            .clamp(0, sleepWidth * 0.5)
            .toDouble();
        return ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            height: 18,
            child: Stack(
              children: [
                Container(color: _bedColor.withValues(alpha: 0.35)),
                if (sleepWidth > 0)
                  Positioned(
                    left: sleepStart,
                    width: sleepWidth,
                    top: 0,
                    bottom: 0,
                    child: Container(color: _sleepColor),
                  ),
                if (awakeWidth > 0 && sleepWidth > 0)
                  Positioned(
                    left: sleepStart + sleepWidth * 0.4,
                    width: awakeWidth,
                    top: 0,
                    bottom: 0,
                    child: Container(color: _awakeColor),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(color: _textMuted, fontSize: 11)),
      ],
    );
  }
}

class _StatsTab extends StatefulWidget {
  const _StatsTab({
    required this.entries,
    required this.bedTarget,
    required this.onOpenEntry,
  });

  final List<SleepEntry> entries;
  final int bedTarget;
  final ValueChanged<SleepEntry> onOpenEntry;

  @override
  State<_StatsTab> createState() => _StatsTabState();
}

class _StatsTabState extends State<_StatsTab> {
  int _periodOffset = 0;

  @override
  Widget build(BuildContext context) {
    final entries = widget.entries;
    if (entries.isEmpty) {
      return const _EmptyState(
        icon: Icons.insights_outlined,
        message:
            'Noch zu wenig Daten für Statistiken.\nErfasse ein paar Nächte.',
      );
    }

    const periodSize = 7;
    final maxOffset = (entries.length - 1) ~/ periodSize;
    final offset = _periodOffset.clamp(0, maxOffset);
    final start = offset * periodSize;
    final periodEntries = entries.skip(start).take(periodSize).toList();
    final chronological = periodEntries.reversed.toList();
    final calculations = entries.map((entry) => entry.calculation).toList();
    final periodEfficiencies = periodEntries
        .map((entry) => entry.calculation.efficiency)
        .toList();
    final averageEfficiency = _average(periodEfficiencies);
    final averageBed = _average(
      periodEntries.map((entry) => entry.calculation.timeInBed),
    );
    final averageSleep = _average(
      periodEntries.map((entry) => entry.calculation.sleepDuration),
    );
    final averageLatency = _average(
      periodEntries.map((entry) => entry.calculation.sleepLatency),
    );
    final best = entries.reduce(
      (left, right) =>
          left.calculation.efficiency >= right.calculation.efficiency
          ? left
          : right,
    );
    final worst = entries.reduce(
      (left, right) =>
          left.calculation.efficiency <= right.calculation.efficiency
          ? left
          : right,
    );
    final overallEfficiency = _average(
      calculations.map((calculation) => calculation.efficiency),
    );
    final overallBed = _average(
      calculations.map((calculation) => calculation.timeInBed),
    );
    final overallSleep = _average(
      calculations.map((calculation) => calculation.sleepDuration),
    );
    final overallLatency = _average(
      calculations.map((calculation) => calculation.sleepLatency),
    );
    final overallAwake = _average(
      calculations.map((calculation) => calculation.midNightAwake),
    );
    final good = calculations.where((calc) => calc.efficiency >= 85).length;
    final medium = calculations
        .where((calc) => calc.efficiency >= 70 && calc.efficiency < 85)
        .length;
    final low = calculations.where((calc) => calc.efficiency < 70).length;
    final range =
        calculations
            .map((calculation) => calculation.efficiency)
            .reduce((a, b) => a > b ? a : b) -
        calculations
            .map((calculation) => calculation.efficiency)
            .reduce((a, b) => a < b ? a : b);

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        _Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SectionTitle('Schlafeffizienz · 7-Nächte-Perioden'),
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
                        color: _efficiencyColor(averageEfficiency),
                        fontSize: 42,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Durchschnitt dieser Periode · '
                      '${_nightCountLabel(periodEntries.length)}',
                      style: const TextStyle(color: _textMuted),
                    ),
                    const SizedBox(height: 8),
                    _QualityBadge(efficiency: averageEfficiency),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _CompactMetric(
                      label: 'Bettzeit',
                      value: formatDuration(averageBed),
                    ),
                  ),
                  Expanded(
                    child: _CompactMetric(
                      label: 'Schlafzeit',
                      value: formatDuration(averageSleep),
                    ),
                  ),
                  Expanded(
                    child: _CompactMetric(
                      label: 'Einschlafen',
                      value: formatDuration(averageLatency),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SectionTitle('Einschätzung'),
              const SizedBox(height: 10),
              Text(
                _sleepInsight(
                  averageEfficiency,
                  averageLatency,
                  averageSleep,
                  periodEntries.length,
                ),
                style: const TextStyle(height: 1.5, color: Color(0xFFDCE3F0)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SectionTitle('Verlauf Schlafeffizienz'),
              const SizedBox(height: 4),
              _PeriodNavigator(
                entries: chronological,
                offset: offset,
                canGoOlder: offset < maxOffset,
                canGoNewer: offset > 0,
                onOlder: () => setState(() => _periodOffset++),
                onNewer: () => setState(() => _periodOffset--),
              ),
              const SizedBox(height: 10),
              if (chronological.length >= 2)
                _BarChart(
                  entries: chronological,
                  valueFor: (entry) => entry.calculation.efficiency,
                  maximum: 100,
                  colorFor: (entry) =>
                      _efficiencyColor(entry.calculation.efficiency),
                  valueLabel: (entry) => '${entry.calculation.efficiency}%',
                  onTap: widget.onOpenEntry,
                )
              else
                const Text(
                  'Mindestens 2 Nächte in dieser Periode nötig für den Verlauf.',
                  style: TextStyle(color: _textMuted, fontSize: 12),
                ),
              if (chronological.length >= 3)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    _trendLabel(chronological),
                    style: const TextStyle(color: _textMuted, fontSize: 12),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SectionTitle('Verlauf Bettzeit'),
              const SizedBox(height: 4),
              _PeriodNavigator(
                entries: chronological,
                offset: offset,
                canGoOlder: offset < maxOffset,
                canGoNewer: offset > 0,
                onOlder: () => setState(() => _periodOffset++),
                onNewer: () => setState(() => _periodOffset--),
              ),
              const SizedBox(height: 6),
              Text(
                'Ziel: ${formatBedTarget(widget.bedTarget)} · Rot = '
                'mehr als 15 Min über dem damaligen Ziel',
                style: const TextStyle(color: _textMuted, fontSize: 11),
              ),
              const SizedBox(height: 12),
              if (chronological.length >= 2)
                _BarChart(
                  entries: chronological,
                  valueFor: (entry) => entry.calculation.timeInBed,
                  maximum: chronological
                      .map((entry) => entry.calculation.timeInBed)
                      .fold<int>(widget.bedTarget, (a, b) => a > b ? a : b),
                  colorFor: (entry) =>
                      entry.bedTargetExceeded ? _danger : _bedColor,
                  valueLabel: (entry) =>
                      _shortDuration(entry.calculation.timeInBed),
                  onTap: widget.onOpenEntry,
                )
              else
                const Text(
                  'Mindestens 2 Nächte in dieser Periode nötig für den Verlauf.',
                  style: TextStyle(color: _textMuted, fontSize: 12),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionTitle(
                'Effizienz-Verteilung · ${_nightCountLabel(entries.length)}',
              ),
              const SizedBox(height: 12),
              _QualityRow(
                label: '≥ 85 %',
                count: good,
                total: entries.length,
                color: _success,
              ),
              _QualityRow(
                label: '70–84 %',
                count: medium,
                total: entries.length,
                color: _warning,
              ),
              _QualityRow(
                label: '< 70 %',
                count: low,
                total: entries.length,
                color: _danger,
              ),
              const SizedBox(height: 8),
              const Text(
                'App-interne Gruppierung, keine medizinische Bewertung.',
                style: TextStyle(color: _textMuted, fontSize: 11),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SectionTitle('Beste & schwächste Nacht'),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _HighlightCard(label: 'Beste', entry: best),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _HighlightCard(label: 'Schwächste', entry: worst),
                  ),
                ],
              ),
              if (entries.length >= 3)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    'Schwankungsbreite: $range Prozentpunkte',
                    style: const TextStyle(color: _textMuted, fontSize: 12),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SectionTitle('Gesamt-Durchschnitt · alle Nächte'),
              const SizedBox(height: 10),
              _AverageRow(
                label: 'Ø Schlafeffizienz',
                value: '$overallEfficiency%',
                color: _efficiencyColor(overallEfficiency),
              ),
              _AverageRow(
                label: 'Ø Bettzeit',
                value: formatDuration(overallBed),
              ),
              _AverageRow(
                label: 'Ø Schlafzeit',
                value: formatDuration(overallSleep),
              ),
              _AverageRow(
                label: 'Ø Einschlafzeit',
                value: formatDuration(overallLatency),
              ),
              _AverageRow(
                label: 'Ø Wachphasen',
                value: formatDuration(overallAwake),
              ),
              _AverageRow(label: 'Erfasste Nächte', value: '${entries.length}'),
            ],
          ),
        ),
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
                style: const TextStyle(color: _textMuted, fontSize: 11),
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
                          style: const TextStyle(
                            fontSize: 10,
                            color: _textMuted,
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
                      style: const TextStyle(fontSize: 9, color: _textMuted),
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

class _QualityBadge extends StatelessWidget {
  const _QualityBadge({required this.efficiency});

  final int efficiency;

  @override
  Widget build(BuildContext context) {
    final label = efficiency >= 85
        ? 'Sehr gut'
        : efficiency >= 70
        ? 'Solide'
        : 'Ausbaufähig';
    final color = _efficiencyColor(efficiency);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _QualityRow extends StatelessWidget {
  const _QualityRow({
    required this.label,
    required this.count,
    required this.total,
    required this.color,
  });

  final String label;
  final int count;
  final int total;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        children: [
          SizedBox(
            width: 74,
            child: Text(label, style: const TextStyle(color: _textMuted)),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: LinearProgressIndicator(
                value: total == 0 ? 0 : count / total,
                minHeight: 7,
                color: color,
                backgroundColor: _surfaceRaised,
              ),
            ),
          ),
          SizedBox(width: 28, child: Text('$count', textAlign: TextAlign.end)),
        ],
      ),
    );
  }
}

class _HighlightCard extends StatelessWidget {
  const _HighlightCard({required this.label, required this.entry});

  final String label;
  final SleepEntry entry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(color: _textMuted)),
          const SizedBox(height: 4),
          Text(
            '${entry.calculation.efficiency}%',
            style: TextStyle(
              color: _efficiencyColor(entry.calculation.efficiency),
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            _dateLabel(DateTime.parse(entry.date), short: true),
            style: const TextStyle(color: _textMuted, fontSize: 12),
          ),
        ],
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
          style: const TextStyle(color: _textMuted, fontSize: 11),
        ),
      ],
    );
  }
}

class _AverageRow extends StatelessWidget {
  const _AverageRow({required this.label, required this.value, this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: const TextStyle(color: _textMuted)),
          ),
          Text(
            value,
            style: TextStyle(fontWeight: FontWeight.w600, color: color),
          ),
        ],
      ),
    );
  }
}

class _MetaText extends StatelessWidget {
  const _MetaText({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: _textMuted),
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(color: _textMuted, fontSize: 12)),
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
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: _background,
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
          Text(label, style: const TextStyle(color: _textMuted, fontSize: 11)),
        ],
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color = _surface,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: borderColor ?? Colors.white.withValues(alpha: 0.08),
        ),
        boxShadow: [
          BoxShadow(
            color: _violet.withValues(alpha: 0.035),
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
    return Text(
      text,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: Color(0xFFC8D2E2),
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
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: _accent, size: 38),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: _textMuted, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}

Color _efficiencyColor(int efficiency) {
  if (efficiency >= 85) return _success;
  if (efficiency >= 70) return _warning;
  return _danger;
}

String _dateLabel(DateTime date, {bool short = false}) {
  return DateFormat(
    short ? 'd. MMM' : 'EEE, d. MMM yyyy',
    'de_DE',
  ).format(date);
}

String _nightCountLabel(int count) => count == 1 ? '1 Nacht' : '$count Nächte';

int _average(Iterable<int> values) {
  final list = values.toList();
  if (list.isEmpty) return 0;
  return (list.reduce((a, b) => a + b) / list.length).round();
}

String _shortDuration(int minutes) {
  final hours = minutes ~/ 60;
  final remaining = minutes % 60;
  if (hours == 0) return '${remaining}m';
  if (remaining == 0) return '${hours}h';
  return '${hours}h$remaining';
}

String _sleepInsight(
  int efficiency,
  int latency,
  int sleepDuration,
  int nights,
) {
  final summary = efficiency >= 85
      ? 'Die erfasste Schlafeffizienz liegt bei $efficiency %.'
      : 'Die erfasste Schlafeffizienz liegt bei $efficiency %; beobachte, '
            'wie sich dein persönlicher Schlafverlauf entwickelt.';
  final additional = latency > 30
      ? ' Die durchschnittliche Einschlafzeit beträgt ${formatDuration(latency)}.'
      : latency <= 15
      ? ' Die durchschnittliche Einschlafzeit beträgt ${formatDuration(latency)}.'
      : '';
  final duration =
      ' Durchschnittliche protokollierte Schlafdauer: '
      '${formatDuration(sleepDuration)}; der individuelle Schlafbedarf ist verschieden.';
  const context =
      ' Die 85-%-Schwelle steuert nur die vereinfachte App-Funktion und ist '
      'keine medizinische Bewertung.';
  return 'Aus ${_nightCountLabel(nights)}: $summary$additional$duration$context';
}

String _trendLabel(List<SleepEntry> chronological) {
  final split = chronological.length ~/ 2;
  final earlier = _average(
    chronological.take(split).map((entry) => entry.calculation.efficiency),
  );
  final later = _average(
    chronological.skip(split).map((entry) => entry.calculation.efficiency),
  );
  final difference = later - earlier;
  if (difference >= 4) return 'Tendenz in dieser Periode: steigend ↑';
  if (difference <= -4) return 'Tendenz in dieser Periode: fallend ↓';
  return 'Tendenz in dieser Periode: stabil →';
}
