import '../knowledge_model.dart';
import 'course_sources.dart';

/// M3 Wie Schlaf funktioniert: Schlafdruck, innere Uhr, Schlafphasen und
/// wie viel Schlaf man braucht.
// Quellen: Borbély et al. 2016 (Zwei-Prozess-Modell); Ohayon et al. 2004
// (Schlafparameter über die Lebensspanne); Watson et al. 2015
// (Schlafdauer-Empfehlung); AWMF S3 Insomnie 2025.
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
      owl: OwlLine(
        'Schlafdruck und innere Uhr: Mit diesen beiden Kräften arbeiten fast alle Werkzeuge im Kurs.',
        mood: OwlMood.curious,
        simpler: OwlLine(
          'Je länger du wach bist, desto müder wirst du. Und deine innere Uhr sagt, wann Schlafenszeit ist.',
        ),
      ),
    ),
    KnowledgeSlide(
      title: 'Was den Schlafdruck verändert',
      paragraphs: [
        'Jonas, 34, hat vor zwei Monaten eine neue Stelle angefangen. Seitdem liegt er abends lange wach. Nach schlechten Nächten versucht er, Schlaf nachzuholen, wo es geht.',
        'Manches davon fühlt sich vernünftig an, senkt aber genau den Schlafdruck, den er abends zum Einschlafen braucht. Probier aus, was Jonas’ Tag mit seinem Schlafdruck macht.',
      ],
      owl: OwlLine(
        'Schau bei jeder Situation: Füllt sie den Schlafdruck auf, oder lässt sie ihn ab?',
        mood: OwlMood.thinking,
        simpler: OwlLine(
          'Schlafdruck ist wie ein Gefäß, das sich tagsüber füllt. Ein Nickerchen leert es ein Stück.',
        ),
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
                    'Auch tagsüber baut Schlaf Schlafdruck ab. Eine Stunde Schlaf am Nachmittag fehlt am Abend.',
              ),
              ChoiceOption(
                text: 'Erhöht den Schlafdruck',
                effect: PressureChange.raises,
                explanation:
                    'Ausgeruht fühlt sich Jonas danach vielleicht, aber der Schlafdruck sinkt. Er wird abends eher später müde.',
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
                    'Aufstehen fühlt sich nach wenig Schlaf hart an. Doch je früher der Tag beginnt, desto länger ist Jonas abends schon wach.',
              ),
              ChoiceOption(
                text: 'Ändert nichts',
                effect: PressureChange.keeps,
                explanation:
                    'Die Aufstehzeit bestimmt, wie lange Jonas bis zum Abend wach ist. Damit verändert sie den Schlafdruck.',
              ),
              ChoiceOption(
                text: 'Erhöht den Schlafdruck',
                effect: PressureChange.raises,
                explanation:
                    'Genau. Wer zur gewohnten Zeit aufsteht, ist abends lange genug wach, damit sich Schlafdruck aufbaut. Ausschlafen würde ihn senken.',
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
                    'Richtig, auch kurzes Einnicken am Abend lässt Schlafdruck ab. Danach liegt Jonas im Bett oft wacher als gedacht.',
              ),
              ChoiceOption(
                text: 'Ändert nichts',
                effect: PressureChange.keeps,
                explanation:
                    'Auch 20 Minuten sind Schlaf. Gerade abends kurz vor dem Zubettgehen fehlen sie dann beim Einschlafen.',
              ),
              ChoiceOption(
                text: 'Erhöht den Schlafdruck',
                effect: PressureChange.raises,
                explanation:
                    'Einnicken fühlt sich nach Müdigkeit an. Es baut aber Schlafdruck ab, statt ihn zu erhöhen.',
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
        'Auch eine feste Aufstehzeit hilft der Uhr, im Takt zu bleiben. Wer am Wochenende lange ausschläft, verschiebt sie dagegen – ähnlich wie bei einer kleinen Zeitumstellung.',
        // TODO(fachlich): Aussage zur früher laufenden inneren Uhr im Alter
        // und zu Abendlicht bei Früherwachen prüfen.
        'Mit dem Alter läuft die innere Uhr bei vielen Menschen etwas früher. Dann wird man abends früher müde und wacht morgens früher auf.',
      ],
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
                    'Genau. Morgenlicht stellt die innere Uhr früher. Abends wirst du dann eher zur passenden Zeit müde.',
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
                    'Richtig. Helles Licht spät am Abend stellt die Uhr eher später, und das Müdewerden verschiebt sich.',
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
                    'Ausschlafen verschiebt das Morgenlicht nach hinten. Die Uhr läuft dadurch eher später.',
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
                    'Genau. Spätes Aufstehen verschiebt die Uhr nach hinten. Eine feste Aufstehzeit hält sie im Takt.',
              ),
            ],
            answer: ClockShift.later,
          ),
        ],
      ),
      example: KnowledgeExample(
        situation:
            'Helga, 67, wird abends schon um 20:30 Uhr müde und wacht gegen 4 Uhr auf. Sie geht dann früh ins Bett, damit die Nacht nicht zu kurz wird.',
        solutionSteps: [
          'Sie hält ihre Aufstehzeit fest, statt früh im Bett wach zu liegen.',
          'Am frühen Abend geht sie bei Tageslicht spazieren und bleibt bis zur Müdigkeit wach, etwa mit Lesen oder einem Telefonat.',
          'Sie geht erst ins Bett, wenn sie schläfrig ist und es zu ihrem Bettzeit-Ziel passt.',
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
      owl: OwlLine(
        'In deinen letzten Nächten hast du im Schnitt {avgSleep} geschlafen. Ob das für dich passt, zeigt eher dein Tag als eine Zahl.',
        mood: OwlMood.thinking,
        fallback: OwlLine(
          'Ob dein Schlaf für dich passt, zeigt eher dein Tag als eine bestimmte Zahl.',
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
      prompt: 'Was stellt die innere Uhr am stärksten?',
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
              'Die Bettzeit allein stellt die Uhr kaum. Licht und eine feste Aufstehzeit wirken stärker.',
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
              'Genau. Wichtig ist, was danach passiert: ruhig bleiben statt grübeln oder auf die Uhr schauen.',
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
  sources: [borbely2016, ohayon2004, watson2015, awmf2025],
);
