import '../../sleep_entry.dart';
import '../course/check_in_record.dart';
import '../course/sleep_focus.dart';
import '../knowledge_model.dart';
import 'check_in_model.dart';
import 'diary_metrics.dart';
import 'tips.dart';

// ---------------------------------------------------------------------------
// Fragen
// ---------------------------------------------------------------------------

/// Schritt 1: Befinden. „Oft niedergeschlagen“ führt zur Nachfrage nach
/// Hoffnungslosigkeit und zum Hinweis auf ärztliche Hilfe.
const moodQuestion = CheckInQuestion(
  id: moodQuestionId,
  prompt: 'Wie geht es dir gerade?',
  options: [
    CheckInOption(
      id: 'good',
      label: 'Eher gut',
      reply: OwlLine('Das freut mich. Dann schauen wir, was dazu beiträgt.', mood: OwlMood.pleased),
    ),
    CheckInOption(
      id: 'mixed',
      label: 'Durchwachsen',
      reply: OwlLine('Das kennen viele, gerade am Anfang. Lass uns in Ruhe draufschauen.', mood: OwlMood.comforting),
    ),
    CheckInOption(
      id: 'hard',
      label: 'Anstrengend',
      reply: OwlLine(
        'Danke, dass du es so offen sagst. Anstrengende Phasen gehören zur Veränderung dazu. Wir schauen gemeinsam, was dir jetzt hilft.',
        mood: OwlMood.comforting,
      ),
    ),
    CheckInOption(
      id: lowMoodOptionId,
      label: 'Ich fühle mich oft niedergeschlagen',
      reply: OwlLine(
        'Danke, dass du mir das sagst. Darauf möchte ich gleich noch eingehen, denn das verdient Aufmerksamkeit.',
        mood: OwlMood.comforting,
      ),
    ),
  ],
);

/// Nachfrage, nur nach „oft niedergeschlagen“.
const hopelessQuestion = CheckInQuestion(
  id: hopelessQuestionId,
  prompt: 'Fühlst du dich manchmal hoffnungslos, oder denkst du daran, dir etwas anzutun?',
  options: [
    CheckInOption(id: 'no', label: 'Nein'),
    CheckInOption(id: yesOptionId, label: 'Ja'),
  ],
);

const _diaryQuestion = CheckInQuestion(
  id: 'diary',
  prompt: 'Wie klappt das Eintragen?',
  options: [
    CheckInOption(id: 'easy', label: 'Klappt gut'),
    CheckInOption(id: 'forget', label: 'Ich vergesse es manchmal'),
    CheckInOption(id: 'effort', label: 'Es ist mühsam'),
  ],
);

const _clockQuestion = CheckInQuestion(
  id: 'clock',
  prompt: 'Hast du nachts auf die Uhr geschaut?',
  askWhen: AskAfterStep('m2-diary'),
  options: [
    CheckInOption(id: 'rarely', label: 'Kaum'),
    CheckInOption(id: 'sometimes', label: 'Manchmal'),
    CheckInOption(id: 'often', label: 'Oft'),
  ],
);

const _gotUpQuestion = CheckInQuestion(
  id: 'got-up',
  prompt: 'Bist du aufgestanden, wenn du nachts lange wach lagst?',
  askWhen: AskAfterStep('m6-bed-and-sleep'),
  options: [
    CheckInOption(id: 'mostly', label: 'Meistens'),
    CheckInOption(id: 'sometimes', label: 'Manchmal'),
    CheckInOption(id: 'rarely', label: 'Selten'),
    CheckInOption(id: 'not-needed', label: 'War nicht nötig'),
  ],
);

const _wakeTimeQuestion = CheckInQuestion(
  id: 'wake-time',
  prompt: 'Hast du deine Aufstehzeit meistens eingehalten?',
  askWhen: AskWithFixedWakeTime(),
  options: [
    CheckInOption(id: 'yes', label: 'Ja'),
    CheckInOption(id: 'mostly', label: 'Meistens'),
    CheckInOption(id: 'no', label: 'Eher nicht'),
  ],
);

