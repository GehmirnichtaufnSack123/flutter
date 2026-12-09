import '../knowledge_model.dart';

/// Sicherheitsfragen vor dem Schlaffenster. Schlafrestriktion erhöht anfangs
/// die Tagesmüdigkeit und kann bei bestimmten Erkrankungen schaden.
// Quellen: AWMF S3 Insomnie 2025 (Kap. Schlafrestriktion, Kontraindikationen);
// Riemann et al. 2023; Kyle et al. 2014 (Nebenwirkungen der Schlafrestriktion).
// TODO(fachlich): Liste und Formulierungen der Ausschlussgründe prüfen,
// insbesondere Schwangerschaft und Schichtarbeit.
const sleepWindowSafetyItems = [
  SafetyItem(
    question:
        'Fährst du beruflich, etwa Bus, Lkw oder Taxi, oder arbeitest du an gefährlichen Maschinen oder in großer Höhe?',
    reason:
        'Ein Schlaffenster macht in den ersten Wochen müder. Bei solchen Tätigkeiten kann das gefährlich werden.',
  ),
  SafetyItem(
    question: 'Ist bei dir eine bipolare Störung bekannt?',
    reason:
        'Weniger Schlaf kann bei einer bipolaren Störung eine manische Phase auslösen.',
  ),
  SafetyItem(
    question: 'Hast du eine Epilepsie oder ein anderes Anfallsleiden?',
    reason: 'Schlafmangel kann Anfälle begünstigen.',
  ),
  SafetyItem(
    question: 'Bist du schwanger?',
    reason:
        'In der Schwangerschaft sollte eine Verkürzung der Bettzeit nur ärztlich begleitet erfolgen.',
  ),
  SafetyItem(
    question: 'Arbeitest du im Schichtdienst oder nachts?',
    reason:
        'Mit wechselnden Arbeitszeiten passt ein festes Schlaffenster oft nicht. Das sollte individuell geplant werden.',
  ),
  SafetyItem(
    question:
        'Schnarchst du laut, oder hat jemand bei dir Atemaussetzer im Schlaf bemerkt?',
    reason:
        'Das können Zeichen einer Schlafapnoe sein. Sie sollte vorher ärztlich abgeklärt werden.',
  ),
  SafetyItem(
    question:
        'Nickst du tagsüber ungewollt ein, etwa beim Fernsehen, beim Lesen oder am Steuer?',
    reason:
        'Starke Tagesschläfrigkeit spricht gegen eine kürzere Bettzeit, bis die Ursache geklärt ist.',
  ),
];

