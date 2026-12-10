import '../knowledge_model.dart';
import 'course_sources.dart';

/// M3 Wie Schlaf funktioniert: Schlafdruck, innere Uhr, Schlafphasen und
/// wie viel Schlaf man braucht.
// Quellen: Borbély et al. 2016 (Zwei-Prozess-Modell); Ohayon et al. 2004
// (Schlafparameter über die Lebensspanne); Watson et al. 2015
// (Schlafdauer-Empfehlung); Auger et al. 2015 (Licht am Abend bei
// vorverlagerter Schlafphase); AWMF S3 Insomnie 2025.
const howSleepWorksModule = KnowledgeModule(
  id: 'm3-how-sleep-works',
  title: 'Wie Schlaf funktioniert',
  subtitle: 'Schlafdruck, innere Uhr und eine ganz normale Nacht',
  estimatedMinutes: 14,
  slides: [
    KnowledgeSlide(
      title: 'Zwei Kräfte, die Schlaf möglich machen',
      paragraphs: [
        'Ob du abends einschläfst, hängt vor allem von zwei Kräften ab. Die Schlafforschung beschreibt sie im Zwei-Prozess-Modell.',
        'Die erste Kraft ist der Schlafdruck. Er baut sich auf, solange du wach bist, und baut sich im Schlaf wieder ab. Je länger du wach bist, desto leichter fällt das Einschlafen.',
        'Die zweite Kraft ist die innere Uhr. Sie gibt den Takt vor, wann dein Körper auf Wachsein und wann er auf Schlaf eingestellt ist. Schlaf gelingt am besten, wenn beide Kräfte zusammenpassen: hoher Schlafdruck zur Schlafenszeit deiner inneren Uhr.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Zwei Kräfte entscheiden, ob du einschläfst.',
            OwlLine(
              'Lass uns in Ruhe anschauen, wie Schlaf eigentlich entsteht. Wenn du das einmal verstanden hast, ergibt vieles in deinem Training Sinn. Ob du abends einschläfst, hängt vor allem von zwei Kräften ab.',
              mood: OwlMood.curious,
            ),
          ),
          TalkSection(
            'Schlafdruck: Er wächst, solange du wach bist.',
            OwlLine(
              'Die erste Kraft ist der Schlafdruck. Vom Moment, in dem du aufwachst, sammelt er sich an. Mit jeder wachen Stunde wird er stärker, und im Schlaf baut er sich wieder ab. Je länger du also wach bist, desto leichter fällt dir das Einschlafen.',
            ),
          ),
          TalkSection(
            'Innere Uhr: Sie gibt den Takt vor.',
            OwlLine(
              'Die zweite Kraft ist deine innere Uhr. Sie bestimmt, wann dein Körper auf Wachsein eingestellt ist und wann auf Schlaf. Deshalb kannst du müde sein und trotzdem nicht einschlafen, wenn es für deine innere Uhr noch zu früh ist.',
              mood: OwlMood.thinking,
            ),
          ),
          TalkSection(
            'Am leichtesten schläfst du, wenn beide zusammenkommen.',
            OwlLine(
              'Am besten gelingt Schlaf, wenn beides zusammenkommt: genug Schlafdruck, und das zu der Zeit, die zu deiner inneren Uhr passt. Mit diesen beiden Kräften arbeiten wir fast im ganzen Kurs.',
              mood: OwlMood.encouraging,
            ),
          ),
        ],
        simpler: OwlLine(
          'Je länger du wach bist, desto müder wirst du. Und deine innere Uhr sagt, wann Schlafenszeit ist. Passt beides zusammen, schläfst du leichter ein.',
        ),
      ),
      owl: OwlLine(
        'Schlafdruck und innere Uhr: Mit diesen beiden Kräften arbeiten fast alle Werkzeuge im Kurs.',
        mood: OwlMood.curious,
      ),
    ),
    KnowledgeSlide(
      title: 'Was den Schlafdruck verändert',
      paragraphs: [
        'Jonas, 34, hat vor zwei Monaten eine neue Stelle angefangen. Seitdem liegt er abends lange wach. Nach schlechten Nächten versucht er, Schlaf nachzuholen, wo es geht.',
        'Manches davon fühlt sich vernünftig an, senkt aber genau den Schlafdruck, den er abends zum Einschlafen braucht. Probier aus, was Jonas’ Tag mit seinem Schlafdruck macht.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Jonas schläft schlecht und will Schlaf nachholen.',
            OwlLine(
              'Ich möchte dir Jonas vorstellen. Er ist 34 und hat vor zwei Monaten eine neue Stelle angefangen. Seitdem liegt er abends lange wach. Nach schlechten Nächten versucht er, den Schlaf irgendwie nachzuholen.',
              mood: OwlMood.comforting,
            ),
          ),
          TalkSection(
            'Schlaf am Tag kostet Schlafdruck am Abend.',
            OwlLine(
              'Das ist sehr verständlich. Vielleicht kennst du es auch von dir. Nur hat es einen Haken: Was Jonas tagsüber an Schlaf nachholt, fehlt ihm abends an Schlafdruck. Und dann liegt er wieder länger wach.',
              mood: OwlMood.thinking,
            ),
          ),
          TalkSection(
            'Probier aus, was Jonas’ Tag bewirkt.',
            OwlLine(
              'Schau dir gleich Jonas’ Tag an. Überleg bei jeder Situation: Baut sie Schlafdruck auf, oder baut sie ihn ab? Es macht nichts, wenn du danebenliegst. Ich erkläre dir jedes Mal, was dahintersteckt.',
              mood: OwlMood.curious,
            ),
          ),
        ],
        simpler: OwlLine(
          'Schlafdruck ist wie ein Gefäß, das sich tagsüber füllt. Ein Nickerchen leert es ein Stück. Am Abend ist es dann nicht voll genug, und das Einschlafen dauert länger.',
        ),
      ),
      owl: OwlLine(
        'Überleg bei jeder Situation: Baut sie Schlafdruck auf, oder baut sie ihn ab?',
        mood: OwlMood.thinking,
      ),
      activity: PressureActivity(
        title: 'Jonas’ Schlafdruck',
        instruction:
            'Wähle für jede Situation, was sie mit dem Schlafdruck am Abend macht.',
        learningGoal:
            'Du erkennst, welche Gewohnheiten den Schlafdruck am Abend senken und welche ihn aufbauen.',
        hint:
            'Schlafdruck baut sich durch Wachsein auf. Alles, was zwischendurch Schlaf ist, baut ihn ab.',
        scenario:
            'Jonas hat schlecht geschlafen und ist tagsüber müde. Er überlegt, wie er den Tag gestaltet.',
        groups: [
          ChoiceGroup(
            prompt: 'Um 16 Uhr legt er sich eine Stunde aufs Sofa und schläft ein.',
            options: [
              ChoiceOption(
                text: 'Senkt den Schlafdruck',
                effect: PressureChange.lowers,
                explanation:
                    'Ein Nickerchen baut Schlafdruck ab. Am Abend fehlt dann ein Teil davon, und das Einschlafen kann schwerer fallen.',
              ),
              ChoiceOption(
                text: 'Ändert nichts',
                effect: PressureChange.keeps,
                explanation:
                    'Auch Schlaf am Tag baut Schlafdruck ab. Was am Nachmittag abgebaut wird, fehlt am Abend.',
              ),
              ChoiceOption(
                text: 'Erhöht den Schlafdruck',
                effect: PressureChange.raises,
                explanation:
                    'Jonas fühlt sich danach vielleicht ausgeruht. Sein Schlafdruck ist aber gesunken, und abends wird er meist später müde.',
              ),
            ],
            answer: PressureChange.lowers,
          ),
          ChoiceGroup(
            prompt:
                'Er steht trotz der schlechten Nacht zur gewohnten Zeit um 6:30 Uhr auf.',
            options: [
              ChoiceOption(
                text: 'Senkt den Schlafdruck',
                effect: PressureChange.lowers,
                explanation:
                    'Nach wenig Schlaf fällt das Aufstehen schwer. Den Schlafdruck senkt es aber nicht: Jonas ist bis zum Abend länger wach, und dabei baut er sich auf.',
              ),
              ChoiceOption(
                text: 'Ändert nichts',
                effect: PressureChange.keeps,
                explanation:
                    'Die Aufstehzeit bestimmt, wie lange Jonas bis zum Abend wach ist. Deshalb wirkt sie sich auf den Schlafdruck aus.',
              ),
              ChoiceOption(
                text: 'Erhöht den Schlafdruck',
                effect: PressureChange.raises,
                explanation:
                    'Wer zur gewohnten Zeit aufsteht, ist bis zum Abend lange genug wach, um Schlafdruck aufzubauen. Nach langem Ausschlafen wäre er am Abend niedriger.',
              ),
            ],
            answer: PressureChange.raises,
          ),
          ChoiceGroup(
            prompt: 'Um 21 Uhr nickt er beim Fernsehen 20 Minuten ein.',
            options: [
              ChoiceOption(
                text: 'Senkt den Schlafdruck',
                effect: PressureChange.lowers,
                explanation:
                    'Auch kurzes Einnicken am Abend baut Schlafdruck ab. Im Bett ist Jonas danach oft wacher, als er erwartet.',
              ),
              ChoiceOption(
                text: 'Ändert nichts',
                effect: PressureChange.keeps,
                explanation:
                    'Auch 20 Minuten Schlaf bauen Schlafdruck ab. So kurz vor dem Zubettgehen macht sich das beim Einschlafen bemerkbar.',
              ),
              ChoiceOption(
                text: 'Erhöht den Schlafdruck',
                effect: PressureChange.raises,
                explanation:
                    'Dass Jonas einnickt, zeigt, wie hoch sein Schlafdruck gerade ist. Das Einnicken selbst baut ihn aber ab.',
              ),
            ],
            answer: PressureChange.lowers,
          ),
        ],
      ),
    ),
    KnowledgeSlide(
      title: 'Deine innere Uhr',
      paragraphs: [
        'Die innere Uhr läuft ungefähr im 24-Stunden-Takt. Ihr wichtigster Zeitgeber ist Licht: Helles Licht am Morgen stellt sie früher, helles Licht spät am Abend eher später.',
        'Auch eine feste Aufstehzeit hilft der Uhr, im Takt zu bleiben. Wer am Wochenende lange ausschläft, verschiebt sie dagegen nach hinten, ähnlich wie bei einer kleinen Zeitumstellung.',
        // TODO(fachlich): Aussage zur früher laufenden inneren Uhr im Alter
        // und zu Abendlicht bei Früherwachen prüfen.
        'Mit dem Alter stellt sich die innere Uhr bei vielen Menschen etwas früher. Dann wird man abends früher müde und wacht morgens früher auf.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Licht ist der stärkste Taktgeber.',
            OwlLine(
              'Deine innere Uhr läuft ungefähr im 24-Stunden-Takt. Damit sie richtig geht, muss sie jeden Tag ein wenig gestellt werden. Das macht vor allem das Licht. Helles Licht am Morgen stellt sie früher, helles Licht spät am Abend eher später.',
            ),
          ),
          TalkSection(
            'Eine feste Aufstehzeit hält die Uhr im Takt.',
            OwlLine(
              'Auch eine feste Aufstehzeit hilft ihr. Wenn du am Wochenende lange ausschläfst, verschiebt sich deine Uhr nach hinten, ähnlich wie bei einer kleinen Zeitumstellung. Am Sonntagabend bist du dann oft noch nicht müde.',
              mood: OwlMood.thinking,
            ),
          ),
          TalkSection(
            'Helgas Nacht beginnt früh und endet deshalb auch früh.',
            OwlLine(
              'Mit dem Alter geht die innere Uhr bei vielen Menschen etwas vor. So ist es bei Helga, sie ist 67. Um halb neun abends schläft sie ein, und gegen vier Uhr ist sie wach. Dann liegt sie bis sieben im Bett und ärgert sich. Dabei hat sie schon etwa sieben Stunden geschlafen. Ihre Nacht hat nur sehr früh angefangen.',
              mood: OwlMood.comforting,
            ),
          ),
          TalkSection(
            'Abends Licht, etwas länger aufbleiben, morgens feste Zeit.',
            OwlLine(
              'Helga geht jetzt am frühen Abend noch einmal bei Tageslicht nach draußen und bleibt bewusst etwas länger auf. Ins Bett geht sie erst, wenn sie wirklich schläfrig ist. Und morgens steht sie immer zur gleichen Zeit auf. So rückt ihre Nacht nach und nach etwas nach hinten.',
              mood: OwlMood.encouraging,
            ),
          ),
        ],
        simpler: OwlLine(
          'Deine innere Uhr richtet sich nach dem Licht. Morgens Licht heißt: Du wirst abends früher müde. Spät am Abend viel Licht heißt: Du wirst später müde. Und wenn du jeden Tag zur gleichen Zeit aufstehst, geht sie gleichmäßiger.',
        ),
      ),
      owl: OwlLine(
        'Licht ist der stärkste Taktgeber deiner inneren Uhr. Morgens hilft es besonders.',
        mood: OwlMood.encouraging,
      ),
      activity: CircadianActivity(
        title: 'Was stellt die Uhr?',
        instruction: 'Wähle, wie sich die innere Uhr in jeder Situation verschiebt.',
        learningGoal:
            'Du weißt, wie Licht und Aufstehzeit deine innere Uhr früher oder später stellen.',
        hint: 'Licht am Morgen stellt die Uhr früher, Licht spät am Abend später.',
        groups: [
          ChoiceGroup(
            prompt: 'Eine halbe Stunde Tageslicht am Morgen, etwa auf dem Weg zur Arbeit.',
            options: [
              ChoiceOption(
                text: 'Früher',
                effect: ClockShift.earlier,
                explanation:
                    'Morgenlicht stellt die innere Uhr früher. Dann wirst du auch abends früher müde.',
              ),
              ChoiceOption(
                text: 'Keine Änderung',
                effect: ClockShift.none,
                explanation:
                    'Licht ist der wichtigste Zeitgeber. Morgens stellt es die Uhr früher.',
              ),
              ChoiceOption(
                text: 'Später',
                effect: ClockShift.later,
                explanation:
                    'Später verschiebt sich die Uhr eher durch helles Licht am späten Abend. Morgenlicht wirkt in die andere Richtung.',
              ),
            ],
            answer: ClockShift.earlier,
          ),
          ChoiceGroup(
            prompt: 'Bis Mitternacht bei hellem Licht am Bildschirm arbeiten.',
            options: [
              ChoiceOption(
                text: 'Früher',
                effect: ClockShift.earlier,
                explanation:
                    'Helles Licht am späten Abend wirkt eher in die andere Richtung: Es stellt die Uhr später.',
              ),
              ChoiceOption(
                text: 'Keine Änderung',
                effect: ClockShift.none,
                explanation:
                    'Licht am späten Abend kann die innere Uhr später stellen. Dazu kommt, dass Arbeit wach hält.',
              ),
              ChoiceOption(
                text: 'Später',
                effect: ClockShift.later,
                explanation:
                    'Helles Licht spät am Abend stellt die innere Uhr eher später. Dann wirst du auch später müde.',
              ),
            ],
            answer: ClockShift.later,
          ),
          ChoiceGroup(
            prompt: 'Am Wochenende bis 10 Uhr ausschlafen statt um 7 Uhr aufzustehen.',
            options: [
              ChoiceOption(
                text: 'Früher',
                effect: ClockShift.earlier,
                explanation:
                    'Wer lange ausschläft, bekommt das erste Tageslicht später. Dadurch verschiebt sich die Uhr eher nach hinten.',
              ),
              ChoiceOption(
                text: 'Keine Änderung',
                effect: ClockShift.none,
                explanation:
                    'Drei Stunden später aufstehen wirkt wie eine kleine Zeitumstellung. Am Sonntagabend fällt das Einschlafen dann oft schwerer.',
              ),
              ChoiceOption(
                text: 'Später',
                effect: ClockShift.later,
                explanation:
                    'Spätes Aufstehen verschiebt die Uhr nach hinten. Eine feste Aufstehzeit hält sie im Takt.',
              ),
            ],
            answer: ClockShift.later,
          ),
        ],
      ),
      // Quelle: Auger et al. 2015 (AASM): Licht am Abend bei vorverlagerter
      // Schlafphase, schwache Empfehlung.
      // TODO(fachlich): Übertragung auf Alltagslicht statt Lichttherapie prüfen.
      example: KnowledgeExample(
        situation:
            'Helga, 67, schläft abends schon um 20:30 Uhr ein und ist gegen 4 Uhr wach. Bis 7 Uhr liegt sie dann im Bett und ärgert sich, dass sie nicht durchschläft. Dabei hat sie schon etwa sieben Stunden geschlafen. Ihre innere Uhr geht inzwischen etwas vor: Die Nacht beginnt früher und endet deshalb auch früher. Geht Helga noch zeitiger ins Bett, wacht sie eher noch früher auf. Das hilft ihr:',
        solutionSteps: [
          'Am frühen Abend geht sie bei Tageslicht nach draußen. Licht am Abend stellt ihre innere Uhr etwas später.',
          'Danach bleibt sie bewusst etwas länger auf, etwa mit einem Telefonat oder einem Spiel, und geht erst ins Bett, wenn sie wirklich schläfrig ist.',
          'Morgens steht sie jeden Tag zur gleichen Zeit auf, statt lange wach zu liegen. So rückt ihre Nacht nach und nach etwas nach hinten.',
        ],
      ),
    ),
    KnowledgeSlide(
      title: 'Eine ganz normale Nacht',
      paragraphs: [
        'Schlaf ist kein gleichmäßiger Zustand. Er läuft in Zyklen von etwa 90 Minuten ab, mit Leichtschlaf, Tiefschlaf und REM-Schlaf, in dem wir viel träumen.',
        'Tiefschlaf kommt vor allem in der ersten Nachthälfte vor, REM-Schlaf eher in der zweiten. Zwischen den Zyklen wachen auch gute Schläferinnen und Schläfer oft kurz auf. Die meisten dieser Wachphasen sind so kurz, dass man sich morgens nicht an sie erinnert.',
        'Kurzes Aufwachen ist also kein Zeichen, dass etwas mit deinem Schlaf nicht stimmt. Schwierig wird es erst, wenn aus kurzen Wachphasen lange Grübelzeiten werden.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Schlaf läuft in Zyklen von etwa 90 Minuten.',
            OwlLine(
              'Viele stellen sich guten Schlaf so vor: Augen zu, acht Stunden Ruhe, Augen auf. So schläft aber niemand. Schlaf läuft in Zyklen von etwa neunzig Minuten ab. Du wechselst zwischen Leichtschlaf, Tiefschlaf und dem REM-Schlaf, in dem du viel träumst.',
              spokenText:
                  'Viele stellen sich guten Schlaf so vor: Augen zu, acht Stunden Ruhe, Augen auf. So schläft aber niemand. Schlaf läuft in Zyklen von etwa neunzig Minuten ab. Du wechselst zwischen Leichtschlaf, Tiefschlaf und dem Remm-Schlaf, in dem du viel träumst.',
              mood: OwlMood.curious,
            ),
          ),
          TalkSection(
            'Kurz aufwachen gehört zu jeder Nacht.',
            OwlLine(
              'Zwischen diesen Zyklen wachen auch Menschen, die gut schlafen, oft kurz auf. Meistens so kurz, dass sie sich morgens nicht daran erinnern. Wenn du nachts kurz wach bist, heißt das also nicht, dass mit deinem Schlaf etwas nicht stimmt.',
              mood: OwlMood.comforting,
            ),
          ),
          TalkSection(
            'Entscheidend ist, was nach dem Aufwachen passiert.',
            OwlLine(
              'Schwierig wird es erst, wenn aus einem kurzen Aufwachen eine lange Grübelzeit wird. Genau dafür lernst du im Kurs noch Werkzeuge kennen. Schau dir jetzt erst einmal eine ganz normale Nacht an, und achte darauf, wie oft sie kurz unterbrochen ist.',
              mood: OwlMood.encouraging,
            ),
          ),
        ],
        simpler: OwlLine(
          'In der Nacht schläfst du mal leichter und mal tiefer. Dazwischen wirst du immer wieder kurz wach. Das ist bei allen Menschen so und ganz normal.',
        ),
      ),
      owl: OwlLine(
        'Kurz aufwachen gehört zu jeder Nacht. Wichtig ist, was danach passiert.',
        mood: OwlMood.comforting,
      ),
      activity: HypnogramActivity(
        title: 'Eine Nacht im Schlaflabor',
        instruction:
            'Spiel die Nacht ab und tippe auf die Phasen, um mehr über sie zu erfahren.',
        learningGoal:
            'Du weißt, dass kurze Wachphasen zu einer normalen Nacht gehören.',
        hint: 'Achte darauf, wie oft die Linie kurz nach oben zu „Wach“ springt.',
        nightStages: [
          SleepStage.awake,
          SleepStage.light,
          SleepStage.deep,
          SleepStage.deep,
          SleepStage.deep,
          SleepStage.light,
          SleepStage.rem,
          SleepStage.light,
          SleepStage.awake,
          SleepStage.light,
          SleepStage.deep,
          SleepStage.deep,
          SleepStage.light,
          SleepStage.rem,
          SleepStage.rem,
          SleepStage.light,
          SleepStage.awake,
          SleepStage.light,
          SleepStage.deep,
          SleepStage.light,
          SleepStage.rem,
          SleepStage.rem,
          SleepStage.light,
          SleepStage.awake,
          SleepStage.light,
          SleepStage.light,
          SleepStage.rem,
          SleepStage.rem,
          SleepStage.rem,
          SleepStage.light,
          SleepStage.awake,
        ],
        stageNotes: [
          StageNote(
            stage: SleepStage.awake,
            title: 'Kurz wach',
            explanation:
                'Mehrere kurze Wachphasen pro Nacht sind normal, gerade zwischen den Zyklen und mit zunehmendem Alter. An die meisten erinnert man sich nicht.',
          ),
          StageNote(
            stage: SleepStage.light,
            title: 'Leichtschlaf',
            explanation:
                'Der größte Teil der Nacht ist Leichtschlaf. Aus ihm wacht man leichter auf, und manchmal fühlt er sich an wie Dösen.',
          ),
          StageNote(
            stage: SleepStage.deep,
            title: 'Tiefschlaf',
            explanation:
                'Tiefschlaf kommt vor allem in der ersten Nachthälfte vor. Nach einer kurzen Nacht holt der Körper ihn bevorzugt nach.',
          ),
          StageNote(
            stage: SleepStage.rem,
            title: 'REM-Schlaf',
            explanation:
                'Im REM-Schlaf träumen wir besonders lebhaft. Er wird gegen Morgen länger.',
          ),
        ],
      ),
    ),
    KnowledgeSlide(
      title: 'Wie viel Schlaf brauchst du?',
      paragraphs: [
        'Für Erwachsene empfehlen Fachgesellschaften regelmäßig sieben Stunden oder mehr. Der Bedarf ist aber von Mensch zu Mensch verschieden, und eine feste Zahl für alle gibt es nicht.',
        'Mit dem Alter wird Schlaf im Schnitt kürzer und leichter, und nächtliches Aufwachen wird häufiger. Das ist eine normale Veränderung und keine Krankheit.',
        'Wichtiger als eine bestimmte Stundenzahl ist, wie es dir tagsüber geht. Prüf ein paar verbreitete Aussagen über Schlaf.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Eine feste Zahl für alle gibt es nicht.',
            OwlLine(
              'Wie viel Schlaf brauchst du eigentlich? Fachgesellschaften empfehlen Erwachsenen regelmäßig sieben Stunden oder mehr. Das ist eine Orientierung. Der Bedarf ist von Mensch zu Mensch verschieden.',
              mood: OwlMood.curious,
            ),
          ),
          TalkSection(
            'Mit dem Alter wird Schlaf kürzer und leichter.',
            OwlLine(
              'Er verändert sich auch im Laufe des Lebens. Mit dem Alter wird Schlaf im Schnitt kürzer und leichter, und man wacht nachts häufiger auf. Das ist eine normale Veränderung und keine Krankheit.',
            ),
          ),
          TalkSection(
            'Wie es dir tagsüber geht, zählt mehr als eine Zahl.',
            OwlLine(
              'In deinen letzten Nächten hast du im Schnitt {avgSleep} geschlafen. Nimm das als Beobachtung und nicht als Note. Ob dein Schlaf für dich reicht, merkst du eher daran, wie es dir tagsüber geht.',
              mood: OwlMood.thinking,
              fallback: OwlLine(
                'Ob dein Schlaf für dich reicht, merkst du eher daran, wie es dir tagsüber geht. Eine einzelne Zahl sagt darüber wenig. Du musst also keinem Wert hinterherlaufen.',
                mood: OwlMood.thinking,
              ),
            ),
          ),
        ],
        simpler: OwlLine(
          'Manche Menschen brauchen mehr Schlaf, manche weniger. Wenn du dich tagsüber meistens gut fühlst, schläfst du wahrscheinlich genug.',
        ),
      ),
      owl: OwlLine(
        'In deinen letzten Nächten hast du im Schnitt {avgSleep} geschlafen. Ob das für dich reicht, merkst du eher daran, wie es dir tagsüber geht.',
        mood: OwlMood.thinking,
        fallback: OwlLine(
          'Ob dein Schlaf für dich reicht, merkst du eher daran, wie es dir tagsüber geht.',
          mood: OwlMood.thinking,
        ),
      ),
      ask: OwlAsk(
        prompt: OwlLine('Hast du schon einmal gehört, dass jeder Mensch acht Stunden braucht?'),
        choices: [
          OwlChoice(
            label: 'Ja, das dachte ich',
            reply: OwlLine(
              'Das denken viele. Acht Stunden sind ein Durchschnittswert, kein Muss. Manche brauchen weniger, manche mehr.',
              mood: OwlMood.comforting,
            ),
          ),
          OwlChoice(
            label: 'Nein, nie gehört',
            reply: OwlLine(
              'Gut so. Dann musst du dich auch nicht von einer Zahl unter Druck setzen lassen.',
              mood: OwlMood.pleased,
            ),
          ),
        ],
      ),
      activity: CategorizeActivity(
        title: 'Mythos oder belegt?',
        instruction: 'Ordne jede Aussage ein.',
        learningGoal:
            'Du kannst verbreitete Annahmen über Schlafdauer und Wachphasen einordnen.',
        hint: 'Achte auf Wörter wie „jeder“ und „immer“. Schlaf ist selten so starr.',
        categories: mythCategories,
        items: [
          CategorizeItem(
            label: 'Jeder Mensch braucht acht Stunden Schlaf.',
            category: 0,
            explanation:
                'Der Bedarf ist individuell. Für Erwachsene gelten sieben Stunden oder mehr als Orientierung, nicht acht für alle.',
          ),
          CategorizeItem(
            label: 'Kurzes Aufwachen in der Nacht ist normal.',
            category: 1,
            explanation:
                'Auch gute Schläferinnen und Schläfer wachen nachts mehrmals kurz auf. Mit dem Alter wird das häufiger.',
          ),
          CategorizeItem(
            label: 'Schlaf vor Mitternacht zählt doppelt.',
            category: 0,
            explanation:
                'Es gibt keine magische Uhrzeit. Tiefschlaf liegt am Anfang der Nacht, egal wann sie beginnt.',
          ),
          CategorizeItem(
            label: 'Nach einer kurzen Nacht holt der Körper Tiefschlaf bevorzugt nach.',
            category: 1,
            explanation:
                'Nach Schlafmangel steigt der Anteil an Tiefschlaf. Eine einzelne kurze Nacht muss man deshalb nicht Stunde für Stunde nachholen.',
          ),
        ],
      ),
    ),
  ],
  questions: [
    KnowledgeQuestion(
      prompt: 'Jonas ist nach einer schlechten Nacht müde. Was hilft ihm, am Abend leichter einzuschlafen?',
      options: [
        QuizOption(
          text: 'Ein langes Nickerchen am Nachmittag',
          feedback:
              'Das fühlt sich erholsam an, baut aber Schlafdruck ab. Am Abend fehlt er dann.',
        ),
        QuizOption(
          text: 'Zur gewohnten Zeit aufstehen und tagsüber wach bleiben',
          feedback:
              'So baut sich über den Tag genug Schlafdruck auf, und die innere Uhr bleibt im Takt.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'Früher ins Bett gehen, um mehr Zeit zum Schlafen zu haben',
          feedback:
              'Früher im Bett heißt meist länger wach im Bett. Der Schlafdruck ist um diese Zeit noch nicht hoch genug.',
        ),
      ],
    ),
    KnowledgeQuestion(
      prompt: 'Was beeinflusst die innere Uhr am stärksten?',
      options: [
        QuizOption(
          text: 'Licht, besonders am Morgen',
          feedback:
              'Licht ist der wichtigste Zeitgeber. Morgenlicht stellt die Uhr früher, Licht spät am Abend eher später.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'Die Zeit, zu der man ins Bett geht',
          feedback:
              'Die Zubettgehzeit allein beeinflusst die Uhr kaum. Licht und eine feste Aufstehzeit wirken stärker.',
        ),
        QuizOption(
          text: 'Wie viel man am Abend isst',
          feedback:
              'Mahlzeiten spielen eine kleine Rolle. Der wichtigste Zeitgeber ist aber Licht.',
        ),
      ],
    ),
    KnowledgeQuestion(
      prompt: 'Du wachst nachts zweimal kurz auf. Was bedeutet das?',
      options: [
        QuizOption(
          text: 'Mein Schlaf ist gestört, ich muss etwas dagegen tun',
          feedback:
              'Kurzes Aufwachen gehört zu einer normalen Nacht. Es ist kein Zeichen einer Störung.',
        ),
        QuizOption(
          text: 'Das ist normal und passiert auch guten Schläferinnen und Schläfern',
          feedback:
              'Wichtig ist, was danach passiert: ruhig bleiben statt grübeln oder auf die Uhr schauen.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'Ich habe zu wenig Tiefschlaf',
          feedback:
              'Aus kurzen Wachphasen lässt sich nicht auf den Tiefschlaf schließen. Sie gehören zu jedem Schlafzyklus dazu.',
        ),
      ],
    ),
  ],
  dailyTask: DailyTask(
    title: 'Licht am Morgen',
    instruction:
        'Geh morgen früh in der ersten Stunde nach dem Aufstehen mindestens 15 Minuten nach draußen oder setz dich ans Fenster. Und verzichte heute auf ein Nickerchen.',
  ),
  takeaways: [
    'Schlafdruck baut sich im Wachsein auf. Nickerchen und langes Ausschlafen senken ihn.',
    'Licht am Morgen und eine feste Aufstehzeit halten deine innere Uhr im Takt.',
    'Kurzes Aufwachen in der Nacht ist normal. Acht Stunden sind kein Muss.',
  ],
  sources: [borbely2016, ohayon2004, watson2015, auger2015, awmf2025],
);
