import '../knowledge_model.dart';
import 'course_sources.dart';

/// M8 Gedanken und Sorgen: das Gedankenkarussell, belastende Gedanken
/// prüfen, die eigene Erholung nach kürzeren Nächten und eine Grübelzeit.
// Quellen: Harvey 2002 (kognitives Modell der Insomnie); Carney & Waters
// 2006 (konstruktives Sorgen vor dem Schlafen); AWMF S3 Insomnie 2025;
// Riemann et al. 2023.
/// Grübelzeit und Gedankenparkplatz; die Ids werden gespeichert.
const worryTimePrompts = [
  NotePrompt(
    id: 'm8-worry-time',
    label: 'Wann und wo ist deine Grübelzeit?',
    example: 'z. B. 18:30 Uhr am Küchentisch, 15 Minuten',
  ),
  NotePrompt(
    id: 'm8-parking',
    label: 'Gedankenparkplatz: Was darf bis dahin warten?',
    example:
        'z. B. Gespräch mit der Chefin – nächster Schritt: morgen drei Stichpunkte notieren',
  ),
];

const thoughtsModule = KnowledgeModule(
  id: 'm8-thoughts',
  title: 'Gedanken und Sorgen',
  subtitle: 'Was hilft, wenn das Gedankenkarussell losgeht',
  estimatedMinutes: 15,
  slides: [
    KnowledgeSlide(
      title: 'Das Gedankenkarussell',
      paragraphs: [
        'Mara, 41, wacht nachts gegen 3 Uhr auf. Sofort ist ihr Kopf hellwach: das Gespräch mit der Chefin, die Rechnung, die noch offen ist, und dann die Frage, wie sie den Tag mit so wenig Schlaf schaffen soll.',
        'Die Forschung beschreibt das als Kreislauf: Sorgen machen den Körper angespannt. Angespannt achtet man stärker auf jedes Zeichen von Wachsein. Und das bestätigt die Sorge, dass die Nacht schlecht wird.',
        'Sorgen über den Schlaf selbst spielen dabei eine besondere Rolle. Sie sind oft düsterer als das, was am nächsten Tag tatsächlich passiert.',
      ],
      owl: OwlLine(
        'Gedanken in der Nacht wirken oft größer als am Tag. Das ist kein Zeichen von Schwäche, sondern wie unser Kopf nachts arbeitet.',
        mood: OwlMood.comforting,
        simpler: OwlLine(
          'Sorgen machen wach. Und wach sein macht neue Sorgen. Diesen Kreis kannst du unterbrechen.',
        ),
      ),
      ask: OwlAsk(
        prompt: OwlLine('Kennst du das, dass nachts die Gedanken kreisen?'),
        choices: [
          OwlChoice(
            label: 'Ja, ziemlich oft',
            reply: OwlLine(
              'Dann ist dieses Modul genau richtig für dich. Du bekommst gleich ein paar Werkzeuge dagegen.',
              mood: OwlMood.encouraging,
            ),
          ),
          OwlChoice(
            label: 'Eher selten',
            reply: OwlLine(
              'Schön. Die Werkzeuge helfen auch bei einzelnen unruhigen Nächten.',
              mood: OwlMood.pleased,
            ),
          ),
        ],
      ),
    ),
    KnowledgeSlide(
      title: 'Einen Gedanken prüfen',
      paragraphs: [
        'Belastende Gedanken kann man nicht einfach abstellen. Man kann sie aber prüfen: Stimmt das wirklich? Was spricht dafür, was dagegen? Gibt es eine Sicht, die genauso wahr ist und weniger Druck macht?',
        'Es geht nicht darum, sich etwas schönzureden. Eine hilfreiche Sicht ist ehrlich und trotzdem ruhiger.',
      ],
      owl: OwlLine(
        'Ein Gedanke ist ein Gedanke, keine Tatsache. Schauen wir uns Maras Gedanken gemeinsam an.',
        mood: OwlMood.thinking,
      ),
      activity: ThoughtActivity(
        title: 'Maras Gedanke um 3 Uhr',
        instruction: 'Tippe die Antworten an und schau, welche Mara wirklich weiterhilft.',
        learningGoal:
            'Du kannst einen belastenden Gedanken über den Schlaf erkennen, prüfen und hilfreicher formulieren.',
        hint:
            'Eine hilfreiche Sicht ist ehrlich. Sie verspricht nicht, dass alles gut wird, aber sie macht die Lage nicht schlimmer.',
        situation: 'Mara liegt um 3 Uhr wach. Um 9 Uhr hat sie ein wichtiges Gespräch.',
        thought: '„Wenn ich jetzt nicht sofort einschlafe, verpatze ich morgen alles.“',
        reframes: [
          ThoughtReframe(
            text: '„Ich muss jetzt unbedingt einschlafen.“',
            explanation:
                'Druck macht wacher. Schlaf lässt sich nicht erzwingen, und der Versuch hält den Kopf in Alarm.',
            isHelpful: false,
          ),
          ThoughtReframe(
            text:
                '„Ich habe schon oft nach kurzen Nächten Gespräche gut geführt. Müde ist unangenehm, aber ich schaffe das.“',
            explanation:
                'Das ist ehrlich und stützt sich auf Erfahrung. Es nimmt Druck raus, ohne etwas zu versprechen.',
            isHelpful: true,
          ),
          ThoughtReframe(
            text: '„Alles wird perfekt laufen, ich muss mir keine Gedanken machen.“',
            explanation:
                'Das klingt beruhigend, glaubt man sich nachts aber kaum. Hilfreicher ist eine Sicht, die realistisch bleibt.',
            isHelpful: false,
          ),
          ThoughtReframe(
            text:
                '„Ruhig liegen ist auch Erholung. Wenn ich nicht schläfrig werde, stehe ich kurz auf.“',
            explanation:
                'Das gibt Mara einen Plan für die Nacht, statt zu grübeln. Und es passt zu den Regeln aus Modul 6.',
            isHelpful: true,
          ),
        ],
      ),
    ),
    KnowledgeSlide(
      title: 'Wie ging es dir wirklich?',
      paragraphs: [
        'Nachts fühlt sich eine kurze Nacht oft wie eine Katastrophe für den nächsten Tag an. Dein Tagebuch kann zeigen, wie es dir nach kürzeren Nächten tatsächlich ging.',
        'Dafür vergleicht SleepAI deine Angabe zur Erholung nach deinen kürzeren Nächten mit der nach deinen längeren.',
      ],
      owl: OwlLine(
        'Deine eigenen Daten sind oft das beste Argument gegen nächtliche Schwarzmalerei.',
        mood: OwlMood.curious,
      ),
      activity: DiaryInsightActivity(
        kind: DiaryInsightKind.restAfterShortNights,
        title: 'Deine Erholung nach kürzeren Nächten',
        instruction: 'Vergleiche, wie erholt du dich nach kürzeren und nach längeren Nächten gefühlt hast.',
        learningGoal:
            'Du kannst mit eigenen Daten prüfen, wie stark kurze Nächte deinen Tag wirklich beeinflussen.',
        fallback:
            'Dafür braucht es mindestens sechs Nächte mit einer Angabe zur Erholung. Ein Beispiel: Bei Mara lag die Erholung nach kürzeren Nächten bei 2,8 von 5, nach längeren bei 3,3 von 5. Der Unterschied war kleiner, als sie nachts befürchtet hatte. Trag die Erholung weiter ein, dann kannst du es bald selbst sehen.',
      ),
    ),
    KnowledgeSlide(
      title: 'Grübelzeit und Gedankenparkplatz',
      paragraphs: [
        // Quelle: Carney & Waters 2006: strukturiertes Problemlösen am frühen
        // Abend senkte die gedankliche Anspannung vor dem Schlafen.
        'Viele Sorgen melden sich nachts, weil tagsüber keine Zeit für sie war. Eine feste Grübelzeit am frühen Abend gibt ihnen einen Platz: 15 Minuten, in denen du aufschreibst, was dich beschäftigt, und für jeden Punkt einen nächsten kleinen Schritt.',
        'In einer Studie half so ein strukturiertes Aufschreiben am frühen Abend, vor dem Schlafen weniger angespannt zu sein. Wichtig ist der Abstand zum Zubettgehen: lieber nicht im Bett, sondern ein paar Stunden vorher.',
        'Was dir nachts einfällt, darf auf den Gedankenparkplatz: Du notierst es kurz, und es wartet dort bis zur nächsten Grübelzeit.',
      ],
      owl: OwlLine(
        'Deine Sorgen bekommen einen Termin. Nachts darfst du ihnen sagen: Morgen um halb sieben, nicht jetzt.',
        mood: OwlMood.encouraging,
      ),
      activity: NotesActivity(
        title: 'Deine Grübelzeit',
        instruction: 'Plane deine Grübelzeit und parke, was dich gerade beschäftigt.',
        learningGoal:
            'Du hast eine feste Grübelzeit geplant und einen Ort, an dem Sorgen bis dahin warten können.',
        hint: 'Kurze Stichworte reichen. Es geht darum, den Kopf zu entlasten, nicht um einen Aufsatz.',
        prompts: worryTimePrompts,
      ),
    ),
    KnowledgeSlide(
      title: 'Wenn nachts die Gedanken kommen',
      paragraphs: [
        'Auch mit Grübelzeit tauchen nachts Gedanken auf. Dann hilft es nicht, mit ihnen zu diskutieren oder sie wegzudrücken. Besser: den Gedanken bemerken, ihn kurz benennen und auf den Parkplatz stellen.',
        'Bist du nach einer Weile nicht schläfrig, gilt die Regel aus Modul 6: aufstehen, etwas Ruhiges tun, erst bei Schläfrigkeit zurück ins Bett.',
      ],
      owl: OwlLine(
        'Du musst Gedanken nicht loswerden. Du musst ihnen nur nicht die ganze Nacht folgen.',
        mood: OwlMood.comforting,
      ),
      example: KnowledgeExample(
        situation:
            'Mara wacht um 3 Uhr auf, und sofort ist das Gespräch mit der Chefin da.',
        solutionSteps: [
          'Sie bemerkt: „Da ist wieder der Gedanke an das Gespräch.“',
          'Sie sagt sich: „Das steht auf meinem Parkplatz, morgen um 18:30 Uhr ist Zeit dafür.“',
          'Sie atmet ein paar Mal langsam aus und lässt die Augen zu.',
          'Nach einer Weile ist sie immer noch hellwach. Sie steht auf, setzt sich mit gedämpftem Licht aufs Sofa und geht zurück, als sie schläfrig wird.',
        ],
      ),
    ),
  ],
  questions: [
    KnowledgeQuestion(
      prompt: 'Welche Sicht auf eine wache Nacht ist am hilfreichsten?',
      options: [
        QuizOption(
          text: '„Ich muss jetzt sofort einschlafen.“',
          feedback: 'Druck macht wacher. Schlaf lässt sich nicht erzwingen.',
        ),
        QuizOption(
          text: '„Müde ist unangenehm, aber ich habe solche Tage schon oft geschafft.“',
          feedback: 'Genau. Ehrlich, auf Erfahrung gestützt und ohne zusätzlichen Druck.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: '„Morgen wird ein Desaster.“',
          feedback:
              'Nachts wirken Folgen oft größer, als sie am nächsten Tag sind. Dein Tagebuch kann das prüfen.',
        ),
      ],
    ),
    KnowledgeQuestion(
      prompt: 'Wann ist eine gute Zeit für die Grübelzeit?',
      options: [
        QuizOption(
          text: 'Im Bett, kurz vor dem Einschlafen',
          feedback: 'Im Bett verknüpft sich das Grübeln mit dem Bett. Besser mit Abstand zum Zubettgehen.',
        ),
        QuizOption(
          text: 'Am frühen Abend, einige Stunden vor dem Zubettgehen',
          feedback: 'Genau. So bekommen die Sorgen einen Platz, bevor du ins Bett gehst.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'Nachts, wenn die Gedanken ohnehin da sind',
          feedback: 'Nachts wirken Sorgen größer und halten wach. Der Parkplatz hilft, sie bis zum Abend warten zu lassen.',
        ),
      ],
    ),
    KnowledgeQuestion(
      prompt: 'Nachts taucht ein Sorgengedanke auf. Was hilft?',
      options: [
        QuizOption(
          text: 'Den Gedanken so lange durchdenken, bis er gelöst ist',
          feedback: 'Nachts löst man selten etwas. Meist wird man nur wacher.',
        ),
        QuizOption(
          text: 'Den Gedanken bemerken, auf den Parkplatz stellen und bei Wachheit aufstehen',
          feedback: 'Genau. So folgst du dem Gedanken nicht die ganze Nacht.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'Den Gedanken mit aller Kraft wegdrücken',
          feedback: 'Wegdrücken macht Gedanken oft hartnäckiger. Bemerken und parken ist leichter.',
        ),
      ],
    ),
  ],
  dailyTask: DailyTask(
    title: 'Erste Grübelzeit',
    instruction:
        'Nimm dir heute am frühen Abend 15 Minuten. Schreib auf, was dich beschäftigt, und notiere zu jedem Punkt einen kleinen nächsten Schritt.',
  ),
  takeaways: [
    'Gedanken sind keine Tatsachen. Eine hilfreiche Sicht ist ehrlich und macht weniger Druck.',
    'Dein Tagebuch zeigt, wie es dir nach kürzeren Nächten wirklich ging.',
    'Eine feste Grübelzeit am frühen Abend gibt Sorgen einen Platz außerhalb der Nacht.',
  ],
  sources: [harvey2002, carneyWaters2006, awmf2025, riemann2023],
);
