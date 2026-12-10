/// Stimmungen von Elli. `sleepy` nutzt die Begleitung abends in ruhigen
/// Momenten (siehe `owlMoodAt`), Inhalte setzen sie nicht selbst.
enum OwlMood { calm, curious, thinking, encouraging, pleased, comforting, sleepy }

/// Eine Zeile von Elli. Der Text ist immer vollständig sichtbar
/// (Untertitel-Prinzip); [spokenText] ist die Fassung zum Vorlesen, etwa
/// „K-V-T-I“ statt „KVT-I“. Fehlt sie, wird [text] vorgelesen.
///
/// Platzhalter in geschweiften Klammern, etwa `{avgAwakeInBed}`, werden aus
/// den eigenen Tagebuchdaten gefüllt (`CourseDataContext`). Fehlen die
/// Daten, gilt [fallback]; eine Zeile mit Platzhaltern braucht deshalb
/// immer einen Ersatz ohne Platzhalter.
final class OwlLine {
  const OwlLine(
    this.text, {
    this.spokenText,
    this.mood = OwlMood.calm,
    this.simpler,
    this.fallback,
  });

  final String text;
  final String? spokenText;
  final OwlMood mood;

  /// Antwort auf „Erklär's mir einfacher“ beim Antippen von Elli.
  final OwlLine? simpler;
  final OwlLine? fallback;

  // Gleicher Inhalt heißt gleiche Zeile: Seiten, die Zeilen beim Aufbau neu
  // erzeugen, sollen Elli nicht erneut sprechen lassen.
  @override
  bool operator ==(Object other) =>
      other is OwlLine &&
      other.text == text &&
      other.spokenText == spokenText &&
      other.mood == mood &&
      other.simpler == simpler &&
      other.fallback == fallback;

  @override
  int get hashCode => Object.hash(text, spokenText, mood, simpler, fallback);
}

/// Elli stellt eine Frage mit Antwort-Chips und reagiert auf jede Antwort
/// mit einer eigenen Zeile.
final class OwlAsk {
  const OwlAsk({required this.prompt, required this.choices});

  final OwlLine prompt;
  final List<OwlChoice> choices;
}

final class OwlChoice {
  const OwlChoice({
    required this.label,
    required this.reply,
    this.effect = OwlEffect.none,
  });

  final String label;
  final OwlLine reply;
  final OwlEffect effect;
}

/// Was eine Antwort außer Ellis Reaktion bewirkt.
enum OwlEffect { none, readAloudOn, readAloudOff }

final class KnowledgeModule {
  const KnowledgeModule({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.estimatedMinutes,
    required this.slides,
    required this.questions,
    required this.dailyTask,
    required this.takeaways,
    required this.sources,
  });

  final String id;
  final String title;
  final String subtitle;
  final int estimatedMinutes;
  final List<KnowledgeSlide> slides;
  final List<KnowledgeQuestion> questions;
  final DailyTask dailyTask;
  final List<String> takeaways;
  final List<KnowledgeSource> sources;
}

final class KnowledgeSlide {
  const KnowledgeSlide({
    required this.title,
    required this.paragraphs,
    required this.owl,
    this.ask,
    this.example,
    this.activity,
    this.talk,
  });

  final String title;
  final List<String> paragraphs;
  final OwlLine owl;

  /// Optionale Frage von Elli mit Antwort-Chips.
  final OwlAsk? ask;
  final KnowledgeExample? example;
  final KnowledgeActivity? activity;

  /// Ellis Vortrag zu dieser Folie. Fehlt er, zeigt der Player die Folie nur
  /// als Text mit Sprechblase.
  final SlideTalk? talk;
}

/// Die Hörfassung einer Folie. [KnowledgeSlide.paragraphs] ist die
/// Lesefassung; beide sagen inhaltlich dasselbe, sind aber für Ohr und Auge
/// getrennt geschrieben. Ein Beispiel der Folie gehört in die Abschnitte,
/// weil der Audiomodus die Beispielkarte nicht zeigt.
final class SlideTalk {
  const SlideTalk({required this.sections, required this.simpler});

  /// Kurze Abschnitte von etwa zwei bis vier Sätzen. Pause und Wiederholen
  /// gelten je Abschnitt.
  final List<TalkSection> sections;

  /// „Erklär's mir einfacher“ zum Inhalt der Folie.
  final OwlLine simpler;
}