/// M5 Dein Schlaffenster: Ausgangswoche, warum weniger Zeit im Bett den
/// Schlaf verdichtet, Einrichtung mit Sicherheitsfragen und die Grundregeln.
// Quellen: AWMF S3 Insomnie 2025; Edinger et al. 2021 (AASM); Riemann et al.
// 2023; Kyle et al. 2014.
const sleepWindowModule = KnowledgeModule(
  id: 'm5-sleep-window',
  title: 'Dein Schlaffenster',
  subtitle: 'Weniger Zeit wach im Bett, dichterer Schlaf',
  estimatedMinutes: 15,
  slides: [
    KnowledgeSlide(
      title: 'Deine Ausgangswoche',
      paragraphs: [
        'Deine eingetragenen Nächte sind jetzt die Grundlage für den wichtigsten Schritt im Kurs: dein Schlaffenster.',
        // Quelle: Edinger et al. 2021: Schlafrestriktion auch als Einzelmaßnahme
        // empfohlen (bedingte Empfehlung); AWMF 2025: Kernbaustein der KVT-I.
        'Fachlich heißt das Schlafrestriktion. Du verbringst vorübergehend nur so viel Zeit im Bett, wie du im Moment tatsächlich schläfst. Sie ist ein Kernbaustein der KVT-I, und die amerikanische Leitlinie empfiehlt sie auch für sich allein.',
        'Schau dir zuerst an, wie deine Nächte bisher aussahen: Wie viel der Zeit im Bett hast du geschlafen, und wie viel lagst du wach?',
      ],
      owl: OwlLine(
        'In deinen letzten {averagedNights} Nächten lagst du im Schnitt {avgAwakeInBed} wach im Bett.',
        mood: OwlMood.thinking,
        fallback: OwlLine(
          'Schauen wir gemeinsam auf deine Nächte. Wie viel Zeit davon warst du wach im Bett?',
          mood: OwlMood.thinking,
        ),
        simpler: OwlLine(
          'Der helle Teil jedes Balkens ist wache Zeit im Bett. Die wollen wir verkleinern.',
        ),
      ),
      activity: DiaryInsightActivity(
        title: 'Deine Nächte im Überblick',
        instruction:
            'Jeder Balken ist eine Nacht. Die ganze Länge ist die Zeit im Bett, der gefüllte Teil die geschätzte Schlafdauer.',
        learningGoal:
            'Du erkennst, wie viel deiner Zeit im Bett du wach verbringst.',
        hint:
            'Schau, wo der helle Teil groß ist. Das sind Nächte mit viel Wachliegen.',
        kind: DiaryInsightKind.baselineWeek,
        fallback:
            'Für deine eigene Auswertung fehlen noch Nächte: Ich brauche 7 eingetragene Nächte aus den letzten 14 Tagen. Bis dahin hilft das Beispiel auf der nächsten Seite.',
      ),
    ),
    KnowledgeSlide(
      title: 'Weniger Zeit im Bett, dichterer Schlaf',
      paragraphs: [
        'Wer schlecht schläft, geht oft früher ins Bett oder bleibt morgens länger liegen, um Schlaf nachzuholen. Dadurch wächst aber vor allem die Zeit, in der man wach liegt.',
        'Mit einem Schlaffenster baut sich bis zum Abend mehr Schlafdruck auf. Du schläfst leichter ein, wachst seltener auf, und der Schlaf wird dichter.',
        // TODO(fachlich): Zeitangabe „nach ein bis zwei Wochen“ prüfen.
        'In den ersten ein bis zwei Wochen bist du tagsüber oft müder. Das ist ein erwartbarer Teil des Weges und meist vorübergehend. Sobald dein Schlaf dichter ist, wird das Fenster schrittweise wieder länger.',
      ],
      owl: OwlLine(
        'Probier den Regler aus. Achte darauf, was mit der wachen Zeit im Bett passiert.',
        mood: OwlMood.curious,
        simpler: OwlLine(
          'Kürzer im Bett heißt nicht weniger Schlaf, sondern weniger Wachliegen.',
        ),
      ),
      activity: SleepWindowActivity(
        title: 'Das Schlaffenster ausprobieren',
        instruction:
            'Verschiebe den Regler und beobachte, wie sich Wachzeit und Schlafeffizienz verändern.',
        learningGoal:
            'Du verstehst, warum eine kürzere Bettzeit die wache Zeit im Bett verringert und die Schlafeffizienz erhöht.',
        hint:
            'Der Schlaf bleibt in der Übung gleich. Nur die wache Zeit im Bett wird kleiner.',
        scenario:
            'Jonas liegt jede Nacht 8 Stunden im Bett und schläft davon etwa 6 Stunden.',
        bedMinutes: 480,
        sleepMinutes: 360,
      ),
    ),
    KnowledgeSlide(
      title: 'Dein Schlaffenster einrichten',
      paragraphs: [
        'Jetzt planen wir dein Schlaffenster gemeinsam. Zuerst ein paar Fragen zur Sicherheit, dann wählst du deine feste Aufstehzeit, und zum Schluss legst du dein Bettzeit-Ziel fest.',
        'Du entscheidest. Ich mache einen Vorschlag, und du kannst etwas mehr Zeit wählen. Ohne deine Bestätigung beginnt nichts.',
      ],
      owl: OwlLine(
        'Nimm dir für die Fragen einen Moment Zeit. Ehrliche Antworten schützen dich.',
        mood: OwlMood.comforting,
      ),
      activity: SleepWindowSetupActivity(
        title: 'Schlaffenster planen',
        instruction:
            'Beantworte die Sicherheitsfragen, wähle deine Aufstehzeit und bestätige dein Bettzeit-Ziel.',
        learningGoal:
            'Du kennst dein Bettzeit-Ziel, deine feste Aufstehzeit und die früheste Zeit, zu der du ins Bett gehst.',
        hint:
            'Die früheste Zubettgehzeit ergibt sich aus Aufstehzeit minus Bettzeit-Ziel.',
        safetyItems: sleepWindowSafetyItems,
      ),
    ),
    KnowledgeSlide(
      title: 'Die Grundregeln',
      paragraphs: [
        // Quelle: Reizkontrolle nach Bootzin, AWMF 2025 und Edinger et al. 2021.
        'Damit das Schlaffenster wirkt, gehören ein paar Regeln dazu. Sie stammen aus der Reizkontrolle, einem weiteren Kernbaustein der KVT-I.',
        'Geh frühestens zu deiner Zubettgehzeit ins Bett, und erst, wenn du schläfrig bist. Müde allein reicht nicht; schläfrig heißt, dass dir die Augen zufallen.',
        // TODO(fachlich): „etwa eine Viertelstunde“ als Faustregel prüfen.
        'Wenn du nicht einschlafen kannst oder nachts länger wach liegst, steh auf. Als Faustregel gilt etwa eine Viertelstunde, geschätzt, ohne auf die Uhr zu schauen. Geh in einen anderen Raum und mach etwas Ruhiges bei gedämpftem Licht. Zurück ins Bett geht es, wenn du wieder schläfrig bist.',
        'Steh jeden Tag zur festen Aufstehzeit auf, auch am Wochenende und nach einer schlechten Nacht. Und leg dich tagsüber möglichst nicht hin.',
      ],
      owl: OwlLine(
        'Überleg dir schon jetzt, was du bis zur Bettzeit machst. Dann fällt das Wachbleiben am Abend leichter.',
        mood: OwlMood.encouraging,
        simpler: OwlLine(
          'Schläfrig ins Bett, wach raus aus dem Bett, jeden Morgen zur gleichen Zeit aufstehen.',
        ),
      ),
      activity: PlanActivity(
        title: 'Was mache ich bis zur Bettzeit?',
        instruction:
            'Wähle aus, womit du die Zeit bis zur Zubettgehzeit ruhig füllen möchtest.',
        learningGoal:
            'Du hast einen Plan für den Abend, damit du nicht vor deiner Zubettgehzeit einschläfst.',
        hint:
            'Gut sind ruhige Dinge, bei denen du nicht auf dem Sofa einnickst.',
        items: [
          PlanItem(
            id: 'm5-read',
            label: 'Lesen im Sessel statt im Bett',
            explanation:
                'Ein Buch oder eine Zeitschrift bei warmem Licht. Aufrecht sitzen hilft gegen Einnicken.',
          ),
          PlanItem(
            id: 'm5-audio',
            label: 'Musik oder Hörbuch',
            explanation:
                'Ruhig und ohne Bildschirm. So bleibt der Abend entspannt.',
          ),
          PlanItem(
            id: 'm5-chores',
            label: 'Leichte Handarbeit oder Aufräumen',
            explanation:
                'Etwas mit den Händen hält wach, ohne aufzuregen.',
          ),
          PlanItem(
            id: 'm5-walk',
            label: 'Kurzer Abendspaziergang',
            explanation:
                'Frische Luft am frühen Abend. Kurz vor dem Schlafen lieber nichts Anstrengendes.',
          ),
          PlanItem(
            id: 'm5-no-sofa',
            label: 'Nicht auf dem Sofa hinlegen',
            explanation:
                'Wer abends liegend einnickt, baut Schlafdruck ab, der in der Nacht fehlt.',
          ),
        ],
      ),
    ),
    KnowledgeSlide(
      title: 'Die ersten Wochen',
      paragraphs: [
        'Alle sieben Nächte schaust du mit mir in einem Wochen-Check-in auf deine Werte. Ist dein Schlaf dicht genug, schlage ich vor, das Fenster um 15 Minuten zu verlängern. Du entscheidest jedes Mal selbst.',
        // Quelle: AWMF 2025; Kyle et al. 2014 (Tagesmüdigkeit unter Schlafrestriktion).
        'Wenn du tagsüber sehr müde bist, fahr nicht Auto und bediene keine gefährlichen Maschinen. Nickst du ungewollt ein, verlängere dein Fenster und sprich mit deiner Ärztin oder deinem Arzt.',
        'Bei Krankheit oder auf Reisen kannst du das Schlaffenster pausieren. Fortsetzen kannst du es jederzeit mit einem kurzen Check-in.',
      ],
      owl: OwlLine(
        'Die ersten Wochen sind die anstrengendsten. Ich begleite dich dabei.',
        mood: OwlMood.encouraging,
      ),
      ask: OwlAsk(
        prompt: OwlLine(
          'Was beschäftigt dich beim Gedanken an die nächsten Wochen am meisten?',
          mood: OwlMood.curious,
        ),
        choices: [
          OwlChoice(
            label: 'Die Müdigkeit am Anfang',
            reply: OwlLine(
              'Verständlich. Die Müdigkeit ist meist vorübergehend. Plane in den ersten Tagen nichts, was viel Konzentration verlangt, und sei vorsichtig im Straßenverkehr.',
              mood: OwlMood.comforting,
            ),
          ),
          OwlChoice(
            label: 'Ob ich das durchhalte',
            reply: OwlLine(
              'Du musst nicht perfekt sein. Auch wenn es nicht jeden Tag klappt, wirkt das Schlaffenster. Im Check-in schauen wir gemeinsam, was hilft.',
              mood: OwlMood.encouraging,
            ),
          ),
          OwlChoice(
            label: 'Die Abende bis zur Bettzeit',
            reply: OwlLine(
              'Dein Plan von eben hilft dabei. Viele finden die letzte Stunde am schwersten. Steh ruhig zwischendurch auf und bewege dich ein wenig.',
              mood: OwlMood.encouraging,
            ),
          ),
        ],
      ),
      example: KnowledgeExample(
        situation:
            'Helga, 67, wacht seit Monaten gegen 4 Uhr auf und bleibt dann bis 7 Uhr liegen. Sie geht schon um 21:30 Uhr ins Bett, um genug Schlaf zu bekommen.',
        solutionSteps: [
          'Helga hat im Schnitt 6 Stunden geschlafen. Ihr Bettzeit-Ziel ist deshalb 6 Stunden.',
          'Sie wählt 6:00 Uhr als feste Aufstehzeit und geht frühestens um 0:00 Uhr ins Bett.',
          'Abends hört sie Hörbücher im Sessel, damit sie nicht vorher einnickt.',
          'Nach zwei Wochen wacht sie seltener früh auf. Im Check-in verlängert sie ihr Fenster um 15 Minuten.',
        ],
      ),
    ),
  ],
  questions: [
    KnowledgeQuestion(
      prompt: 'Wie entsteht der Vorschlag für dein Bettzeit-Ziel?',
      options: [
        QuizOption(
          text: 'Aus deiner mittleren Schlafdauer in der Ausgangswoche, nie unter 5 Stunden',
          feedback:
              'Genau. Das Fenster passt zu dem Schlaf, den du gerade bekommst, und wird später wieder länger.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'Immer 8 Stunden, weil das gesund ist',
          feedback:
              'Der Schlafbedarf ist individuell. Das Ziel richtet sich nach deinem tatsächlichen Schlaf.',
        ),
        QuizOption(
          text: 'So kurz wie möglich, damit es schneller wirkt',
          feedback:
              'Kürzer ist nicht besser. Unter 5 Stunden geht das Ziel nie, und die Untergrenze schützt dich.',
        ),
      ],
    ),
    KnowledgeQuestion(
      prompt: 'Du liegst nachts gefühlt lange wach und ärgerst dich. Was hilft am ehesten?',
      options: [
        QuizOption(
          text: 'Liegen bleiben und mit aller Kraft versuchen einzuschlafen',
          feedback:
              'Sich zum Schlafen zu zwingen macht meist wacher. Das Bett verknüpft sich dann mit Anstrengung.',
        ),
        QuizOption(
          text: 'Aufstehen, etwas Ruhiges in einem anderen Raum machen und schläfrig zurück ins Bett',
          feedback:
              'Richtig. So bleibt das Bett ein Ort für Schlaf, nicht für Grübeln.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'Auf die Uhr schauen, um zu sehen, wie viel Zeit noch bleibt',
          feedback:
              'Der Blick auf die Uhr setzt eher unter Druck. Schätzen reicht, auch hier.',
        ),
      ],
    ),
    KnowledgeQuestion(
      prompt: 'Nach einer schlechten Nacht: Wann stehst du am nächsten Morgen auf?',
      options: [
        QuizOption(
          text: 'Später, um Schlaf nachzuholen',
          feedback:
              'Das ist verständlich, schwächt aber den Schlafdruck für die nächste Nacht.',
        ),
        QuizOption(
          text: 'Zur festen Aufstehzeit wie an jedem anderen Tag',
          feedback:
              'Genau. Die feste Aufstehzeit hält deine innere Uhr stabil, und die nächste Nacht wird oft besser.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'Je nachdem, wie ich mich fühle',
          feedback:
              'Gerade nach schlechten Nächten hilft eine feste Zeit am meisten. Sie ist dein Anker.',
        ),
      ],
    ),
  ],
  dailyTask: DailyTask(
    title: 'Die erste Nacht im Fenster',
    instruction:
        'Geh heute frühestens zu deiner Zubettgehzeit ins Bett und steh morgen zur festen Aufstehzeit auf. Trag die Nacht morgens wie gewohnt ein.',
  ),
  takeaways: [
    'Das Schlaffenster verringert die wache Zeit im Bett. Der Schlaf wird dadurch dichter.',
    'Dein Bettzeit-Ziel richtet sich nach deiner Schlafdauer und liegt nie unter 5 Stunden.',
    'Feste Aufstehzeit, schläfrig ins Bett, bei langem Wachliegen aufstehen.',
    'In den ersten Wochen bist du oft müder. Bei starker Müdigkeit kein Auto fahren.',
  ],
  sources: [
    KnowledgeSource(
      citation:
          'AWMF (2025): Leitlinie „Insomnie bei Erwachsenen“ – Update 2025, S3, AWMF-Register-Nr. 063-003, Version 2.0.',
      url: 'https://www.awmf.org/aktuelles/awmf-aktuell/insomnie-bei-erwachsenen',
    ),
    KnowledgeSource(
      citation:
          'Edinger et al. (2021): Behavioral and psychological treatments for chronic insomnia disorder in adults: an American Academy of Sleep Medicine clinical practice guideline. J Clin Sleep Med 17(2), 255–262.',
      url: 'https://doi.org/10.5664/jcsm.8986',
    ),
    KnowledgeSource(
      citation:
          'Riemann et al. (2023): The European Insomnia Guideline: An update on the diagnosis and treatment of insomnia 2023. J Sleep Res 32(6), e14035.',
      url: 'https://doi.org/10.1111/jsr.14035',
    ),
    KnowledgeSource(
      citation:
          'Kyle et al. (2014): Sleep restriction therapy for insomnia is associated with reduced objective total sleep time, increased daytime somnolence, and objectively impaired vigilance. Sleep 37(2), 229–237.',
      url: 'https://doi.org/10.5665/sleep.3386',
    ),
  ],
);
