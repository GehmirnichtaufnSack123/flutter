import '../knowledge_model.dart';
import 'course_sources.dart';

/// M4 Warum Schlafprobleme bleiben: 3-P-Modell, eigene aufrechterhaltende
/// Faktoren und der Kreislauf aus schlechter Nacht und Ausgleichsversuchen.
// Quellen: Spielman et al. 1987 (3-P-Modell); Riemann et al. 2023;
// AWMF S3 Insomnie 2025; Harvey 2002.
const whyItPersistsModule = KnowledgeModule(
  id: 'm4-why-it-persists',
  title: 'Warum Schlafprobleme bleiben',
  subtitle: 'Was schlechten Schlaf am Laufen hält und wo du ansetzen kannst',
  estimatedMinutes: 14,
  slides: [
    KnowledgeSlide(
      title: 'Drei Arten von Gründen',
      paragraphs: [
        'Fast jeder Mensch schläft mal ein paar Nächte schlecht, etwa vor einer Prüfung oder nach einem Streit. Meistens gibt sich das wieder. Warum bleibt es bei manchen über Monate?',
        'Das 3-P-Modell unterscheidet drei Arten von Gründen. Veranlagung: was dich empfindlicher macht, zum Beispiel eine Neigung zum Grübeln. Auslöser: was die Schlafprobleme in Gang gebracht hat, etwa Stress im Job oder ein Verlust. Aufrechterhaltung: was sie heute am Laufen hält.',
        'Der dritte Teil ist der wichtigste für dich. Der Auslöser ist oft längst vorbei, doch die Gewohnheiten, mit denen man schlechten Schlaf ausgleichen wollte, sind geblieben.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Warum bleibt schlechter Schlaf manchmal?',
            OwlLine(
              'Ein paar schlechte Nächte kennt fast jeder, vor einer Prüfung zum Beispiel oder nach einem Streit. Meistens gibt sich das wieder. Aber warum bleibt es bei manchen über Monate? Dabei hilft ein Modell, das drei Arten von Gründen unterscheidet.',
              mood: OwlMood.curious,
            ),
          ),
          TalkSection(
            'Veranlagung: was dich empfindlicher macht.',
            OwlLine(
              'Das Erste ist die Veranlagung. Manche Menschen grübeln zum Beispiel schon immer viel, oder sie schlafen von jeher leicht. Das macht empfindlicher. Für sich allein führt es aber meist noch nicht zu Schlafproblemen.',
              mood: OwlMood.thinking,
            ),
          ),
          TalkSection(
            'Auslöser: womit es angefangen hat.',
            OwlLine(
              'Das Zweite ist der Auslöser, also das, womit es angefangen hat. Das kann Stress bei der Arbeit sein, eine Krankheit, ein Baby oder ein Verlust. Überleg mal kurz: Was war bei dir los, als es mit dem Schlaf schwierig wurde?',
              mood: OwlMood.comforting,
            ),
          ),
          TalkSection(
            'Aufrechterhaltung: was es heute am Laufen hält.',
            OwlLine(
              'Das Dritte hält die Schlafprobleme heute am Laufen. Oft ist der Auslöser längst vorbei. Geblieben sind Gewohnheiten, mit denen man den schlechten Schlaf ausgleichen wollte, zum Beispiel früher ins Bett zu gehen. Für dich ist das der wichtigste Teil, denn daran kannst du etwas ändern.',
              mood: OwlMood.encouraging,
            ),
          ),
          TalkSection(
            'Was spielt bei Jonas und Helga mit?',
            OwlLine(
              'Schau dir gleich an, was bei Jonas und Helga mitspielt. Helga ist 67, und ihr Mann ist vor einem Jahr gestorben. Frag dich jedes Mal: War das schon immer so? Hat es damit angefangen? Oder passiert es heute noch?',
              mood: OwlMood.curious,
            ),
          ),
        ],
        simpler: OwlLine(
          'Stell dir ein Feuer vor. Die Veranlagung ist trockenes Holz, der Auslöser ist der Funke, und manche Gewohnheiten legen immer wieder Holz nach. Den Funken kannst du nicht zurücknehmen. Aber nachlegen musst du nicht mehr.',
        ),
      ),
      owl: OwlLine(
        'Auslöser kann man oft nicht ändern. Was Schlafprobleme heute am Laufen hält, dagegen schon.',
        mood: OwlMood.encouraging,
      ),
      activity: CategorizeActivity(
        title: 'Veranlagung, Auslöser oder Aufrechterhaltung?',
        instruction: 'Ordne jeden Faktor einer der drei Arten zu.',
        learningGoal:
            'Du kannst Veranlagung, Auslöser und aufrechterhaltende Faktoren unterscheiden.',
        hint:
            'Frag dich: War es schon immer so? Hat es angefangen? Oder passiert es jetzt jeden Tag?',
        categories: [
          CategoryLabel(label: 'Veranlagung', verdict: 'Das ist eine Veranlagung.'),
          CategoryLabel(label: 'Auslöser', verdict: 'Das ist ein Auslöser.'),
          CategoryLabel(
            label: 'Hält es am Laufen',
            verdict: 'Das hält die Schlafprobleme am Laufen.',
          ),
        ],
        items: [
          CategorizeItem(
            label: 'Jonas grübelt schon seit seiner Jugend viel.',
            category: 0,
            explanation:
                'Eine Neigung zum Grübeln macht empfindlicher für Schlafprobleme. Sie allein löst sie aber nicht aus.',
          ),
          CategorizeItem(
            label: 'Jonas hat vor zwei Monaten eine neue Stelle mit viel Druck angetreten.',
            category: 1,
            explanation:
                'Der Jobwechsel hat die schlechten Nächte in Gang gebracht. Auslöser sind oft Stress, Krankheit oder Verluste.',
          ),
          CategorizeItem(
            label: 'Nach schlechten Nächten bleibt Jonas morgens länger liegen.',
            category: 2,
            explanation:
                'Länger liegen soll Schlaf nachholen. Es senkt aber den Schlafdruck für die nächste Nacht und hält das Problem so am Laufen.',
          ),
          CategorizeItem(
            label: 'Jonas geht abends früher ins Bett, um mehr Schlaf zu bekommen.',
            category: 2,
            explanation:
                'Früher im Bett heißt meist länger wach im Bett. Das Bett wird so mit Wachliegen verknüpft.',
          ),
          CategorizeItem(
            label: 'Helgas Mann ist vor einem Jahr gestorben.',
            category: 1,
            explanation:
                'Ein Verlust ist ein häufiger Auslöser. Schlafprobleme in dieser Zeit sind verständlich. Bleiben sie über Monate, lohnt es sich, auf die heutigen Gewohnheiten zu schauen.',
          ),
        ],
      ),
    ),
    KnowledgeSlide(
      title: 'Dein persönliches Modell',
      paragraphs: [
        'Jetzt geht es um dich. Viele Gewohnheiten, die Schlafprobleme am Laufen halten, sind gut gemeint: Man will Schlaf nachholen, sich schonen oder auf alles vorbereitet sein. Du bist also nicht schuld an deinen schlechten Nächten.',
        'Im ersten Moment hilft vieles davon sogar. Ein Nickerchen macht wacher, und länger liegen zu bleiben tut gut. Der Nachteil zeigt sich erst in der nächsten Nacht. Deshalb fällt einem der Zusammenhang oft gar nicht auf.',
        'Wähl aus, was du von dir kennst. Zu jedem Punkt siehst du, warum er den Schlaf erschwert und wo im Kurs du daran arbeitest. Deine Auswahl bleibt auf deinem Gerät.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Gut gemeint, und trotzdem im Weg.',
            OwlLine(
              'Jetzt geht es um dich. Viele Gewohnheiten, die Schlafprobleme am Laufen halten, sind gut gemeint. Man will Schlaf nachholen, sich schonen oder auf alles vorbereitet sein. Du bist also nicht schuld an deinen schlechten Nächten.',
              mood: OwlMood.comforting,
            ),
          ),
          TalkSection(
            'Erst hilft es, in der nächsten Nacht fehlt es.',
            OwlLine(
              'Im ersten Moment hilft vieles davon sogar. Ein Nickerchen macht wacher, und länger liegen zu bleiben tut gut. Der Nachteil zeigt sich erst in der nächsten Nacht. Deshalb fällt einem der Zusammenhang oft gar nicht auf.',
              mood: OwlMood.thinking,
            ),
          ),
          TalkSection(
            'Was kennst du von dir?',
            OwlLine(
              'Schau dir die Liste in Ruhe an und tipp an, was du von dir kennst. Zu jedem Punkt siehst du, warum er den Schlaf erschwert und in welchem Modul wir daran arbeiten. Heute musst du noch nichts davon ändern.',
              mood: OwlMood.encouraging,
            ),
          ),
        ],
        simpler: OwlLine(
          'Tipp an, was du nach schlechten Nächten machst, um klarzukommen. Dann wissen wir, woran wir später arbeiten.',
        ),
      ),
      owl: OwlLine(
        'Hier gibt es kein Richtig oder Falsch. Du schaust einfach, was bei dir mitspielt.',
        mood: OwlMood.comforting,
      ),
      activity: ProfileChoiceActivity(
        kind: ProfileKind.ownFactors,
        title: 'Was hält es bei dir am Laufen?',
        instruction: 'Wähle alles, was du von dir kennst.',
        learningGoal:
            'Du kennst deine eigenen aufrechterhaltenden Faktoren und weißt, wo du ansetzen kannst.',
        options: [
          ProfileOption(
            id: 'stay-in-bed-longer',
            label: 'Nach schlechten Nächten bleibe ich länger liegen',
            explanation:
                'Das senkt den Schlafdruck für die nächste Nacht. Im Schlaffenster (Modul 5) hältst du deine Aufstehzeit fest.',
          ),
          ProfileOption(
            id: 'early-to-bed',
            label: 'Ich gehe früher ins Bett, um mehr Schlaf zu bekommen',
            explanation:
                'Mehr Zeit im Bett bringt meist mehr Wachliegen. Das Schlaffenster (Modul 5) verdichtet deinen Schlaf.',
          ),
          ProfileOption(
            id: 'napping',
            label: 'Ich mache tagsüber Nickerchen oder nicke abends ein',
            explanation:
                'Jedes Nickerchen baut Schlafdruck ab. Wie du müde Tage ohne Nickerchen schaffst, lernst du in Modul 7.',
          ),
          ProfileOption(
            id: 'awake-in-bed',
            label: 'Ich bleibe wach im Bett liegen und warte',
            explanation:
                'So lernt der Kopf: Bett heißt wach sein. Wie du das Bett wieder mit Schlaf verbindest, lernst du in Modul 6.',
          ),
          ProfileOption(
            id: 'worrying-in-bed',
            label: 'Im Bett fange ich an zu grübeln',
            explanation:
                'Grübeln hält den Kopf wach. Werkzeuge gegen das Gedankenkarussell lernst du in Modul 8.',
          ),
          ProfileOption(
            id: 'clock-watching',
            label: 'Ich schaue nachts oft auf die Uhr',
            explanation:
                'Rechnen, wie viel Schlaf noch bleibt, macht wacher. Darum geht es in Modul 10.',
          ),
          ProfileOption(
            id: 'cancel-plans',
            label: 'Nach schlechten Nächten sage ich Pläne ab',
            explanation:
                'Schonung macht den Tag leerer und die Sorge um den Schlaf größer. In Modul 7 übst du, den Tag trotzdem zu leben.',
          ),
          ProfileOption(
            id: 'more-caffeine',
            label: 'Ich trinke mehr Kaffee, um durchzuhalten',
            explanation:
                'Koffein wirkt lange nach und kann das Einschlafen erschweren. Mehr dazu in Modul 10.',
          ),
        ],
      ),
    ),
    KnowledgeSlide(
      title: 'Der Kreislauf',
      paragraphs: [
        'Aufrechterhaltende Faktoren greifen oft ineinander und bilden einen Kreislauf. Eine schlechte Nacht macht Sorgen. Die Sorgen führen zu Ausgleichsversuchen. Und die Ausgleichsversuche machen die nächste Nacht wieder schwerer.',
        // Quelle: Harvey 2002 (Sorge und Selbstbeobachtung halten wach).
        'Mit der Zeit kommt oft die Angst vor der nächsten Nacht dazu. Man beobachtet sich selbst und strengt sich an zu schlafen. Nur lässt sich Schlaf nicht erzwingen, und die Anstrengung macht meist wacher.',
        'Ein Kreislauf hat aber auch einen Vorteil: Du kannst an jeder Stelle ansetzen, und oft verändern sich die anderen Stationen mit. Probier aus, wo Jonas anfangen könnte.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Eines führt zum anderen.',
            OwlLine(
              'Diese Gewohnheiten kommen selten allein. Nach einer schlechten Nacht macht man sich Sorgen. Aus Sorge versucht man, den Schlaf auszugleichen. Dadurch fehlt abends Schlafdruck, und die nächste Nacht wird wieder schwer.',
              mood: OwlMood.thinking,
            ),
          ),
          TalkSection(
            'Auch die Angst vor der Nacht hält wach.',
            OwlLine(
              'Mit der Zeit kommt oft noch etwas dazu: die Angst vor der nächsten Nacht. Man beobachtet sich selbst und strengt sich an zu schlafen. Nur lässt sich Schlaf nicht erzwingen. Je mehr man sich anstrengt, desto wacher wird man meist.',
              mood: OwlMood.comforting,
            ),
          ),
          TalkSection(
            'Du kannst an jeder Stelle ansetzen.',
            OwlLine(
              'So ein Kreislauf hat aber auch einen Vorteil: Du kannst an jeder Stelle ansetzen. Änderst du eine Sache, verändern sich die anderen oft mit. Du musst also nicht alles auf einmal schaffen.',
              mood: OwlMood.encouraging,
            ),
          ),
          TalkSection(
            'Wo könnte Jonas anfangen?',
            OwlLine(
              'Geh mal die Stationen von Jonas durch. Er ist der mit der neuen Stelle. Überleg dabei, was ihm wohl am leichtesten fallen würde. Vielleicht entdeckst du auch etwas, das du von dir kennst.',
              mood: OwlMood.curious,
            ),
          ),
        ],
        simpler: OwlLine(
          'Schlechte Nacht, Sorgen, früher ins Bett, wieder eine schlechte Nacht: So dreht es sich im Kreis. Änderst du eine Sache darin, kommt oft auch der Rest in Bewegung.',
        ),
      ),
      owl: OwlLine(
        'Ein Kreislauf lässt sich an jeder Stelle unterbrechen. Du musst nicht alles auf einmal ändern.',
        mood: OwlMood.encouraging,
      ),
      activity: LoopActivity(
        title: 'Jonas’ Kreislauf',
        instruction:
            'Sieh dir die Stationen an und wähle dann eine Idee, wo Jonas den Kreislauf unterbrechen kann.',
        learningGoal:
            'Du kannst zeigen, wie Ausgleichsversuche Schlafprobleme verstärken und wo du den Kreislauf unterbrechen kannst.',
        hint: 'Jede Station ist eine Stelle zum Ansetzen. Am leichtesten ist oft das Verhalten.',
        nodes: [
          LoopNode(
            label: 'Schlechte Nacht',
            explanation: 'Jonas liegt bis 2 Uhr wach und schläft nur gut fünf Stunden.',
          ),
          LoopNode(
            label: 'Sorge um den Schlaf',
            explanation:
                'Am Morgen denkt er: „Wenn das so weitergeht, schaffe ich die Probezeit nicht.“',
          ),
          LoopNode(
            label: 'Ausgleichsversuche',
            explanation:
                'Er schläft am Wochenende aus, macht nachmittags ein Nickerchen und geht früher ins Bett.',
          ),
          LoopNode(
            label: 'Weniger Schlafdruck, mehr Wachliegen',
            explanation:
                'Abends ist er nicht schläfrig genug. Er liegt lange wach und ist dabei angespannt.',
          ),
        ],
        breaks: [
          LoopBreak(
            nodeIndex: 2,
            idea: 'Feste Aufstehzeit, kein Nickerchen',
            explanation:
                'So baut sich bis zum Abend genug Schlafdruck auf. Das ist der Kern des Schlaffensters.',
          ),
          LoopBreak(
            nodeIndex: 1,
            idea: 'Den Sorgengedanken prüfen',
            explanation:
                'Stimmt es wirklich, dass eine schlechte Nacht die Probezeit gefährdet? Gedanken prüfen übst du in Modul 8.',
          ),
          LoopBreak(
            nodeIndex: 3,
            idea: 'Aufstehen statt wach liegen',
            explanation:
                'Wenn Jonas lange wach liegt, steht er auf und kommt erst zurück, wenn ihm die Augen zufallen. So bleibt das Bett ein Ort für Schlaf.',
          ),
        ],
      ),
    ),
    KnowledgeSlide(
      title: 'Was das für dich heißt',
      paragraphs: [
        'Die KVT-I setzt genau bei den aufrechterhaltenden Faktoren an. Deshalb hilft sie auch dann, wenn der Auslöser nicht mehr zu ändern ist oder schon lange zurückliegt.',
        'Die nächsten Module bauen darauf auf. Sobald du sieben Nächte eingetragen hast, planen wir dein Schlaffenster. Es stärkt deinen Schlafdruck. Danach geht es darum, wie dein Bett wieder ein Ort für Schlaf wird, und später um Gedanken, Entspannung und Gewohnheiten.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Der Auslöser muss nicht gelöst sein.',
            OwlLine(
              'Vielleicht denkst du: Meine schwierige Zeit ist doch lange vorbei. Oder du sagst dir: Daran kann ich sowieso nichts ändern. Beides steht dir nicht im Weg. Dein Training setzt bei dem an, was deinen Schlaf heute stört.',
              mood: OwlMood.encouraging,
            ),
          ),
          TalkSection(
            'Bei Mara ist das frühe Zubettgehen geblieben.',
            OwlLine(
              'Bei Mara hat es mit einer stressigen Zeit bei der Arbeit angefangen. Die ist vorbei. Geblieben ist, dass sie schon um halb zehn ins Bett geht und nachts um drei über den nächsten Tag nachdenkt. An diesen beiden Dingen will sie jetzt etwas ändern.',
              mood: OwlMood.thinking,
            ),
          ),
          TalkSection(
            'Als Nächstes planen wir dein Schlaffenster.',
            OwlLine(
              'Wie geht es weiter? Sobald du sieben Nächte eingetragen hast, planen wir dein Schlaffenster. Danach schauen wir, wie dein Bett wieder ein Ort für Schlaf wird. Und später geht es um Gedanken, Entspannung und Gewohnheiten.',
              mood: OwlMood.pleased,
            ),
          ),
        ],
        simpler: OwlLine(
          'Egal, womit es angefangen hat: Wir ändern das, was deinen Schlaf heute stört. Das kann auch nach Jahren noch helfen.',
        ),
      ),
      owl: OwlLine(
        'Du hast jetzt eine Landkarte für deine Schlafprobleme. Ab hier gehen wir sie Schritt für Schritt an.',
        mood: OwlMood.pleased,
      ),
      example: KnowledgeExample(
        situation:
            'Mara wacht nachts gegen 3 Uhr auf und denkt dann an alles, was am nächsten Tag ansteht. Damit sie überhaupt genug Schlaf bekommt, geht sie inzwischen schon um 21:30 Uhr ins Bett.',
        solutionSteps: [
          'Auslöser war eine stressige Zeit im Job. Die ist vorbei, das frühe Zubettgehen ist geblieben.',
          'Mara schreibt sich auf, was ihren Schlaf heute am Laufen hält: frühes Zubettgehen und Grübeln im Bett.',
          'Mit dem Schlaffenster geht sie später ins Bett, und in Modul 8 lernt sie, mit den Gedanken um 3 Uhr anders umzugehen.',
        ],
      ),
    ),
  ],
  questions: [
    KnowledgeQuestion(
      prompt: 'Welcher Faktor hält Schlafprobleme typischerweise am Laufen?',
      options: [
        QuizOption(
          text: 'Ein stressiger Jobwechsel vor einigen Monaten',
          feedback: 'Das ist eher ein Auslöser. Er hat die Probleme in Gang gebracht.',
        ),
        QuizOption(
          text: 'Nach schlechten Nächten morgens länger liegen bleiben',
          feedback:
              'Das senkt den Schlafdruck für die nächste Nacht und hält den Kreislauf am Laufen.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'Eine Neigung zum Grübeln seit der Jugend',
          feedback: 'Das ist eher eine Veranlagung. Sie macht empfindlicher, ist aber kein Auslöser.',
        ),
      ],
    ),
    KnowledgeQuestion(
      prompt: 'Der Auslöser deiner Schlafprobleme ist längst vorbei. Kann die KVT-I trotzdem helfen?',
      options: [
        QuizOption(
          text: 'Nein, erst muss der Auslöser verarbeitet sein',
          feedback:
              'Die KVT-I setzt an dem an, was die Probleme heute am Laufen hält. Dafür muss der Auslöser nicht erst verschwunden sein.',
        ),
        QuizOption(
          text: 'Ja, weil sie an den heutigen Gewohnheiten und Gedanken ansetzt',
          feedback:
              'Die aufrechterhaltenden Faktoren lassen sich auch dann ändern, wenn der Auslöser lange zurückliegt.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'Nur, wenn die Schlafprobleme erst seit Kurzem bestehen',
          feedback:
              'Die KVT-I hilft auch bei Schlafproblemen, die seit Jahren bestehen.',
        ),
      ],
    ),
    KnowledgeQuestion(
      prompt: 'Wo kannst du einen Kreislauf aus schlechter Nacht und Ausgleichsversuchen unterbrechen?',
      options: [
        QuizOption(
          text: 'Nur bei der schlechten Nacht selbst',
          feedback:
              'Die Nacht lässt sich schwer direkt steuern. Leichter ist es bei dem, was du tagsüber und im Bett tust.',
        ),
        QuizOption(
          text: 'An jeder Stelle, zum Beispiel bei den Ausgleichsversuchen',
          feedback:
              'Jede Station ist ein möglicher Ansatzpunkt, und du musst nicht alles auf einmal ändern.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'Gar nicht, er löst sich irgendwann von selbst',
          feedback:
              'Manchmal ja. Bei anhaltenden Schlafproblemen hält er sich aber oft selbst am Laufen.',
        ),
      ],
    ),
  ],
  dailyTask: DailyTask(
    title: 'Einen Ausgleichsversuch beobachten',
    instruction:
        'Achte heute darauf, wann du Schlaf ausgleichen willst, etwa durch Liegenbleiben, ein Nickerchen oder früheres Zubettgehen. Notiere es im Tagebuch als Kommentar.',
  ),
  takeaways: [
    'Veranlagung und Auslöser kannst du oft nicht ändern, aufrechterhaltende Faktoren schon.',
    'Gut gemeinte Ausgleichsversuche wie Liegenbleiben oder Nickerchen halten Schlafprobleme am Laufen.',
    'Ein Kreislauf lässt sich an jeder Stelle unterbrechen.',
  ],
  sources: [spielman1987, riemann2023, awmf2025, harvey2002],
);