final class TalkSection {
  const TalkSection(this.keyPoint, this.line);

  /// Kernaussage, die beim Zuhören auf dem Bildschirm steht.
  final String keyPoint;

  /// Was Elli dazu sagt.
  final OwlLine line;
}

final class KnowledgeExample {
  const KnowledgeExample({
    required this.situation,
    required this.solutionSteps,
  });

  final String situation;
  final List<String> solutionSteps;
}

final class KnowledgeQuestion {
  const KnowledgeQuestion({required this.prompt, required this.options});

  final String prompt;
  final List<QuizOption> options;
}

final class QuizOption {
  const QuizOption({
    required this.text,
    required this.feedback,
    this.isCorrect = false,
    this.mood = OwlMood.calm,
  });

  final String text;
  final String feedback;
  final bool isCorrect;
  final OwlMood mood;
}

/// Ellis Reaktion auf eine Quizantwort. Das Urteil steht hier, damit die
/// Rückmeldungen im Inhalt ohne „Genau.“ auskommen.
String quizReply(QuizOption option) =>
    '${option.isCorrect ? 'Genau. ' : 'Nicht ganz. '}${option.feedback}';

/// Ellis Satz auf der letzten Seite eines Moduls.
OwlLine moduleClosingLine(KnowledgeModule module) => OwlLine(
  'Das war „${module.title}“. Hier ist das Wichtigste zum Mitnehmen.',
  mood: OwlMood.pleased,
);

final class DailyTask {
  const DailyTask({required this.title, required this.instruction});

  final String title;
  final String instruction;
}

final class KnowledgeSource {
  const KnowledgeSource({required this.citation, required this.url});

  final String citation;
  final String url;
}

sealed class KnowledgeActivity {
  const KnowledgeActivity({
    required this.title,
    required this.instruction,
    required this.learningGoal,
    this.hint,
  });

  final String title;
  final String instruction;

  /// Ein Satz: Was soll man nach der Übung verstehen oder tun können?
  /// Reine Dekoration ohne Lernziel gibt es nicht.
  final String learningGoal;

  /// Hinweis zur Übung, wenn man Elli antippt.
  final String? hint;
}

/// Was man über sich selbst auswählt; die Auswahl landet im Kurszustand und
/// wird später im Kurs wieder aufgegriffen (etwa die Ziele in M12).
///
/// Die Namen werden gespeichert; nicht umbenennen.
enum ProfileKind {
  nightTypes,
  goals,
  ownFactors,

  // Weitere Fragen der Anamnese in M1.
  since,
  frequency,
  daytime,
  tried,
  circumstances,

  /// Schwerpunkt, den man nach dem Blick ins Tagebuch übernommen hat.
  diaryFocus,
}

/// Auswahl über sich selbst, etwa „Welche Nacht kennst du?“. Zu jeder
/// gewählten Option erscheint sofort eine passende Erklärung.
final class ProfileChoiceActivity extends KnowledgeActivity {
  const ProfileChoiceActivity({
    required super.title,
    required super.instruction,
    required super.learningGoal,
    super.hint,
    required this.kind,
    required this.options,
    this.showsFocus = false,
  });

  final ProfileKind kind;
  final List<ProfileOption> options;

  /// Zeigt über der Auswahl den Schwerpunkt aus der Anamnese.
  final bool showsFocus;
}

/// Die Anamnese: kurze Fragen nacheinander, jede darf man überspringen. Die
/// Antworten werden lokal im Kurszustand gespeichert.
final class IntakeActivity extends KnowledgeActivity {
  const IntakeActivity({
    required super.title,
    required super.instruction,
    required super.learningGoal,
    super.hint,
    required this.questions,
  });

  final List<IntakeQuestion> questions;
}

final class IntakeQuestion {
  const IntakeQuestion({
    required this.kind,
    required this.prompt,
    required this.options,
    this.multiple = false,
  });

  final ProfileKind kind;
  final String prompt;
  final List<ProfileOption> options;
  final bool multiple;
}

final class ProfileOption {
  const ProfileOption({
    required this.id,
    required this.label,
    required this.explanation,
    this.exclusive = false,
  });

  /// Wird gespeichert; nicht umbenennen.
  final String id;
  final String label;
  final String explanation;

