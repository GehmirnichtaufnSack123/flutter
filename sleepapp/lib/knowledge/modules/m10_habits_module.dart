import '../knowledge_model.dart';
import 'course_sources.dart';

/// M10 Schlafumgebung und Gewohnheiten: Schlafzimmer, Koffein, Alkohol und
/// Bewegung, und was davon belegt ist.
// Quellen: AWMF S3 Insomnie 2025, S. 14 (Regeln für einen gesunden Schlaf) und
// S. 16 (Psychoedukation allein nicht wirksam); Edinger et al. 2021
// (Schlafhygiene nicht als alleinige Behandlung); Tang et al. 2007 (Uhr
// beobachten); Drake et al. 2013 und Gardiner et al. 2023 (Koffein); Ebrahim
// et al. 2013 und Gardiner et al. 2025 (Alkohol); Stutz et al. 2019 (Sport am
// Abend).
const habitsModule = KnowledgeModule(
  id: 'm10-habits',
  title: 'Schlafumgebung und Gewohnheiten',
  subtitle: 'Licht, Koffein, Alkohol und Bewegung: was belegt ist und was nicht',
  estimatedMinutes: 16,
  slides: [
    KnowledgeSlide(
      title: 'Ein Blick ins Schlafzimmer',
      paragraphs: [
        'Rund ums Schlafen gibt es unzählige Tipps: nicht zu warm, kein Handy, kein Kaffee am Abend. Fachleute fassen solche Regeln unter dem Wort Schlafhygiene zusammen.',
        // Quelle: Edinger et al. 2021; AWMF 2025, S. 16.
        'Einzeln reichen sie bei anhaltenden Schlafproblemen meist nicht aus. Wenn du das alles schon probiert hast und trotzdem schlecht geschlafen hast, lag es also nicht an dir. Als Ergänzung zu deinem Training sind manche davon aber nützlich.',
        'Du musst nicht alles auf einmal ändern. Schau dich im Schlafzimmer um und such dir heraus, was bei dir einen Unterschied machen könnte.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Du kennst bestimmt viele Schlaftipps.',
            OwlLine(
              'Kein Handy im Bett, nicht zu warm, kein Kaffee am Abend. Solche Tipps hast du bestimmt schon oft gehört. Vielleicht hast du sie alle ausprobiert und trotzdem schlecht geschlafen.',
              mood: OwlMood.comforting,
            ),
          ),
          TalkSection(
            'Allein reichen sie meist nicht aus.',
            OwlLine(
              'Dann lag das nicht an dir. Bei Schlafproblemen, die schon länger dauern, reichen solche Regeln allein meistens nicht. Deshalb kommen sie auch erst jetzt dran. Das Wichtigste machst du schon seit Wochen.',
              mood: OwlMood.encouraging,
            ),
          ),
          TalkSection(
            'Als Ergänzung können sie nützlich sein.',
            OwlLine(
              'Zusammen mit deinem Training kann die eine oder andere Änderung aber guttun. Du musst dafür nicht das ganze Zimmer umbauen. Meistens reichen ein oder zwei Dinge.',
            ),
          ),
          TalkSection(
            'Was könnte bei dir einen Unterschied machen?',
            OwlLine(
              'Unten siehst du ein Schlafzimmer. Tipp die markierten Stellen an, dann erzähle ich dir etwas dazu. Und überleg nebenbei: Was davon ist bei dir zu Hause anders?',
              mood: OwlMood.curious,
            ),
          ),
        ],
        simpler: OwlLine(
          'Ein ruhiges, dunkles und eher kühles Zimmer hilft beim Schlafen. Das allein löst das Problem meist nicht, aber es unterstützt dich.',
        ),
      ),
      owl: OwlLine(
        'Tipp die Dinge im Zimmer an. Was davon ist bei dir zu Hause anders?',
        mood: OwlMood.curious,
      ),
      activity: HotspotActivity(
        title: 'Das Schlafzimmer',
        instruction: 'Tippe jede markierte Stelle an.',
        learningGoal:
            'Du weißt, was im Schlafzimmer den Schlaf unterstützen kann, und findest etwas, das zu dir passt.',
        hint: 'Es gibt sechs Stellen: Uhr, Handy, Thermometer, Lampe, Fenster und Bett.',
        spots: [
          Hotspot(
            label: 'Wecker mit Leuchtziffern',
            icon: HotspotIcon.clock,
            x: 0.08,
            y: 0.55,
            // Quelle: Tang et al. 2007; AWMF 2025, S. 14.
            explanation:
                'Wer nachts auf die Uhr schaut, rechnet schnell nach, wie viel Schlaf noch bleibt. Das macht Sorgen und hält wach. Dreh den Wecker zur Wand. Klingeln hörst du ihn trotzdem.',
          ),
          Hotspot(
            label: 'Handy auf dem Nachttisch',
            icon: HotspotIcon.phone,
            x: 0.28,
            y: 0.5,
            explanation:
                'Nachrichten und Videos halten den Kopf wach, und oft schaut man länger, als man wollte. Leg das Handy so weit weg, dass du dafür aufstehen müsstest. Zum Wecken reicht ein einfacher Wecker.',
          ),
          Hotspot(
            label: 'Thermometer',
            icon: HotspotIcon.thermometer,
            x: 0.92,
            y: 0.15,
            // Quelle: AWMF 2025, S. 14 („kühl, ruhig und verdunkelt“); bewusst
            // ohne feste Gradzahl.
            explanation:
                'Empfohlen wird ein eher kühles Schlafzimmer. Welche Temperatur dir guttut, findest du selbst heraus. Du solltest nicht schwitzen, aber auch nicht frieren.',
          ),
          Hotspot(
            label: 'Lampe',
            icon: HotspotIcon.lamp,
            x: 0.5,
            y: 0.05,
            explanation:
                'Helles Licht am Abend kann wacher machen. Nimm vor dem Schlafen lieber eine kleine Lampe. Stört dich nachts Licht von draußen, helfen dichte Vorhänge oder eine Schlafmaske.',
          ),
          Hotspot(
            label: 'Fenster',
            icon: HotspotIcon.window,
            x: 0.75,
            y: 0.1,
            explanation:
                'Lärm kann den Schlaf stören. Manchmal hilft es schon, nachts das Fenster zu schließen und vorher gut zu lüften. Ohrstöpsel sind auch eine Möglichkeit, solange du deinen Wecker noch hörst.',
          ),
          Hotspot(
            label: 'Bett',
            icon: HotspotIcon.bed,
            x: 0.55,
            y: 0.7,
            explanation:
                'Das kennst du schon aus Modul 6: Dein Bett ist für Schlaf und Sex da. Liegen dort noch Laptop, Papiere oder die Fernbedienung, such ihnen einen anderen Platz.',
          ),
        ],
      ),
    ),
    KnowledgeSlide(
      title: 'Koffein wirkt länger, als man denkt',
      paragraphs: [
        // Quelle: Drake et al. 2013: 400 mg Koffein sechs Stunden vor dem
        // Zubettgehen verkürzten den Schlaf messbar.
        'Koffein überdeckt den Schlafdruck, deshalb macht es wach. In einer Studie schliefen die Teilnehmenden auch dann noch kürzer, wenn sie eine große Menge Koffein sechs Stunden vor dem Zubettgehen genommen hatten.',
        // Quelle: Gardiner et al. 2023 (Metaanalyse, 24 Studien): 8,8 Stunden
        // Abstand für eine Tasse Kaffee mit 107 mg.
        // Quelle: AWMF 2025, S. 14 (nach dem Mittagessen kein Koffein).
        'Eine Auswertung von 24 Studien kommt für eine Tasse Kaffee auf knapp neun Stunden Abstand zum Schlafengehen. Die deutsche Leitlinie rät einfacher: nach dem Mittagessen kein Koffein mehr. Das gilt auch für schwarzen Tee, Cola und Energydrinks.',
        // Quelle: AGES (2 bis 8 Stunden, in der Schwangerschaft bis 18 Stunden).
        'Wie schnell der Körper Koffein abbaut, ist sehr verschieden. Bis die Hälfte weg ist, dauert es bei Erwachsenen etwa 2 bis 8 Stunden, in der Schwangerschaft noch länger. Mit dem Rechner kannst du schätzen, wie viel bei dir am Abend noch übrig ist.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Koffein überdeckt den Schlafdruck.',
            OwlLine(
              'Reden wir über Kaffee. Koffein macht wach, weil es den Schlafdruck überdeckt. Der ist dann nicht weg, du spürst ihn nur nicht. Tagsüber ist das praktisch, am Abend eher nicht.',
              mood: OwlMood.thinking,
            ),
          ),
          TalkSection(
            'Es wirkt noch Stunden später.',
            OwlLine(
              'Und Koffein bleibt lange im Körper. In einer Studie schliefen Menschen sogar dann noch kürzer, wenn sie viel Koffein sechs Stunden vor dem Schlafengehen genommen hatten. Das Tückische ist: Man merkt es oft gar nicht.',
            ),
          ),
          TalkSection(
            'Bei jedem wirkt es unterschiedlich lange.',
            OwlLine(
              'Wie schnell du Koffein abbaust, ist deine persönliche Sache. Bei manchen ist nach zwei Stunden die Hälfte weg, bei anderen erst nach acht. Deshalb trinkt deine Freundin vielleicht abends Espresso und schläft wunderbar, und du nicht.',
              mood: OwlMood.comforting,
            ),
          ),
          TalkSection(
            'Ein guter Anfang: nach dem Mittagessen keines mehr.',
            OwlLine(
              'Eine einfache Regel ist: nach dem Mittagessen kein Koffein mehr. Denk dabei auch an schwarzen Tee, Cola und Energydrinks. Du kannst es eine Woche lang testen und im Tagebuch schauen, ob sich etwas ändert.',
              mood: OwlMood.encouraging,
            ),
          ),
          TalkSection(
            'Was ist am Abend noch übrig?',
            OwlLine(
              'Mit dem Rechner kannst du ein bisschen spielen. Gib ein, was du trinkst und wann, und schau, was am Abend noch übrig ist. Er zeigt dir eine Spanne, weil niemand deinen genauen Wert kennt.',
              mood: OwlMood.curious,
            ),
          ),
        ],
        simpler: OwlLine(
          'Kaffee vom Nachmittag kann dich abends noch wach halten, auch wenn du es nicht merkst. Versuch mal, nach dem Mittagessen keinen mehr zu trinken.',
        ),
      ),
      owl: OwlLine(
        'Der Rechner zeigt dir eine Spanne, weil jeder Mensch Koffein unterschiedlich schnell abbaut.',
        mood: OwlMood.thinking,
      ),
      activity: CaffeineCalcActivity(
        title: 'Koffein-Rechner',
        instruction:
            'Wähle ein Getränk, die Uhrzeit und deine Zubettgehzeit. Ändere die Werte und sieh, was sich verschiebt.',
        learningGoal:
            'Du kannst abschätzen, wie lange Koffein nachwirkt, und eine eigene Uhrzeit für den letzten Kaffee festlegen.',
        hint: 'Probier aus, was passiert, wenn du den Kaffee von 17 Uhr auf 13 Uhr verlegst.',
        // Quelle: Halbwertszeit nach AGES (2 bis 8 Stunden), Koffeingehalte
        // nach BfR (übliche Portionen).
        halfLifeShortHours: 2,
        halfLifeLongHours: 8,
        drinks: [
          CaffeineDrink(label: 'Tasse Filterkaffee', milligrams: 90),
          CaffeineDrink(label: 'Espresso', milligrams: 80),
          CaffeineDrink(label: 'Schwarzer Tee', milligrams: 45),
          CaffeineDrink(label: 'Dose Cola', milligrams: 35),
          CaffeineDrink(label: 'Energydrink', milligrams: 80),
        ],
      ),
    ),
    KnowledgeSlide(
      title: 'Alkohol ist kein Schlafmittel',
      paragraphs: [
        // Quelle: Ebrahim et al. 2013; Gardiner et al. 2025 (27 Studien: schon
        // etwa zwei Getränke verkürzen den REM-Schlaf; wie stark man nachts
        // wacher liegt, bleibt unsicher).
        // TODO(fachlich): Ebrahim 2013 und Gardiner 2025 bewerten die zweite
        // Nachthälfte unterschiedlich sicher; Formulierung prüfen.
        'Alkohol kann müde machen, und manche schlafen damit schneller ein. Der Schlaf danach ist aber oft nicht so gut: Schon etwa zwei Getränke verkürzen den REM-Schlaf, in dem wir lebhaft träumen. Viele wachen außerdem in der zweiten Nachthälfte häufiger auf.',
        // Quelle: AWMF 2025, S. 14 („keinesfalls als Schlafmittel einsetzen“).
        'Die deutsche Leitlinie rät deshalb, Alkohol nicht als Schlafmittel zu verwenden. Wer regelmäßig damit einschläft, gewöhnt sich leicht daran und kann irgendwann schlecht darauf verzichten.',
        // TODO(fachlich): Hinweis zu regelmäßigem Trinken und zum Absetzen
        // prüfen.
        'Trinkst du jeden Abend, um schlafen zu können, oder fällt es dir schwer, darauf zu verzichten? Dann sprich mit deiner Ärztin oder deinem Arzt. Wer viel und regelmäßig getrunken hat, sollte nicht ohne ärztlichen Rat von heute auf morgen aufhören.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Helga trinkt abends gern ein Glas Rotwein.',
            OwlLine(
              'Helga trinkt um vier mit ihrer Nachbarin Kaffee und abends gern ein Glas Rotwein. Damit schlafe ich besser, sagt sie. Das hört man oft, und es stimmt sogar ein kleines bisschen.',
              mood: OwlMood.curious,
            ),
          ),
          TalkSection(
            'Müde ja, aber der Schlaf wird oft unruhiger.',
            OwlLine(
              'Alkohol kann müde machen, und manche schlafen damit schneller ein. Der Schlaf danach ist aber oft nicht so gut. Der Traumschlaf wird kürzer, und viele wachen in der zweiten Nachthälfte häufiger auf. Als Schlafmittel taugt er also nicht.',
              mood: OwlMood.thinking,
            ),
          ),
          TalkSection(
            'Helga probiert es zwei Wochen anders.',
            OwlLine(
              'Helga will es ausprobieren. Um vier trinkt sie jetzt Kräutertee, und den Rotwein gibt es nur noch ab und zu zum Essen. Im Tagebuch schaut sie nach zwei Wochen, ob sie gegen Morgen weniger wach liegt.',
              mood: OwlMood.encouraging,
            ),
          ),
          TalkSection(
            'Schwer, darauf zu verzichten? Hol dir Rat.',
            OwlLine(
              'Vielleicht brauchst du abends Alkohol, um überhaupt schlafen zu können. Dafür musst du dich nicht schämen. Sprich bitte mit deiner Ärztin oder deinem Arzt, und hör nicht plötzlich ganz auf, wenn du regelmäßig viel trinkst. Das kann gefährlich sein.',
              mood: OwlMood.comforting,
            ),
          ),
        ],
        simpler: OwlLine(
          'Wein kann müde machen. Danach schläft man aber oft schlechter. Deshalb ist er kein gutes Mittel zum Einschlafen.',
        ),
      ),
      owl: OwlLine(
        'Dass ein Glas Wein beim Einschlafen hilft, hört man oft. Nur geht die Nacht danach ja noch weiter.',
        mood: OwlMood.thinking,
      ),
      example: KnowledgeExample(
        situation:
            'Helga trinkt um 16 Uhr mit ihrer Nachbarin Kaffee und abends gern ein Glas Rotwein, „damit ich besser schlafe“.',
        solutionSteps: [
          'Um 16 Uhr trinkt sie jetzt Kräutertee. Ihren Kaffee gibt es am Vormittag.',
          'Rotwein trinkt sie nur noch ab und zu zum Essen und nicht mehr zum Einschlafen.',
          'Nach zwei Wochen schaut sie im Tagebuch nach, ob sie gegen Morgen weniger wach liegt.',
        ],
      ),
    ),
    KnowledgeSlide(
      title: 'Bewegung und andere Gerüchte',
      paragraphs: [
        // Quelle: AWMF 2025, S. 14 (regelmäßige körperliche Aktivität).
        'Regelmäßige Bewegung wird für einen gesunden Schlaf empfohlen. Es muss kein Sport sein. Ein täglicher Spaziergang zählt auch, und du bekommst dabei gleich Tageslicht ab.',
        // Quelle: Stutz et al. 2019 (Metaanalyse, gesunde Erwachsene).
        'Dass Sport am Abend grundsätzlich den Schlaf stört, stimmt nicht. Bei gesunden Erwachsenen fanden Forschende dafür keinen Beleg. Nur sehr anstrengendes Training, das weniger als eine Stunde vor dem Schlafengehen endet, kann das Einschlafen erschweren.',
        'Über Schlaf wird viel behauptet. Prüf ein paar Aussagen.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Bewegung tut dem Schlaf gut.',
            OwlLine(
              'Wer sich regelmäßig bewegt, tut auch seinem Schlaf etwas Gutes. Es muss gar kein Sport sein. Ein Spaziergang am Tag zählt auch, und du bekommst dabei gleich Tageslicht ab.',
              mood: OwlMood.encouraging,
            ),
          ),
          TalkSection(
            'Sport am Abend ist meistens kein Problem.',
            OwlLine(
              'Vielleicht hast du gehört, dass man abends keinen Sport mehr machen soll. So streng muss man das nicht sehen. Nur wenn du dich richtig auspowerst und kurz danach ins Bett willst, kann das Einschlafen schwerer werden.',
            ),
          ),
          TalkSection(
            'Nimm, was dir Freude macht.',
            OwlLine(
              'Wenn dir der Tanzkurs am Abend guttut, geh ruhig weiter hin. Schau im Tagebuch, wie du danach schläfst. Dein eigener Eindruck zählt hier mehr als eine allgemeine Regel.',
              mood: OwlMood.comforting,
            ),
          ),
          TalkSection(
            'Stimmt das, oder ist es ein Gerücht?',
            OwlLine(
              'Über Schlaf wird ja viel erzählt. Unten findest du ein paar Sätze, die man immer wieder hört. Was meinst du, was davon stimmt?',
              mood: OwlMood.curious,
            ),
          ),
        ],
        simpler: OwlLine(
          'Beweg dich jeden Tag ein bisschen, am besten draußen. Abends ist Sport meistens auch in Ordnung, nur nicht ganz wild direkt vor dem Schlafen.',
        ),
      ),
      owl: OwlLine(
        'Über Schlaf wird viel erzählt. Was meinst du, was davon stimmt?',
        mood: OwlMood.curious,
      ),
      activity: CategorizeActivity(
        title: 'Mythos oder belegt?',
        instruction: 'Ordne jede Aussage ein.',
        learningGoal:
            'Du kannst verbreitete Annahmen über Alkohol, Koffein und Bewegung einordnen.',
        categories: mythCategories,
        items: [
          CategorizeItem(
            label: 'Ein Glas Wein am Abend ist eine gute Einschlafhilfe.',
            category: 0,
            explanation:
                'Manche schlafen damit schneller ein. Der Schlaf danach wird aber oft unruhiger.',
          ),
          CategorizeItem(
            label: 'Sport am Abend ruiniert immer den Schlaf.',
            category: 0,
            explanation:
                'Den meisten schadet er nicht. Nur sehr anstrengendes Training kurz vor dem Schlafengehen kann das Einschlafen erschweren.',
          ),
          CategorizeItem(
            label: 'Ein Kaffee am Nachmittag kann abends noch wirken.',
            category: 1,
            explanation:
                'Koffein wird langsam abgebaut. Von einem Kaffee um 16 Uhr kann am Abend noch ein guter Teil im Körper sein.',
          ),
          CategorizeItem(
            label: 'Mit den richtigen Schlaftipps verschwindet jedes Schlafproblem.',
            category: 0,
            explanation:
                'Bei länger anhaltenden Schlafproblemen reichen Tipps allein meist nicht. Besser belegt ist das ganze Training, das du hier machst.',
          ),
          CategorizeItem(
            label: 'Regelmäßige Bewegung kann den Schlaf unterstützen.',
            category: 1,
            explanation:
                'Deshalb steht sie auch in der Leitlinie. Draußen bekommst du außerdem Tageslicht, und das hilft deiner inneren Uhr.',
          ),
        ],
      ),
    ),
  ],
  questions: [
    KnowledgeQuestion(
      prompt: 'Warum hilft es, den Wecker nachts zur Wand zu drehen?',
      options: [
        QuizOption(
          text: 'Weil die Leuchtziffern das Zimmer zu hell machen',
          feedback:
              'Das bisschen Licht macht meist wenig aus. Wichtiger ist, was du denkst, wenn du die Uhrzeit siehst.',
        ),
        QuizOption(
          text: 'Weil du dann nicht nachrechnest, wie viel Schlaf noch bleibt',
          feedback: 'Das Nachrechnen macht Sorgen, und Sorgen halten wach.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'Weil man dann den Wecker nicht hört',
          feedback: 'Klingeln hörst du ihn trotzdem. Du siehst nur die Uhrzeit nicht.',
        ),
      ],
    ),
    KnowledgeQuestion(
      prompt: 'Wie wirkt Alkohol auf den Schlaf?',
      options: [
        QuizOption(
          text: 'Er macht den ganzen Schlaf tiefer und erholsamer',
          feedback:
              'Müde macht er vielleicht. Der Schlaf danach wird aber oft unruhiger.',
        ),
        QuizOption(
          text: 'Er kann müde machen, stört aber oft den Schlaf danach',
          feedback: 'Deshalb ist Alkohol als Einschlafhilfe nicht geeignet.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'Er hat keine Wirkung auf den Schlaf',
          feedback: 'Doch. Schon etwa zwei Getränke verkürzen den Traumschlaf.',
        ),
      ],
    ),
    KnowledgeQuestion(
      prompt: 'Was gilt für Koffein?',
      options: [
        QuizOption(
          text: 'Nach zwei Stunden ist es vollständig abgebaut',
          feedback:
              'So schnell geht es bei niemandem. Oft ist nach mehreren Stunden erst die Hälfte weg.',
        ),
        QuizOption(
          text: 'Es wirkt bei allen Menschen gleich lange',
          feedback:
              'Das ist sehr verschieden. Deshalb zeigt der Rechner auch eine Spanne.',
        ),
        QuizOption(
          text: 'Es kann noch Stunden später den Schlaf stören',
          feedback: 'Deshalb lohnt es sich, nach dem Mittagessen darauf zu verzichten.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
      ],
    ),
  ],
  dailyTask: DailyTask(
    title: 'Eine Sache ändern',
    instruction:
        'Such dir heute eine einzige Sache aus. Dreh zum Beispiel den Wecker zur Wand, leg das Handy weiter weg oder trink nach dem Mittagessen keinen Kaffee mehr. Bleib eine Woche dabei und schau dann ins Tagebuch.',
  ),
  takeaways: [
    'Schlaftipps allein reichen meist nicht, sie können dein Training aber ergänzen.',
    'Koffein kann noch Stunden später stören. Nach dem Mittagessen lieber keines mehr.',
    'Alkohol ist kein Schlafmittel. Der Schlaf danach wird oft unruhiger.',
    'Regelmäßige Bewegung tut gut, und meistens darf es auch am Abend sein.',
  ],
  sources: [
    awmf2025,
    edinger2021,
    tang2007,
    drake2013,
    gardinerCaffeine2023,
    agesCaffeine,
    bfrCaffeine,
    ebrahim2013,
    gardinerAlcohol2025,
    stutz2019,
  ],
);