const _difficultQuestion = CheckInQuestion(
  id: 'difficult',
  prompt: 'Was war in den letzten Tagen schwierig? Du kannst mehreres wählen.',
  multiple: true,
  options: [
    CheckInOption(id: 'falling-asleep', label: 'Einschlafen'),
    CheckInOption(id: 'night-waking', label: 'Durchschlafen'),
    CheckInOption(id: 'thoughts', label: 'Grübeln'),
    CheckInOption(id: 'tired', label: 'Müdigkeit am Tag'),
    CheckInOption(id: 'nothing', label: 'Nichts Besonderes'),
  ],
);

/// Sicherheitsfrage in jedem Check-in.
const _sleepinessQuestion = CheckInQuestion(
  id: sleepinessQuestionId,
  prompt: 'Bist du tagsüber ungewollt eingenickt, etwa beim Fernsehen oder am Steuer?',
  options: [
    CheckInOption(id: 'no', label: 'Nein'),
    CheckInOption(id: yesOptionId, label: 'Ja'),
  ],
);

// ---------------------------------------------------------------------------
// Check-ins
// ---------------------------------------------------------------------------

const firstLookCheckIn = CheckInDefinition(
  id: 'first-look',
  title: 'Erster Blick',
  greeting: OwlLine(
    'Schön, dass du da bist. Du hast deine ersten Nächte eingetragen. Lass uns gemeinsam darauf schauen.',
    mood: OwlMood.pleased,
  ),
  questions: [_diaryQuestion, _clockQuestion, _difficultQuestion, _sleepinessQuestion],
);

const welcomeBackCheckIn = CheckInDefinition(
  id: 'welcome-back',
  title: 'Willkommen zurück',
  greeting: OwlLine(
    'Schön, dass du wieder da bist. Pausen gehören dazu, und du machst einfach dort weiter, wo du warst.',
    mood: OwlMood.pleased,
  ),
  questions: [_difficultQuestion, _diaryQuestion, _sleepinessQuestion],
);

const manualCheckIn = CheckInDefinition(
  id: 'manual',
  title: 'Kurz-Check-in',
  greeting: OwlLine(
    'Gut, dass du dir einen Moment nimmst. Lass uns schauen, wie es dir gerade geht.',
  ),
  questions: [
    _clockQuestion,
    _gotUpQuestion,
    _wakeTimeQuestion,
    _difficultQuestion,
    _sleepinessQuestion,
  ],
);

/// Wochen-Check-in: alle 7 Nächte, mit Vorschlag zum Schlaffenster.
const weeklyCheckIn = CheckInDefinition(
  id: 'weekly',
  title: 'Wochen-Check-in',
  greeting: OwlLine(
    'Eine Woche ist geschafft. Lass uns in Ruhe darauf schauen, wie es dir ergangen ist.',
    mood: OwlMood.pleased,
  ),
  questions: [
    _wakeTimeQuestion,
    _gotUpQuestion,
    _difficultQuestion,
    _sleepinessQuestion,
  ],
  windowPart: CheckInWindowPart.adjust,
);

/// Fortsetzen nach einer Pause: kurz nachfragen und das Fenster bestätigen.
const resumeCheckIn = CheckInDefinition(
  id: 'resume',
  title: 'Schlaffenster fortsetzen',
  greeting: OwlLine(
    'Schön, dass du weitermachst. Bevor es losgeht, schauen wir kurz, wie es dir geht.',
    mood: OwlMood.encouraging,
  ),
  questions: [_sleepinessQuestion],
  windowPart: CheckInWindowPart.resume,
);

/// Check-in eines Kursschritts; null, solange sein Inhalt fehlt.
CheckInDefinition? checkInForStep(String stepId) => switch (stepId) {
  'checkin-first-look' => firstLookCheckIn,
  'checkin-week-1' || 'checkin-week-2' || 'checkin-weekly' => weeklyCheckIn,
  _ => null,
};