  /// Schließt die anderen Antworten aus, etwa „Nichts davon“.
  final bool exclusive;
}

/// Wie sich Nächte über mehrere Stationen verändern. Jede Station ist ein
/// Balken auf derselben Zeitachse, damit man sieht, wie Schlaf zusammenrückt.
final class NightStagesActivity extends KnowledgeActivity {
  const NightStagesActivity({
    required super.title,
    required super.instruction,
    required super.learningGoal,
    super.hint,
    required this.stages,
  });

  final List<NightStage> stages;
}

final class NightStage {
  const NightStage({
    required this.label,
    required this.bedTime,
    required this.segments,
    required this.explanation,
  });

  final String label;

  /// Zeit des Zubettgehens, `HH:mm`.
  final String bedTime;

  /// Minuten im Wechsel, beginnend mit wach: wach, Schlaf, wach, …
  final List<int> segments;
  final String explanation;

  int get minutesInBed => segments.fold(0, (sum, minutes) => sum + minutes);

  int get minutesAsleep {
    var sum = 0;
    for (var i = 1; i < segments.length; i += 2) {
      sum += segments[i];
    }
    return sum;
  }
}

/// Warnzeichen, die man mit Ja oder Nein beantwortet. Die Antworten werden
/// bewusst nicht gespeichert: Es sind Gesundheitsangaben, und die Übung
/// braucht sie nur für die Empfehlung im Moment.
final class SafetyCheckActivity extends KnowledgeActivity {
  const SafetyCheckActivity({
    required super.title,
    required super.instruction,
    required super.learningGoal,
    super.hint,
    required this.items,
    required this.allClear,
    required this.concern,
  });

  final List<SafetyItem> items;

  /// Text, wenn nichts zutrifft.
  final String allClear;

  /// Text, wenn mindestens ein Warnzeichen zutrifft.
  final String concern;
}

final class SafetyItem {
  const SafetyItem({
    required this.question,
    required this.reason,
    this.crisis = false,
  });

  final String question;

  /// Warum das Warnzeichen wichtig ist; erscheint bei „Ja“.
  final String reason;

  /// Bei „Ja“ erscheinen zusätzlich die Krisenhinweise.
  final bool crisis;
}

/// Was eine Auswertung eigener Daten zeigt.
enum DiaryInsightKind {
  /// Die Ausgangswoche: je Nacht Zeit im Bett und Schlafdauer als Balken.
  baselineWeek,

  /// Erholung am Tag nach kürzeren und nach längeren Nächten.
  restAfterShortNights,

  /// Der eigene Verlauf in Wochen: Schlafeffizienz und Schlafdauer.
  ownTimeline,

  /// Ausgangswoche und letzte Woche nebeneinander.
  beforeAfter,
}

/// Zeigt eigene Tagebuchdaten mit einer Erkenntnis dazu. Ohne genügend
/// Nächte erscheint [fallback] mit einem Beispiel.
final class DiaryInsightActivity extends KnowledgeActivity {
  const DiaryInsightActivity({
    required super.title,
    required super.instruction,
    required super.learningGoal,
    super.hint,
    required this.kind,
    required this.fallback,
  });

  final DiaryInsightKind kind;

  /// Text, wenn die eigenen Daten nicht reichen.
  final String fallback;
}

/// Richtet das Schlaffenster gemeinsam mit dem User ein: Sicherheitsfragen,
/// feste Aufstehzeit, Vorschlag für das Bettzeit-Ziel und aktive
/// Bestätigung. Bei einem Warnzeichen empfiehlt Elli ärztliche Rücksprache
/// und bietet den Weg ohne Schlaffenster an. Die Antworten auf die
/// Sicherheitsfragen werden nicht gespeichert.
final class SleepWindowSetupActivity extends KnowledgeActivity {
  const SleepWindowSetupActivity({
    required super.title,
    required super.instruction,
    required super.learningGoal,
    super.hint,
    required this.safetyItems,
  });

  final List<SafetyItem> safetyItems;
}

/// Geführter Probe-Eintrag: Ein Beispiel-Eintrag, dessen Werte man
/// verändert und dabei sieht, wie sich Bettzeit, Schlafdauer und
/// Schlafeffizienz sofort mitändern. Gerechnet wird mit derselben Funktion
/// wie im Tagebuch.
final class DiaryPracticeActivity extends KnowledgeActivity {
  const DiaryPracticeActivity({
    required super.title,
    required super.instruction,
    required super.learningGoal,
    super.hint,
    required this.sample,
    required this.fields,
  });

