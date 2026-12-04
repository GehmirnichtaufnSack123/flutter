import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_theme.dart';

class SleepKnowledgePage extends StatefulWidget {
  const SleepKnowledgePage({super.key});

  @override
  State<SleepKnowledgePage> createState() => _SleepKnowledgePageState();
}

class _SleepKnowledgePageState extends State<SleepKnowledgePage> {
  static const _completedKey = 'sleepKnowledgeCompletedModules';
  static const _certificateDateKey = 'sleepKnowledgeCertificateDate';
  static const _latestScoreKey = 'sleepKnowledgeLatestScore';

  Set<String> _completedModules = {};
  String? _certificateDate;
  int? _latestScore;
  _KnowledgeLesson? _activeLesson;
  bool _showFinalQuiz = false;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final completedCount = _completedModules.length;
    final allLessonsCompleted = completedCount == _lessons.length;

    if (_activeLesson != null) {
      final lesson = _activeLesson!;
      return _LessonScreen(
        key: ValueKey(lesson.id),
        lesson: lesson,
        onBack: () => setState(() => _activeLesson = null),
        onCompleted: () => _completeLesson(lesson),
      );
    }
    if (_showFinalQuiz) {
      return _FinalQuizScreen(
        onBack: () => setState(() => _showFinalQuiz = false),
        onCompleted: _saveQuizResult,
      );
    }

    return SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _KnowledgeHeading(
                  title: 'Schlafwissen',
                  subtitle:
                      'Lerne Schritt für Schritt, wie Schlaf und CBT-I '
                      'zusammenhängen.',
                ),
                const SizedBox(height: 16),
                const _KnowledgeCard(
                  icon: Icons.psychology_outlined,
                  title: 'Was ist CBT-I?',
                  body:
                      'Die kognitive Verhaltenstherapie bei Insomnie (CBT-I) '
                      'ist eine strukturierte Behandlung bei anhaltenden Ein- '
                      'und Durchschlafproblemen. Sie kann Informationen über '
                      'Schlaf, Veränderungen von Gewohnheiten und Gedanken '
                      'sowie Schlafrestriktion umfassen. Eine qualifizierte '
                      'Fachperson kann passende Schritte individuell begleiten.',
                ),
                const SizedBox(height: 12),
                const _KnowledgeCard(
                  icon: Icons.edit_note_outlined,
                  title: 'Warum ein Schlafprotokoll?',
                  body:
                      'Notiere möglichst zeitnah Bettzeit, Einschlafzeit, '
                      'Wachphasen und Aufstehzeit. Einzelne Nächte schwanken '
                      'oft; mehrere Einträge helfen, persönliche Muster statt '
                      'nur eine besonders gute oder schlechte Nacht zu sehen.',
                ),
                const SizedBox(height: 12),
                const _KnowledgeCard(
                  icon: Icons.timelapse_outlined,
                  title: 'Schlafeffizienz einordnen',
                  body:
                      'SleepAI berechnet einen Näherungswert aus geschätzter '
                      'Schlafdauer und Zeit im Bett. Die 85-%-Marke ist hier '
                      'eine technische Voraussetzung für eine mögliche '
                      'Erhöhung des Bettzeit-Ziels – keine Diagnose und keine '
                      'allgemeine Bewertung deiner Schlafgesundheit.',
                ),
                const SizedBox(height: 12),
                _SafetyNote(color: palette.warning, textColor: palette.text),
                const SizedBox(height: 24),
                Text(
                  'Dein Lernpfad',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: palette.text,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '$completedCount von ${_lessons.length} Modulen abgeschlossen',
                  style: TextStyle(color: palette.textMuted),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: LinearProgressIndicator(
                    value: completedCount / _lessons.length,
                    minHeight: 8,
                    backgroundColor: palette.violet.withValues(alpha: 0.18),
                    color: palette.accent,
                  ),
                ),
                const SizedBox(height: 14),
                ...List.generate(_lessons.length, (index) {
                  final lesson = _lessons[index];
                  final isCompleted = _completedModules.contains(lesson.id);
                  final isUnlocked =
                      index == 0 ||
                      _completedModules.contains(_lessons[index - 1].id);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _LessonTile(
                      lesson: lesson,
                      number: index + 1,
                      isCompleted: isCompleted,
                      isUnlocked: isUnlocked,
                      onTap: isUnlocked
                          ? () => setState(() => _activeLesson = lesson)
                          : null,
                    ),
                  );
                }),
                const SizedBox(height: 8),
                _QuizTile(
                  isUnlocked: allLessonsCompleted,
                  isCertified: _certificateDate != null,
                  latestScore: _latestScore,
                  certificateDate: _certificateDate,
                  onTap: allLessonsCompleted
                      ? () => setState(() => _showFinalQuiz = true)
                      : null,
                  onShowCertificate: _certificateDate == null
                      ? null
                      : _showCertificate,
                ),
                const SizedBox(height: 14),
                Text(
                  'Die Lernmodule vermitteln allgemeine Informationen und '
                  'ersetzen keine persönliche medizinische Beratung oder '
                  'Behandlung.',
                  style: TextStyle(
                    color: palette.textMuted,
                    fontSize: 12,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _loadProgress() async {
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _completedModules =
          preferences
              .getStringList(_completedKey)
              ?.where((id) => _lessons.any((lesson) => lesson.id == id))
              .toSet() ??
          {};
      _certificateDate = preferences.getString(_certificateDateKey);
      _latestScore = preferences.getInt(_latestScoreKey);
    });
  }

  Future<void> _completeLesson(_KnowledgeLesson lesson) async {
    final updatedModules = {..._completedModules, lesson.id};
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setStringList(
      _completedKey,
      _lessons
          .where((item) => updatedModules.contains(item.id))
          .map((item) => item.id)
          .toList(),
    );
    if (!saved) {
      _showSaveError();
      return;
    }
    setState(() {
      _completedModules = updatedModules;
      _activeLesson = null;
    });
  }

  Future<void> _saveQuizResult(int score) async {
    final preferences = await SharedPreferences.getInstance();
    final savedScore = await preferences.setInt(_latestScoreKey, score);
    final passed = score >= _passingScore;
    final certificateDate = passed
        ? DateTime.now().toIso8601String()
        : _certificateDate;
    final savedDate =
        !passed ||
        await preferences.setString(_certificateDateKey, certificateDate!);
    if (!savedScore || !savedDate) {
      _showSaveError();
      return;
    }
    setState(() {
      _latestScore = score;
      _showFinalQuiz = false;
      if (passed) _certificateDate = certificateDate;
    });
  }

  void _showSaveError() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Der Lernfortschritt konnte nicht gespeichert werden. '
          'Bitte versuche es erneut.',
        ),
      ),
    );
  }

  void _showCertificate() {
    final date = DateTime.tryParse(_certificateDate ?? '');
    if (date == null) {
      _showSaveError();
      return;
    }
    showDialog<void>(
      context: context,
      builder: (context) =>
          _CertificateDialog(date: date, score: _latestScore ?? _passingScore),
    );
  }
}

