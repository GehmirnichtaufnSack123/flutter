import '../knowledge_model.dart';
import 'course_sources.dart';

/// M7 Durch schwierige Tage: Müdigkeit in den ersten Wochen, der Morgen
/// nach einer schlechten Nacht und Sicherheit bei Müdigkeit.
// Quellen: Kyle et al. 2014 (Tagesmüdigkeit und Vigilanz unter
// Schlafrestriktion); AWMF S3 Insomnie 2025; Edinger et al. 2021;
// Riemann et al. 2023.
const difficultDaysModule = KnowledgeModule(
  id: 'm7-difficult-days',
  title: 'Durch schwierige Tage',
  subtitle: 'Müde Tage gut überstehen – und sicher bleiben',
  estimatedMinutes: 12,
  slides: [
    KnowledgeSlide(
      title: 'Müde in den ersten Wochen',
      paragraphs: [
        'Das Schlaffenster und die Stimuluskontrolle wirken, aber sie haben einen Preis: In den ersten Wochen schlafen viele etwas weniger als vorher und sind tagsüber müder.',
        'Studien zeigen, dass das vorübergehend ist. Meist wird es besser, sobald der Schlaf dichter wird und das Bettzeit-Ziel wieder wachsen darf.',
        'Müdigkeit heißt also nicht, dass etwas schiefläuft. Sie heißt aber, dass du auf dich achten solltest, besonders im Straßenverkehr.',
      ],
      owl: OwlLine(
        'In deinen letzten {averagedNights} Nächten hast du im Schnitt {avgSleep} geschlafen. Wenn du dich gerade müder fühlst, passt das zu dieser Phase.',
        mood: OwlMood.comforting,
        fallback: OwlLine(
          'Müde Tage gehören zu dieser Phase. Sie gehen vorbei, und du musst sie nicht allein schaffen.',
          mood: OwlMood.comforting,
        ),
      ),
    ),
    KnowledgeSlide(
      title: 'Der Morgen nach einer schlechten Nacht',
      paragraphs: [
        'Nach einer schlechten Nacht liegt es nahe, den Tag zu schonen: ausschlafen, Termine absagen, viel Kaffee. Das fühlt sich vernünftig an, macht die nächste Nacht aber oft schwerer.',
        'Begleite Jonas durch so einen Tag und entscheide an jeder Stelle mit.',
      ],
      owl: OwlLine(
        'Bei jeder Entscheidung hilft eine Frage: Was hilft mir jetzt, und was hilft meiner nächsten Nacht?',
        mood: OwlMood.thinking,
      ),
      activity: DecisionActivity(
        title: 'Jonas’ Tag nach einer schlechten Nacht',
        instruction: 'Entscheide an jeder Stelle, was Jonas tun soll.',
        learningGoal:
            'Du kannst nach einer schlechten Nacht Entscheidungen treffen, die die nächste Nacht erleichtern.',
        hint:
            'Ausgleichen wollen ist verständlich. Frag dich aber jedes Mal, was es mit dem Schlafdruck am Abend macht.',
        situation:
            'Jonas hat nur etwa vier Stunden geschlafen. Um 6:30 Uhr klingelt der Wecker.',
        steps: [
          DecisionStep(
            prompt: 'Der Wecker klingelt. Was macht Jonas?',
            options: [
              DecisionOption(
                text: 'Er stellt den Wecker auf 8 Uhr und schläft weiter',
                consequence:
                    'Das bringt etwas Schlaf, senkt aber den Schlafdruck für heute Abend und verschiebt die innere Uhr. Die nächste Nacht wird eher schwerer.',
              ),
              DecisionOption(
                text: 'Er steht zur festen Zeit auf und geht ans Tageslicht',
                consequence:
                    'Das fällt schwer, hält aber Schlafdruck und innere Uhr im Takt. So hat die nächste Nacht die besten Chancen.',
                isRecommended: true,
                mood: OwlMood.pleased,
              ),
            ],
          ),
          DecisionStep(
            prompt: 'Um 10 Uhr hat er eine Besprechung. Er fühlt sich matt.',
            options: [
              DecisionOption(
                text: 'Er sagt ab und legt sich wieder hin',
                consequence:
                    'Absagen macht den Tag leer und gibt der Sorge um den Schlaf mehr Gewicht. Hinlegen würde zudem Schlafdruck abbauen.',
              ),
              DecisionOption(
                text: 'Er geht hin und plant den Rest des Tages etwas ruhiger',
                consequence:
                    'Die meisten Dinge gelingen auch nach einer schlechten Nacht, wenn auch mit mehr Mühe. Ein ruhigerer Nachmittag ist ein guter Kompromiss.',
                isRecommended: true,
                mood: OwlMood.pleased,
              ),
            ],
          ),
          DecisionStep(
            prompt: 'Um 15 Uhr kommt das große Tief. Was hilft?',
            options: [
              DecisionOption(
                text: 'Ein kurzer Spaziergang an der frischen Luft',
                consequence:
                    'Bewegung und Tageslicht machen wacher, ohne den Schlafdruck abzubauen.',
                isRecommended: true,
                mood: OwlMood.pleased,
              ),
              DecisionOption(
                text: 'Ein Nickerchen im Auto in der Pause',
                consequence:
                    'Ein Nickerchen baut Schlafdruck ab, der heute Abend fehlt. Solange du im Schlaffenster bist, verzichte besser darauf.',
              ),
            ],
          ),
          DecisionStep(
            prompt: 'Um 17 Uhr bietet ihm ein Kollege einen Kaffee an.',
            options: [
              DecisionOption(
                text: 'Gern, sonst schafft er den Abend nicht',
                consequence:
                    'Koffein wirkt viele Stunden nach. Ein Kaffee um 17 Uhr kann beim Zubettgehen noch spürbar wirken.',
              ),
              DecisionOption(
                text: 'Lieber ein Glas Wasser oder einen Tee ohne Koffein',
                consequence:
                    'Gute Wahl. So bleibt der Abend frei von Koffein, und der Schlafdruck kann wirken.',
                isRecommended: true,
                mood: OwlMood.pleased,
              ),
            ],
          ),
          DecisionStep(
            prompt: 'Um 20 Uhr ist er erschöpft. Ins Bett darf er laut Schlaffenster erst um 23:30 Uhr.',
            options: [
              DecisionOption(
                text: 'Er geht schon jetzt ins Bett, er ist ja müde',
                consequence:
                    'Sehr früh im Bett liegt Jonas oft doch wieder wach. Das Schlaffenster schützt genau davor.',
              ),
              DecisionOption(
                text: 'Er bleibt bis zum Schlaffenster wach und macht etwas Ruhiges',
                consequence:
                    'So nutzt er den hohen Schlafdruck für eine dichtere Nacht. Wichtig: Wenn er vor Müdigkeit kaum die Augen offen halten kann, ist das ein Thema für den Wochen-Check-in.',
                isRecommended: true,
                mood: OwlMood.pleased,
              ),
            ],
          ),
        ],
      ),
    ),
    KnowledgeSlide(
      title: 'Sicherheit geht vor',
      paragraphs: [
        // Quelle: Kyle et al. 2014: messbar verringerte Vigilanz in den ersten
        // Wochen der Schlafrestriktion.
        'In den ersten Wochen im Schlaffenster kann die Aufmerksamkeit messbar nachlassen. Das betrifft vor allem Situationen, in denen ein kurzer Aussetzer gefährlich wird: Autofahren, Arbeiten an Maschinen, Arbeiten in der Höhe.',
        'Wenn du sehr müde bist, fahr nicht selbst. Nimm öffentliche Verkehrsmittel, lass dich fahren oder verschieb die Fahrt. Kaffee und ein offenes Fenster ersetzen keinen Schlaf.',
        // TODO(fachlich): Formulierung zu „ungewollt einnicken“ und ärztlicher
        // Rücksprache prüfen.
        'Wenn du tagsüber ungewollt einnickst, etwa beim Fernsehen oder im Gespräch, sag es im nächsten Wochen-Check-in. Dann ist eine längere Bettzeit dran. Hält das an, sprich mit deiner Ärztin oder deinem Arzt.',
      ],
      owl: OwlLine(
        'Das ist mir wichtig: Wenn du zu müde zum Fahren bist, ist Nicht-Fahren immer die richtige Entscheidung.',
        mood: OwlMood.comforting,
      ),
      activity: DecisionActivity(
        title: 'Müde und eine Fahrt steht an',
        instruction: 'Wähle, was du an Helgas Stelle tun würdest.',
        learningGoal:
            'Du weißt, was du tust, wenn du für eine Fahrt zu müde bist.',
        situation:
            'Helga hat in den letzten Nächten wenig geschlafen. Sie merkt, dass ihr beim Lesen die Augen zufallen. Am Nachmittag will sie mit dem Auto ihre Schwester besuchen, 40 Minuten über Land.',
        steps: [
          DecisionStep(
            prompt: 'Was macht Helga?',
            options: [
              DecisionOption(
                text: 'Sie fährt los und macht das Fenster auf, falls sie müde wird',
                consequence:
                    'Frische Luft und laute Musik helfen kaum gegen Sekundenschlaf. Wer schon beim Lesen einnickt, sollte nicht selbst fahren.',
              ),
              DecisionOption(
                text: 'Sie nimmt den Bus, lässt sich abholen oder verschiebt den Besuch',
                consequence:
                    'Genau richtig. So kommt sie sicher an oder holt den Besuch an einem wacheren Tag nach. Im nächsten Check-in sagt sie, dass sie tagsüber einnickt.',
                isRecommended: true,
                mood: OwlMood.pleased,
              ),
              DecisionOption(
                text: 'Sie trinkt vorher zwei Tassen Kaffee und fährt',
                consequence:
                    'Koffein überdeckt Müdigkeit nur teilweise und unzuverlässig. Bei so starker Müdigkeit bleibt die Fahrt riskant.',
              ),
            ],
          ),
        ],
      ),
    ),
    KnowledgeSlide(
      title: 'Eine schlechte Nacht ist kein Rückschritt',
      paragraphs: [
        'Auch mitten im Kurs gibt es schlechte Nächte. Sie sind normal und sagen wenig darüber aus, ob die Methode wirkt. Entscheidend ist die Entwicklung über Wochen, nicht die einzelne Nacht.',
        'Darum schaust du in den Wochen-Check-ins auf sieben Nächte zusammen. Eine schlechte Nacht geht darin auf, ein Trend wird sichtbar.',
      ],
      owl: OwlLine(
        'Eine schlechte Nacht ist eine Nacht, keine Richtung. Wir schauen gemeinsam auf die ganze Woche.',
        mood: OwlMood.encouraging,
      ),
      example: KnowledgeExample(
        situation:
            'Mara hatte nach drei guten Nächten wieder eine, in der sie ab 3 Uhr wach lag. Sie denkt: „Es bringt ja doch nichts.“',
        solutionSteps: [
          'Sie steht zur festen Zeit auf, auch wenn es schwerfällt.',
          'Sie trägt die Nacht ehrlich ins Tagebuch ein – auch schlechte Nächte gehören in den Wochenschnitt.',
          'Sie plant den Tag wie vorgesehen und gönnt sich am Nachmittag einen Spaziergang statt eines Nickerchens.',
          'Im Wochen-Check-in sieht sie: Ihre Woche war insgesamt besser als die Ausgangswoche.',
        ],
      ),
    ),
  ],
  questions: [
    KnowledgeQuestion(
      prompt: 'Du hast schlecht geschlafen. Was hilft deiner nächsten Nacht am meisten?',
      options: [
        QuizOption(
          text: 'Ausschlafen, damit du dich erholst',
          feedback:
              'Ausschlafen senkt den Schlafdruck für die nächste Nacht und verschiebt die innere Uhr.',
        ),
        QuizOption(
          text: 'Zur festen Zeit aufstehen und den Tag möglichst normal gestalten',
          feedback:
              'Genau. So hilft der Schlafdruck am Abend beim Einschlafen.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'Alle Termine absagen und dich schonen',
          feedback:
              'Schonen macht den Tag leer und gibt der Sorge um den Schlaf mehr Raum. Ein etwas ruhigerer Tag reicht meist.',
        ),
      ],
    ),
    KnowledgeQuestion(
      prompt: 'Du merkst, dass dir beim Lesen die Augen zufallen, und müsstest gleich Auto fahren. Was tust du?',
      options: [
        QuizOption(
          text: 'Mit offenem Fenster und lauter Musik fahren',
          feedback: 'Das hilft kaum gegen Sekundenschlaf und ist bei so starker Müdigkeit riskant.',
        ),
        QuizOption(
          text: 'Nicht selbst fahren und es im nächsten Check-in ansprechen',
          feedback:
              'Genau. Sicherheit geht vor, und ungewolltes Einnicken ist ein Grund, die Bettzeit zu verlängern.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'Vorher einen starken Kaffee trinken',
          feedback: 'Koffein überdeckt Müdigkeit nur teilweise und unzuverlässig.',
        ),
      ],
    ),
    KnowledgeQuestion(
      prompt: 'Nach drei guten Nächten folgt eine schlechte. Was bedeutet das?',
      options: [
        QuizOption(
          text: 'Die Methode wirkt bei mir nicht',
          feedback:
              'Eine einzelne Nacht sagt wenig. Wichtig ist die Entwicklung über Wochen.',
        ),
        QuizOption(
          text: 'Schlechte Nächte gehören dazu, entscheidend ist der Wochenschnitt',
          feedback: 'Genau. Darum schauen die Check-ins auf sieben Nächte zusammen.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'Ich sollte das Bettzeit-Ziel sofort verlängern',
          feedback:
              'Über das Bettzeit-Ziel entscheidest du im Wochen-Check-in, auf Grundlage einer ganzen Woche. Nur bei starker Tagesschläfrigkeit gilt: Sicherheit zuerst.',
        ),
      ],
    ),
  ],
  dailyTask: DailyTask(
    title: 'Plan für den Tag danach',
    instruction:
        'Überlege dir heute, was du nach der nächsten schlechten Nacht machst: zur festen Zeit aufstehen, raus ans Licht, eine Sache, die dir guttut. Und wie du ohne eigenes Auto ans Ziel kommst, falls du zu müde bist.',
  ),
  takeaways: [
    'Müdigkeit in den ersten Wochen ist normal und vorübergehend.',
    'Nach schlechten Nächten hilft ein möglichst normaler Tag mehr als Schonung und Nickerchen.',
    'Wenn du zu müde zum Fahren bist, fahr nicht. Ungewolltes Einnicken gehört in den Check-in.',
  ],
  sources: [kyle2014, awmf2025, edinger2021, riemann2023],
);