const List<CheckInDefinition> allCheckIns = [
  firstLookCheckIn,
  welcomeBackCheckIn,
  manualCheckIn,
  weeklyCheckIn,
  resumeCheckIn,
];

// ---------------------------------------------------------------------------
// Tipp-Bibliothek
// ---------------------------------------------------------------------------

const _awmf = 'AWMF S3-Leitlinie Insomnie bei Erwachsenen (2025)';
const _aasm = 'AASM-Leitlinie, Edinger u. a. (2021)';
const _european = 'Europäische Insomnie-Leitlinie, Riemann u. a. (2023)';
const _nhs = 'NHS Every Mind Matters: Sleep problems';

/// Reihenfolge und Priorität: zuerst Tipps aus eigenen Daten, dann aus
/// Antworten, zuletzt allgemeine. Sicherheit regeln die Warnzeichen.
const List<CourseTip> tipLibrary = [
  CourseTip(
    id: 'buffer-time',
    title: 'Eine Pufferzeit vor dem Bett',
    text:
        'Plane die letzte Stunde vor dem Zubettgehen als ruhige Zeit: gedämpftes Licht, nichts Aufregendes, keine Arbeit. Geh erst ins Bett, wenn du schläfrig bist.',
    source: _awmf,
    priority: 5,
    focuses: {SleepFocus.fallingAsleep},
    condition: TipAnyOf([
      LongSleepLatency(),
      AnswerIs('difficult', 'falling-asleep'),
    ]),
  ),
  CourseTip(
    id: 'get-up-when-awake',
    title: 'Aufstehen statt Wachliegen',
    text:
        'Liegst du nachts gefühlt länger als eine Viertelstunde wach, steh auf und tu an einem anderen Ort etwas Ruhiges. Geh zurück ins Bett, sobald du schläfrig bist. Bei Epilepsie, einer bipolaren Störung oder Schlafwandeln besprich das bitte zuerst ärztlich.',
    source: _awmf,
    priority: 5,
    focuses: {SleepFocus.stayingAsleep},
    condition: TipAnyOf([LongWakeAfterSleepOnset(), AnswerIs('got-up', 'rarely')]),
  ),
  CourseTip(
    id: 'bed-for-sleep',
    title: 'Das Bett nur zum Schlafen',
    text:
        'Du verbringst einige Zeit im Bett, bevor du das Licht ausmachst. Lesen, Handy und Serien funktionieren auch auf dem Sofa. So verbindet dein Kopf das Bett wieder mit Schlaf.',
    source: _awmf,
    priority: 4,
    focuses: {SleepFocus.fallingAsleep},
    condition: LongBeforeLightsOut(),
  ),
  CourseTip(
    id: 'get-up-after-waking',
    title: 'Aufstehen, wenn du wach bist',
    text:
        'Nach dem endgültigen Aufwachen bleibst du oft noch eine Weile liegen. Steh lieber auf, sobald du wach bist. Das senkt die wache Zeit im Bett und stärkt deinen Rhythmus.',
    source: _awmf,
    priority: 4,
    focuses: {SleepFocus.stayingAsleep},
    condition: LongAfterFinalWake(),
  ),
  CourseTip(
    id: 'fixed-wake-time',
    title: 'Auch am Wochenende zur gleichen Zeit aufstehen',
    text:
        'Am Wochenende stehst du deutlich später auf. Das verschiebt die innere Uhr und kann das Einschlafen am Sonntagabend erschweren. Eine feste Aufstehzeit an allen Tagen hilft deinem Rhythmus.',
    source: _awmf,
    priority: 4,
    focuses: {SleepFocus.fallingAsleep},
    condition: WeekendSleepIn(),
  ),
  CourseTip(
    id: 'regular-times',
    title: 'Regelmäßige Zeiten',
    text:
        'Deine Zeiten für „Licht aus“ schwanken stark. Beginne mit einer festen Aufstehzeit; sie hilft der inneren Uhr am meisten. Ins Bett gehst du, wenn du schläfrig bist.',
    source: _european,
    priority: 3,
    focuses: {SleepFocus.fallingAsleep},
    condition: IrregularLightsOut(),
  ),
  CourseTip(
    id: 'naps',
    title: 'Schlafdruck für die Nacht aufheben',
    // TODO(fachlich): Empfehlung zu kurzen Nickerchen bei starker Müdigkeit prüfen.
    text:
        'Nickerchen bauen Schlafdruck ab, der dir abends beim Einschlafen fehlt. Versuch, tagsüber wach zu bleiben, etwa mit einem kurzen Gang an die frische Luft. Wenn du gefährlich müde bist, geht Sicherheit vor.',
    source: _aasm,
    priority: 4,
    focuses: {SleepFocus.fallingAsleep, SleepFocus.days},
    condition: NapsOnDays(),
  ),
  CourseTip(
    id: 'caffeine',
    title: 'Koffein früher am Tag',
    // TODO(fachlich): Halbwertszeit und Uhrzeitgrenze für Koffein belegen.
    text:
        'Koffein wirkt viele Stunden nach, auch wenn du es nicht mehr spürst. Versuch es eine Woche lang mit einer Grenze am frühen Nachmittag und schau im Tagebuch, was sich ändert.',
    source: _nhs,
    priority: 3,
    focuses: {SleepFocus.fallingAsleep},
    condition: CaffeineAfternoons(),
  ),
  CourseTip(
    id: 'alcohol',
    title: 'Alkohol am Abend',
    text:
        'Alkohol macht zunächst müde, kann aber die zweite Nachthälfte unruhiger machen. Probier aus, wie du an Abenden ohne Alkohol schläfst.',
    source: _nhs,
    priority: 3,
    focuses: {SleepFocus.stayingAsleep},
    condition: AlcoholEvenings(),
  ),
  CourseTip(
    id: 'clock-away',
    title: 'Die Uhr außer Sicht',
    text:
        'Stell Wecker und Handy so, dass du die Uhrzeit vom Bett aus nicht siehst. Wer nachts rechnet, wie viel Schlaf noch bleibt, wird eher wacher.',
    source: 'Tang, Schmidt & Harvey (2007)',
    priority: 2,
    focuses: {SleepFocus.stayingAsleep, SleepFocus.thoughts},
    condition: TipAnyOf([AnswerIs('clock', 'often'), AnswerIs('clock', 'sometimes')]),
  ),
  CourseTip(
    id: 'worry-time',
    title: 'Grübeln einen Platz geben',
    // TODO(fachlich): „Sorgenzeit“ als Technik mit Quelle belegen (kommt in M8).
    text:
        'Nimm dir am frühen Abend 15 Minuten und schreib auf, was dich beschäftigt, und einen nächsten kleinen Schritt dazu. Kommt der Gedanke nachts wieder, darfst du ihn auf morgen verschieben.',
    source: _european,
    priority: 2,
    focuses: {SleepFocus.thoughts},
    condition: TipAnyOf([AnswerIs('difficult', 'thoughts'), NightTypeIs('racing-thoughts')]),
  ),
  CourseTip(
    id: 'tired-days',
    title: 'Gut durch müde Tage',
    text:
        'Müdigkeit am Tag ist in den ersten Wochen häufig. Tageslicht am Vormittag und etwas Bewegung können helfen. Plane anspruchsvolle Aufgaben, wenn es geht, nicht direkt nach einer schlechten Nacht.',
    source: _european,
    priority: 2,
    focuses: {SleepFocus.days},
    condition: AnswerIs('difficult', 'tired'),
  ),
  CourseTip(
    id: 'diary-habit',
    title: 'Das Tagebuch an eine Gewohnheit knüpfen',
    text:
        'Verknüpfe den Eintrag mit etwas, das du jeden Morgen ohnehin tust, etwa dem ersten Kaffee. Schätzen reicht, und eine vergessene Nacht ist kein Problem.',
    source: _awmf,
    priority: 2,
    condition: TipAnyOf([AnswerIs('diary', 'forget'), AnswerIs('diary', 'effort')]),
  ),
  CourseTip(
    id: 'keep-going',
    title: 'Weiter eintragen',
    text:
        'Trag weiter jeden Morgen deine Nacht ein. Je mehr Nächte zusammenkommen, desto klarer wird das Bild, und desto genauer passen die nächsten Schritte zu dir.',
    source: _awmf,
    priority: 0,
    condition: TipAlways(),
  ),
];