class _KnowledgeLesson {
  const _KnowledgeLesson({
    required this.id,
    required this.title,
    required this.source,
    required this.icon,
    required this.sceneTitle,
    required this.scene,
    required this.question,
    required this.answers,
    required this.correctAnswer,
    required this.correctFeedback,
    required this.tryAgainFeedback,
    this.sceneIcon = Icons.bedtime_outlined,
    this.owlIntro = 'Ich begleite dich durch diese kurze Lernszene.',
  });

  final String id;
  final String title;
  final String source;
  final IconData icon;
  final String sceneTitle;
  final String scene;
  final String question;
  final List<String> answers;
  final int correctAnswer;
  final String correctFeedback;
  final String tryAgainFeedback;
  final IconData sceneIcon;
  final String owlIntro;
}

const List<_KnowledgeLesson> _lessons = [
  _KnowledgeLesson(
    id: 'start',
    title: 'Willkommen bei SleepAI',
    source: 'Einführung',
    icon: Icons.waving_hand_outlined,
    sceneTitle: 'Mira startet ihre Lernreise',
    scene:
        'Mira möchte sofort alles über Schlaf lernen. Doch viele neue Regeln '
        'auf einmal fühlen sich anstrengend an.',
    question: 'Was wäre ein guter Start?',
    answers: [
      'Alle Inhalte heute Nacht durcharbeiten.',
      'In kleinen Einheiten und im eigenen Tempo lernen.',
      'Nach jeder Nacht die eigene Routine komplett ändern.',
    ],
    correctAnswer: 1,
    correctFeedback:
        'Genau. Kleine Lerneinheiten lassen sich leichter in den Alltag '
        'einbauen. Nimm dir Zeit, das Gelernte auszuprobieren.',
    tryAgainFeedback:
        'Ein ruhiger, schrittweiser Einstieg ist meist besser als Druck. '
        'SleepAI empfiehlt, die Inhalte auf mehrere kurze Einheiten zu '
        'verteilen.',
    sceneIcon: Icons.map_outlined,
    owlIntro:
        'Hallo! Ich bin Elli, deine Lern-Eule. Wir schauen uns Schlafwissen '
        'in kleinen, anschaulichen Schritten an.',
  ),
  _KnowledgeLesson(
    id: 'sleep-basics',
    title: 'Schlaf verstehen',
    source: 'Schlafwissen',
    icon: Icons.nightlight_outlined,
    sceneTitle: 'Tom wacht kurz auf',
    scene:
        'Tom wird nachts kurz wach und fragt sich, ob sein Schlaf jetzt '
        'ruiniert ist. Schlaf verläuft in Phasen und Zyklen, die oft mit '
        'ungefähr 90 Minuten beschrieben werden, aber variieren können. '
        'Kurze Wachmomente können dazugehören.',
    question: 'Welche Einordnung hilft Tom am ehesten?',
    answers: [
      'Jedes Wachwerden bedeutet, dass die Nacht misslungen ist.',
      'Ein kurzes Wachwerden kann vorkommen; eine Nacht erzählt nicht alles.',
      'Alle Menschen schlafen in exakt gleichen Zyklen und brauchen gleich viel Schlaf.',
    ],
    correctAnswer: 1,
    correctFeedback:
        'Richtig. Schlaf ist nicht jede Nacht gleich. Schlafbedarf und '
        'Chronotyp unterscheiden sich von Mensch zu Mensch.',
    tryAgainFeedback:
        'Kurze Wachmomente können normal sein. Schlafbedarf, Chronotyp und '
        'Schlafverlauf sind individuell verschieden.',
    sceneIcon: Icons.brightness_3_outlined,
  ),
  _KnowledgeLesson(
    id: 'insomnia-cycle',
    title: 'Der Kreislauf der Insomnie',
    source: 'Kreislauf der Insomnie',
    icon: Icons.sync_outlined,
    sceneTitle: 'Wenn sich Sorgen aufschaukeln',
    scene:
        'Nach einer schlechten Nacht macht sich Alex Sorgen. Die Anspannung '
        'führt zu mehr Grübeln und verändert den Umgang mit Schlaf – und '
        'die nächste Nacht wird wieder zur Prüfung.',
    question: 'Was kann diesen Kreislauf mit aufrechterhalten?',
    answers: [
      'Nur die Zahl der Stunden im Bett entscheidet über Schlaf.',
      'Ein einzelner Gedanke verursacht immer eine schlaflose Nacht.',
      'Gedanken, Anspannung, Tagesfolgen und Gewohnheiten beeinflussen sich.',
    ],
    correctAnswer: 2,
    correctFeedback:
        'Genau. Mehrere Faktoren können sich gegenseitig verstärken. '
        'CBT-I betrachtet diese Zusammenhänge, statt nur eine einzelne Nacht.',
    tryAgainFeedback:
        'Der Kreislauf entsteht nicht durch einen einzigen Auslöser. '
        'Gedanken, Gefühle, körperliche Anspannung und Gewohnheiten können '
        'zusammenspielen.',
    sceneIcon: Icons.loop_outlined,
  ),
  _KnowledgeLesson(
    id: 'thoughts',
    title: 'Gedanken freundlich prüfen',
    source: 'Gedanken',
    icon: Icons.chat_bubble_outline,
    sceneTitle: 'Noras Gedankenkarussell',
    scene:
        'Nora denkt: „Wenn ich heute nicht perfekt schlafe, wird morgen '
        'alles schiefgehen.“ Der Gedanke fühlt sich sicher an, obwohl '
        'niemand die nächste Nacht genau vorhersagen kann.',
    question: 'Welche Antwort auf den Gedanken ist ausgewogener?',
    answers: [
      '„Ich muss mich sofort beruhigen, sonst kann ich nicht schlafen.“',
      '„Das ist eine Sorge, keine sichere Vorhersage. Ich muss Schlaf nicht erzwingen.“',
      '„Ich sollte die Uhr ständig prüfen, um die Nacht zu kontrollieren.“',
    ],
    correctAnswer: 1,
    correctFeedback:
        'Gut erkannt. Einen belastenden Gedanken als Sorge zu bemerken '
        'kann etwas Abstand schaffen – ohne Schlaf erzwingen zu müssen.',
    tryAgainFeedback:
        'Kontrollieren oder sich zum Einschlafen drängen kann zusätzlichen '
        'Druck machen. Versuche, den Gedanken als Sorge statt als Tatsache '
        'zu erkennen.',
    sceneIcon: Icons.cloud_outlined,
  ),
  _KnowledgeLesson(
    id: 'everyday-decisions',
    title: 'Alltagsentscheidungen',
    source: 'Alltagsentscheidungen',
    icon: Icons.alt_route_outlined,
    sceneTitle: 'Sam plant nach einer unruhigen Nacht',
    scene:
        'Sam möchte nach einer schlechten Nacht den ganzen Tages- und '
        'Schlafrhythmus umwerfen. Die Lernreise erinnert daran, Muster über '
        'mehrere Nächte anzusehen.',
    question: 'Was ist eine hilfreiche Orientierung?',
    answers: [
      'Nach jeder unruhigen Nacht die Bettzeit stark verschieben.',
      'Einzelne Nächte nicht überbewerten und Veränderungen überlegt angehen.',
      'Schlaf ausschließlich daran messen, wie er sich in einer Nacht angefühlt hat.',
    ],
    correctAnswer: 1,
    correctFeedback:
        'Richtig. Einzelne Nächte schwanken. Mehrere Beobachtungen geben '
        'eine bessere Grundlage für Gespräche und Entscheidungen.',
    tryAgainFeedback:
        'Eine einzelne Nacht ist kein verlässliches Gesamtbild. Notiere '
        'Beobachtungen und vermeide abrupte Änderungen ohne fachliche '
        'Begleitung.',
    sceneIcon: Icons.wb_twilight_outlined,
  ),
  _KnowledgeLesson(
    id: 'journal',
    title: 'Das Schlafprotokoll nutzen',
    source: 'Schlafprotokoll',
    icon: Icons.edit_note_outlined,
    sceneTitle: 'Lea schaut auf eine Woche',
    scene:
        'Lea trägt Bettzeit, geschätzte Einschlafzeit, Wachphasen und '
        'Aufstehzeit ein. Sie möchte verstehen, was ihr Protokoll aussagt.',
    question: 'Wofür ist das Protokoll besonders hilfreich?',
    answers: [
      'Es misst jede Schlafphase exakt wie ein medizinisches Gerät.',
      'Es zeigt geschätzte Muster über mehrere Nächte, keine Diagnose.',
      'Es beweist, dass eine bestimmte Gewohnheit die Ursache ist.',
    ],
    correctAnswer: 1,
    correctFeedback:
        'Genau. Ein Protokoll hält eigene Schätzungen fest und unterstützt '
        'den Blick auf Muster. Es ersetzt keine Schlafmessung oder Diagnose.',
    tryAgainFeedback:
        'Das Protokoll beruht auf deinen Einträgen und Schätzungen. Es hilft '
        'beim Beobachten, stellt aber keine Diagnose und misst Schlafphasen '
        'nicht exakt.',
    sceneIcon: Icons.menu_book_outlined,
  ),
  _KnowledgeLesson(
    id: 'sleep-behavior',
    title: 'Wach im Bett: Was nun?',
    source: 'Schlafverhalten',
    icon: Icons.bedtime_off_outlined,
    sceneTitle: 'Stefan liegt nachts wach',
    scene:
        'Stefan wälzt sich wach im Bett und merkt, dass er immer angespannter '
        'wird. Elli erinnert ihn daran, Bett und Wachsein nicht unnötig zu '
        'verknüpfen.',
    question: 'Was kann Stefan als ruhige Orientierung versuchen?',
    answers: [
      'Im Bett bleiben und sich zum Einschlafen zwingen.',
      'Aufstehen, etwas Ruhiges tun und bei Schläfrigkeit zurück ins Bett gehen.',
      'Auf die Uhr schauen und die verbleibende Schlafzeit ausrechnen.',
    ],
    correctAnswer: 1,
    correctFeedback:
        'Gut gewählt. Eine ruhige Tätigkeit außerhalb des Betts und die '
        'Rückkehr bei Schläfrigkeit können helfen, das Bett wieder mit '
        'Schlafen statt Wachliegen zu verbinden.',
    tryAgainFeedback:
        'Mehr Druck und Uhrkontrolle können das Wachliegen belastender '
        'machen. Eine ruhige Tätigkeit außerhalb des Betts ist eine '
        'allgemeine CBT-I-Orientierung.',
    sceneIcon: Icons.bedtime_off_outlined,
    owlIntro:
        'Schau dir Stefans Situation an. Was könnte ihm helfen, statt im Bett '
        'weiter gegen das Wachsein anzukämpfen?',
  ),
  _KnowledgeLesson(
    id: 'sleep-environment',
    title: 'Schlafumgebung & Gewohnheiten',
    source: 'Schlafverhalten',
    icon: Icons.tune_outlined,
    sceneTitle: 'Laras Blick auf ihre Schlafumgebung',
    scene:
        'Lara schaut auf Geräusche, Temperatur, Bewegung und ihre '
        'Gewohnheiten rund um den Abend. Sie fragt sich auch, ob Alkohol '
        'den Schlaf verbessert und was sie bei Fragen zu Schlafmitteln tun soll.',
    question: 'Welche Einordnung ist am hilfreichsten?',
    answers: [
      'Alkohol sorgt zuverlässig für erholsamen Schlaf in der ganzen Nacht.',
      'Umgebung und Gewohnheiten können eine Rolle spielen; bei Fragen zu '
          'Schlafmitteln eine Fachperson fragen.',
      'Das Schlafzimmer muss für alle Menschen exakt dieselbe Temperatur haben.',
    ],
    correctAnswer: 1,
    correctFeedback:
        'Richtig. Faktoren wie Lärm und Temperatur können individuell '
        'relevant sein; etwa 17 °C können ein Orientierungswert sein, keine '
        'Vorgabe. Alkohol kann die Schlafqualität besonders in der '
        'zweiten Nachthälfte beeinträchtigen; bei Schlafmitteln helfen '
        'Ärztin, Arzt oder Apotheke weiter.',
    tryAgainFeedback:
        'Es gibt keine einzelne Umgebung, die für alle gleich passt. '
        'Alkohol kann den Schlaf beeinträchtigen; Fragen zu Schlafmitteln '
        'besprich bitte mit einer Ärztin, einem Arzt oder der Apotheke.',
    sceneIcon: Icons.weekend_outlined,
  ),
  _KnowledgeLesson(
    id: 'relaxation',
    title: 'Entspannung ausprobieren',
    source: 'Entspannung',
    icon: Icons.spa_outlined,
    sceneTitle: 'Eine kleine Pause für den Körper',
    scene:
        'Mika möchte progressive Muskelentspannung ausprobieren. Dabei '
        'werden Muskelgruppen nacheinander bewusst angespannt und wieder '
        'gelöst – ohne dass daraus eine Leistung werden muss.',
    question: 'Wie kann Mika behutsam üben?',
    answers: [
      'Alle Muskeln so kräftig wie möglich anspannen.',
      'Weiterüben, auch wenn eine Bewegung Schmerzen verursacht.',
      'Eine Muskelgruppe sanft anspannen, wieder lösen und den eigenen Grenzen folgen.',
    ],
    correctAnswer: 2,
    correctFeedback:
        'Genau. Sanftes Üben und das Wahrnehmen des Unterschieds zwischen '
        'Anspannung und Lösung stehen im Vordergrund. Bei Beschwerden '
        'pausieren.',
    tryAgainFeedback:
        'Entspannung ist kein Krafttraining. Übe sanft und überspringe '
        'Bewegungen, die unangenehm sind oder Schmerzen verursachen.',
    sceneIcon: Icons.spa_outlined,
  ),
  _KnowledgeLesson(
    id: 'sleep-window',
    title: 'Schlafzeiten und Schlafdruck',
    source: 'Schlafzeiten',
    icon: Icons.timelapse_outlined,
    sceneTitle: 'Ein Schlafzeitfenster wird angepasst',
    scene:
        'Nach sieben dokumentierten Nächten schaut Jo auf den '
        'Durchschnitt. Im SleepAI-Tracker wird das Bettzeit-Ziel nur '
        'schrittweise und nach erfüllter Bedingung erhöht.',
    question: 'Wann erlaubt SleepAI die nächste Erhöhung des Bettzeit-Ziels?',
    answers: [
      'Nach einer einzelnen guten Nacht – sofort um eine Stunde.',
      'Nach mindestens sieben Nächten mit durchschnittlich über 85 % – um 15 Minuten.',
      'Unabhängig von den Einträgen jeden Tag ein wenig.',
    ],
    correctAnswer: 1,
    correctFeedback:
        'Richtig. In SleepAI sind mindestens sieben Nächte mit einem '
        'Durchschnitt über 85 % nötig. Eine mögliche Erhöhung beträgt '
        '15 Minuten; sie ist keine allgemeine medizinische Empfehlung.',
    tryAgainFeedback:
        'SleepAI verlangt mindestens sieben Nächte und einen Durchschnitt '
        'über 85 %. Dann kann das Ziel um genau 15 Minuten steigen.',
    sceneIcon: Icons.hourglass_bottom_outlined,
  ),
  _KnowledgeLesson(
    id: 'practice',
    title: 'Alles zusammenbringen',
    source: 'Praktische Übung',
    icon: Icons.checklist_outlined,
    sceneTitle: 'Emil blickt auf seinen Lernweg',
    scene:
        'Emil hat in den Modulen Schlaf beobachtet, Gedanken eingeordnet '
        'und Strategien kennengelernt. Er möchte daraus einen hilfreichen '
        'nächsten Schritt machen.',
    question: 'Was passt am besten zu einem achtsamen Umgang mit Schlaf?',
    answers: [
      'Beobachten, kleine Schritte wählen und bei Bedarf Fachpersonen einbeziehen.',
      'Eine schlechte Nacht als Beweis nehmen, dass nichts helfen kann.',
      'Schlafwerte als Diagnose verwenden und selbst behandeln.',
    ],
    correctAnswer: 0,
    correctFeedback:
        'Sehr gut. Schlaf verändert sich. Beobachtungen, kleine Schritte '
        'und fachliche Begleitung können helfen, den eigenen Weg zu finden.',
    tryAgainFeedback:
        'Eine Nacht und ein einzelner Kennwert sind keine Diagnose. '
        'Beobachte über Zeit und hole dir bei Sorgen fachliche Unterstützung.',
    sceneIcon: Icons.lightbulb_outline,
  ),
];

