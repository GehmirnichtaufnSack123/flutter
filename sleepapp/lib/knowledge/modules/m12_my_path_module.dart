import '../knowledge_model.dart';
import 'course_sources.dart';
import 'm1_welcome_module.dart';

/// Ab so vielen richtigen Antworten im Abschlussquiz gibt es den
/// Lernnachweis. Wie im früheren Lernbereich: 6 von 8.
const finalQuizPassingScore = 6;

/// Abschlussquiz über den ganzen Kurs: je eine Frage zu den wichtigsten
/// Werkzeugen.
const finalQuizQuestions = [
  KnowledgeQuestion(
    prompt:
        'Lea lag 8 Stunden im Bett und hat davon 6 Stunden geschlafen. Wie hoch ist ihre Schlafeffizienz?',
    options: [
      QuizOption(text: '60 %', feedback: '6 geteilt durch 8 ergibt 75 %.'),
      QuizOption(
        text: '75 %',
        feedback: 'Genau: geschlafene Zeit geteilt durch Zeit im Bett.',
        isCorrect: true,
        mood: OwlMood.pleased,
      ),
      QuizOption(text: '133 %', feedback: 'Hier wurde andersherum gerechnet. Richtig ist 6 geteilt durch 8, also 75 %.'),
    ],
  ),
  KnowledgeQuestion(
    prompt: 'Was senkt den Schlafdruck für die nächste Nacht?',
    options: [
      QuizOption(
        text: 'Ein Nickerchen am Nachmittag',
        feedback: 'Genau. Jedes Nickerchen baut Schlafdruck ab, der am Abend fehlt.',
        isCorrect: true,
        mood: OwlMood.pleased,
      ),
      QuizOption(
        text: 'Zur festen Zeit aufstehen',
        feedback: 'Eine feste Aufstehzeit hilft, Schlafdruck bis zum Abend aufzubauen.',
      ),
      QuizOption(
        text: 'Ein Spaziergang im Tageslicht',
        feedback: 'Bewegung und Licht machen wacher, senken aber den Schlafdruck nicht.',
      ),
    ],
  ),
  KnowledgeQuestion(
    prompt: 'Wie wird dein Bettzeit-Ziel im Schlaffenster festgelegt?',
    options: [
      QuizOption(
        text: 'Immer auf acht Stunden',
        feedback: 'Das Ziel richtet sich nach deinem eigenen Schlaf, nicht nach einer festen Zahl.',
      ),
      QuizOption(
        text: 'Nach deiner durchschnittlichen Schlafdauer, aber nie unter 5 Stunden',
        feedback: 'Genau. Und es ändert sich nur, wenn du im Check-in zustimmst.',
        isCorrect: true,
        mood: OwlMood.pleased,
      ),
      QuizOption(
        text: 'So kurz wie möglich, damit der Schlaf schneller dichter wird',
        feedback: 'Zu kurz wäre nicht sicher. Darum liegt die Untergrenze bei 5 Stunden.',
      ),
    ],
  ),
  KnowledgeQuestion(
    prompt: 'Du liegst nachts wach und bist nicht schläfrig. Was hilft?',
    options: [
      QuizOption(
        text: 'Liegen bleiben und den Schlaf erzwingen',
        feedback: 'Schlaf lässt sich nicht erzwingen. Wachliegen verknüpft das Bett mit Wachsein.',
      ),
      QuizOption(
        text: 'Im Bett das Handy nehmen, bis du müde wirst',
        feedback: 'Licht und Inhalte halten wach, und das Bett wird zum Ort für Bildschirm.',
      ),
      QuizOption(
        text: 'Aufstehen, etwas Ruhiges tun und bei Schläfrigkeit zurück ins Bett',
        feedback: 'Genau. So bleibt das Bett ein Ort für Schlaf.',
        isCorrect: true,
        mood: OwlMood.pleased,
      ),
    ],
  ),
  KnowledgeQuestion(
    prompt: 'Du bist tagsüber so müde, dass dir beim Lesen die Augen zufallen. Was ist richtig?',
    options: [
      QuizOption(
        text: 'Nicht selbst Auto fahren und es im Check-in ansprechen',
        feedback: 'Genau. Sicherheit geht vor, und die Bettzeit kann dann verlängert werden.',
        isCorrect: true,
        mood: OwlMood.pleased,
      ),
      QuizOption(
        text: 'Mit viel Kaffee weitermachen wie bisher',
        feedback: 'Koffein überdeckt Müdigkeit nur teilweise. Bei starker Müdigkeit ist Vorsicht wichtiger.',
      ),
      QuizOption(
        text: 'Das Schlaffenster sofort ganz abbrechen',
        feedback: 'Meist reicht eine längere Bettzeit. Darüber entscheidest du im Check-in.',
      ),
    ],
  ),
  KnowledgeQuestion(
    prompt: 'Was ist eine Grübelzeit?',
    options: [
      QuizOption(
        text: 'Zeit im Bett, um den Tag noch einmal durchzugehen',
        feedback: 'Im Bett verknüpft sich das Grübeln mit dem Bett. Die Grübelzeit liegt früher am Abend.',
      ),
      QuizOption(
        text: 'Feste Zeit am frühen Abend, in der du Sorgen aufschreibst und nächste Schritte planst',
        feedback: 'Genau. So bekommen Sorgen einen Platz außerhalb der Nacht.',
        isCorrect: true,
        mood: OwlMood.pleased,
      ),
      QuizOption(
        text: 'Die Zeit nachts, in der man wach liegt',
        feedback: 'Nachts sollen Sorgen eher auf den Parkplatz und bis zur Grübelzeit warten.',
      ),
    ],
  ),
  KnowledgeQuestion(
    prompt: 'Wie wirkt ein Glas Wein am Abend auf den Schlaf?',
    options: [
      QuizOption(
        text: 'Es macht den Schlaf insgesamt tiefer',
        feedback: 'Zu Beginn vielleicht schläfriger, aber die zweite Nachthälfte wird oft unruhiger.',
      ),
      QuizOption(
        text: 'Es erleichtert vielleicht das Einschlafen, stört aber die zweite Nachthälfte',
        feedback: 'Genau. Als Einschlafhilfe taugt Alkohol nicht.',
        isCorrect: true,
        mood: OwlMood.pleased,
      ),
      QuizOption(
        text: 'Es hat keinen Einfluss',
        feedback: 'Doch, Alkohol verändert den Schlaf deutlich.',
      ),
    ],
  ),
  KnowledgeQuestion(
    prompt: 'Nach dem Kurs hast du wieder ein paar schlechte Nächte. Was tust du zuerst?',
    options: [
      QuizOption(
        text: 'Früher ins Bett gehen, um Schlaf nachzuholen',
        feedback: 'Das ist ein alter Ausgleichsversuch und kann das Problem wieder festigen.',
      ),
      QuizOption(
        text: 'Ruhig bleiben, Aufstehzeit halten und auf die Erste-Hilfe-Karte schauen',
        feedback: 'Genau. Ein paar schlechte Nächte sind noch kein Rückfall.',
        isCorrect: true,
        mood: OwlMood.pleased,
      ),
      QuizOption(
        text: 'Sofort ein Schlafmittel nehmen',
        feedback: 'Über Schlafmittel entscheidest du mit deiner Ärztin oder deinem Arzt. Zuerst helfen die Werkzeuge aus dem Kurs.',
      ),
    ],
  ),
];

