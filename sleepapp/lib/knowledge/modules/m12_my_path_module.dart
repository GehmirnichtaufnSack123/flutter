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
        'Helga lag 8 Stunden im Bett und hat davon 6 Stunden geschlafen. Wie hoch ist ihre Schlafeffizienz?',
    options: [
      QuizOption(text: '60 %', feedback: '6 geteilt durch 8 ergibt 75 %.'),
      QuizOption(
        text: '75 %',
        feedback: 'Du teilst die geschlafene Zeit durch die Zeit im Bett.',
        isCorrect: true,
        mood: OwlMood.pleased,
      ),
      QuizOption(text: '133 %', feedback: 'Hier wurde andersherum gerechnet. 6 geteilt durch 8 ergibt 75 %.'),
    ],
  ),
  KnowledgeQuestion(
    prompt: 'Was senkt den Schlafdruck für die nächste Nacht?',
    options: [
      QuizOption(
        text: 'Ein Nickerchen am Nachmittag',
        feedback: 'Was du nachmittags schläfst, fehlt dir am Abend.',
        isCorrect: true,
        mood: OwlMood.pleased,
      ),
      QuizOption(
        text: 'Zur festen Zeit aufstehen',
        feedback: 'Damit hast du am Abend eher genug Schlafdruck.',
      ),
      QuizOption(
        text: 'Ein Spaziergang im Tageslicht',
        feedback: 'Davon wirst du etwas wacher, aber der Schlafdruck bleibt erhalten.',
      ),
    ],
  ),
  KnowledgeQuestion(
    prompt: 'Wie wird das Bettzeit-Ziel im Schlaffenster festgelegt?',
    options: [
      QuizOption(
        text: 'Immer auf acht Stunden',
        feedback: 'Es richtet sich nach deinem eigenen Schlaf. Eine feste Zahl für alle gibt es nicht.',
      ),
      QuizOption(
        text: 'Nach deiner durchschnittlichen Schlafdauer, aber nie unter 5 Stunden',
        feedback: 'Und es ändert sich nur, wenn du im Check-in zustimmst.',
        isCorrect: true,
        mood: OwlMood.pleased,
      ),
      QuizOption(
        text: 'So kurz wie möglich, dann wirkt es schneller',
        feedback: 'Das wäre nicht sicher. Deshalb geht es nie unter 5 Stunden.',
      ),
    ],
  ),
  KnowledgeQuestion(
    prompt: 'Du liegst nachts schon länger wach und bist nicht schläfrig. Was hilft?',
    options: [
      QuizOption(
        text: 'Liegen bleiben und dich aufs Einschlafen konzentrieren',
        feedback: 'Je mehr du dich anstrengst, desto wacher wirst du meist.',
      ),
      QuizOption(
        text: 'Im Bett aufs Handy schauen, bis dir die Augen zufallen',
        feedback: 'Damit übst du wieder, im Bett wach zu sein.',
      ),
      QuizOption(
        text: 'Aufstehen, etwas Ruhiges tun und erst schläfrig zurück ins Bett',
        feedback: 'So verbindet dein Kopf das Bett nach und nach wieder mit Schlaf.',
        isCorrect: true,
        mood: OwlMood.pleased,
      ),
    ],
  ),
  KnowledgeQuestion(
    prompt: 'Dir fallen tagsüber beim Lesen die Augen zu. Was ist jetzt wichtig?',
    options: [
      QuizOption(
        text: 'Nicht selbst Auto fahren und es im Check-in angeben',
        feedback: 'Sicherheit geht vor. Passiert es öfter, sprich auch mit deiner Ärztin oder deinem Arzt.',
        isCorrect: true,
        mood: OwlMood.pleased,
      ),
      QuizOption(
        text: 'Mit viel Kaffee weitermachen wie bisher',
        feedback: 'Koffein kann eine Weile wacher machen, aber den Schlaf ersetzt es nicht.',
      ),
      QuizOption(
        text: 'Den ganzen Kurs abbrechen',
        feedback: 'Das ist meist nicht nötig. Oft hilft es schon, mehr Zeit im Bett einzuplanen. Das geht im Check-in.',
      ),
    ],
  ),
  KnowledgeQuestion(
    prompt: 'Was ist eine Grübelzeit?',
    options: [
      QuizOption(
        text: 'Zeit im Bett, um den Tag noch einmal durchzugehen',
        feedback: 'Im Bett würdest du damit das Grübeln üben. Die Grübelzeit liegt früher am Abend.',
      ),
      QuizOption(
        text: 'Feste Zeit am frühen Abend, in der du Sorgen und nächste Schritte aufschreibst',
        feedback: 'So haben deine Sorgen schon Zeit bekommen, bevor du ins Bett gehst.',
        isCorrect: true,
        mood: OwlMood.pleased,
      ),
      QuizOption(
        text: 'Die Zeit nachts, in der man wach liegt',
        feedback: 'Nachts reicht ein Stichwort auf dem Zettel. Um den Rest kümmerst du dich am nächsten Tag.',
      ),
    ],
  ),
  KnowledgeQuestion(
    prompt: 'Wie wirkt Alkohol am Abend auf den Schlaf?',
    options: [
      QuizOption(
        text: 'Er macht den Schlaf insgesamt tiefer',
        feedback: 'Müde macht er vielleicht. Der Schlaf danach wird aber oft unruhiger.',
      ),
      QuizOption(
        text: 'Er kann müde machen, stört aber oft den Schlaf danach',
        feedback: 'Deshalb ist Alkohol als Einschlafhilfe nicht geeignet.',
        isCorrect: true,
        mood: OwlMood.pleased,
      ),
      QuizOption(
        text: 'Er hat keinen Einfluss',
        feedback: 'Doch. Schon etwa zwei Getränke verkürzen den Traumschlaf.',
      ),
    ],
  ),
  KnowledgeQuestion(
    prompt: 'Nach dem Kurs hast du wieder ein paar schlechte Nächte. Was tust du zuerst?',
    options: [
      QuizOption(
        text: 'Früher ins Bett gehen, um Schlaf nachzuholen',
        feedback: 'Das ist eine der alten Gewohnheiten. Dann liegst du wahrscheinlich wieder länger wach.',
      ),
      QuizOption(
        text: 'Bei der Aufstehzeit bleiben und auf die Erste-Hilfe-Karte schauen',
        feedback: 'Dort steht, was dir schon einmal geholfen hat.',
        isCorrect: true,
        mood: OwlMood.pleased,
      ),
      QuizOption(
        text: 'Sofort ein Schlafmittel nehmen',
        feedback: 'Darüber entscheidest du am besten mit deiner Ärztin oder deinem Arzt. Nach ein paar Nächten reicht meist das, was du im Kurs gelernt hast.',
      ),
    ],
  ),
];