const int _passingScore = 6;

const List<_QuizQuestion> _finalQuestions = [
  _QuizQuestion('Was beschreibt ein Schlafprotokoll in SleepAI?', [
    'Eine exakte medizinische Messung aller Schlafphasen.',
    'Eigene Schätzungen und mögliche Muster über mehrere Nächte.',
    'Eine Diagnose der Ursache von Schlafproblemen.',
  ], 1),
  _QuizQuestion(
    'Was kann bei längerem Wachliegen im Bett eine Orientierung sein?',
    [
      'Sich zum Einschlafen zwingen.',
      'Immer wieder die Uhr kontrollieren.',
      'Etwas Ruhiges außerhalb des Betts tun und bei Schläfrigkeit zurückkehren.',
    ],
    2,
  ),
  _QuizQuestion(
    'Wie können sich Faktoren im Kreislauf der Insomnie verhalten?',
    [
      'Nur die Bettzeit spielt eine Rolle.',
      'Ein einzelner Gedanke bestimmt immer die ganze Nacht.',
      'Gedanken, Anspannung, Tagesfolgen und Gewohnheiten können sich beeinflussen.',
    ],
    2,
  ),
  _QuizQuestion(
    'Was sagt ein einzelner schlechter Schlaf über die nächsten Nächte aus?',
    [
      'Er beweist, dass die Schlafroutine nicht funktioniert.',
      'Er bedeutet, dass jede Nacht gleich verlaufen wird.',
      'Er ist kein vollständiges Bild; Schlaf kann von Nacht zu Nacht schwanken.',
    ],
    2,
  ),
  _QuizQuestion('Welche Aussage zu Schlafbedarf und Chronotyp passt?', [
    'Sie sind bei allen Menschen identisch.',
    'Sie können von Mensch zu Mensch unterschiedlich sein.',
    'Sie lassen sich aus einer einzelnen Nacht sicher ableiten.',
  ], 1),
  _QuizQuestion('Wie ist die 85-%-Marke in SleepAI einzuordnen?', [
    'Als technische Bedingung für eine mögliche Erhöhung, nicht als Diagnose.',
    'Als allgemeine Grenze für gesunden Schlaf.',
    'Als Beweis, dass eine Behandlung erfolgreich ist.',
  ], 0),
  _QuizQuestion('Wie sollte progressive Muskelentspannung geübt werden?', [
    'Mit maximaler Kraft und ohne Unterbrechung.',
    'Auch bei Schmerzen unbedingt fortsetzen.',
    'Sanft und innerhalb der eigenen Grenzen; bei Beschwerden pausieren.',
  ], 2),
  _QuizQuestion(
    'Was ist ein sinnvoller nächster Schritt bei gesundheitlichen Fragen?',
    [
      'Eine App-Kennzahl als Diagnose verwenden.',
      'Schlafmittel eigenständig verändern.',
      'Eine qualifizierte medizinische Fachperson ansprechen.',
    ],
    2,
  ),
];