/// M12 Mein Weg und Abschluss: vorher und jetzt, Rückblick auf die Ziele,
/// Abschlussquiz mit Lernnachweis und wie es weitergeht.
// Quellen: van Straten et al. 2018; AWMF S3 Insomnie 2025; Riemann et al.
// 2023; Edinger et al. 2021.
const myPathModule = KnowledgeModule(
  id: 'm12-my-path',
  title: 'Mein Weg und Abschluss',
  subtitle: 'Was sich verändert hat – und wie es weitergeht',
  estimatedMinutes: 15,
  slides: [
    KnowledgeSlide(
      title: 'Vorher und jetzt',
      paragraphs: [
        'Du bist am Ende des Kurses angekommen. Zeit für einen ehrlichen Vergleich: Wie sahen deine Nächte in der Ausgangswoche aus, und wie sehen sie jetzt aus?',
        'Nicht jede Zahl muss sich verbessert haben. Schlaf verändert sich oft in kleinen Schritten, und manches zeigt sich erst nach dem Kurs.',
      ],
      owl: OwlLine(
        'Was auch immer die Zahlen zeigen: Du hast über Wochen drangeblieben. Das ist schon viel.',
        mood: OwlMood.pleased,
      ),
      activity: DiaryInsightActivity(
        kind: DiaryInsightKind.beforeAfter,
        title: 'Deine Nächte vorher und jetzt',
        instruction: 'Vergleiche deine Ausgangswoche mit den letzten sieben Nächten.',
        learningGoal:
            'Du siehst an deinen eigenen Daten, was sich seit dem Kursbeginn verändert hat.',
        fallback:
            'Für den Vergleich braucht es mindestens drei Nächte in der Ausgangswoche und drei in der letzten Woche. Trag weiter ein, dann kannst du den Vergleich hier jederzeit ansehen.',
      ),
    ),
    KnowledgeSlide(
      title: 'Deine Ziele',
      paragraphs: [
        'Am Anfang hast du dir Ziele gesetzt. Schau, wo du bei jedem heute stehst. Es gibt keine falsche Antwort.',
      ],
      owl: OwlLine(
        'Auch ein Ziel, das noch offen ist, zeigt dir, woran du weiter arbeiten kannst.',
        mood: OwlMood.encouraging,
      ),
      activity: GoalsReviewActivity(
        title: 'Rückblick auf deine Ziele',
        instruction: 'Sag zu jedem Ziel, wie es heute aussieht.',
        learningGoal:
            'Du kannst einschätzen, welche deiner Ziele du erreicht hast und woran du weiter arbeiten willst.',
        goals: welcomeGoalOptions,
        answers: [
          GoalAnswer(
            label: 'Schon besser',
            reply:
                'Das freut mich sehr. Überleg kurz, was dabei am meisten geholfen hat. Genau das gehört auf deine Erste-Hilfe-Karte.',
          ),
          GoalAnswer(
            label: 'Teilweise',
            reply:
                'Ein Teilerfolg ist ein Erfolg. Viele merken die volle Wirkung erst in den Wochen nach dem Kurs, wenn sie dranbleiben.',
          ),
          GoalAnswer(
            label: 'Noch nicht',
            reply:
                'Danke für deine Ehrlichkeit. Das ist kein Scheitern. Bleib bei den Werkzeugen, die dir am ehesten liegen, und sprich mit deiner Ärztin oder deinem Arzt, wenn es dich weiter belastet.',
          ),
        ],
      ),
    ),
    KnowledgeSlide(
      title: 'Abschlussquiz',
      paragraphs: [
        'Zum Schluss ein kurzes Quiz über den ganzen Kurs. Es ist keine Prüfung: Nach jeder Antwort siehst du eine Erklärung, und du kannst es so oft wiederholen, wie du magst.',
        'Ab $finalQuizPassingScore von 8 richtigen Antworten bekommst du einen persönlichen Lernnachweis. Er erscheint auch in der Kursübersicht.',
      ],
      owl: OwlLine(
        'Lass dir Zeit. Die Erklärungen sind genauso wichtig wie die Antworten.',
        mood: OwlMood.encouraging,
      ),
      activity: FinalQuizActivity(
        title: 'Abschlussquiz',
        instruction: 'Beantworte alle Fragen und tippe dann auf „Auswerten“.',
        learningGoal:
            'Du kannst die wichtigsten Werkzeuge aus dem Kurs benennen und anwenden.',
        hint: 'Wenn du unsicher bist: Denk an Schlafdruck, Bett nur zum Schlafen und Sicherheit zuerst.',
        questions: finalQuizQuestions,
        passingScore: finalQuizPassingScore,
      ),
    ),
    KnowledgeSlide(
      title: 'Wie es weitergeht',
      paragraphs: [
        'Der Kurs endet, die Werkzeuge bleiben. Halte deine Aufstehzeit, geh erst bei Schläfrigkeit ins Bett und nutz die Wochen-Check-ins, solange dein Schlaffenster läuft. So kann dein Bettzeit-Ziel weiter wachsen, bis es zu dir passt.',
        'Das Tagebuch kannst du weiterführen oder pausieren. In schwierigen Phasen hilft es, wieder einzutragen.',
        'Wenn deine Schlafprobleme anhalten oder dich stark belasten, sprich mit deiner Ärztin oder deinem Arzt. Eine KVT-I mit therapeutischer Begleitung ist dann ein guter nächster Schritt, und dein Tagebuch ist dafür eine wertvolle Grundlage.',
      ],
      owl: OwlLine(
        'Es war schön, dich zu begleiten. Ich bin weiter da, wenn du einen Check-in machen magst.',
        mood: OwlMood.pleased,
      ),
      example: KnowledgeExample(
        situation:
            'Jonas, Mara und Helga sind am Ende des Kurses angekommen. Jede und jeder hat etwas anderes mitgenommen.',
        solutionSteps: [
          'Jonas hält seine Aufstehzeit auch am Wochenende und hat sein Bettzeit-Ziel auf 6 Stunden 45 Minuten verlängert.',
          'Mara nutzt die Grübelzeit um 18:30 Uhr. Nachts parkt sie Gedanken, statt ihnen zu folgen.',
          'Helga geht später ins Bett, trinkt ihren Kaffee mittags und hat ihre Erste-Hilfe-Karte an den Kühlschrank geheftet.',
        ],
      ),
    ),
  ],
  questions: [
    KnowledgeQuestion(
      prompt: 'Wie geht es mit deinem Schlaffenster nach dem Kurs weiter?',
      options: [
        QuizOption(
          text: 'Es endet automatisch mit dem Kurs',
          feedback: 'Das Schlaffenster läuft, bis du es selbst pausierst oder änderst.',
        ),
        QuizOption(
          text: 'In den Wochen-Check-ins entscheidest du weiter, ob es wachsen darf',
          feedback: 'Genau. So kann es weiter wachsen, bis es zu dir passt.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'SleepAI verlängert es selbstständig',
          feedback: 'SleepAI ändert dein Bettzeit-Ziel nie von selbst. Du entscheidest.',
        ),
      ],
    ),
    KnowledgeQuestion(
      prompt: 'Ein Ziel aus dem Kursbeginn ist noch nicht erreicht. Was heißt das?',
      options: [
        QuizOption(
          text: 'Der Kurs ist gescheitert',
          feedback: 'Viele merken die volle Wirkung erst nach dem Kurs. Ein offenes Ziel zeigt, woran du weiter arbeiten kannst.',
        ),
        QuizOption(
          text: 'Es zeigt, woran du weiter arbeiten kannst – und wann Hilfe sinnvoll ist',
          feedback: 'Genau. Bleib dran, und hol dir Unterstützung, wenn es dich weiter belastet.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'Du solltest das Ziel einfach vergessen',
          feedback: 'Dein Ziel war dir wichtig. Es lohnt sich, es im Blick zu behalten.',
        ),
      ],
    ),
    KnowledgeQuestion(
      prompt: 'Wofür ist der Lernnachweis gedacht?',
      options: [
        QuizOption(
          text: 'Als persönliche Erinnerung an das, was du gelernt hast',
          feedback: 'Genau. Er ist kein Therapie- oder Qualifikationsnachweis.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'Als Nachweis einer abgeschlossenen Therapie',
          feedback: 'Der Kurs ersetzt keine Therapie. Der Nachweis ist eine persönliche Erinnerung.',
        ),
        QuizOption(
          text: 'Als Voraussetzung für die Wochen-Check-ins',
          feedback: 'Die Check-ins stehen dir unabhängig vom Quiz offen.',
        ),
      ],
    ),
  ],
  dailyTask: DailyTask(
    title: 'Dein nächster Schritt',
    instruction:
        'Such dir ein Werkzeug aus dem Kurs aus, das du in den nächsten vier Wochen beibehalten willst, und schreib es auf deine Erste-Hilfe-Karte.',
  ),
  takeaways: [
    'Veränderungen im Schlaf kommen oft in kleinen Schritten, auch nach dem Kurs.',
    'Aufstehzeit, Schläfrigkeit als Signal und die Check-ins bleiben deine wichtigsten Werkzeuge.',
    'Wenn Schlafprobleme anhalten oder stark belasten, ist ärztliche Hilfe ein guter nächster Schritt.',
  ],
  sources: [vanStraten2018, awmf2025, riemann2023, edinger2021],
);
