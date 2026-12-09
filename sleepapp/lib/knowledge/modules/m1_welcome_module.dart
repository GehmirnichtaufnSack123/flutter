import '../knowledge_model.dart';

/// M1 Willkommen: Elli stellt sich vor, Ablauf des Kurses, Nachttyp und
/// Ziele (gespeichert für die Check-ins und M12), Sicherheitscheck und die
/// Frage nach dem Vorlesen (Standard aus, bis man zustimmt).
const welcomeModule = KnowledgeModule(
  id: 'm1-welcome',
  title: 'Willkommen',
  subtitle: 'Elli stellt sich vor, und du erfährst, wie der Kurs abläuft',
  estimatedMinutes: 8,
  slides: [
    KnowledgeSlide(
      title: 'Schön, dass du da bist',
      paragraphs: [
        // Quelle: AWMF S3 Insomnie 2025 und Riemann et al. 2023 (Europäische
        // Leitlinie): KVT-I ist die Behandlung der ersten Wahl.
        'Dieser Kurs folgt der kognitiven Verhaltenstherapie für Insomnie, kurz KVT-I. Die deutsche und die europäische Leitlinie empfehlen sie als erste Behandlung bei anhaltenden Schlafproblemen, noch vor Schlafmitteln.',
        'Ich bin Elli. Ich erkläre dir, was hinter den einzelnen Schritten steckt, schaue mit dir auf deine Einträge und erinnere dich daran, dass schlechte Nächte dazugehören. Eine ärztliche Behandlung ersetze ich nicht.',
        'Du gehst in deinem eigenen Tempo vor. Es gibt keine Fristen und nichts, was du verlieren kannst.',
      ],
      owl: OwlLine(
        'Hallo, ich bin Elli. Ich begleite dich durch diesen Kurs, Schritt für Schritt.',
        mood: OwlMood.pleased,
        simpler: OwlLine(
          'Kurz gesagt: Du lernst hier, wie du deinen Schlaf selbst wieder in Gang bringst. Ich helfe dir dabei.',
        ),
      ),
      ask: OwlAsk(
        prompt: OwlLine(
          'Soll ich dir meine Sätze vorlesen? Das kannst du jederzeit über den Lautsprecher-Knopf oder in den Einstellungen ändern.',
          mood: OwlMood.curious,
        ),
        choices: [
          OwlChoice(
            label: 'Ja, bitte vorlesen',
            reply: OwlLine(
              'Gern. Ich lese ab jetzt vor. Der Text bleibt trotzdem immer sichtbar.',
              mood: OwlMood.pleased,
            ),
            effect: OwlEffect.readAloudOn,
          ),
          OwlChoice(
            label: 'Nein, ich lese selbst',
            reply: OwlLine('In Ordnung. Ich bleibe beim Text.'),
            effect: OwlEffect.readAloudOff,
          ),
        ],
      ),
    ),
    KnowledgeSlide(
      title: 'So funktioniert der Kurs',
      paragraphs: [
        'Der Kurs folgt dem Ablauf einer KVT-I. Zuerst beobachtest du deinen Schlaf eine Weile mit dem Schlaftagebuch. Dann verstehst du, wie Schlaf funktioniert und warum Schlafprobleme bleiben. Danach planst du, wenn es für dich passt, dein persönliches Schlaffenster. Werkzeuge für Gedanken, Entspannung und Gewohnheiten kommen begleitend dazu.',
        'Neue Schritte öffnen sich über deine Einträge im Schlaftagebuch. Das hat einen Grund: Viele Schritte bauen auf deinen eigenen Nächten auf, und manche Veränderungen brauchen ein paar Tage, bis sie sich zeigen.',
        'Zwischendurch schauen wir in kurzen Check-ins gemeinsam auf deine Woche. Wenn du ein paar Tage nichts einträgst, passiert nichts Schlimmes. Du machst einfach dort weiter, wo du warst.',
      ],
      owl: OwlLine(
        'Der Kurs geht in deinem Tempo. Neue Schritte öffnen sich, sobald deine Einträge dafür reichen.',
        simpler: OwlLine(
          'Du trägst jeden Morgen kurz deine Nacht ein. Dadurch öffnen sich nach und nach die nächsten Schritte.',
        ),
      ),
      activity: TimelineActivity(
        title: 'Dein Weg durch den Kurs',
        instruction: 'Geh die Abschnitte nacheinander durch.',
        learningGoal:
            'Du weißt, in welcher Reihenfolge der Kurs vorgeht und warum das Tagebuch am Anfang steht.',
        hint:
            'Jeder Abschnitt baut auf dem vorigen auf. Das Schlaffenster zum Beispiel braucht deine Daten aus dem Beobachten.',
        phases: [
          TimelinePhase(
            label: 'Beobachten',
            explanation:
                'Etwa ein bis zwei Wochen trägst du jeden Morgen deine Nacht ein.',
            example: 'Morgens nach dem Aufstehen, in weniger als einer Minute.',
          ),
          TimelinePhase(
            label: 'Verstehen',
            explanation:
                'Du lernst, wie Schlafdruck und innere Uhr zusammenspielen und was Schlafprobleme am Laufen hält.',
            example:
                'Warum ein langes Nickerchen das Einschlafen am Abend schwerer machen kann.',
          ),
          TimelinePhase(
            label: 'Schlaffenster',
            explanation:
                'Mit deinen eigenen Daten planst du feste Zeiten für das Bett. Das ist ein zentraler Baustein der KVT-I, passt aber nicht für alle. Das klären wir vorher gemeinsam.',
            example:
                'Zum Beispiel jeden Tag um 6:30 Uhr aufstehen und nicht vor 0:15 Uhr ins Bett gehen.',
          ),
          TimelinePhase(
            label: 'Werkzeuge',
            explanation:
                'Begleitend kommen Übungen gegen Grübeln, zur Entspannung und für gute Gewohnheiten dazu.',
            example: 'Eine feste Sorgenzeit am frühen Abend.',
          ),
          TimelinePhase(
            label: 'Dranbleiben',
            explanation:
                'Am Ende hältst du fest, was dir geholfen hat, und planst für schwierige Phasen vor.',
            example: 'Eine persönliche Erste-Hilfe-Karte für schlechte Wochen.',
          ),
        ],
      ),
    ),
    KnowledgeSlide(
      title: 'Welche Nacht kennst du?',
      paragraphs: [
        'Schlafprobleme sehen nicht bei allen gleich aus. Manche liegen abends lange wach, andere wachen nachts auf oder viel zu früh am Morgen. Oft kommt einiges zusammen.',
        'Wähle aus, was du kennst. Ich greife das im Kurs wieder auf, zum Beispiel bei passenden Tipps in den Check-ins.',
      ],
      owl: OwlLine(
        'Erzähl mir ein bisschen von deinen Nächten. Du darfst gern mehreres auswählen.',
        mood: OwlMood.curious,
      ),
      activity: ProfileChoiceActivity(
        kind: ProfileKind.nightTypes,
        title: 'Deine Nächte',
        instruction: 'Tippe an, was auf dich zutrifft.',
        learningGoal:
            'Du erkennst, welche Art von Schlafproblem bei dir im Vordergrund steht, und weißt, wo der Kurs dafür ansetzt.',
        hint:
            'Denk an die letzten zwei, drei Wochen, nicht an eine einzelne Nacht.',
        options: [
          ProfileOption(
            id: 'falling-asleep',
            label: 'Ich liege abends lange wach',
            explanation:
                'Beim Einschlafen helfen vor allem genug Schlafdruck und eine ruhige Zeit vor dem Bett. Beides lernst du in Modul 3 und Modul 9 kennen.',
          ),
          ProfileOption(
            id: 'staying-asleep',
            label: 'Ich wache nachts auf und liege wach',
            explanation:
                'Kurze Wachphasen in der Nacht sind normal. Belastend ist langes Wachliegen. Dafür gibt es in Modul 6 eine klare Regel: aufstehen und erst schläfrig zurück ins Bett.',
          ),
          ProfileOption(
            id: 'early-waking',
            label: 'Ich wache morgens viel zu früh auf',
            explanation:
                'Frühes Erwachen hängt oft mit der inneren Uhr zusammen. Licht zur richtigen Tageszeit und eine feste Aufstehzeit spielen dabei eine Rolle, darum geht es in Modul 3 und Modul 5.',
          ),
          ProfileOption(
            id: 'racing-thoughts',
            label: 'Mein Kopf kommt nicht zur Ruhe',
            explanation:
                'Grübeln hält wach. In Modul 8 übst du, Gedanken zu prüfen und ihnen tagsüber einen festen Platz zu geben.',
          ),
          ProfileOption(
            id: 'tired-days',
            label: 'Ich bin tagsüber erschöpft',
            explanation:
                'Erschöpfung am Tag ist bei Schlafproblemen häufig. In Modul 7 geht es darum, wie du gut durch solche Tage kommst. Nickst du ungewollt ein, lass das bitte ärztlich abklären.',
          ),
        ],
      ),
    ),
    KnowledgeSlide(
      title: 'Was möchtest du erreichen?',
      paragraphs: [
        'Ein Ziel hilft beim Dranbleiben, besonders in den ersten Wochen, die anstrengend sein können. Gute Ziele beschreiben, was sich in deinem Alltag ändern soll, und nicht eine bestimmte Zahl an Stunden.',
        'Am Ende des Kurses schauen wir gemeinsam, was sich bei deinen Zielen getan hat.',
      ],
      owl: OwlLine(
        'Was soll sich für dich ändern? Am Ende des Kurses schauen wir gemeinsam darauf.',
        mood: OwlMood.encouraging,
        simpler: OwlLine(
          'Such dir aus, was dir am wichtigsten ist. Eine falsche Wahl gibt es nicht.',
        ),
      ),
      activity: ProfileChoiceActivity(
        kind: ProfileKind.goals,
        title: 'Deine Ziele',
        instruction: 'Wähle ein bis drei Ziele, die dir wichtig sind.',
        learningGoal:
            'Du hast festgehalten, woran du später merkst, dass sich etwas verbessert hat.',
        options: welcomeGoalOptions,
      ),
    ),
    KnowledgeSlide(
      title: 'Kurz zur Sicherheit',
      paragraphs: [
        'Manche Schlafprobleme haben Ursachen, die eine Ärztin oder ein Arzt abklären sollte, zum Beispiel nächtliche Atemaussetzer. Dann hilft ein Kurs allein nicht weiter.',
        'Deine Antworten bleiben auf dieser Seite. SleepAI speichert sie nicht.',
      ],
      owl: OwlLine(
        'Bevor wir starten, schauen wir kurz auf ein paar Warnzeichen. Das dauert nur eine Minute.',
        mood: OwlMood.comforting,
      ),
      // TODO(fachlich): Liste der Warnzeichen mit AWMF S3 Insomnie 2025
      // (Diagnostik, Differenzialdiagnosen) abgleichen.
      activity: SafetyCheckActivity(
        title: 'Warnzeichen',
        instruction:
            'Beantworte jede Frage mit Ja oder Nein. Bei einem Ja erfährst du, warum es wichtig ist.',
        learningGoal:
            'Du weißt, bei welchen Anzeichen du deinen Schlaf ärztlich abklären lassen solltest.',
        items: [
          SafetyItem(
            question:
                'Schnarchst du laut, oder hat jemand bei dir Atemaussetzer im Schlaf bemerkt?',
            reason:
                'Das kann auf eine Schlafapnoe hinweisen. Sie ist gut behandelbar, braucht aber eine ärztliche Untersuchung.',
          ),
          SafetyItem(
            question:
                'Nickst du tagsüber ungewollt ein, etwa beim Lesen, beim Fernsehen oder am Steuer?',
            reason:
                'Starke Tagesschläfrigkeit sollte ärztlich abgeklärt werden. Bis dahin gilt: Fahr nicht Auto, wenn du dich schläfrig fühlst.',
          ),
          SafetyItem(
            question:
                'Spürst du abends oder nachts ein unangenehmes Kribbeln oder einen Bewegungsdrang in den Beinen?',
            reason:
                'Das kann auf ein Restless-Legs-Syndrom hinweisen, das sich gezielt behandeln lässt.',
          ),
          SafetyItem(
            question:
                'Hast du Schmerzen, Atemnot oder eine andere körperliche Beschwerde, die dich nachts wach hält?',
            reason:
                'Dann lohnt es sich, auch die Ursache behandeln zu lassen. Sprich mit deiner Ärztin oder deinem Arzt darüber.',
          ),
          SafetyItem(
            question:
                'Fühlst du dich seit mehr als zwei Wochen fast jeden Tag niedergeschlagen, oder hast du an kaum etwas Freude?',
            reason:
                'Schlafprobleme und gedrückte Stimmung hängen oft zusammen. Eine Ärztin, ein Arzt oder eine Psychotherapeutin kann einschätzen, was dir hilft.',
          ),
          SafetyItem(
            question:
                'Hast du Gedanken, dass das Leben keinen Sinn hat, oder daran, dir etwas anzutun?',
            reason:
                'Danke, dass du ehrlich antwortest. Bitte hol dir heute noch Unterstützung. Die Nummern stehen direkt hier.',
            crisis: true,
          ),
        ],
        allClear:
            'Nichts davon trifft gerade zu. Wenn sich das ändert, sprich mit deiner Ärztin oder deinem Arzt. Bevor du ein Schlaffenster planst, stelle ich dir in Modul 5 noch ein paar genauere Fragen.',
        concern:
            'Mindestens ein Warnzeichen trifft zu. Bitte lass das ärztlich abklären. Mit dem Kurs kannst du trotzdem weitermachen, denn Beobachten und Verstehen schaden nicht. Ob ein Schlaffenster für dich passt, besprichst du am besten vorher mit deiner Ärztin oder deinem Arzt.',
      ),
    ),
  ],
  questions: [
    KnowledgeQuestion(
      prompt: 'Wie öffnen sich die nächsten Schritte im Kurs?',
      options: [
        QuizOption(
          text: 'Über deine Einträge im Schlaftagebuch',
          feedback:
              'Viele Schritte bauen auf deinen eigenen Nächten auf. Deshalb öffnen sie sich über deine Einträge.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'Nach einer festen Anzahl von Tagen, egal was du tust',
          feedback:
              'Es zählt nicht die Zeit allein, sondern deine Einträge. So passt sich der Kurs deinem Tempo an.',
        ),
        QuizOption(
          text: 'Erst, wenn du alle Fragen richtig beantwortet hast',
          feedback:
              'Die Fragen helfen beim Verstehen, mehr nicht. Neue Schritte öffnen sich über das Schlaftagebuch.',
        ),
      ],
    ),
    KnowledgeQuestion(
      prompt: 'Du hast fünf Tage lang nichts eingetragen. Was passiert?',
      options: [
        QuizOption(
          text: 'Bereits geöffnete Schritte werden wieder gesperrt',
          feedback:
              'Was einmal offen ist, bleibt offen. Der Kurs bestraft keine Pausen.',
        ),
        QuizOption(
          text: 'Du machst einfach dort weiter, wo du warst',
          feedback:
              'Lücken sind kein Problem. Schritte, die schon offen waren, bleiben offen.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'Du musst den Kurs von vorn beginnen',
          feedback:
              'Dein Fortschritt bleibt gespeichert. Du machst dort weiter, wo du aufgehört hast.',
        ),
      ],
    ),
    KnowledgeQuestion(
      prompt: 'Wann ist eine ärztliche Abklärung besonders wichtig?',
      options: [
        QuizOption(
          text: 'Wenn du eine Nacht schlecht geschlafen hast',
          feedback:
              'Einzelne schlechte Nächte kennt fast jeder. Sie sind für sich allein kein Warnzeichen.',
        ),
        QuizOption(
          text: 'Nur wenn du Schlafmittel nimmst',
          feedback:
              'Auch ohne Schlafmittel gibt es Warnzeichen, die eine Abklärung brauchen, etwa Atemaussetzer im Schlaf.',
        ),
        QuizOption(
          text:
              'Bei lautem Schnarchen mit Atemaussetzern oder ungewolltem Einnicken am Tag',
          feedback:
              'Beides kann auf eine Erkrankung hinweisen, die eine Untersuchung braucht.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
      ],
    ),
  ],
  dailyTask: DailyTask(
    title: 'Morgen früh: dein erster Eintrag',
    instruction:
        'Trag morgen nach dem Aufstehen deine Nacht im Schlaftagebuch ein. Schätzen reicht, und es dauert weniger als eine Minute.',
  ),
  takeaways: [
    'Der Kurs folgt der kognitiven Verhaltenstherapie für Insomnie (KVT-I), die Leitlinien als erste Behandlung bei anhaltenden Schlafproblemen empfehlen.',
    'Neue Schritte öffnen sich über dein Schlaftagebuch. Pausen sind erlaubt, und nichts wird wieder gesperrt.',
    'Bei Warnzeichen wie Atemaussetzern oder ungewolltem Einnicken lässt du deinen Schlaf ärztlich abklären.',
  ],
  sources: [
    KnowledgeSource(
      citation:
          'AWMF (2025): Leitlinie „Insomnie bei Erwachsenen“ – Update 2025, S3, AWMF-Register-Nr. 063-003, Version 2.0.',
      url: 'https://www.awmf.org/aktuelles/awmf-aktuell/insomnie-bei-erwachsenen',
    ),
    KnowledgeSource(
      citation:
          'Riemann et al. (2023): The European Insomnia Guideline: An update on the diagnosis and treatment of insomnia 2023. J Sleep Res 32(6), e14035.',
      url: 'https://doi.org/10.1111/jsr.14035',
    ),
    KnowledgeSource(
      citation:
          'Edinger et al. (2021): Behavioral and psychological treatments for chronic insomnia disorder in adults: an American Academy of Sleep Medicine clinical practice guideline. J Clin Sleep Med.',
      url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC7853203/',
    ),
  ],
);

/// Die Ziele aus M1. M12 greift sie im Rückblick wieder auf; die Ids
/// werden gespeichert und dürfen sich nicht ändern.
const welcomeGoalOptions = [
  ProfileOption(
    id: 'fall-asleep-easier',
    label: 'Leichter einschlafen',
    explanation:
        'Daran erkennst du es später: Deine geschätzte Einschlafdauer im Tagebuch wird kürzer.',
  ),
  ProfileOption(
    id: 'less-awake-at-night',
    label: 'Nachts weniger wach liegen',
    explanation:
        'Daran erkennst du es später: Die Wachzeit in der Nacht im Tagebuch wird kürzer.',
  ),
  ProfileOption(
    id: 'feel-rested',
    label: 'Erholter in den Tag starten',
    explanation:
        'Daran erkennst du es später: Deine Bewertung der Erholung im Tagebuch steigt.',
  ),
  ProfileOption(
    id: 'less-worry',
    label: 'Weniger Sorgen um den Schlaf',
    explanation:
        'Daran erkennst du es später: Eine schlechte Nacht bringt dich weniger aus der Ruhe. Darüber sprechen wir in den Check-ins.',
  ),
  ProfileOption(
    id: 'more-energy',
    label: 'Tagsüber mehr Energie',
    explanation:
        'Daran erkennst du es später: Du schaffst im Alltag wieder mehr von dem, was dir wichtig ist. Auch darauf schauen wir in den Check-ins.',
  ),
  ProfileOption(
    id: 'without-sleeping-pills',
    label: 'Ohne Schlafmittel auskommen',
    // TODO(fachlich): Aussage zur Unterstützung beim Absetzen mit AWMF S3 2025 abgleichen.
    explanation:
        'Bitte setz Schlafmittel nicht auf eigene Faust ab. Sprich mit deiner Ärztin oder deinem Arzt darüber, wie du sie begleitet verringern kannst. Die KVT-I kann dich dabei unterstützen.',
  ),
];