class _QuizQuestion {
  const _QuizQuestion(this.prompt, this.answers, this.correctAnswer);

  final String prompt;
  final List<String> answers;
  final int correctAnswer;
}

class _LessonScreen extends StatefulWidget {
  const _LessonScreen({
    required this.lesson,
    required this.onBack,
    required this.onCompleted,
    super.key,
  });

  final _KnowledgeLesson lesson;
  final VoidCallback onBack;
  final VoidCallback onCompleted;

  @override
  State<_LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<_LessonScreen> {
  int? _selectedAnswer;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final lesson = widget.lesson;
    final hasAnswered = _selectedAnswer != null;
    final isCorrect = _selectedAnswer == lesson.correctAnswer;

    return SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: widget.onBack,
                      tooltip: 'Zurück zu Schlafwissen',
                      icon: const Icon(Icons.arrow_back),
                    ),
                    Expanded(
                      child: Text(
                        lesson.title,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: palette.text,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                Text(
                  'Lernmodul · ${lesson.source}',
                  style: TextStyle(
                    color: palette.accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 14),
                _SceneIllustration(
                  icon: lesson.sceneIcon,
                  title: lesson.sceneTitle,
                  isAwakeInBed: lesson.id == 'sleep-behavior',
                  isResolved: hasAnswered && isCorrect,
                ),
                const SizedBox(height: 16),
                _OwlSpeech(text: lesson.owlIntro),
                const SizedBox(height: 18),
                Text(
                  lesson.scene,
                  style: TextStyle(
                    color: palette.text,
                    fontSize: 16,
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  lesson.question,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: palette.text,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                ...List.generate(lesson.answers.length, (index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 9),
                    child: _AnswerOption(
                      label: lesson.answers[index],
                      isSelected: _selectedAnswer == index,
                      isCorrect: index == lesson.correctAnswer,
                      revealAnswer: hasAnswered,
                      onTap: hasAnswered
                          ? null
                          : () => setState(() => _selectedAnswer = index),
                    ),
                  );
                }),
                if (hasAnswered) ...[
                  const SizedBox(height: 5),
                  _OwlSpeech(
                    text: isCorrect
                        ? lesson.correctFeedback
                        : lesson.tryAgainFeedback,
                    isHappy: isCorrect,
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: widget.onCompleted,
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text('Lernmodul abschließen'),
                  ),
                ] else
                  Text(
                    'Wähle eine Antwort, damit Elli dir eine Rückmeldung '
                    'geben kann.',
                    style: TextStyle(color: palette.textMuted, height: 1.5),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FinalQuizScreen extends StatefulWidget {
  const _FinalQuizScreen({required this.onBack, required this.onCompleted});

  final VoidCallback onBack;
  final ValueChanged<int> onCompleted;

  @override
  State<_FinalQuizScreen> createState() => _FinalQuizScreenState();
}

class _FinalQuizScreenState extends State<_FinalQuizScreen> {
  int _questionIndex = 0;
  int? _selectedAnswer;
  int _score = 0;
  bool _showResult = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    if (_showResult) return _buildResult(context);

    final question = _finalQuestions[_questionIndex];
    final hasAnswered = _selectedAnswer != null;
    final isCorrect = _selectedAnswer == question.correctAnswer;

    return SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 22, 18, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: widget.onBack,
                      tooltip: 'Zurück zu Schlafwissen',
                      icon: const Icon(Icons.arrow_back),
                    ),
                    Text(
                      'Abschlusstest',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: palette.text,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                Text(
                  'Frage ${_questionIndex + 1} von ${_finalQuestions.length}',
                  style: TextStyle(
                    color: palette.accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 9),
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: LinearProgressIndicator(
                    value:
                        (_questionIndex + (hasAnswered ? 1 : 0)) /
                        _finalQuestions.length,
                    minHeight: 7,
                    backgroundColor: palette.violet.withValues(alpha: 0.18),
                    color: palette.accent,
                  ),
                ),
                const SizedBox(height: 20),
                _OwlSpeech(
                  text: hasAnswered
                      ? (isCorrect
                            ? 'Das stimmt! Weiter geht’s.'
                            : 'Danke fürs Mitmachen. Hier ist die passende '
                                  'Einordnung: ${question.answers[question.correctAnswer]}')
                      : 'Du hast den Lernpfad geschafft. Beantworte '
                            'mindestens $_passingScore von '
                            '${_finalQuestions.length} Fragen richtig, um '
                            'dein Lernzertifikat zu erhalten.',
                  isHappy: hasAnswered && isCorrect,
                ),
                const SizedBox(height: 22),
                Text(
                  question.prompt,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: palette.text,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 14),
                ...List.generate(question.answers.length, (index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _AnswerOption(
                      label: question.answers[index],
                      isSelected: _selectedAnswer == index,
                      isCorrect: index == question.correctAnswer,
                      revealAnswer: hasAnswered,
                      onTap: hasAnswered
                          ? null
                          : () => setState(() {
                              _selectedAnswer = index;
                              if (index == question.correctAnswer) _score++;
                            }),
                    ),
                  );
                }),
                if (hasAnswered) ...[
                  const SizedBox(height: 10),
                  FilledButton(
                    onPressed: _advance,
                    child: Text(
                      _questionIndex == _finalQuestions.length - 1
                          ? 'Auswertung ansehen'
                          : 'Nächste Frage',
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResult(BuildContext context) {
    final palette = context.sleepPalette;
    final passed = _score >= _passingScore;
    return SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: widget.onBack,
                      tooltip: 'Zurück zu Schlafwissen',
                      icon: const Icon(Icons.arrow_back),
                    ),
                    Text(
                      'Dein Ergebnis',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: palette.text,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                _OwlSpeech(
                  text: passed
                      ? 'Wunderbar! Du hast die wichtigsten Inhalte '
                            'verstanden. Dein Lernzertifikat ist bereit.'
                      : 'Du hast $_score von ${_finalQuestions.length} '
                            'Fragen richtig. Schau dir die Module noch einmal '
                            'an und versuche es danach erneut.',
                  isHappy: passed,
                ),
                const SizedBox(height: 24),
                Icon(
                  passed ? Icons.workspace_premium : Icons.menu_book_outlined,
                  size: 72,
                  color: passed ? palette.accent : palette.textMuted,
                ),
                const SizedBox(height: 12),
                Text(
                  passed ? 'Geschafft!' : 'Fast geschafft',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: palette.text,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '$_score von ${_finalQuestions.length} richtig '
                  '· benötigt werden mindestens $_passingScore',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: palette.textMuted, height: 1.5),
                ),
                if (passed) ...[
                  const SizedBox(height: 18),
                  _CertificateCard(
                    date: DateTime.now(),
                    score: _score,
                    compact: true,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Persönlicher Lernnachweis – kein Therapie- oder '
                    'Qualifikationsnachweis.',
                    style: TextStyle(
                      color: palette.textMuted,
                      fontSize: 12,
                      height: 1.45,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () => widget.onCompleted(_score),
                  child: const Text('Zurück zu Schlafwissen'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _advance() {
    if (_questionIndex == _finalQuestions.length - 1) {
      setState(() => _showResult = true);
    } else {
      setState(() {
        _questionIndex++;
        _selectedAnswer = null;
      });
    }
  }
}

class _KnowledgeHeading extends StatelessWidget {
  const _KnowledgeHeading({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.menu_book_outlined, color: palette.accent, size: 27),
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

class _KnowledgeCard extends StatelessWidget {
  const _KnowledgeCard({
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
      padding: const EdgeInsets.all(17),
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
          const SizedBox(height: 9),
          Text(body, style: TextStyle(color: palette.textMuted, height: 1.5)),
        ],
      ),
    );
  }
}

class _SafetyNote extends StatelessWidget {
  const _SafetyNote({required this.color, required this.textColor});

  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        'Wichtig: Schlafrestriktion kann die Müdigkeit tagsüber zunächst '
        'verstärken. Ändere dein Schlafzeitfenster nicht allein, wenn du '
        'starke Tagesschläfrigkeit oder relevante gesundheitliche '
        'Besonderheiten hast. Lass dich im Zweifel medizinisch beraten.',
        style: TextStyle(color: textColor, height: 1.5),
      ),
    );
  }
}

class _LessonTile extends StatelessWidget {
  const _LessonTile({
    required this.lesson,
    required this.number,
    required this.isCompleted,
    required this.isUnlocked,
    required this.onTap,
  });

  final _KnowledgeLesson lesson;
  final int number;
  final bool isCompleted;
  final bool isUnlocked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    return Material(
      color: palette.surface.withValues(alpha: 0.96),
      borderRadius: BorderRadius.circular(18),
      child: ListTile(
        enabled: isUnlocked,
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        leading: CircleAvatar(
          backgroundColor: isCompleted
              ? palette.success.withValues(alpha: 0.16)
              : palette.surfaceRaised,
          foregroundColor: isCompleted ? palette.success : palette.accent,
          child: Icon(
            isCompleted
                ? Icons.check_rounded
                : isUnlocked
                ? lesson.icon
                : Icons.lock_outline,
          ),
        ),
        title: Text(
          '$number. ${lesson.title}',
          style: TextStyle(
            color: isUnlocked ? palette.text : palette.textMuted,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(
          isCompleted
              ? '${lesson.source} · abgeschlossen'
              : isUnlocked
              ? lesson.source
              : 'Schließe zuerst das vorherige Modul ab',
          style: TextStyle(color: palette.textMuted),
        ),
        trailing: Icon(
          isUnlocked ? Icons.chevron_right : Icons.lock_outline,
          color: palette.textMuted,
        ),
        isThreeLine: true,
      ),
    );
  }
}

class _QuizTile extends StatelessWidget {
  const _QuizTile({
    required this.isUnlocked,
    required this.isCertified,
    required this.latestScore,
    required this.certificateDate,
    required this.onTap,
    required this.onShowCertificate,
  });

  final bool isUnlocked;
  final bool isCertified;
  final int? latestScore;
  final String? certificateDate;
  final VoidCallback? onTap;
  final VoidCallback? onShowCertificate;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final date = DateTime.tryParse(certificateDate ?? '');
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surfaceRaised.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.violet.withValues(alpha: 0.24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                isCertified ? Icons.workspace_premium : Icons.quiz_outlined,
                color: palette.accent,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Abschlusstest & Lernzertifikat',
                  style: TextStyle(
                    color: palette.text,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (!isUnlocked)
                Icon(Icons.lock_outline, color: palette.textMuted, size: 19),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            isCertified && date != null
                ? 'Bestanden am ${_shortDate(date)}'
                : isUnlocked
                ? 'Beantworte 8 Fragen; ab 6 richtigen Antworten erhältst du '
                      'deinen persönlichen Lernnachweis.'
                : 'Wird nach Abschluss aller Lernmodule freigeschaltet.',
            style: TextStyle(color: palette.textMuted, height: 1.45),
          ),
          if (latestScore != null && !isCertified) ...[
            const SizedBox(height: 5),
            Text(
              'Letzter Versuch: $latestScore von ${_finalQuestions.length} richtig',
              style: TextStyle(color: palette.textMuted, fontSize: 13),
            ),
          ],
          const SizedBox(height: 12),
          if (isCertified)
            OutlinedButton.icon(
              onPressed: onShowCertificate,
              icon: const Icon(Icons.workspace_premium_outlined),
              label: const Text('Zertifikat ansehen'),
            )
          else
            FilledButton.tonal(
              onPressed: onTap,
              child: const Text('Abschlusstest starten'),
            ),
        ],
      ),
    );
  }
}

class _SceneIllustration extends StatelessWidget {
  const _SceneIllustration({
    required this.icon,
    required this.title,
    required this.isAwakeInBed,
    required this.isResolved,
  });

  final IconData icon;
  final String title;
  final bool isAwakeInBed;
  final bool isResolved;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    return Container(
      height: 184,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          colors: [
            palette.surfaceRaised,
            palette.violet.withValues(alpha: 0.22),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 17,
            right: 22,
            child: Icon(
              Icons.auto_awesome,
              color: palette.accent.withValues(alpha: 0.5),
              size: 22,
            ),
          ),
          Positioned(
            top: 40,
            left: 30,
            child: Icon(
              Icons.star_outline,
              color: palette.accent.withValues(alpha: 0.4),
              size: 18,
            ),
          ),
          if (isAwakeInBed) ...[
            Positioned(
              bottom: 25,
              left: 44,
              right: 44,
              child: Container(
                height: 45,
                decoration: BoxDecoration(
                  color: palette.accent.withValues(alpha: 0.2),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(18),
                    bottom: Radius.circular(8),
                  ),
                  border: Border.all(
                    color: palette.accent.withValues(alpha: 0.4),
                  ),
                ),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Icon(
                    Icons.bed_outlined,
                    color: palette.accent,
                    size: 38,
                  ),
                ),
              ),
            ),
            AnimatedAlign(
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeInOut,
              alignment: isResolved
                  ? const Alignment(0.56, -0.18)
                  : const Alignment(-0.02, 0.12),
              child: Icon(
                isResolved ? Icons.chair_alt_outlined : Icons.person_outline,
                color: palette.accent,
                size: 58,
              ),
            ),
          ] else
            Center(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.7, end: 1),
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOutBack,
                builder: (context, scale, child) =>
                    Transform.scale(scale: scale, child: child),
                child: Icon(icon, color: palette.accent, size: 64),
              ),
            ),
          Positioned(
            bottom: 10,
            left: 16,
            right: 16,
            child: Text(
              title,
              style: TextStyle(
                color: palette.text,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

class _OwlSpeech extends StatelessWidget {
  const _OwlSpeech({required this.text, this.isHappy = false});

  final String text;
  final bool isHappy;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: palette.surface.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: (isHappy ? palette.success : palette.violet).withValues(
            alpha: 0.3,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _OwlAvatar(),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isHappy ? 'Elli freut sich' : 'Elli, deine Lern-Eule',
                  style: TextStyle(
                    color: palette.accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(text, style: TextStyle(color: palette.text, height: 1.45)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OwlAvatar extends StatelessWidget {
  const _OwlAvatar();

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    return Semantics(
      label: 'Elli, eine sprechende Eule',
      child: SizedBox(
        width: 52,
        height: 52,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CircleAvatar(
              backgroundColor: palette.surfaceRaised,
              radius: 25,
              child: const SizedBox.shrink(),
            ),
            Positioned(top: 13, left: 8, child: _OwlEye(pupil: palette.text)),
            Positioned(top: 13, right: 8, child: _OwlEye(pupil: palette.text)),
            Positioned(
              top: 30,
              child: Transform.rotate(
                angle: 3.14159,
                child: Icon(
                  Icons.change_history,
                  color: palette.warning,
                  size: 17,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OwlEye extends StatelessWidget {
  const _OwlEye({required this.pupil});

  final Color pupil;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 17,
      height: 17,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Container(
        width: 7,
        height: 7,
        decoration: BoxDecoration(color: pupil, shape: BoxShape.circle),
      ),
    );
  }
}

class _AnswerOption extends StatelessWidget {
  const _AnswerOption({
    required this.label,
    required this.isSelected,
    required this.isCorrect,
    required this.revealAnswer,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final bool isCorrect;
  final bool revealAnswer;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final showCorrect = revealAnswer && isCorrect;
    final showIncorrect = revealAnswer && isSelected && !isCorrect;
    final color = showCorrect
        ? palette.success
        : showIncorrect
        ? palette.danger
        : palette.violet;

    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: palette.surface.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(15),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(15),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: (showCorrect || showIncorrect || isSelected)
                    ? color
                    : palette.violet.withValues(alpha: 0.2),
                width: isSelected || showCorrect ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  showCorrect
                      ? Icons.check_circle_outline
                      : showIncorrect
                      ? Icons.cancel_outlined
                      : isSelected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: isSelected || showCorrect ? color : palette.textMuted,
                  size: 21,
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(color: palette.text, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CertificateDialog extends StatelessWidget {
  const _CertificateDialog({required this.date, required this.score});

  final DateTime date;
  final int score;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      content: _CertificateCard(date: date, score: score),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Schließen'),
        ),
      ],
    );
  }
}

class _CertificateCard extends StatelessWidget {
  const _CertificateCard({
    required this.date,
    required this.score,
    this.compact = false,
  });

  final DateTime date;
  final int score;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    return Container(
      padding: EdgeInsets.all(compact ? 16 : 22),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.accent.withValues(alpha: 0.45)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.workspace_premium,
            color: palette.accent,
            size: compact ? 42 : 54,
          ),
          const SizedBox(height: 8),
          Text(
            'SleepAI · Lernzertifikat',
            style: TextStyle(
              color: palette.accent,
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            'Schlafwissen & CBT-I Grundlagen',
            style: TextStyle(
              color: palette.text,
              fontSize: compact ? 16 : 18,
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Lernpfad abgeschlossen am ${_shortDate(date)}\n'
            '$score von ${_finalQuestions.length} Fragen richtig',
            style: TextStyle(color: palette.textMuted, height: 1.5),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

String _shortDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}.'
    '${date.month.toString().padLeft(2, '0')}.${date.year}';
