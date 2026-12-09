import '../knowledge_model.dart';
import 'course_sources.dart';

/// M10 Schlafumgebung und Gewohnheiten: Schlafzimmer, Koffein, Alkohol und
/// Bewegung – was belegt ist und was Mythos.
// Quellen: Tang et al. 2007 (Uhr beobachten); Drake et al. 2013 (Koffein);
// Ebrahim et al. 2013 (Alkohol); Stutz et al. 2019 (Sport am Abend);
// Edinger et al. 2021 (Schlafhygiene allein nicht empfohlen);
// AWMF S3 Insomnie 2025.
const habitsModule = KnowledgeModule(
  id: 'm10-habits',
  title: 'Schlafumgebung und Gewohnheiten',
  subtitle: 'Licht, Koffein, Alkohol, Bewegung – was belegt ist und was Mythos',
  estimatedMinutes: 14,
  slides: [
    KnowledgeSlide(
      title: 'Ein Blick ins Schlafzimmer',
      paragraphs: [
        'Rund ums Schlafen kursieren viele Tipps, oft unter dem Namen Schlafhygiene. Einige sind gut begründet, andere eher Gewohnheit.',
        'Wichtig zu wissen: Schlafhygiene allein reicht bei anhaltenden Schlafproblemen meist nicht. Die amerikanische Leitlinie rät davon ab, sie als einzige Behandlung zu nutzen. Als Ergänzung zu dem, was du im Kurs schon machst, kann sie aber helfen.',
        'Schau dich in einem Schlafzimmer um: Was ist dort für den Schlaf wichtig?',
      ],
      owl: OwlLine(
        'Tipp die Dinge im Zimmer an. Zu jedem gibt es einen kurzen Hinweis.',
        mood: OwlMood.curious,
      ),
      activity: HotspotActivity(
        title: 'Das Schlafzimmer',
        instruction: 'Tippe jede markierte Stelle an.',
        learningGoal:
            'Du kennst die wichtigsten Punkte einer schlaffreundlichen Umgebung und weißt, welche davon belegt sind.',
        hint: 'Es gibt sechs Stellen: Uhr, Handy, Thermometer, Lampe, Fenster und Bett.',
        spots: [
          Hotspot(
            label: 'Wecker mit Leuchtziffern',
            icon: HotspotIcon.clock,
            x: 0.08,
            y: 0.55,
            explanation:
                'Wer nachts auf die Uhr schaut, rechnet oft nach, wie viel Schlaf noch bleibt. Studien zeigen, dass das Sorgen und Wachliegen verstärken kann. Dreh den Wecker zur Wand – klingeln tut er trotzdem.',
          ),
          Hotspot(
            label: 'Handy auf dem Nachttisch',
            icon: HotspotIcon.phone,
            x: 0.28,
            y: 0.5,
            explanation:
                'Helles Licht am Abend und anregende Inhalte können das Müdewerden verzögern. Leg das Handy außerhalb der Reichweite, am besten in ein anderes Zimmer, und nutz einen einfachen Wecker.',
          ),
          Hotspot(
            label: 'Thermometer',
            icon: HotspotIcon.thermometer,
            x: 0.92,
            y: 0.15,
            // TODO(fachlich): Angabe zur Raumtemperatur prüfen; bewusst ohne
            // feste Gradzahl.
            explanation:
                'Die meisten schlafen in einem eher kühlen Zimmer besser als in einem warmen. Eine feste ideale Temperatur gibt es nicht. Wichtig ist, dass du nicht frierst und nicht schwitzt.',
          ),
          Hotspot(
            label: 'Lampe',
            icon: HotspotIcon.lamp,
            x: 0.5,
            y: 0.05,
            explanation:
                'Dunkelheit unterstützt den Schlaf. Wenn Licht von draußen stört, helfen Vorhänge oder eine Schlafmaske. Abends vor dem Schlafen gedämpftes, warmes Licht nutzen.',
          ),
          Hotspot(
            label: 'Fenster',
            icon: HotspotIcon.window,
            x: 0.75,
            y: 0.1,
            explanation:
                'Lärm kann den Schlaf stören, auch wenn man nicht ganz aufwacht. Ohrstöpsel oder ein gleichmäßiges Hintergrundgeräusch können helfen. Lüften vor dem Schlafen sorgt für frische, kühle Luft.',
          ),
          Hotspot(
            label: 'Bett',
            icon: HotspotIcon.bed,
            x: 0.55,
            y: 0.7,
            explanation:
                'Das Bett ist zum Schlafen und für Sex da, nicht für Arbeit, Serien oder Grübeln. So bleibt die Verbindung von Bett und Schlaf stark, wie in Modul 6.',
          ),
        ],
      ),
    ),
    KnowledgeSlide(
      title: 'Koffein wirkt länger, als man denkt',
      paragraphs: [
        // Quelle: Drake et al. 2013: 400 mg Koffein sechs Stunden vor dem
        // Zubettgehen verkürzten den Schlaf messbar.
        'Koffein macht wach, indem es das Signal für Schlafdruck im Gehirn dämpft. In einer Studie verkürzte eine hohe Dosis Koffein den Schlaf auch dann noch, wenn sie sechs Stunden vor dem Zubettgehen genommen wurde.',
        // TODO(fachlich): Spanne der Halbwertszeit (3 bis 7 Stunden) und
        // Koffeingehalte der Getränke prüfen (Orientierung: EFSA 2015).
        'Wie schnell der Körper Koffein abbaut, ist von Mensch zu Mensch sehr verschieden. Bei vielen ist nach etwa 3 bis 7 Stunden die Hälfte abgebaut, bei manchen dauert es länger, etwa in der Schwangerschaft. Rechne aus, wie viel bei dir beim Zubettgehen noch wirken könnte.',
      ],
      owl: OwlLine(
        'Der Rechner zeigt eine Spanne, keine genaue Zahl. Wie schnell du Koffein abbaust, ist ganz persönlich.',
        mood: OwlMood.thinking,
      ),
      activity: CaffeineCalcActivity(
        title: 'Koffein-Rechner',
        instruction:
            'Wähle ein Getränk, die Uhrzeit und deine Zubettgehzeit. Ändere die Werte und sieh, was sich verschiebt.',
        learningGoal:
            'Du kannst abschätzen, wie lange Koffein nachwirkt, und eine eigene Uhrzeit für den letzten Kaffee festlegen.',
        hint: 'Probier aus, was passiert, wenn du den Kaffee von 17 Uhr auf 13 Uhr verlegst.',
        halfLifeShortHours: 3,
        halfLifeLongHours: 7,
        drinks: [
          CaffeineDrink(label: 'Tasse Filterkaffee', milligrams: 90),
          CaffeineDrink(label: 'Espresso', milligrams: 80),
          CaffeineDrink(label: 'Schwarzer Tee', milligrams: 50),
          CaffeineDrink(label: 'Dose Cola', milligrams: 35),
          CaffeineDrink(label: 'Energydrink', milligrams: 80),
        ],
      ),
    ),
    KnowledgeSlide(
      title: 'Alkohol, Bewegung und andere Mythen',
      paragraphs: [
        'Alkohol macht zunächst schläfrig. In der zweiten Nachthälfte wird der Schlaf aber oft unruhiger, mit mehr Aufwachen. Als Einschlafhilfe taugt er deshalb nicht.',
        'Regelmäßige Bewegung tut dem Schlaf gut. Und Sport am Abend schadet den meisten weniger als gedacht: Nur sehr anstrengendes Training kurz vor dem Zubettgehen kann das Einschlafen verzögern.',
        'Prüf ein paar verbreitete Aussagen.',
      ],
      owl: OwlLine(
        'Manche Gewohnheiten sind besser als ihr Ruf, andere schlechter. Schauen wir genau hin.',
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
                'Alkohol erleichtert vielleicht das Einschlafen, stört aber die zweite Nachthälfte. Unterm Strich wird der Schlaf eher schlechter.',
          ),
          CategorizeItem(
            label: 'Sport am Abend ruiniert immer den Schlaf.',
            category: 0,
            explanation:
                'Moderater Sport am Abend schadet den meisten nicht. Nur sehr anstrengendes Training kurz vor dem Zubettgehen kann das Einschlafen verzögern.',
          ),
          CategorizeItem(
            label: 'Ein Kaffee am Nachmittag kann abends noch wirken.',
            category: 1,
            explanation:
                'Koffein wird langsam abgebaut. Was um 16 Uhr getrunken wird, ist beim Zubettgehen oft noch zu einem guten Teil im Körper.',
          ),
          CategorizeItem(
            label: 'Schlafhygiene allein löst anhaltende Schlafprobleme.',
            category: 0,
            explanation:
                'Die Leitlinien empfehlen Schlafhygiene nicht als alleinige Behandlung. Wirksam ist die Kombination aus Schlaffenster, Stimuluskontrolle und den übrigen Bausteinen der KVT-I.',
          ),
          CategorizeItem(
            label: 'Regelmäßige Bewegung am Tag kann den Schlaf unterstützen.',
            category: 1,
            explanation:
                'Bewegung tagsüber kann helfen, besser zu schlafen, und tut auch sonst gut. Ein Spaziergang im Tageslicht hilft zudem der inneren Uhr.',
          ),
        ],
      ),
      example: KnowledgeExample(
        situation:
            'Helga trinkt um 16 Uhr mit ihrer Nachbarin Kaffee und abends gern ein Glas Rotwein, „damit ich besser schlafe“.',
        solutionSteps: [
          'Sie verlegt den Nachmittagskaffee auf die Mittagszeit und trinkt um 16 Uhr Kräutertee.',
          'Den Rotwein trinkt sie nicht mehr als Einschlafhilfe, sondern wenn überhaupt zum Essen.',
          'Nach zwei Wochen sieht sie im Tagebuch, ob sich die Wachzeit am frühen Morgen verändert.',
        ],
      ),
    ),
  ],
  questions: [
    KnowledgeQuestion(
      prompt: 'Warum hilft es, den Wecker nachts zur Wand zu drehen?',
      options: [
        QuizOption(
          text: 'Weil das Licht der Ziffern den Schlaf verhindert',
          feedback: 'Das Licht spielt eine kleine Rolle. Wichtiger ist, was im Kopf passiert, wenn man auf die Uhr schaut.',
        ),
        QuizOption(
          text: 'Weil Uhr-Schauen zum Nachrechnen und Sorgen führt',
          feedback: 'Genau. Wer rechnet, wie viel Schlaf noch bleibt, wird wacher.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'Weil man dann den Wecker nicht hört',
          feedback: 'Der Wecker klingelt trotzdem. Es geht nur darum, nicht auf die Ziffern zu schauen.',
        ),
      ],
    ),
    KnowledgeQuestion(
      prompt: 'Wie wirkt Alkohol auf den Schlaf?',
      options: [
        QuizOption(
          text: 'Er macht den ganzen Schlaf tiefer und erholsamer',
          feedback: 'Zu Beginn vielleicht schläfriger, aber die zweite Nachthälfte wird oft unruhiger.',
        ),
        QuizOption(
          text: 'Er macht schläfrig, stört aber die zweite Nachthälfte',
          feedback: 'Genau. Darum taugt Alkohol nicht als Einschlafhilfe.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'Er hat keine Wirkung auf den Schlaf',
          feedback: 'Doch, Alkohol verändert den Schlaf deutlich, vor allem in der zweiten Nachthälfte.',
        ),
      ],
    ),
    KnowledgeQuestion(
      prompt: 'Was gilt für Koffein?',
      options: [
        QuizOption(
          text: 'Nach zwei Stunden ist es vollständig abgebaut',
          feedback: 'Koffein wird deutlich langsamer abgebaut. Nach mehreren Stunden ist oft erst die Hälfte weg.',
        ),
        QuizOption(
          text: 'Es wirkt bei allen Menschen gleich lange',
          feedback: 'Der Abbau ist sehr individuell. Darum zeigt der Rechner eine Spanne.',
        ),
        QuizOption(
          text: 'Es kann noch Stunden später den Schlaf beeinflussen',
          feedback: 'Genau. Eine eigene Uhrzeit für den letzten Kaffee hilft.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
      ],
    ),
  ],
  dailyTask: DailyTask(
    title: 'Eine Sache im Schlafzimmer ändern',
    instruction:
        'Such dir heute eine Sache aus: Wecker zur Wand drehen, Handy aus dem Schlafzimmer oder eine Uhrzeit für den letzten Kaffee festlegen.',
  ),
  takeaways: [
    'Schlafhygiene ergänzt die KVT-I, ersetzt sie aber nicht.',
    'Koffein wirkt viele Stunden nach; wie lange, ist individuell.',
    'Alkohol stört die zweite Nachthälfte. Bewegung am Tag tut dem Schlaf gut.',
  ],
  sources: [tang2007, drake2013, ebrahim2013, stutz2019, edinger2021],
);