/// M12 Mein Weg und Abschluss: vorher und jetzt, Rückblick auf die Ziele,
/// Abschlussquiz mit Lernnachweis und wie es weitergeht.
// Quellen: van der Zweerde et al. 2019 (Langzeitwirkung); AWMF S3 Insomnie
// 2025; Riemann et al. 2023; Edinger et al. 2021.
const myPathModule = KnowledgeModule(
  id: 'm12-my-path',
  title: 'Mein Weg und Abschluss',
  subtitle: 'Was sich verändert hat und wie es weitergeht',
  estimatedMinutes: 16,
  slides: [
    KnowledgeSlide(
      title: 'Vorher und jetzt',
      paragraphs: [
        'Du bist am Ende des Kurses angekommen. Zeit für einen ehrlichen Vergleich: Wie sahen deine Nächte in der Ausgangswoche aus, und wie sehen sie jetzt aus?',
        'Vielleicht siehst du eine deutliche Veränderung, vielleicht nur eine kleine. Auch eine einzelne schwierige Woche kann den Vergleich verschieben, wenn du zum Beispiel krank warst.',
        'Und nicht alles steht in den Zahlen. Vielleicht ärgerst du dich nachts weniger als früher oder kommst besser durch müde Tage.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Du hast es bis zum Ende geschafft.',
            OwlLine(
              'Das ist unser letztes Modul. Du bist wirklich bis hierher drangeblieben, über viele Wochen und bestimmt auch durch ein paar schwierige Nächte. Darauf darfst du stolz sein.',
              mood: OwlMood.pleased,
            ),
          ),
          TalkSection(
            'Wie waren deine Nächte damals, wie sind sie heute?',
            OwlLine(
              'Lass uns zusammen zurückschauen. Unten siehst du deine Ausgangswoche neben deinen letzten sieben Nächten. Schau erst einmal in Ruhe, ohne es gleich zu bewerten.',
              mood: OwlMood.curious,
            ),
          ),
          TalkSection(
            'Vielleicht viel, vielleicht nur ein wenig.',
            OwlLine(
              'Bei manchen hat sich viel getan, bei anderen nur ein wenig. Und wenn du letzte Woche krank warst oder viel Stress hattest, sieht man das natürlich auch. Eine Woche erzählt nie die ganze Geschichte.',
              mood: OwlMood.comforting,
            ),
          ),
          TalkSection(
            'Was hat sich noch verändert?',
            OwlLine(
              'Manches steht auch gar nicht in den Zahlen. Vielleicht ärgerst du dich nachts nicht mehr so sehr. Oder du hast vor dem nächsten Tag weniger Angst. Fällt dir etwas ein, das heute anders ist?',
              mood: OwlMood.thinking,
            ),
          ),
        ],
        simpler: OwlLine(
          'Wir vergleichen deine ersten Nächte mit deinen letzten. Freu dich über alles, was besser geworden ist, auch wenn es wenig ist.',
        ),
      ),
      owl: OwlLine(
        'Du bist über viele Wochen drangeblieben. Darauf darfst du stolz sein, egal, was die Zahlen zeigen.',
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
        'In Modul 1 hast du dir Ziele ausgesucht. Schau jetzt, wie es heute bei jedem aussieht. Antworte so, wie es sich für dich anfühlt.',
        'Ein Ziel muss nicht ganz erreicht sein, damit sich etwas gelohnt hat. Und wenn eines noch offen ist, kannst du nach dem Kurs daran weiterarbeiten.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Was hattest du dir vorgenommen?',
            OwlLine(
              'Weißt du noch, was du dir ganz am Anfang gewünscht hast? Leichter einschlafen zum Beispiel oder nachts weniger wach liegen. Deine Ziele von damals habe ich dir unten noch einmal hingelegt.',
              mood: OwlMood.curious,
            ),
          ),
          TalkSection(
            'Antworte so, wie es sich für dich anfühlt.',
            OwlLine(
              'Geh sie der Reihe nach durch und sag mir, wie es heute aussieht. Du musst mir nichts beweisen. Wenn etwas noch nicht geklappt hat, ist das auch eine gute Antwort, denn dann wissen wir, wo du weitermachen kannst.',
              mood: OwlMood.comforting,
            ),
          ),
        ],
        simpler: OwlLine(
          'Schau dir deine Ziele vom Anfang an. Was klappt jetzt besser? Und was noch nicht?',
        ),
      ),
      owl: OwlLine(
        'Antworte so, wie es sich für dich anfühlt. Auch „noch nicht“ ist eine gute Antwort.',
        mood: OwlMood.comforting,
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
                'Das freut mich sehr. Überleg kurz, was dir dabei am meisten geholfen hat, und schreib es auf deine Erste-Hilfe-Karte.',
          ),
          GoalAnswer(
            label: 'Teilweise',
            reply:
                'Da hat sich also schon etwas bewegt. Bleib bei dem, was dir bisher geholfen hat, und schau in ein paar Wochen noch einmal hin.',
          ),
          GoalAnswer(
            label: 'Noch nicht',
            reply:
                'Danke, dass du das so ehrlich sagst. Das ist bestimmt enttäuschend nach all der Mühe. Wenn es dich weiter belastet, sprich mit deiner Ärztin oder deinem Arzt. Du musst das nicht allein lösen.',
          ),
        ],
      ),
    ),
    KnowledgeSlide(
      title: 'Abschlussquiz',
      paragraphs: [
        'Zum Schluss gibt es ein kurzes Quiz über den ganzen Kurs, mit acht Fragen. Nach jeder Antwort siehst du gleich eine Erklärung. Du kannst es so oft wiederholen, wie du magst.',
        'Ab $finalQuizPassingScore von 8 richtigen Antworten bekommst du einen persönlichen Lernnachweis. Er erscheint auch in der Kursübersicht. Den Kurs schließt du auch ohne ihn ab.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Acht Fragen über den ganzen Kurs.',
            OwlLine(
              'Hast du Lust auf ein kleines Quiz? Es sind acht Fragen quer durch den Kurs. Du wirst staunen, wie viel du inzwischen weißt.',
              mood: OwlMood.encouraging,
            ),
          ),
          TalkSection(
            'Du kannst es so oft machen, wie du magst.',
            OwlLine(
              'Lass dir Zeit. Wenn du mal danebenliegst, steht bei der Antwort, warum. Ab sechs richtigen Antworten bekommst du einen Lernnachweis. Den Kurs schließt du aber auch ohne ihn ab.',
              mood: OwlMood.comforting,
            ),
          ),
        ],
        simpler: OwlLine(
          'Beantworte die acht Fragen, so gut du kannst. Du kannst nichts falsch machen und es jederzeit noch einmal versuchen.',
        ),
      ),
      owl: OwlLine(
        'Lass dir Zeit. Wenn du mal danebenliegst, steht bei der Antwort, warum.',
        mood: OwlMood.encouraging,
      ),
      activity: FinalQuizActivity(
        title: 'Abschlussquiz',
        instruction: 'Beantworte alle Fragen und tippe dann auf „Auswerten“.',
        learningGoal:
            'Du kannst die wichtigsten Werkzeuge aus dem Kurs benennen und anwenden.',
        hint: 'Wenn du unsicher bist, denk daran, was Mara, Jonas oder Helga in der Lage getan haben.',
        questions: finalQuizQuestions,
        passingScore: finalQuizPassingScore,
      ),
    ),
    KnowledgeSlide(
      title: 'Wie es weitergeht',
      paragraphs: [
        'Der Kurs ist zu Ende, aber das meiste davon kannst du behalten: deine feste Aufstehzeit, erst schläfrig ins Bett zu gehen und aufzustehen, wenn du lange wach liegst.',
        'Läuft dein Schlaffenster noch, dann mach die Wochen-Check-ins weiter. Dort entscheidest du, ob dein Bettzeit-Ziel wachsen darf, bis es zu dir passt.',
        'Das Tagebuch kannst du weiterführen oder pausieren. Wird der Schlaf wieder schlechter, fang einfach wieder damit an.',
        // Quelle: AWMF 2025 (KVT-I als erste Behandlung, auch mit Begleitung).
        'Hat sich bei dir wenig verändert, oder belastet dich dein Schlaf weiterhin stark? Dann sprich mit deiner Ärztin oder deinem Arzt. Eine KVT-I mit therapeutischer Begleitung kann der nächste Schritt sein. Nimm dein Tagebuch dorthin mit.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Das Wichtigste kannst du behalten.',
            OwlLine(
              'Der Kurs ist jetzt zu Ende, aber was du gelernt hast, bleibt dir. Vor allem drei Dinge: zur festen Zeit aufstehen, erst schläfrig ins Bett gehen und nachts aufstehen, wenn du lange wach liegst.',
              mood: OwlMood.encouraging,
            ),
          ),
          TalkSection(
            'Jonas, Mara und Helga machen auch weiter.',
            OwlLine(
              'Jonas steht auch am Wochenende um halb sieben auf und hat inzwischen eine Dreiviertelstunde mehr Bettzeit. Mara hat ihre Grübelzeit am Küchentisch. Und Helga hat ihre Erste-Hilfe-Karte an den Kühlschrank gehängt.',
              mood: OwlMood.pleased,
            ),
          ),
          TalkSection(
            'Die Check-ins bleiben für dich da.',
            OwlLine(
              'Wenn dein Schlaffenster noch läuft, mach die Wochen-Check-ins ruhig weiter. Dort entscheidest du, ob du wieder länger im Bett bleiben kannst. Das Tagebuch darfst du auch mal pausieren. Es wartet auf dich.',
            ),
          ),
          TalkSection(
            'Noch nicht besser? Dann hol dir Unterstützung.',
            OwlLine(
              'Und wenn sich bei dir wenig verändert hat, gib dir bitte nicht die Schuld. Dieses Training hilft vielen, aber nicht allen. Sprich mit deiner Ärztin oder deinem Arzt und nimm dein Tagebuch mit. Damit habt ihr schon eine gute Grundlage.',
              mood: OwlMood.comforting,
            ),
          ),
          TalkSection(
            'Danke, dass ich dich begleiten durfte.',
            OwlLine(
              'Ich habe dich gern begleitet. Wenn du mal nachschauen möchtest, wie etwas ging, findest du alle Module weiter hier. Und mich natürlich auch. Ich wünsche dir viele ruhige Nächte.',
              mood: OwlMood.pleased,
            ),
          ),
        ],
        simpler: OwlLine(
          'Mach mit dem weiter, was dir geholfen hat. Wird es wieder schwieriger, schau auf deine Karte. Und wenn es nicht besser wird, hol dir Hilfe.',
        ),
      ),
      owl: OwlLine(
        'Ich habe dich gern begleitet. Alle Module bleiben für dich offen, und ich wünsche dir viele ruhige Nächte.',
        mood: OwlMood.pleased,
      ),
      example: KnowledgeExample(
        situation:
            'Auch Jonas, Mara und Helga sind am Ende des Kurses angekommen. Alle drei machen mit etwas anderem weiter.',
        solutionSteps: [
          'Jonas steht auch am Wochenende um 6:30 Uhr auf. Sein Bettzeit-Ziel ist von 6 Stunden auf 6 Stunden 45 Minuten gewachsen.',
          'Mara hat jeden Abend um 18:30 Uhr ihre Grübelzeit. Fällt ihr nachts etwas ein, notiert sie ein Stichwort.',
          'Helga trinkt ihren Kaffee am Vormittag und hat ihre Erste-Hilfe-Karte an den Kühlschrank gehängt.',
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
          feedback: 'Es läuft weiter, bis du es selbst pausierst oder änderst.',
        ),
        QuizOption(
          text: 'In den Wochen-Check-ins entscheidest du, ob es wachsen darf',
          feedback: 'So kann deine Bettzeit länger werden, bis sie zu dir passt.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'SleepAI verlängert es selbstständig',
          feedback: 'SleepAI ändert dein Bettzeit-Ziel nie von selbst. Das entscheidest immer du.',
        ),
      ],
    ),
    KnowledgeQuestion(
      prompt: 'Ein Ziel aus dem Kursbeginn ist noch nicht erreicht. Was machst du?',
      options: [
        QuizOption(
          text: 'Aufgeben, der Kurs hat nichts gebracht',
          feedback: 'Du kannst auch nach dem Kurs daran weiterarbeiten. Und du musst es nicht allein tun.',
        ),
        QuizOption(
          text: 'Weitermachen und Hilfe holen, wenn es dich belastet',
          feedback: 'Dein Tagebuch ist dafür eine gute Grundlage.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'Das Ziel vergessen',
          feedback: 'Es war dir am Anfang wichtig. Vielleicht schaust du in ein paar Wochen noch einmal darauf.',
        ),
      ],
    ),
    KnowledgeQuestion(
      prompt: 'Wofür ist der Lernnachweis gedacht?',
      options: [
        QuizOption(
          text: 'Als persönliche Erinnerung an das, was du gelernt hast',
          feedback: 'Er ist kein Nachweis über eine Therapie oder eine Qualifikation.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'Als Nachweis einer abgeschlossenen Therapie',
          feedback: 'Der Kurs ersetzt keine Therapie. Der Lernnachweis ist nur für dich.',
        ),
        QuizOption(
          text: 'Als Voraussetzung für die Wochen-Check-ins',
          feedback: 'Die Check-ins kannst du auch ohne Quiz machen.',
        ),
      ],
    ),
  ],
  dailyTask: DailyTask(
    title: 'Dein nächster Schritt',
    instruction:
        'Such dir eine Sache aus dem Kurs aus, bei der du in den nächsten vier Wochen bleiben willst, und schreib sie auf deine Erste-Hilfe-Karte.',
  ),
  takeaways: [
    'Deine feste Aufstehzeit und erst schläfrig ins Bett zu gehen bleiben das Wichtigste.',
    'In den Wochen-Check-ins kannst du dein Bettzeit-Ziel weiter anpassen.',
    'Wird der Schlaf wieder schlechter, schau auf deine Erste-Hilfe-Karte.',
    'Hat sich wenig verändert oder belastet es dich stark, hol dir ärztliche Hilfe.',
  ],
  sources: [vanDerZweerde2019, awmf2025, riemann2023, edinger2021],
);
