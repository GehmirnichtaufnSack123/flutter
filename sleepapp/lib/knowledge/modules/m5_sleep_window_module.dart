import '../knowledge_model.dart';
import '../safety_texts.dart';

/// Sicherheitsfragen vor dem Schlaffenster. Bettzeitrestriktion erhöht anfangs
/// die Tagesmüdigkeit und kann bei bestimmten Erkrankungen schaden.
// Quellen: AWMF S3 Insomnie 2025, S. 21 (Vorsicht bei gefährlichen
// Tätigkeiten, Epilepsie, bipolarer Störung und NREM-Parasomnie); Riemann et
// al. 2023; Kyle et al. 2014 (Nebenwirkungen der Bettzeitrestriktion).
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
    question:
        'Schlafwandelst du, oder stehst du nachts auf und weißt morgens nichts mehr davon?',
    reason:
        'Weniger Schlaf kann Schlafwandeln verstärken, und dabei kannst du dich verletzen. Bitte klär das vorher ärztlich ab.',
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
        // Quelle: Edinger et al. 2021: Bettzeitrestriktion auch als Einzelmaßnahme
        // empfohlen (bedingte Empfehlung); AWMF 2025: Kernbaustein der KVT-I.
        'Fachlich heißt das Bettzeitrestriktion, oft auch Schlafrestriktion genannt. Du verbringst vorübergehend nur so viel Zeit im Bett, wie du im Moment tatsächlich schläfst. Sie ist ein Kernbaustein der KVT-I, und die amerikanische Leitlinie empfiehlt sie auch für sich allein.',
        'Schau dir zuerst an, wie deine Nächte bisher aussahen: Wie viel der Zeit im Bett hast du geschlafen, und wie viel lagst du wach?',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Jetzt kommt der wichtigste Schritt.',
            OwlLine(
              'Du hast deine Nächte aufgeschrieben, und jetzt machen wir etwas daraus. Heute planen wir dein Schlaffenster. Das ist der wichtigste Schritt im ganzen Training, deshalb nehmen wir uns Zeit dafür.',
              mood: OwlMood.encouraging,
            ),
          ),
          TalkSection(
            'Bei deiner wachen Zeit im Bett setzen wir an.',
            OwlLine(
              'In deinen letzten {averagedNights} Nächten hast du im Schnitt {avgSleep} geschlafen. Wach im Bett warst du durchschnittlich {avgAwakeInBed}. Genau bei dieser wachen Zeit setzen wir an.',
              mood: OwlMood.thinking,
              fallback: OwlLine(
                'Schauen wir zuerst auf deine Nächte. Wie viel hast du geschlafen, und wie lange hast du wach im Bett gelegen? Genau bei dieser wachen Zeit setzen wir an.',
                mood: OwlMood.thinking,
              ),
            ),
          ),
          TalkSection(
            'So lange im Bett, wie du im Moment schläfst.',
            OwlLine(
              'Die Idee kennst du schon aus Modul 1. Eine Zeit lang verbringst du nur so viel Zeit im Bett, wie du im Moment tatsächlich schläfst. Fachleute nennen das Bettzeitrestriktion. Sie ist einer der wichtigsten Bausteine, wenn Schlafprobleme behandelt werden.',
            ),
          ),
          TalkSection(
            'Jeder Balken ist eine Nacht.',
            OwlLine(
              'Unten siehst du deine Nächte als Balken. Die ganze Länge ist die Zeit im Bett. Der gefüllte Teil ist Schlaf, der helle Teil ist Wachliegen. Schau mal, in welchen Nächten der helle Teil besonders groß ist.',
              mood: OwlMood.curious,
            ),
          ),
        ],
        simpler: OwlLine(
          'Der helle Teil jedes Balkens ist die Zeit, die du wach im Bett liegst. Diesen Teil wollen wir kleiner machen.',
        ),
      ),
      owl: OwlLine(
        'In deinen letzten {averagedNights} Nächten lagst du im Schnitt {avgAwakeInBed} wach im Bett.',
        mood: OwlMood.thinking,
        fallback: OwlLine(
          'Schauen wir gemeinsam auf deine Nächte. Wie viel Zeit davon warst du wach im Bett?',
          mood: OwlMood.thinking,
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
        // Quelle: Maurer et al. 2021 (Schlafdauer nach der Behandlung
        // unverändert); Kyle et al. 2014 (anfangs kürzerer Schlaf).
        'In den ersten ein bis zwei Wochen bist du tagsüber oft müder, und vielleicht schläfst du erst einmal etwas weniger. Das ist ein erwartbarer Teil des Weges und meist vorübergehend. Sobald dein Schlaf dichter ist, wird das Fenster schrittweise wieder länger.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Mehr Zeit im Bett ist meist mehr Wachliegen.',
            OwlLine(
              'Nehmen wir noch einmal Jonas. Er liegt acht Stunden im Bett und schläft davon sechs. Zwei Stunden liegt er also wach, und das fast jede Nacht. Würde er noch früher ins Bett gehen, würde er vor allem noch länger wach liegen.',
              mood: OwlMood.thinking,
            ),
          ),
          TalkSection(
            'Länger auf sein heißt mehr Schlafdruck.',
            OwlLine(
              'Verkürzt er seine Zeit im Bett, ist er abends länger auf. So sammelt sich mehr Schlafdruck an. Er schläft leichter ein, wacht seltener auf, und sein Schlaf wird dichter.',
            ),
          ),
          TalkSection(
            'Am Anfang bist du müder.',
            OwlLine(
              'Das kostet am Anfang Kraft. In den ersten ein bis zwei Wochen bist du tagsüber oft müder, und vielleicht schläfst du erst einmal etwas weniger. Meist lässt das wieder nach. Sobald dein Schlaf dichter ist, wird das Fenster Schritt für Schritt länger.',
              mood: OwlMood.comforting,
            ),
          ),
          TalkSection(
            'Probier es mit dem Regler aus.',
            OwlLine(
              'Probier es gleich aus. Verkürz Jonas’ Zeit im Bett mit dem Regler und achte auf die wache Zeit. In der Übung bleibt sein Schlaf gleich lang, damit du den Unterschied gut siehst. In Wirklichkeit kann er am Anfang etwas kürzer sein.',
              mood: OwlMood.curious,
            ),
          ),
        ],
        simpler: OwlLine(
          'Kürzer im Bett heißt vor allem: weniger Wachliegen. Am Anfang schläfst du vielleicht etwas weniger, dafür bald fester.',
        ),
      ),
      owl: OwlLine(
        'Probier den Regler aus. Achte darauf, was mit der wachen Zeit im Bett passiert.',
        mood: OwlMood.curious,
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
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Zuerst ein paar Fragen zur Sicherheit.',
            OwlLine(
              'Jetzt planen wir gemeinsam. Zuerst stelle ich dir ein paar Fragen zu deiner Sicherheit. Für manche Menschen passt ein Schlaffenster nicht, etwa bei einer Epilepsie oder einer bipolaren Störung. Antworte bitte ehrlich, das schützt dich. Gespeichert werden diese Antworten nicht.',
              mood: OwlMood.comforting,
            ),
          ),
          TalkSection(
            'Dann wählst du deine feste Aufstehzeit.',
            OwlLine(
              'Danach wählst du eine feste Aufstehzeit. Nimm eine Uhrzeit, die du wirklich an allen sieben Tagen schaffst, auch am Wochenende. Daran richtet sich alles andere aus.',
            ),
          ),
          TalkSection(
            'Daraus ergibt sich deine Zubettgehzeit.',
            OwlLine(
              'Dann schlage ich dir ein Bettzeit-Ziel vor. Es richtet sich danach, wie viel du im Moment schläfst, und ist nie kürzer als fünf Stunden. Ein Beispiel: Bei sechs Stunden Bettzeit und Aufstehen um halb sieben gehst du frühestens um halb eins ins Bett.',
              mood: OwlMood.thinking,
            ),
          ),
          TalkSection(
            'Du entscheidest.',
            OwlLine(
              'Du kannst auch etwas mehr Zeit wählen. Und wenn du noch kein Schlaffenster möchtest, machst du erst einmal nur mit der festen Aufstehzeit weiter. Ohne deine Bestätigung beginnt nichts.',
              mood: OwlMood.encouraging,
            ),
          ),
        ],
        simpler: OwlLine(
          'Du beantwortest ein paar Fragen und suchst dir eine Aufstehzeit aus. Ich rechne dir vor, wann du ins Bett gehen kannst. Und du sagst, ob du das so möchtest.',
        ),
      ),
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
        // Quelle: Stimuluskontrolle nach Bootzin, AWMF 2025 und Edinger et al. 2021.
        'Damit das Schlaffenster wirkt, gehören ein paar Regeln dazu. Fachlich heißen sie Stimuluskontrolle und sind ein weiterer Kernbaustein der KVT-I. Sie helfen dir auch dann, wenn du ohne Schlaffenster weitermachst.',
        'Geh frühestens zu deiner Zubettgehzeit ins Bett, und erst, wenn du schläfrig bist. Müde allein reicht nicht. Schläfrig heißt, dass dir die Augen zufallen.',
        // TODO(fachlich): „etwa eine Viertelstunde“ als Faustregel prüfen.
        'Wenn du nicht einschlafen kannst oder nachts länger wach liegst, steh auf. Als Faustregel gilt etwa eine Viertelstunde, geschätzt, ohne auf die Uhr zu schauen. Geh in einen anderen Raum und mach etwas Ruhiges bei gedämpftem Licht. Zurück ins Bett geht es, wenn du wieder schläfrig bist.',
        getUpRuleCaution,
        'Steh jeden Tag zur festen Aufstehzeit auf, auch am Wochenende und nach einer schlechten Nacht. Und leg dich tagsüber möglichst nicht hin.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Erst ins Bett, wenn du schläfrig bist.',
            OwlLine(
              'Zu deinen neuen Zeiten gehören ein paar Regeln. Sie helfen dir auch ohne Schlaffenster. Die erste: Geh nicht vor deiner Zubettgehzeit ins Bett, und auch dann erst, wenn du schläfrig bist. Schläfrig heißt, dass dir die Augen zufallen. Erschöpft zu sein reicht noch nicht.',
            ),
          ),
          TalkSection(
            'Liegst du lange wach, steh auf.',
            OwlLine(
              'Die zweite Regel klingt erst einmal hart: Liegst du länger wach, steh auf. Ungefähr nach einer Viertelstunde, nach Gefühl und ohne Uhr. Mach in einem anderen Raum etwas Ruhiges bei wenig Licht. Fallen dir die Augen zu, gehst du zurück ins Bett.',
              mood: OwlMood.thinking,
            ),
          ),
          TalkSection(
            'Bei manchen Erkrankungen erst ärztlich fragen.',
            OwlLine(
              'Auch diese Regel kann am Anfang Schlaf kosten. Hast du eine Epilepsie oder eine bipolare Störung, oder schlafwandelst du, dann besprich sie bitte zuerst mit deiner Ärztin oder deinem Arzt.',
              mood: OwlMood.comforting,
            ),
          ),
          TalkSection(
            'Jeden Morgen zur gleichen Zeit aufstehen.',
            OwlLine(
              'Die dritte Regel: Steh jeden Morgen zu deiner festen Zeit auf, auch am Wochenende und nach einer schlechten Nacht. Und leg dich tagsüber möglichst nicht hin. So nimmst du genug Schlafdruck mit in den Abend.',
            ),
          ),
          TalkSection(
            'Was machst du bis zur Bettzeit?',
            OwlLine(
              'Deine Abende werden jetzt vielleicht länger, und das ist erst einmal ungewohnt. Überleg dir deshalb schon heute, was du bis zur Bettzeit machst. Gut sind ruhige Dinge, bei denen du nicht einnickst. Ein paar Ideen findest du hier.',
              mood: OwlMood.encouraging,
            ),
          ),
        ],
        simpler: OwlLine(
          'Schläfrig ins Bett, raus aus dem Bett, wenn du lange wach liegst, und jeden Morgen zur gleichen Zeit aufstehen.',
        ),
      ),
      owl: OwlLine(
        'Überleg dir schon jetzt, was du bis zur Bettzeit machst. Dann fällt das Wachbleiben am Abend leichter.',
        mood: OwlMood.encouraging,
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
        'Alle sieben Nächte schaust du mit mir in einem Wochen-Check-in auf deine Werte. Hast du ein Schlaffenster und ist dein Schlaf dicht genug, schlage ich vor, es um 15 Minuten zu verlängern. Du entscheidest jedes Mal selbst.',
        // Quelle: AWMF 2025; Kyle et al. 2014 (Tagesmüdigkeit unter Bettzeitrestriktion).
        'Wenn du tagsüber sehr müde bist, fahr nicht Auto und bediene keine gefährlichen Maschinen. Nickst du ungewollt ein, verlängere dein Fenster und sprich mit deiner Ärztin oder deinem Arzt.',
        'Bei Krankheit oder auf Reisen kannst du das Schlaffenster pausieren. Fortsetzen kannst du es jederzeit mit einem kurzen Check-in.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Einmal pro Woche schauen wir auf deine Werte.',
            OwlLine(
              'Ab jetzt treffen wir uns alle sieben Nächte zu einem Check-in. Hast du ein Schlaffenster und schläfst fast die ganze Zeit, die du im Bett bist, schlage ich dir eine Viertelstunde mehr vor. Du entscheidest jedes Mal selbst.',
              mood: OwlMood.encouraging,
            ),
          ),
          TalkSection(
            'Sehr müde? Dann fahr nicht Auto.',
            OwlLine(
              'Das hier ist mir besonders wichtig: Wenn du tagsüber sehr müde bist, fahr nicht Auto und arbeite nicht an gefährlichen Maschinen. Nickst du ungewollt ein, verlängere dein Schlaffenster und sprich mit deiner Ärztin oder deinem Arzt.',
              mood: OwlMood.comforting,
            ),
          ),
          TalkSection(
            'Krank oder auf Reisen? Mach eine Pause.',
            OwlLine(
              'Wirst du krank oder bist du auf Reisen, kannst du dein Schlaffenster pausieren. Danach steigst du mit einem kurzen Check-in wieder ein. Und wenn mal eine Nacht nicht klappt, machst du in der nächsten einfach weiter.',
            ),
          ),
          TalkSection(
            'Helga hat es zwei Wochen lang ausprobiert.',
            OwlLine(
              'Helga zum Beispiel lag morgens ab vier Uhr wach und schlief im Schnitt sechs Stunden. Jetzt geht sie frühestens um Mitternacht ins Bett und steht um sechs Uhr auf. Abends hört sie im Sessel Hörbücher. Nach zwei Wochen wacht sie seltener so früh auf und bekommt eine Viertelstunde mehr.',
              mood: OwlMood.pleased,
            ),
          ),
        ],
        simpler: OwlLine(
          'Halte dich an deine Zeiten, so gut es geht. Jede Woche schauen wir, ob du länger im Bett bleiben kannst. Und wenn du sehr müde bist, fahr bitte nicht Auto.',
        ),
      ),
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
              'Du musst nicht perfekt sein. Wenn ein Tag nicht klappt, machst du am nächsten einfach weiter. Im Check-in schauen wir gemeinsam, was dir hilft.',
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
              'Das Fenster passt zu dem Schlaf, den du gerade bekommst, und wird später wieder länger.',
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
              'So bleibt das Bett ein Ort für Schlaf, nicht für Grübeln.',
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
              'Die feste Aufstehzeit hält deine innere Uhr stabil, und die nächste Nacht wird oft besser.',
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