  final PracticeNight sample;

  /// Die Felder, die man verändern kann, in dieser Reihenfolge.
  final List<PracticeField> fields;
}

final class PracticeNight {
  const PracticeNight({
    required this.bedTime,
    required this.lightsOutTime,
    required this.sleepLatencyMinutes,
    required this.wakeAfterSleepOnsetMinutes,
    required this.finalWakeTime,
    required this.outOfBedTime,
  });

  final String bedTime;
  final String lightsOutTime;
  final int sleepLatencyMinutes;
  final int wakeAfterSleepOnsetMinutes;
  final String finalWakeTime;
  final String outOfBedTime;
}

enum PracticeFieldKind {
  bedTime,
  lightsOut,
  sleepLatency,
  wakeAfterSleepOnset,
  finalWake,
  outOfBed,
}

final class PracticeField {
  const PracticeField({
    required this.kind,
    required this.label,
    required this.explanation,
  });

  final PracticeFieldKind kind;
  final String label;
  final String explanation;
}

final class DecisionActivity extends KnowledgeActivity {
  const DecisionActivity({
    required super.title,
    required super.instruction,
    required super.learningGoal,
    super.hint,
    required this.situation,
    required this.steps,
  });

  final String situation;
  final List<DecisionStep> steps;
}

// Named DecisionStep because Material already defines a class called Step.
final class DecisionStep {
  const DecisionStep({required this.prompt, required this.options});

  final String prompt;
  final List<DecisionOption> options;
}

final class DecisionOption {
  const DecisionOption({
    required this.text,
    required this.consequence,
    this.isRecommended = false,
    this.mood = OwlMood.calm,
  });

  final String text;
  final String consequence;
  final bool isRecommended;
  final OwlMood mood;
}

final class SortActivity extends KnowledgeActivity {
  const SortActivity({
    required super.title,
    required super.instruction,
    required super.learningGoal,
    super.hint,
    required this.items,
  });

  final List<SortItem> items;
}

enum SortCategory { helps, hurts, depends }

final class SortItem {
  const SortItem({
    required this.label,
    required this.category,
    required this.explanation,
  });

  final String label;
  final SortCategory category;
  final String explanation;
}

final class HypnogramActivity extends KnowledgeActivity {
  const HypnogramActivity({
    required super.title,
    required super.instruction,
    required super.learningGoal,
    super.hint,
    required this.nightStages,
    required this.stageNotes,
  });

  final List<SleepStage> nightStages;
  final List<StageNote> stageNotes;
}

enum SleepStage { awake, light, deep, rem }

final class StageNote {
  const StageNote({
    required this.stage,
    required this.title,
    required this.explanation,
  });

  final SleepStage stage;
  final String title;
  final String explanation;
}

final class PressureActivity extends KnowledgeActivity {
  const PressureActivity({
    required super.title,
    required super.instruction,
    required super.learningGoal,
    super.hint,
    required this.scenario,
    required this.groups,
  });

  final String scenario;
  final List<ChoiceGroup<PressureChange>> groups;
}

enum PressureChange { lowers, keeps, raises }

final class CircadianActivity extends KnowledgeActivity {
  const CircadianActivity({
    required super.title,
    required super.instruction,
    required super.learningGoal,
    super.hint,
    required this.groups,
  });

  final List<ChoiceGroup<ClockShift>> groups;
}

enum ClockShift { earlier, none, later }

final class ChoiceGroup<E extends Enum> {
  const ChoiceGroup({
    required this.prompt,
    required this.options,
    required this.answer,
  });

  final String prompt;
  final List<ChoiceOption<E>> options;
  final E answer;
}

final class ChoiceOption<E extends Enum> {
  const ChoiceOption({
    required this.text,
    required this.effect,
    required this.explanation,
  });

  final String text;
  final E effect;
  final String explanation;
}

final class LoopActivity extends KnowledgeActivity {
  const LoopActivity({
    required super.title,
    required super.instruction,
    required super.learningGoal,
    super.hint,
    required this.nodes,
    required this.breaks,
  });

  final List<LoopNode> nodes;
  final List<LoopBreak> breaks;
}

