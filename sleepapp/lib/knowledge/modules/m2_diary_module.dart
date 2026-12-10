import '../knowledge_model.dart';

/// Beispielnacht für den Probe-Eintrag: 8 Std im Bett, 6 Std 5 Min Schlaf,
/// Schlafeffizienz 76 %. Typisch für Insomnie, ohne extrem zu sein.
const _sampleNight = PracticeNight(
  bedTime: '22:45',
  lightsOutTime: '23:00',
  sleepLatencyMinutes: 30,
  wakeAfterSleepOnsetMinutes: 40,
  finalWakeTime: '06:15',
  outOfBedTime: '06:45',
);

/// M2 Dein Schlaftagebuch: Warum das Tagebuch das wichtigste Werkzeug ist,
/// „Schätzen statt messen“, ein geführter Probe-Eintrag und die Kennzahlen.
/// Gerechnet wird wie im Tagebuch nach dem Consensus Sleep Diary
/// (Carney et al. 2012).
const diaryModule = KnowledgeModule(
  id: 'm2-diary',
  title: 'Dein Schlaftagebuch',
  subtitle: 'Warum das Tagebuch dein wichtigstes Werkzeug ist',
  estimatedMinutes: 10,
  slides: [
    KnowledgeSlide(
      title: 'Dein wichtigstes Werkzeug',
      paragraphs: [
        // Quelle: AWMF S3 Insomnie 2025 und Riemann et al. 2023: Schlaftagebuch
        // für Diagnostik und Verlauf.
        'Das Schlaftagebuch ist in der KVT-I das zentrale Werkzeug. Die Leitlinien empfehlen es für die Diagnose und um den Verlauf der Behandlung zu verfolgen. Es zeigt Muster, die man im Kopf leicht übersieht, etwa wie oft die schlechten Nächte wirklich sind oder wie lange Bettzeiten mit langem Wachliegen zusammenhängen.',
        'Das Tagebuch in SleepAI folgt dem Consensus Sleep Diary, einem international abgestimmten Standard aus der Schlafforschung. Es fragt nur das Nötigste ab.',
        'Später planst du mit diesen Daten dein Schlaffenster, und in den Check-ins siehst du, was sich verändert. Je regelmäßiger du einträgst, desto klarer wird das Bild. Einzelne vergessene Tage sind kein Problem.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Dein Tagebuch ist unsere gemeinsame Grundlage.',
            OwlLine(
              'Alles beginnt mit Beobachten. Dafür gibt es das Schlaftagebuch, es ist unsere gemeinsame Grundlage. Aus deinen Nächten planen wir später dein Schlaffenster, und in den Check-ins sehen wir, was sich verändert.',
              mood: OwlMood.encouraging,
            ),
          ),
          TalkSection(
            'Es zeigt, was im Kopf leicht verschwimmt.',
            OwlLine(
              'Nach einer schlechten Woche denkt man schnell: Ich schlafe ja nie. Das Tagebuch zeigt oft ein genaueres Bild. Wie viele Nächte waren wirklich schwierig? Und was war an den besseren Nächten anders?',
              mood: OwlMood.thinking,
            ),
          ),
          TalkSection(
            'Nur das Nötigste, und Lücken sind erlaubt.',
            OwlLine(
              'Die Fragen folgen einem Standard aus der Schlafforschung. Es wird nur das Nötigste abgefragt. Und wenn du mal einen Tag vergisst, ist das kein Problem.',
            ),
          ),
        ],
        simpler: OwlLine(
          'Jeden Morgen schreibst du kurz auf, wie die Nacht war. So sehen wir, was bei dir los ist und ob es besser wird.',
        ),
      ),
      owl: OwlLine(
        'Dein Schlaftagebuch ist unsere gemeinsame Grundlage. Bisher hast du {nightCount} eingetragen.',
        mood: OwlMood.encouraging,
        fallback: OwlLine(
          'Dein Schlaftagebuch ist unsere gemeinsame Grundlage. Ab morgen früh füllt es sich.',
          mood: OwlMood.encouraging,
        ),
      ),
    ),
    KnowledgeSlide(
      title: 'Schätzen statt messen',
      paragraphs: [
        'Viele möchten nachts genau wissen, wie lange sie wach liegen, und schauen deshalb auf die Uhr. Das Tagebuch braucht aber keine Genauigkeit auf die Minute. Eine Schätzung am Morgen reicht völlig.',
        // TODO(fachlich): Beleg für „Uhr außer Sicht“ prüfen (Tang, Schmidt &
        // Harvey 2007, siehe Quellen).
        'Der Blick auf die Uhr kann sogar schaden. Wer nachts die Uhrzeit sieht, fängt leicht an zu rechnen, wie viel Schlaf noch bleibt. Das macht wach und angespannt. Deshalb raten Fachleute, die Uhr nachts außer Sichtweite zu stellen.',
        'Wie du deine Nacht erlebst, zählt auch inhaltlich. Bei Insomnie gehört das Erleben des Schlafs zum Problem dazu und wird in der Behandlung ernst genommen.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Eine Schätzung am Morgen reicht völlig.',
            OwlLine(
              'Vielleicht fragst du dich, wie genau deine Angaben sein müssen. Gar nicht so genau. Eine Schätzung am Morgen reicht völlig. Ungefähr eine halbe Stunde wach, mehr brauchen wir nicht.',
              mood: OwlMood.comforting,
            ),
          ),
          TalkSection(
            'Der Blick auf die Uhr macht eher wach.',
            OwlLine(
              'Schau nachts lieber nicht auf die Uhr. Wer die Uhrzeit sieht, fängt leicht an zu rechnen: Nur noch vier Stunden bis zum Wecker. Das spannt an und macht wach. Stell die Uhr am besten so, dass du sie vom Bett aus nicht sehen kannst.',
              mood: OwlMood.thinking,
            ),
          ),
          TalkSection(
            'Wie du die Nacht erlebst, zählt.',
            OwlLine(
              'Wichtig ist auch, wie du deine Nacht erlebt hast. Hat sie sich schlecht angefühlt, darf das genau so ins Tagebuch. Überleg jetzt mal, was du Jonas raten würdest. Er ist gerade mitten in der Nacht aufgewacht.',
              mood: OwlMood.curious,
            ),
          ),
        ],
        simpler: OwlLine(
          'Nachts nicht auf die Uhr schauen. Morgens grob schätzen, das genügt.',
        ),
      ),
      owl: OwlLine(
        'Schätzen reicht. Niemand erwartet von dir, nachts die Minuten zu zählen.',
        mood: OwlMood.comforting,
      ),
      activity: DecisionActivity(
        title: 'Nachts auf die Uhr schauen?',
        instruction: 'Entscheide, was Jonas in dieser Situation am meisten hilft.',
        learningGoal:
            'Du weißt, warum eine grobe Schätzung am Morgen besser ist als nächtliches Nachsehen.',
        hint:
            'Überleg, was in Jonas’ Kopf passiert, sobald er eine Uhrzeit sieht.',
        situation:
            'Jonas ist 34 und hat vor zwei Monaten eine neue Stelle angefangen. Seitdem liegt er oft lange wach. Jetzt ist er mitten in der Nacht aufgewacht und weiß nicht, wie spät es ist. Das Handy liegt auf dem Nachttisch.',
        steps: [
          DecisionStep(
            prompt: 'Was hilft Jonas am meisten?',
            options: [
              DecisionOption(
                text:
                    'Aufs Handy schauen, um die Wachzeit für das Tagebuch genau zu notieren',
                consequence:
                    'Jonas sieht 3:12 Uhr und rechnet sofort: nur noch dreieinhalb Stunden bis zum Wecker. Der Gedanke macht ihn wacher, und das Display leuchtet ihm ins Gesicht. Für das Tagebuch hätte eine Schätzung am Morgen gereicht.',
              ),
              DecisionOption(
                text:
                    'Nicht nachsehen und morgens grob schätzen, wie lange er wach war',
                consequence:
                    'Jonas weiß nicht, wie spät es ist, und hat deshalb nichts zum Nachrechnen. Liegt er länger wach und ist nicht schläfrig, kann er aufstehen, ohne auf die Uhr zu schauen. Am Morgen schätzt er: etwa eine halbe Stunde wach. Das reicht.',
                isRecommended: true,
                mood: OwlMood.pleased,
              ),
              DecisionOption(
                text: 'Bei jedem Aufwachen die Uhrzeit auf einen Zettel schreiben',
                consequence:
                    'Das klingt gründlich, hält Jonas aber jedes Mal wach: Licht an, Uhr ansehen, schreiben. Die Messung stört genau den Schlaf, den sie messen soll.',
              ),
            ],
          ),
        ],
      ),
    ),
    KnowledgeSlide(
      title: 'Ein Eintrag Schritt für Schritt',
      paragraphs: [
        'Ein Eintrag beschreibt immer eine Nacht und ist nach dem Abend benannt, an dem sie beginnt. Am besten trägst du sie morgens kurz nach dem Aufstehen ein, solange die Erinnerung frisch ist.',
        'Probier es hier an einer Beispielnacht aus. Ändere die Werte und schau, was sich unten verändert. Gespeichert wird dabei nichts.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Ein Eintrag beschreibt eine Nacht.',
            OwlLine(
              'Ein Eintrag beschreibt immer eine Nacht. Er heißt nach dem Abend, an dem sie beginnt. Am besten trägst du sie morgens kurz nach dem Aufstehen ein, solange du dich noch gut erinnerst.',
            ),
          ),
          TalkSection(
            'Probier es an einer Beispielnacht aus.',
            OwlLine(
              'Hier kannst du in Ruhe üben. Zu jedem Feld steht eine kurze Erklärung. Verändere ein paar Werte und schau, was unten passiert. Lass die Person zum Beispiel später aufstehen, ohne dass sie länger schläft. Gespeichert wird dabei nichts.',
              mood: OwlMood.curious,
            ),
          ),
        ],
        simpler: OwlLine(
          'Du trägst ein, wann du ins Bett gegangen bist, wie lange du ungefähr wach warst und wann du aufgestanden bist. Den Rest rechnet die App aus.',
        ),
      ),
      owl: OwlLine(
        'Hier kannst du in Ruhe üben. Zu jedem Feld steht eine kurze Erklärung.',
        mood: OwlMood.curious,
      ),
      activity: DiaryPracticeActivity(
        title: 'Probe-Eintrag',
        instruction:
            'Verändere die Werte der Beispielnacht. Die Kennzahlen unten rechnen sofort mit.',
        learningGoal:
            'Du weißt, was jedes Feld im Tagebuch bedeutet und wie daraus Bettzeit, Schlafdauer und Schlafeffizienz entstehen.',
        hint:
            'Probier aus, was passiert, wenn du später aufstehst, ohne länger zu schlafen.',
        sample: _sampleNight,
        fields: [
          PracticeField(
            kind: PracticeFieldKind.bedTime,
            label: 'Ins Bett gegangen',
            explanation:
                'Wann du dich ins Bett gelegt hast, auch wenn du danach noch gelesen hast.',
          ),
          PracticeField(
            kind: PracticeFieldKind.lightsOut,
            label: 'Licht aus',
            explanation: 'Ab wann du schlafen wolltest.',
          ),
          PracticeField(
            kind: PracticeFieldKind.sleepLatency,
            label: 'Einschlafdauer',
            explanation:
                'Wie lange es nach „Licht aus“ ungefähr gedauert hat, bis du eingeschlafen bist.',
          ),
          PracticeField(
            kind: PracticeFieldKind.wakeAfterSleepOnset,
            label: 'Wach in der Nacht',
            explanation:
                'Wie lange du nach dem Einschlafen insgesamt wach warst, alle Wachphasen zusammen.',
          ),
          PracticeField(
            kind: PracticeFieldKind.finalWake,
            label: 'Endgültig aufgewacht',
            explanation:
                'Wann du zum letzten Mal aufgewacht bist, ohne danach wieder einzuschlafen.',
          ),
          PracticeField(
            kind: PracticeFieldKind.outOfBed,
            label: 'Aufgestanden',
            explanation: 'Wann du am Morgen das Bett verlassen hast.',
          ),
        ],
      ),
    ),
    KnowledgeSlide(
      title: 'Was die Kennzahlen zeigen',
      paragraphs: [
        'Aus jedem Eintrag berechnet SleepAI drei Kennzahlen. Die Bettzeit ist die ganze Zeit vom Zubettgehen bis zum Aufstehen. Die Schlafdauer ist der Teil davon, den du geschlafen hast. Die Schlafeffizienz gibt an, welcher Anteil der Bettzeit Schlaf war.',
        // TODO(fachlich): Richtwert 85 % mit Quelle belegen (gängiger Schwellenwert
        // in der KVT-I-Literatur, z. B. für die Anpassung des Schlaffensters).
        'Bei Menschen ohne Schlafprobleme liegt die Schlafeffizienz meist bei 85 % oder darüber. Bei Insomnie ist sie oft niedriger, weil viel Zeit wach im Bett vergeht.',
        'Genau diese wache Zeit wollen wir verringern. Wenn die Schlafeffizienz steigt, heißt das: Dein Schlaf ist fester geworden, und dein Kopf verbindet das Bett wieder mehr mit Schlaf als mit Wachliegen. Deshalb richten wir uns beim Schlaffenster nach dieser Zahl.',
        'Die Zahlen sind Schätzungen und schwanken von Nacht zu Nacht. Aussagekräftig wird erst der Durchschnitt über eine Woche.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Bettzeit, Schlafdauer, Schlafeffizienz.',
            OwlLine(
              'Aus jedem Eintrag rechnet die App drei Werte aus. Die Bettzeit ist die ganze Zeit, die du im Bett verbringst. Die Schlafdauer ist der Teil davon, in dem du schläfst. Und die Schlafeffizienz sagt dir, wie groß dieser Teil ist.',
              mood: OwlMood.thinking,
            ),
          ),
          TalkSection(
            '8 Stunden im Bett, 6 geschlafen: 75 %.',
            OwlLine(
              'Ein Beispiel: Du liegst acht Stunden im Bett und schläfst davon sechs. Dann liegt deine Schlafeffizienz bei 75 Prozent. Bei Menschen ohne Schlafprobleme sind es meist 85 Prozent oder mehr.',
            ),
          ),
          TalkSection(
            'Steigt sie, liegst du weniger wach.',
            OwlLine(
              'Warum schauen wir gerade auf diesen Wert? Weil er zeigt, wie viel Zeit du wach im Bett liegst. Und genau diese Zeit wollen wir verringern. Dann wird dein Schlaf fester, und dein Kopf verbindet das Bett wieder mit Schlaf.',
              mood: OwlMood.encouraging,
            ),
          ),
          TalkSection(
            'Deine Werte sind ein Ausgangspunkt, kein Zeugnis.',
            OwlLine(
              'In deinen letzten {averagedNights} Nächten lag deine Schlafeffizienz im Schnitt bei {avgEfficiency}. Wach im Bett warst du durchschnittlich {avgAwakeInBed}. Das ist kein Zeugnis. Es zeigt uns nur, wo wir anfangen.',
              mood: OwlMood.comforting,
              fallback: OwlLine(
                'Sobald du ein paar Nächte eingetragen hast, siehst du hier deine eigenen Werte. Sie sind kein Zeugnis. Sie zeigen uns nur, wo wir anfangen.',
                mood: OwlMood.comforting,
              ),
            ),
          ),
        ],
        simpler: OwlLine(
          'Die Schlafeffizienz sagt: Wie viel von der Zeit im Bett hast du wirklich geschlafen? Je höher sie ist, desto weniger liegst du wach.',
        ),
      ),
      owl: OwlLine(
        'In deinen letzten {averagedNights} Nächten lag deine Schlafeffizienz im Schnitt bei {avgEfficiency}. Wach im Bett warst du durchschnittlich {avgAwakeInBed}.',
        mood: OwlMood.thinking,
        fallback: OwlLine(
          'Sobald du ein paar Nächte eingetragen hast, zeige ich dir hier deine eigenen Werte.',
          mood: OwlMood.thinking,
        ),
      ),
    ),
    KnowledgeSlide(
      title: 'Dranbleiben ohne Druck',
      paragraphs: [
        'Am leichtesten fällt das Tagebuch, wenn es eine feste Gewohnheit wird, zum Beispiel direkt nach dem Aufstehen beim ersten Glas Wasser.',
        'Hast du einen Morgen vergessen, kannst du bis zu drei Nächte nachtragen. Liegt eine Nacht weiter zurück, lass sie einfach aus. Eine Lücke ist besser als eine ungenaue Erinnerung.',
        'Und wenn eine Nacht schlecht war: Trag sie trotzdem ein. Gerade die schwierigen Nächte zeigen, wo der Kurs ansetzen kann.',
      ],
      example: KnowledgeExample(
        situation:
            'Jonas trägt seine Nächte seit einer Woche ein. Am Samstagmorgen vergisst er den Eintrag, am Sonntag fällt es ihm ein.',
        solutionSteps: [
          'Er trägt die Nacht von Freitag auf Samstag nach und schätzt die Werte, so gut es geht.',
          'Für die nächsten Tage legt er sein Handy morgens neben die Kaffeemaschine, damit er den Eintrag dort gleich erledigt.',
          'Er macht sich keine Vorwürfe: Eine vergessene Nacht ändert am Gesamtbild kaum etwas.',
        ],
      ),
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Verbinde den Eintrag mit einer Gewohnheit.',
            OwlLine(
              'Am leichtesten bleibst du dran, wenn der Eintrag zu etwas gehört, das du morgens ohnehin machst, zum Beispiel zum ersten Glas Wasser. Er dauert ungefähr eine Minute.',
              mood: OwlMood.encouraging,
            ),
          ),
          TalkSection(
            'Eine vergessene Nacht ist kein Problem.',
            OwlLine(
              'Hast du mal einen Morgen vergessen, kannst du bis zu drei Nächte nachtragen. Liegt die Nacht länger zurück, lass sie einfach aus. Jonas zum Beispiel hat seinen Eintrag am Samstag vergessen. Am Sonntag holt er ihn nach. Und sein Handy legt er morgens jetzt neben die Kaffeemaschine, damit er daran denkt.',
              mood: OwlMood.comforting,
            ),
          ),
          TalkSection(
            'Auch schlechte Nächte gehören hinein.',
            OwlLine(
              'Und wenn eine Nacht schlecht war, trag sie trotzdem ein. Gerade die schwierigen Nächte zeigen uns, wo wir ansetzen können.',
            ),
          ),
        ],
        simpler: OwlLine(
          'Trag einmal am Tag kurz deine Nacht ein. Wenn es mal nicht klappt, machst du am nächsten Morgen einfach weiter.',
        ),
      ),
      owl: OwlLine(
        'Einmal am Tag, ungefähr eine Minute. Und wenn es mal nicht klappt, ist das in Ordnung.',
        mood: OwlMood.encouraging,
      ),
      ask: OwlAsk(
        prompt: OwlLine(
          'Wann passt der Eintrag für dich am besten?',
          mood: OwlMood.curious,
        ),
        choices: [
          OwlChoice(
            label: 'Direkt nach dem Aufstehen',
            reply: OwlLine(
              'Gute Wahl. Dann ist die Nacht noch frisch im Gedächtnis.',
              mood: OwlMood.pleased,
            ),
          ),
          OwlChoice(
            label: 'Beim Frühstück',
            reply: OwlLine(
              'Das klappt gut, wenn das Frühstück fest zu deinem Morgen gehört. Leg das Handy am besten gleich dorthin.',
              mood: OwlMood.pleased,
            ),
          ),
          OwlChoice(
            label: 'Weiß ich noch nicht',
            reply: OwlLine(
              'Das ist in Ordnung. Probier in den nächsten Tagen ein paar Zeitpunkte aus. Hauptsache morgens, solange du dich gut erinnerst.',
              mood: OwlMood.comforting,
            ),
          ),
        ],
      ),
    ),
  ],
  questions: [
    KnowledgeQuestion(
      prompt:
          'Du bist nachts aufgewacht. Wie kommst du am besten zu einem Wert für das Tagebuch?',
      options: [
        QuizOption(
          text: 'Nachts auf die Uhr schauen und mitschreiben',
          feedback:
              'Das macht oft wacher. Für das Tagebuch genügt eine Schätzung am Morgen.',
        ),
        QuizOption(
          text: 'Morgens grob schätzen, wie lange du wach warst',
          feedback:
              'Eine Schätzung reicht völlig, und du ersparst dir den Blick auf die Uhr.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'Den Wert weglassen, weil du ihn nicht genau weißt',
          feedback:
              'Ein geschätzter Wert hilft viel mehr als gar keiner. Niemand erwartet Genauigkeit.',
        ),
      ],
    ),
    KnowledgeQuestion(
      prompt:
          'Mara lag 8 Stunden im Bett und hat davon 6 Stunden geschlafen. Wie hoch ist ihre Schlafeffizienz?',
      options: [
        QuizOption(
          text: '6 Stunden',
          feedback:
              'Das ist ihre Schlafdauer. Die Schlafeffizienz ist der Anteil des Schlafs an der Bettzeit.',
        ),
        QuizOption(
          text: '133 %',
          feedback:
              'Da ist die Rechnung umgedreht. Es geht um die Schlafdauer geteilt durch die Bettzeit.',
        ),
        QuizOption(
          text: '75 %',
          feedback:
              '6 von 8 Stunden sind 75 %. Zwei Stunden lag Mara wach im Bett.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
      ],
    ),
    KnowledgeQuestion(
      prompt:
          'Du bleibst nach dem Aufwachen noch eine Stunde im Bett liegen, ohne wieder einzuschlafen. Was passiert mit der Schlafeffizienz?',
      options: [
        QuizOption(
          text: 'Sie sinkt, weil die Bettzeit länger wird, der Schlaf aber nicht',
          feedback:
              'Die zusätzliche Stunde ist wache Zeit im Bett. Genau diese Zeit soll der Kurs verringern.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'Sie steigt, weil du dich länger ausgeruht hast',
          feedback:
              'Ausruhen kann guttun, aber für die Schlafeffizienz zählt nur der Schlaf. Die zusätzliche Stunde war wache Zeit im Bett.',
        ),
        QuizOption(
          text: 'Sie bleibt gleich, weil du ja nicht mehr schläfst',
          feedback:
              'Die Bettzeit zählt bis zum Aufstehen. Wer länger liegen bleibt, verlängert sie, und die Schlafeffizienz sinkt.',
        ),
      ],
    ),
  ],
  dailyTask: DailyTask(
    title: 'Uhr außer Sicht',
    instruction:
        'Stell heute Abend Wecker und Handy so hin, dass du die Uhrzeit vom Bett aus nicht sehen kannst. Morgen früh trägst du deine Nacht als Schätzung ein.',
  ),
  takeaways: [
    'Das Schlaftagebuch ist die Grundlage für alle weiteren Schritte, besonders für das Schlaffenster.',
    'Schätzen reicht. Nachts auf die Uhr zu schauen macht eher wach.',
    'Die Schlafeffizienz ist der Anteil der Bettzeit, in dem du schläfst. Wachliegen im Bett senkt sie.',
  ],
  sources: [
    KnowledgeSource(
      citation:
          'Carney et al. (2012): The Consensus Sleep Diary: standardizing prospective sleep self-monitoring. Sleep 35(2), 287–302.',
      url: 'https://doi.org/10.5665/sleep.1642',
    ),
    KnowledgeSource(
      citation:
          'AWMF (2025): Leitlinie „Insomnie bei Erwachsenen“ – Update 2025, S3, AWMF-Register-Nr. 063-003, Version 2.0.',
      url: 'https://www.awmf.org/aktuelles/awmf-aktuell/insomnie-bei-erwachsenen',
    ),
    KnowledgeSource(
      citation:
          'Riemann et al. (2023): The European Insomnia Guideline: An update on the diagnosis and treatment of insomnia 2023. J Sleep Res 32(6), e14035.',
      url: 'https://doi.org/10.1111/jsr.14035',
    ),
    // TODO(fachlich): Quelle zum Uhr-Beobachten prüfen und ggf. ersetzen.
    KnowledgeSource(
      citation:
          'Tang, Schmidt & Harvey (2007): Sleeping with the enemy: clock monitoring in the maintenance of insomnia. J Behav Ther Exp Psychiatry 38(1), 40–55.',
      url: 'https://pubmed.ncbi.nlm.nih.gov/?term=Sleeping+with+the+enemy+clock+monitoring+insomnia',
    ),
  ],
);