/// Für den Kursverlauf: lesbare Bezeichnung einer gespeicherten Antwort.
String? checkInOptionLabel(String questionId, String optionId) {
  for (final question in [
    moodQuestion,
    hopelessQuestion,
    for (final definition in allCheckIns) ...definition.questions,
  ]) {
    if (question.id != questionId) continue;
    for (final option in question.options) {
      if (option.id == optionId) return option.label;
    }
  }
  return null;
}

/// Für den Kursverlauf: Bezeichnung eines Check-ins.
String checkInTitle(String definitionId) {
  for (final definition in allCheckIns) {
    if (definition.id == definitionId) return definition.title;
  }
  return 'Check-in';
}

/// Für den Kursverlauf: Titel eines Tipps.
String? tipTitle(String tipId) {
  for (final tip in tipLibrary) {
    if (tip.id == tipId) return tip.title;
  }
  return null;
}

/// Kurztitel der Warnzeichen für Verlauf und Bericht.
String checkInWarningLabel(String name) => switch (name) {
  'crisis' => 'Krisenhinweise gezeigt',
  'lowMood' => 'Gedrückte Stimmung angesprochen',
  'daytimeSleepiness' => 'Ungewolltes Einnicken am Tag',
  'persistentlyPoor' => 'Anhaltend sehr niedrige Werte',
  _ => name,
};