final class LoopNode {
  const LoopNode({required this.label, required this.explanation});

  final String label;
  final String explanation;
}

final class LoopBreak {
  const LoopBreak({
    required this.nodeIndex,
    required this.idea,
    required this.explanation,
  });

  final int nodeIndex;
  final String idea;
  final String explanation;
}

final class SleepWindowActivity extends KnowledgeActivity {
  const SleepWindowActivity({
    required super.title,
    required super.instruction,
    required super.learningGoal,
    super.hint,
    required this.scenario,
    required this.bedMinutes,
    required this.sleepMinutes,
  });

  final String scenario;
  final int bedMinutes;
  final int sleepMinutes;
}

final class ThoughtActivity extends KnowledgeActivity {
  const ThoughtActivity({
    required super.title,
    required super.instruction,
    required super.learningGoal,
    super.hint,
    required this.situation,
    required this.thought,
    required this.reframes,
  });

  final String situation;
  final String thought;
  final List<ThoughtReframe> reframes;
}

final class ThoughtReframe {
  const ThoughtReframe({
    required this.text,
    required this.explanation,
    required this.isHelpful,
  });

  final String text;
  final String explanation;
  final bool isHelpful;
}

final class GuidedExerciseActivity extends KnowledgeActivity {
  const GuidedExerciseActivity({
    required super.title,
    required super.instruction,
    required super.learningGoal,
    super.hint,
    required this.steps,
    required this.rounds,
  });

  final List<GuidedStep> steps;
  /// Wie oft alle Schritte hintereinander durchlaufen werden (mindestens 1).
  final int rounds;
}

final class GuidedStep {
  const GuidedStep({
    required this.label,
    required this.instruction,
    required this.seconds,
    required this.motion,
  });

  final String label;
  final String instruction;
  final int seconds;
  final BreathMotion motion;
}

enum BreathMotion { none, expand, contract }

final class PlanActivity extends KnowledgeActivity {
  const PlanActivity({
    required super.title,
    required super.instruction,
    required super.learningGoal,
    super.hint,
    required this.items,
  });

  final List<PlanItem> items;
}

final class PlanItem {
  const PlanItem({
    required this.id,
    required this.label,
    required this.explanation,
  });

  final String id;
  final String label;
  final String explanation;
}

final class TimelineActivity extends KnowledgeActivity {
  const TimelineActivity({
    required super.title,
    required super.instruction,
    required super.learningGoal,
    super.hint,
    required this.phases,
  });

  final List<TimelinePhase> phases;
}

final class TimelinePhase {
  const TimelinePhase({
    required this.label,
    required this.explanation,
    required this.example,
  });

  final String label;
  final String explanation;
  final String example;
}

final class SceneActivity extends KnowledgeActivity {
  const SceneActivity({
    required super.title,
    required super.instruction,
    required super.learningGoal,
    super.hint,
    required this.beats,
  });

  final List<SceneBeat> beats;
}

enum ScenePlace { bedAwake, bedSleepy, bedAsleep, chairDimLight }

final class SceneBeat {
  const SceneBeat({
    required this.place,
    required this.narration,
    this.clockTime,
  });

  final ScenePlace place;
  final String narration;
  final String? clockTime;
}

/// Aussagen oder Faktoren einer von mehreren Kategorien zuordnen, etwa
/// „Mythos“ oder „belegt“ oder die drei P des 3-P-Modells. Nach jeder Wahl
/// erscheint die Erklärung; eine andere Wahl ist kein Fehler, sondern der
/// Anlass für die Erklärung.
final class CategorizeActivity extends KnowledgeActivity {
  const CategorizeActivity({
    required super.title,
    required super.instruction,
    required super.learningGoal,
    super.hint,
    required this.categories,
    required this.items,
  });

  final List<CategoryLabel> categories;
  final List<CategorizeItem> items;
}

final class CategoryLabel {
  const CategoryLabel({required this.label, required this.verdict});

  /// Beschriftung des Auswahl-Chips, etwa „Mythos“.
  final String label;

  /// Satz, wenn die Forschung die Aussage hier einordnet, etwa
  /// „Das ist ein Mythos.“
  final String verdict;
}

final class CategorizeItem {
  const CategorizeItem({
    required this.label,
    required this.category,
    required this.explanation,
  });

  final String label;

