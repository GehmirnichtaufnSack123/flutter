import '../knowledge_model.dart';

const sleepBehaviorModule = KnowledgeModule(
  id: 'sleep-behavior',
  title: 'Das Bett wieder mit Schlaf verbinden',
  subtitle: 'So wird dein Bett wieder zum Ort für Schlaf',
  estimatedMinutes: 12,
  slides: [
    KnowledgeSlide(
      title: 'Wach im eigenen Bett',
      paragraphs: [
        'Stefan liegt um 23:40 Uhr im Bett und ist hellwach. Das Licht ist aus, die Augen sind zu, doch sein Kopf plant schon den nächsten Arbeitstag. Er dreht sich auf die andere Seite, dann wieder zurück. Seit Wochen laufen fast alle Abende so ab.',
        'Wer oft so wach liegt, verknüpft das Bett mit Anspannung statt mit Ruhe. Die Lerntheorie nennt das klassische Konditionierung: Was häufig zusammen auftritt, gehört im Kopf bald zusammen. Genau hier setzt die Stimuluskontrolle an. Stimuluskontrolle bedeutet, Bett und Schlafzimmer so zu nutzen, dass sie zum Schlafen führen und nicht zum Wachliegen.',
        'Die Idee der Stimuluskontrolle ist laut der deutschen Leitlinie zu anhaltenden Schlafproblemen (Insomnie), die Wachzeit im Bett zu verringern. Das ist ein Erklärungsmodell und keine Zusage für jede Nacht. Es zeigt aber, warum Liegenbleiben und Abwarten die Verknüpfung mit Wachsein eher festigt. In diesem Modul lernst du die Regeln kennen und begleitest Stefan durch eine Nacht.',
      ],
      owl: OwlLine(
        'Wachliegen kennen viele, die schlecht schlafen. Hier lernst du, wie dein Bett wieder ein Ort für Schlaf wird.',
        mood: OwlMood.curious,
      ),
    ),
    KnowledgeSlide(
      title: 'Die Regeln der Stimuluskontrolle',
      paragraphs: [
        'Die Stimuluskontrolle besteht aus vier kurzen Regeln. Die erste lautet: Geh erst ins Bett, wenn du dich schläfrig fühlst. Schläfrig heißt, dass die Lider schwer werden und die Gedanken langsamer laufen. Nur weil es spät ist, bist du noch nicht schläfrig.',
        'Die zweite Regel: Nutze das Bett nur zum Schlafen und für Sex. Die deutsche Leitlinie nennt Lesen, Trinken, Rauchen und Fernsehen als Tätigkeiten, die nicht ins Bett gehören. Du kannst sie auf einen Stuhl oder ins Wohnzimmer verlegen. So lernt dein Kopf, dass das Bett nur eine Aufgabe hat.',
        'Die dritte Regel: Steh jeden Morgen etwa zur selben Zeit auf, auch nach einer schlechten Nacht und unabhängig davon, wann du eingeschlafen bist. Die vierte betrifft den Tag: Die amerikanische Fachgesellschaft für Schlafmedizin empfiehlt, tagsüber nicht zu schlafen. Auch die meisten anderen Leitlinien raten bei anhaltenden Schlafproblemen vom Tagschlaf ab, doch für manche Menschen kann eine kurze Mittagsruhe harmlos sein.',
      ],
      owl: OwlLine(
        'Vier kurze Regeln, die du schon heute Abend ausprobieren kannst.',
        mood: OwlMood.encouraging,
      ),
    ),
    KnowledgeSlide(
      title: 'Aufstehen, wenn Schlaf ausbleibt',
      paragraphs: [
        'Was tust du, wenn du im Bett liegst und der Schlaf nicht kommt? Die Leitlinien raten, nach einer gewissen Zeit aufzustehen. Die Zeitangaben unterscheiden sich: Die deutsche Leitlinie nennt etwa 15 Minuten, der britische Gesundheitsdienst NHS etwa 20 Minuten, die amerikanische Fachgesellschaft nennt keine Zahl. Als Richtwert dienen deshalb etwa 15 bis 20 Minuten.',
        'Dann setzt du dich bequem hin und tust etwas Angenehmes oder Entspannendes, zum Beispiel leise Musik hören oder ein paar Seiten lesen. Der NHS betont, den Schlaf dabei nicht zu erzwingen. Erst wenn du dich wieder schläfrig fühlst, gehst du zurück ins Bett.',
        'Liegst du dort erneut wach, wiederholst du den Ablauf. Das kann in einer Nacht mehrmals passieren. Jeder Durchgang verkürzt die Zeit, die du wach im Bett verbringst.',
        'Oft heißt es, du solltest im Bett liegen bleiben und den Schlaf erzwingen. Das ist ein Mythos: Die amerikanische Leitlinie und der NHS raten zum Aufstehen. Schlaf lässt sich nicht erzwingen, er kommt, wenn du schläfrig bist.',
      ],
      owl: OwlLine(
        'Aufstehen ist kein Scheitern, sondern ein Schritt der Methode.',
        mood: OwlMood.comforting,
      ),
    ),
    KnowledgeSlide(
      title: 'Eine Nacht mit Stefan',
      paragraphs: [
        'Stefan ist 46 und arbeitet als Projektleiter. Abends hat er oft noch die E-Mails des Tages im Kopf. Bisher hat er in solchen Nächten im Bett abgewartet, ob der Schlaf doch noch kommt. Heute probiert er die Regeln aus diesem Modul aus.',
        'Um 23:40 Uhr liegt er wach. Nach etwa 15 bis 20 Minuten steht er auf und setzt sich im Wohnzimmer in einen Sessel. Dort brennt nur eine kleine Lampe, und er hört leise Musik. Das Handy lässt er im Schlafzimmer liegen.',
        'Um 00:55 Uhr ist Stefan noch nicht müde. Er bleibt sitzen, statt sich zurück ins Bett zu zwingen. Erst wenn die Lider schwer werden, lohnt sich der Weg ins Schlafzimmer.',
        'Um 01:30 Uhr ist es so weit, und er geht zurück ins Bett. Um 01:45 Uhr schläft er ein. Das ist ein Beispiel und kein Fahrplan: Manche Nächte dauern länger, und der Weg zurück ins Bett kann mehrere Anläufe brauchen.',
      ],
      owl: OwlLine(
        'Die Uhrzeiten zeigen, wie viel Zeit die einzelnen Schritte brauchen können.',
        mood: OwlMood.curious,
      ),
      activity: SceneActivity(
        title: 'Stefans Nacht',
        instruction:
            'Tippe dich durch Stefans Nacht und sieh, wo er sich jeweils aufhält.',
        learningGoal:
            'Du weißt, wie eine Nacht mit Aufstehen und Zurückgehen bei Schläfrigkeit konkret abläuft.',
        hint:
            'Achte bei jedem Schritt darauf, ob Stefan wach oder schläfrig ist. Davon hängt ab, wo er sich aufhält.',
        beats: [
          SceneBeat(
            place: ScenePlace.bedAwake,
            clockTime: '23:40',
            narration:
                'Stefan liegt wach im Bett. Er ist nicht schläfrig, sondern angespannt. Nach etwa 15 bis 20 Minuten steht er auf.',
          ),
          SceneBeat(
            place: ScenePlace.chairDimLight,
            clockTime: '00:55',
            narration:
                'Stefan sitzt im Wohnzimmer im Sessel, nur eine kleine Lampe brennt. Er hört leise Musik und blättert in einem Buch. Müde ist er noch nicht, also bleibt er sitzen.',
          ),
          SceneBeat(
            place: ScenePlace.bedSleepy,
            clockTime: '01:30',
            narration:
                'Die Lider werden schwer, die Gedanken laufen langsamer. Jetzt geht Stefan zurück ins Bett.',
          ),
          SceneBeat(
            place: ScenePlace.bedAsleep,
            clockTime: '01:45',
            narration:
                'Kurz nach dem Zurückgehen schläft Stefan ein. Seine Wachzeit im Bett ist in dieser Nacht kurz geblieben.',
          ),
        ],
      ),
    ),
    KnowledgeSlide(
      title: 'Kurzfristig weniger Schlaf',
      paragraphs: [
        // TODO(fachlich): Der Zusammenhang zwischen vorübergehendem Schlafentzug (K7), Schlafbedürfnis (B3) und schnellerer Schläfrigkeit am Folgeabend steht in keiner Quelle direkt; Formulierung bleibt vorsichtig.
        'Die Stimuluskontrolle hat einen Preis: Laut der deutschen Leitlinie bewirkt sie einen vorübergehenden, teilweisen Schlafentzug. Du schläfst zu Beginn also eher weniger als vorher. Das kann sich tagsüber als Müdigkeit zeigen und die Konzentration erschweren.',
        'Dahinter steckt ein bekannter Mechanismus: Das Schlafbedürfnis steigt mit der Dauer des Wachseins. Nach einer kurzen Nacht kann es dir deshalb am nächsten Abend leichter fallen, schläfrig ins Bett zu gehen. Tagschlaf kann dieses Schlafbedürfnis dagegen senken.',
        'Plane in der ersten Zeit deshalb etwas Luft ein, zum Beispiel bei Terminen am Morgen. Verzichte auf Tagschlaf, auch wenn die Müdigkeit drückt. Die kurzen Nächte sind Teil der Methode.',
        'Nicht für jeden passt sie in dieser Form. Bei Sturzrisiko oder eingeschränkter Beweglichkeit muss die Stimuluskontrolle angepasst werden, weil nächtliches Aufstehen dann ein Risiko ist. Die amerikanische Leitlinie stuft sie allein als bedingte Empfehlung mit niedriger Evidenzqualität ein. Stark empfohlen wird die Kombination mehrerer Bausteine, die kognitive Verhaltenstherapie für Insomnie (KVT-I).',
      ],
      owl: OwlLine(
        'Kurze Nächte am Anfang gehören zur Methode dazu. Du kannst dich darauf einstellen.',
        mood: OwlMood.comforting,
      ),
    ),
    KnowledgeSlide(
      title: 'Verlockende Abkürzungen',
      paragraphs: [
        'Nachts bieten sich drei Auswege an: weiter versuchen, aufs Handy schauen oder ein Glas Wein trinken. Alle drei fühlen sich vernünftig an, wenn du erschöpft bist. Jeder von ihnen hat jedoch eine Folge für den Rest der Nacht.',
        'Wer im Bett scrollt, nutzt es für etwas anderes als Schlaf. Die Verknüpfung mit Wachsein bleibt dadurch bestehen, auch wenn du dabei ruhig liegst. Dasselbe gilt für stilles Weiterliegen, denn auch dann verbringst du deine Wachzeit im Bett.',
        'Alkohol macht laut NHS zunächst schläfrig, kann aber später in der Nacht zu schlechterem Schlaf führen. Ein Glas Wein kann das Einschlafen also erleichtern und trotzdem die zweite Nachthälfte stören. Die Frage ist deshalb nicht nur, wie schnell du einschläfst, sondern auch, wie du danach schläfst.',
        'Auch Stefan kennt alle drei Auswege. Überlege, was ihm in dieser Nacht am meisten hilft. Beachte dabei, was jede Option mit dem Bett und mit der zweiten Nachthälfte macht.',
      ],
      owl: OwlLine(
        'Prüfe bei jeder Option, was sie mit dem Bett und mit der restlichen Nacht macht.',
        mood: OwlMood.thinking,
      ),
      activity: DecisionActivity(
        title: 'Stefans Entscheidung',
        instruction:
            'Wähle die Option, die du für Stefan am hilfreichsten hältst.',
        learningGoal:
            'Du kannst begründen, warum Aufstehen nachts mehr hilft als Liegenbleiben, Handy oder Alkohol.',
        hint:
            'Frag dich bei jeder Option: Was lernt das Bett dabei, und wie geht die restliche Nacht weiter?',
        situation:
            'Es ist kurz nach Mitternacht. Stefan liegt seit etwa 15 bis 20 Minuten wach im Bett und ist nicht schläfrig.',
        steps: [
          DecisionStep(
            prompt: 'Was sollte Stefan tun?',
            options: [
              DecisionOption(
                text: 'Im Bett bleiben und den Schlaf erzwingen',
                consequence:
                    'Das Erzwingen gilt als Mythos: Die amerikanische Leitlinie und der NHS raten zum Aufstehen. Stefan würde weiter wach im Bett liegen und das Bett noch stärker mit Wachsein verknüpfen.',
              ),
              DecisionOption(
                text: 'Auf dem Handy scrollen, bis er schläfrig wird',
                consequence:
                    'Damit wird das Bett auch zum Ort für Bildschirm und Wachsein. Die Leitlinien raten, das Bett nur zum Schlafen und für Sex zu nutzen und erst bei Schläfrigkeit hineinzugehen. Stefan würde genau die Verknüpfung üben, die er loswerden will.',
              ),
              DecisionOption(
                text:
                    'Aufstehen, in einen Raum mit gedämpftem Licht gehen, etwas Ruhiges tun und erst bei Schläfrigkeit zurück ins Bett gehen',
                consequence:
                    'So bleibt Stefans Wachzeit im Bett kurz, und das Bett bleibt dem Schlaf vorbehalten. Genau das raten die Leitlinien: nach etwa 15 bis 20 Minuten aufstehen und erst bei Schläfrigkeit zurückkehren.',
                isRecommended: true,
                mood: OwlMood.pleased,
              ),
              DecisionOption(
                text: 'Ein Glas Wein trinken, um schneller einzuschlafen',
                consequence:
                    'Alkohol kann Stefan zunächst schläfrig machen. Laut NHS kann er aber später in der Nacht zu schlechterem Schlaf führen, die zweite Nachthälfte wird dann unruhiger.',
              ),
            ],
          ),
        ],
      ),
    ),
  ],
  questions: [
    KnowledgeQuestion(
      prompt:
          'Du liegst seit etwa 15 Minuten wach und bist nicht schläfrig. Was passt zur Stimuluskontrolle?',
      options: [
        QuizOption(
          text: 'Liegen bleiben und warten, bis der Schlaf kommt',
          feedback:
              'Das wirkt ruhig und vernünftig. Es verlängert aber die Wachzeit im Bett, und genau diese Zeit soll die Methode verkürzen.',
        ),
        QuizOption(
          text:
              'Aufstehen, etwas Ruhiges tun und zurückgehen, sobald du schläfrig bist',
          feedback:
              'Diesen Ablauf nennen die Leitlinien. Du verkürzt damit die Wachzeit im Bett.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'Im Bett lesen, bis du müde wirst',
          feedback:
              'Lesen entspannt, doch im Bett bleibst du dabei wach. Die deutsche Leitlinie zählt Lesen zu den Tätigkeiten, die nicht ins Bett gehören.',
        ),
      ],
    ),
    KnowledgeQuestion(
      prompt: 'Wie lange wartest du im Bett, bevor du aufstehst?',
      options: [
        QuizOption(
          text: 'Etwa eine Stunde, damit der Körper genug Zeit zum Einschlafen hat',
          feedback:
              'Jede weitere wache Stunde im Bett stärkt die Verknüpfung von Bett und Wachsein. Die Leitlinien nennen deshalb kürzere Zeiten.',
        ),
        QuizOption(
          text: 'Sofort, sobald du nicht auf der Stelle einschläfst',
          feedback:
              'Die Leitlinien nennen eine Wartezeit, keine sofortige Reaktion. Ein wenig Zeit zum Einschlafen ist also eingeplant.',
        ),
        QuizOption(
          text:
              'Etwa 15 bis 20 Minuten, die Leitlinien nennen leicht unterschiedliche Werte',
          feedback:
              'Die deutsche Leitlinie nennt etwa 15 Minuten, der NHS etwa 20 Minuten, die amerikanische Fachgesellschaft keine Zahl. Daran kannst du dich orientieren, ohne die Minuten genau abzupassen.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
      ],
    ),
    KnowledgeQuestion(
      prompt:
          'Seit du die Stimuluskontrolle ausprobierst, schläfst du ein paar Nächte kürzer als zuvor. Wie ordnest du das ein?',
      options: [
        QuizOption(
          text:
              'Das gehört zur Methode, denn die Stimuluskontrolle bewirkt einen vorübergehenden, teilweisen Schlafentzug',
          feedback:
              'So beschreibt es die deutsche Leitlinie. Weil das Schlafbedürfnis mit der Dauer des Wachseins steigt, kann es dir danach leichter fallen, schläfrig zu werden.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'Die Methode wirkt bei dir nicht, du brichst sie ab',
          feedback:
              'Kurze Nächte am Anfang sind beunruhigend. Das gehört aber zum erwarteten Verlauf und zeigt allein noch nicht, ob die Methode bei dir wirkt.',
        ),
        QuizOption(
          text: 'Du bleibst länger im Bett, damit dein Körper den Schlaf nachholt',
          feedback:
              'Das Schlafbedürfnis steigt mit der Dauer des Wachseins, nicht mit der Dauer im Bett. Mehr Zeit im Bett verlängert vor allem das Wachliegen.',
        ),
      ],
    ),
  ],
  dailyTask: DailyTask(
    title: 'Bett nur zum Schlafen',
    instruction:
        'Such dir heute Abend einen Platz außerhalb des Betts für Handy, Buch und Fernseher. Geh erst ins Bett, wenn deine Lider schwer werden.',
  ),
  takeaways: [
    'Nutze dein Bett nur zum Schlafen und geh erst hinein, wenn du dich schläfrig fühlst.',
    'Liegst du nach etwa 15 bis 20 Minuten noch wach, steh auf, tu etwas Ruhiges und geh erst bei Schläfrigkeit zurück ins Bett.',
    'Kurze Nächte zu Beginn gehören zur Methode, denn sie bewirkt einen vorübergehenden, teilweisen Schlafentzug.',
  ],
  // TODO(fachlich): Quellenlimit von vier erreicht; B3 (NHLBI-SleepWake) ist deshalb nicht gelistet.
  sources: [
    KnowledgeSource(
      citation:
          'Edinger et al. (2021): Behavioral and psychological treatments for chronic insomnia disorder in adults: an American Academy of Sleep Medicine clinical practice guideline. J Clin Sleep Med.',
      url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC7853203/',
    ),
    KnowledgeSource(
      citation:
          'AWMF (2025): Leitlinie „Insomnie bei Erwachsenen“ – Update 2025, S3, AWMF-Register-Nr. 063-003, Version 2.0.',
      url: 'https://www.awmf.org/aktuelles/awmf-aktuell/insomnie-bei-erwachsenen',
    ),
    KnowledgeSource(
      citation:
          'NHS Every Mind Matters: How to fall asleep faster and sleep better.',
      url:
          'https://www.nhs.uk/every-mind-matters/mental-wellbeing-tips/how-to-fall-asleep-faster-and-sleep-better/',
    ),
    KnowledgeSource(
      citation: 'NHS Every Mind Matters: Sleep problems.',
      url: 'https://www.nhs.uk/every-mind-matters/mental-health-issues/sleep/',
    ),
  ],
);
