import '../knowledge_model.dart';
import 'course_sources.dart';

/// M9 Runterkommen: Anspannung und Schlaf, Atemübung, kurze progressive
/// Muskelentspannung und eine Pufferzeit vor dem Schlafen.
// Quellen: Edinger et al. 2021 (Entspannungsverfahren: bedingte Empfehlung);
// AWMF S3 Insomnie 2025 (Entspannung als Baustein der KVT-I); Riemann et al.
// 2023 (Hyperarousal).
/// Plan für die Pufferzeit; die Ids werden gespeichert.
const bufferTimePrompts = [
  NotePrompt(
    id: 'm9-buffer-start',
    label: 'Ab wann beginnt deine Pufferzeit?',
    example: 'z. B. ab 22:30 Uhr, Laptop zu',
  ),
  NotePrompt(
    id: 'm9-buffer-activities',
    label: 'Was tust du in dieser Zeit?',
    example: 'z. B. Licht dimmen, Tee ohne Koffein, ein paar Seiten lesen, Atemkreis',
  ),
  NotePrompt(
    id: 'm9-buffer-avoid',
    label: 'Was lässt du in dieser Zeit weg?',
    example: 'z. B. E-Mails, Nachrichten, Diskussionen über Geld',
  ),
];

const windDownModule = KnowledgeModule(
  id: 'm9-wind-down',
  title: 'Runterkommen',
  subtitle: 'Entspannung, Atmung und eine Pufferzeit vor dem Schlafen',
  estimatedMinutes: 15,
  slides: [
    KnowledgeSlide(
      title: 'Wenn der Körper nicht abschaltet',
      paragraphs: [
        'Viele Menschen mit Schlafproblemen sind abends nicht nur gedanklich, sondern auch körperlich angespannt: Das Herz schlägt schneller, die Schultern sind hochgezogen, der Körper ist auf Leistung eingestellt. Die Forschung spricht von Übererregung.',
        'Entspannungsverfahren sind ein Baustein der KVT-I. Die amerikanische Leitlinie empfiehlt sie mit einer bedingten Empfehlung, also als Werkzeug, das vielen hilft, aber nicht allen gleich gut.',
        'Entspannung wirkt am besten, wenn du sie regelmäßig übst, auch an guten Tagen. Dann klappt sie auch an schwierigen Abenden.',
      ],
      owl: OwlLine(
        'Entspannung ist eine Fertigkeit. Sie wird mit jedem Üben leichter.',
        mood: OwlMood.encouraging,
        simpler: OwlLine(
          'Dein Körper braucht abends ein Signal: Jetzt darfst du runterfahren. Diese Übungen geben ihm das Signal.',
        ),
      ),
    ),
    KnowledgeSlide(
      title: 'Ruhig atmen',
      paragraphs: [
        'Langsames Atmen mit etwas längerem Ausatmen ist eine einfache Art, den Körper zu beruhigen. Du brauchst nichts dafür und kannst es überall machen.',
        'Atme ohne Anstrengung. Wenn dir die Zeiten zu lang sind, atme einfach etwas kürzer. Wird dir schwindelig, atme normal weiter.',
      ],
      owl: OwlLine(
        'Folge dem Kreis: Er wird größer beim Einatmen und kleiner beim Ausatmen.',
        mood: OwlMood.calm,
      ),
      // TODO(fachlich): Atemtakt (4 Sekunden ein, 6 Sekunden aus) und
      // Rundenzahl prüfen.
      activity: GuidedExerciseActivity(
        title: 'Atemkreis',
        instruction: 'Starte die Übung und atme im Takt des Kreises.',
        learningGoal:
            'Du kannst eine kurze Atemübung anwenden, um abends körperlich ruhiger zu werden.',
        hint: 'Es gibt kein Falsch. Atme so, dass es sich angenehm anfühlt.',
        rounds: 5,
        steps: [
          GuidedStep(
            label: 'Einatmen',
            instruction: 'Atme langsam durch die Nase ein.',
            seconds: 4,
            motion: BreathMotion.expand,
          ),
          GuidedStep(
            label: 'Ausatmen',
            instruction: 'Atme langsam und etwas länger aus.',
            seconds: 6,
            motion: BreathMotion.contract,
          ),
        ],
      ),
    ),
    KnowledgeSlide(
      title: 'Anspannen und loslassen',
      paragraphs: [
        'Bei der progressiven Muskelentspannung spannst du nacheinander Muskelgruppen kurz an und lässt sie dann bewusst los. Der Unterschied zwischen Anspannung und Entspannung wird so spürbar.',
        'Hier ist eine kurze Fassung mit drei Muskelgruppen. Spanne nur so fest an, dass es nicht weh tut. Bei Schmerzen oder Verletzungen lass die betroffene Stelle aus.',
      ],
      owl: OwlLine(
        'Achte vor allem auf das Loslassen. Darum geht es bei dieser Übung.',
        mood: OwlMood.calm,
      ),
      activity: GuidedExerciseActivity(
        title: 'Kurze Muskelentspannung',
        instruction: 'Starte die Übung und folge den Anweisungen.',
        learningGoal:
            'Du kannst Anspannung im Körper bemerken und gezielt loslassen.',
        hint: 'Das Anspannen ist kurz, das Loslassen dauert länger. Spür dem Unterschied nach.',
        rounds: 1,
        steps: [
          GuidedStep(
            label: 'Hände',
            instruction: 'Balle beide Hände zu Fäusten und halte die Spannung.',
            seconds: 5,
            motion: BreathMotion.none,
          ),
          GuidedStep(
            label: 'Loslassen',
            instruction: 'Öffne die Hände und spür, wie die Spannung nachlässt.',
            seconds: 10,
            motion: BreathMotion.none,
          ),
          GuidedStep(
            label: 'Schultern',
            instruction: 'Zieh die Schultern Richtung Ohren und halte sie dort.',
            seconds: 5,
            motion: BreathMotion.none,
          ),
          GuidedStep(
            label: 'Loslassen',
            instruction: 'Lass die Schultern sinken. Spür die Schwere.',
            seconds: 10,
            motion: BreathMotion.none,
          ),
          GuidedStep(
            label: 'Gesicht',
            instruction: 'Kneif die Augen zusammen und spanne die Stirn an.',
            seconds: 5,
            motion: BreathMotion.none,
          ),
          GuidedStep(
            label: 'Loslassen',
            instruction: 'Lass das Gesicht weich werden. Atme ruhig weiter.',
            seconds: 10,
            motion: BreathMotion.none,
          ),
        ],
      ),
    ),
    KnowledgeSlide(
      title: 'Deine Pufferzeit',
      paragraphs: [
        'Jonas arbeitet abends oft bis kurz vor dem Zubettgehen am Laptop. Dann liegt er im Bett, und sein Kopf ist noch mitten in den E-Mails.',
        'Eine Pufferzeit trennt den Tag von der Nacht: etwa die letzte Stunde vor dem Schlaffenster, in der du nichts mehr erledigst, sondern runterkommst. Was in diese Zeit passt, ist individuell, zum Beispiel gedämpftes Licht, Musik, ein Buch auf dem Sofa oder eine der Übungen von eben.',
        // TODO(fachlich): Dauer der Pufferzeit (etwa eine Stunde) prüfen.
        'Wichtig ist nur: Die Pufferzeit findet außerhalb des Betts statt. Ins Bett gehst du, wenn du schläfrig bist.',
      ],
      owl: OwlLine(
        'Die Pufferzeit ist kein weiteres Pflichtprogramm. Sie ist Zeit, in der du nichts mehr musst.',
        mood: OwlMood.comforting,
      ),
      activity: NotesActivity(
        title: 'Plan für deine Pufferzeit',
        instruction: 'Plane, wann deine Pufferzeit beginnt und was du darin machst.',
        learningGoal:
            'Du hast eine Pufferzeit geplant, die den Tag vom Schlafen trennt.',
        hint: 'Zwei, drei ruhige Dinge reichen. Es muss nicht jeden Abend gleich sein.',
        summaryTitle: 'Deine Pufferzeit',
        prompts: bufferTimePrompts,
      ),
    ),
    KnowledgeSlide(
      title: 'Entspannung ohne Leistungsdruck',
      paragraphs: [
        'Manchmal wird Entspannung selbst zur Aufgabe: „Jetzt muss ich mich aber entspannen, damit ich schlafe.“ Genau dieser Druck hält wach.',
        'Entspannungsübungen sind kein Schalter für Schlaf. Sie helfen dem Körper, ruhiger zu werden. Ob du danach einschläfst, musst du nicht kontrollieren.',
      ],
      owl: OwlLine(
        'Wenn eine Übung mal nicht klappt, ist das kein Misserfolg. Morgen ist ein neuer Versuch.',
        mood: OwlMood.comforting,
      ),
      example: KnowledgeExample(
        situation:
            'Helga hat die Atemübung im Bett ausprobiert und ist danach nicht eingeschlafen. Sie ist enttäuscht und denkt, Entspannung sei nichts für sie.',
        solutionSteps: [
          'Sie übt den Atemkreis tagsüber, wenn nichts davon abhängt.',
          'Abends macht sie ihn in der Pufferzeit auf dem Sofa, nicht als Einschlafhilfe im Bett.',
          'Sie achtet darauf, ob sie ruhiger wird, nicht darauf, ob sie einschläft.',
          'Nach zwei Wochen fällt ihr das Runterkommen abends leichter.',
        ],
      ),
    ),
  ],
  questions: [
    KnowledgeQuestion(
      prompt: 'Wie übst du Entspannung am besten?',
      options: [
        QuizOption(
          text: 'Nur in schlechten Nächten, wenn es nötig ist',
          feedback: 'Dann fehlt die Übung genau, wenn sie gebraucht wird. Regelmäßig üben macht es leichter.',
        ),
        QuizOption(
          text: 'Regelmäßig, auch an guten Tagen und ohne Druck',
          feedback: 'Genau. Entspannung ist eine Fertigkeit, die mit dem Üben wächst.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'So lange, bis du sicher einschläfst',
          feedback: 'Entspannung ist kein Schalter für Schlaf. Dieser Druck hält eher wach.',
        ),
      ],
    ),
    KnowledgeQuestion(
      prompt: 'Was gehört in die Pufferzeit vor dem Schlafen?',
      options: [
        QuizOption(
          text: 'Die letzten E-Mails des Tages beantworten',
          feedback: 'Arbeit hält den Kopf im Tagesmodus. Die Pufferzeit ist frei von Erledigungen.',
        ),
        QuizOption(
          text: 'Ruhige Dinge außerhalb des Betts, etwa Lesen auf dem Sofa',
          feedback: 'Genau. So trennst du den Tag von der Nacht, und das Bett bleibt für den Schlaf.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'Schon im Bett liegen und warten, bis du müde wirst',
          feedback: 'Wartezeit im Bett verknüpft das Bett mit Wachsein. Ins Bett geht es erst bei Schläfrigkeit.',
        ),
      ],
    ),
    KnowledgeQuestion(
      prompt: 'Eine Atemübung hat dich nicht zum Einschlafen gebracht. Was heißt das?',
      options: [
        QuizOption(
          text: 'Entspannung funktioniert bei mir nicht',
          feedback: 'Eine einzelne Übung sagt wenig. Entspannung wirkt mit der Zeit.',
        ),
        QuizOption(
          text: 'Das ist normal, die Übung soll beruhigen und muss keinen Schlaf erzwingen',
          feedback: 'Genau. Ob du ruhiger wirst, zählt mehr als die Frage, ob du sofort einschläfst.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'Ich muss die Übung länger und strenger machen',
          feedback: 'Mehr Anstrengung bringt mehr Anspannung. Locker bleiben hilft mehr.',
        ),
      ],
    ),
  ],
  dailyTask: DailyTask(
    title: 'Pufferzeit ausprobieren',
    instruction:
        'Starte heute deine Pufferzeit wie geplant und mach darin einmal den Atemkreis oder die Muskelentspannung – auf dem Sofa, nicht im Bett.',
  ),
  takeaways: [
    'Entspannung ist eine Fertigkeit, die mit regelmäßigem Üben leichter wird.',
    'Eine Pufferzeit außerhalb des Betts trennt den Tag vom Schlafen.',
    'Entspannung soll beruhigen, nicht Schlaf erzwingen.',
  ],
  sources: [edinger2021, awmf2025, riemann2023],
);