/// Zusammenfassung eines Check-ins in lesbaren Zeilen; auch für den Bericht.
List<({String label, String value})> describeCheckIn(CheckInRecord record) {
  String answerText(String questionId) => [
    for (final id in record.answers[questionId] ?? const <String>[])
      checkInOptionLabel(questionId, id) ?? id,
  ].join(', ');

  final metrics = [
    for (final metric in DiaryMetric.values)
      if (record.metrics[metric.name] case final double value)
        if (metric != DiaryMetric.sleepDuration && metric != DiaryMetric.awakeInBed)
          '${metric.label} ${formatMetric(metric, value)}',
  ];
  final questionIds = [
    for (final id in record.answers.keys)
      if (id != 'mood' && id != 'hopeless') id,
  ];
  return [
    if (record.answers.containsKey('mood'))
      (label: 'Befinden', value: answerText('mood')),
    if (metrics.isNotEmpty) (label: 'Kennzahlen', value: metrics.join(' · ')),
    for (final id in questionIds)
      (label: _questionLabel(id), value: answerText(id)),
    if (record.targetBefore case final int before)
      (label: 'Bettzeit-Ziel', value: _targetDecision(before, record.targetAfter)),
    if (record.tipIds.isNotEmpty)
      (
        label: 'Tipps',
        value: [for (final id in record.tipIds) tipTitle(id) ?? id].join(' · '),
      ),
    if (record.warnings.isNotEmpty)
      (
        label: 'Hinweise',
        value: record.warnings.map(checkInWarningLabel).join(' · '),
      ),
  ];
}

String _questionLabel(String questionId) => switch (questionId) {
  'diary' => 'Eintragen',
  'clock' => 'Blick auf die Uhr',
  'got-up' => 'Aufgestanden bei Wachliegen',
  'wake-time' => 'Aufstehzeit eingehalten',
  'difficult' => 'Schwierig war',
  'sleepiness' => 'Ungewolltes Einnicken',
  _ => questionId,
};

String _targetDecision(int before, int? after) {
  if (after == null || after == before) {
    return '${formatBedTarget(before)} beibehalten';
  }
  final verb = after > before ? 'verlängert' : 'verkürzt';
  return 'von ${formatBedTarget(before)} auf ${formatBedTarget(after)} $verb';
}