  /// Index in [CategorizeActivity.categories].
  final int category;
  final String explanation;
}

/// Kategorien für Mythen-Checks.
const mythCategories = [
  CategoryLabel(label: 'Mythos', verdict: 'Das ist ein Mythos.'),
  CategoryLabel(label: 'Stimmt so', verdict: 'Das ist gut belegt.'),
];

/// Freie Notizen, etwa ein Gedankenparkplatz oder ein Plan für schwierige
/// Phasen. Sie bleiben auf dem Gerät und lassen sich jederzeit ändern.
/// Ausfüllen ist freiwillig; die Übung gilt auch ohne Text als erledigt.
final class NotesActivity extends KnowledgeActivity {
  const NotesActivity({
    required super.title,
    required super.instruction,
    required super.learningGoal,
    super.hint,
    required this.prompts,
    this.summaryTitle,
  });

  final List<NotePrompt> prompts;

  /// Überschrift der Karte, die nach dem Speichern alle Antworten zeigt,
  /// etwa „Deine Erste-Hilfe-Karte“. Ohne Titel gibt es keine Karte.
  final String? summaryTitle;
}

final class NotePrompt {
  const NotePrompt({
    required this.id,
    required this.label,
    required this.example,
  });

  /// Wird gespeichert; nicht umbenennen.
  final String id;
  final String label;

  /// Beispiel als Hilfe im leeren Feld.
  final String example;
}

/// Rechner: Wie viel Koffein ist beim Zubettgehen noch im Körper? Die
/// Halbwertszeit schwankt stark von Mensch zu Mensch, deshalb zeigt der
/// Rechner eine Spanne statt einer Zahl.
final class CaffeineCalcActivity extends KnowledgeActivity {
  const CaffeineCalcActivity({
    required super.title,
    required super.instruction,
    required super.learningGoal,
    super.hint,
    required this.drinks,
    required this.halfLifeShortHours,
    required this.halfLifeLongHours,
  });

  final List<CaffeineDrink> drinks;
  final double halfLifeShortHours;
  final double halfLifeLongHours;
}

final class CaffeineDrink {
  const CaffeineDrink({required this.label, required this.milligrams});

  final String label;
  final int milligrams;
}

enum HotspotIcon { clock, phone, thermometer, lamp, window, bed }

/// Ein Bild mit Stellen zum Antippen, etwa das Schlafzimmer. Jede Stelle
/// erklärt kurz, was dazu belegt ist.
final class HotspotActivity extends KnowledgeActivity {
  const HotspotActivity({
    required super.title,
    required super.instruction,
    required super.learningGoal,
    super.hint,
    required this.spots,
  });

  final List<Hotspot> spots;
}

final class Hotspot {
  const Hotspot({
    required this.label,
    required this.icon,
    required this.x,
    required this.y,
    required this.explanation,
  });

  final String label;
  final HotspotIcon icon;

  /// Lage im Bild, jeweils von 0 (links oder oben) bis 1.
  final double x;
  final double y;
  final String explanation;
}

/// Abschlussquiz über den ganzen Kurs. Ab [passingScore] richtigen
/// Antworten gibt es einen Lernnachweis. Das Modul gilt auch ohne bestandenes
/// Quiz als erledigt: Der Nachweis ist ein Angebot, keine Prüfung.
final class FinalQuizActivity extends KnowledgeActivity {
  const FinalQuizActivity({
    required super.title,
    required super.instruction,
    required super.learningGoal,
    super.hint,
    required this.questions,
    required this.passingScore,
  });

  final List<KnowledgeQuestion> questions;
  final int passingScore;
}

/// Blick zurück auf die Ziele aus M1. Zu jedem gewählten Ziel sagt man, wie
/// es heute aussieht; Elli antwortet passend. Die Antworten werden nicht
/// gespeichert.
final class GoalsReviewActivity extends KnowledgeActivity {
  const GoalsReviewActivity({
    required super.title,
    required super.instruction,
    required super.learningGoal,
    super.hint,
    required this.goals,
    required this.answers,
  });

  /// Alle Ziele aus M1; gezeigt werden die gewählten, ohne Wahl alle.
  final List<ProfileOption> goals;
  final List<GoalAnswer> answers;
}

final class GoalAnswer {
  const GoalAnswer({required this.label, required this.reply});

  final String label;
  final String reply;
}
