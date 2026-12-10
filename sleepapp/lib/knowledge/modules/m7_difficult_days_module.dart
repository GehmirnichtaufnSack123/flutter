import '../knowledge_model.dart';
import 'course_sources.dart';

/// M7 Durch schwierige Tage: Müdigkeit in den ersten Wochen, der Tag nach
/// einer schlechten Nacht und Sicherheit bei Schläfrigkeit.
///
/// Jonas’ Zeiten passen zu M6: Aufstehen um 6:30 Uhr, frühestens um 0:30 Uhr
/// ins Bett.
// Quellen: Kyle et al. 2014 (Tagesschläfrigkeit und Vigilanz unter
// Bettzeitrestriktion); AWMF S3 Insomnie 2025, S. 15 (Verzicht auf Tagschlaf)
// und S. 21 (Vorsicht bei gefährlichen Tätigkeiten); Reyner & Horne 1997 und
// 1998 (Kurzschlaf, Koffein, Frischluft und Radio am Steuer); Edinger et al.
// 2021.
const difficultDaysModule = KnowledgeModule(
  id: 'm7-difficult-days',
  title: 'Durch schwierige Tage',
  subtitle: 'Müde Tage gut überstehen und sicher bleiben',
  estimatedMinutes: 13,
  slides: [
    KnowledgeSlide(
      title: 'Müde in den ersten Wochen',
      paragraphs: [
        // Quelle: Kyle et al. 2014; AWMF 2025, S. 21.
        'In den ersten Wochen mit den neuen Regeln schlafen viele etwas weniger als vorher. Tagsüber sind sie dann müder, unkonzentrierter oder schneller gereizt. Das gilt besonders, wenn du ein Schlaffenster hast.',
        'Meist lässt das nach, wenn der Schlaf ruhiger wird und das Bettzeit-Ziel wieder wachsen darf. Wie lange es dauert, ist verschieden.',
        'Müdigkeit bedeutet also nicht, dass bei dir etwas schiefläuft. Trotzdem darfst du sie ernst nehmen: Plane in dieser Zeit weniger ein, und sag den Menschen um dich herum ruhig, was gerade los ist.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Am Anfang sind viele tagsüber müder.',
            OwlLine(
              'Reden wir über die Tage. In den ersten Wochen mit den neuen Regeln schlafen viele Menschen etwas weniger als vorher. Tagsüber sind sie dann müder, unkonzentrierter oder schneller gereizt. Wenn es dir auch so geht, bist du damit nicht allein.',
              mood: OwlMood.comforting,
            ),
          ),
          TalkSection(
            'So hast du zuletzt geschlafen.',
            OwlLine(
              'In deinen letzten {averagedNights} Nächten hast du im Schnitt {avgSleep} geschlafen. Wenn du dich gerade müder fühlst als sonst, kann das gut zu dieser Phase passen.',
              mood: OwlMood.thinking,
              fallback: OwlLine(
                'Wie viel du gerade schläfst, siehst du in deinem Tagebuch. Wenn du dich müder fühlst als sonst, kann das gut zu dieser Phase passen.',
                mood: OwlMood.thinking,
              ),
            ),
          ),
          TalkSection(
            'Meist lässt die Müdigkeit wieder nach.',
            OwlLine(
              'Meist wird es leichter, wenn dein Schlaf ruhiger wird und du wieder mehr Zeit im Bett verbringen kannst. Wann das so weit ist, kann ich dir nicht genau sagen. Das ist bei jedem anders.',
              mood: OwlMood.encouraging,
            ),
          ),
          TalkSection(
            'Nimm dir in dieser Zeit weniger vor.',
            OwlLine(
              'Mach es dir so lange ein bisschen leichter. Was warten kann, darf warten. Und erzähl ruhig jemandem, was du gerade machst. Dann wundert sich niemand, wenn du mal kurz angebunden bist.',
              mood: OwlMood.comforting,
            ),
          ),
        ],
        simpler: OwlLine(
          'Am Anfang des Trainings sind viele Menschen müder. Das geht meistens vorbei. Nimm dir in dieser Zeit einfach etwas weniger vor.',
        ),
      ),
      owl: OwlLine(
        'In deinen letzten {averagedNights} Nächten hast du im Schnitt {avgSleep} geschlafen. Wenn du dich gerade müder fühlst, kann das gut zu dieser Phase passen.',
        mood: OwlMood.comforting,
        fallback: OwlLine(
          'Müde Tage gehören am Anfang dazu. Nimm dir in dieser Zeit ruhig etwas weniger vor.',
          mood: OwlMood.comforting,
        ),
      ),
      ask: OwlAsk(
        prompt: OwlLine(
          'Wie geht es dir tagsüber gerade?',
          mood: OwlMood.curious,
        ),
        choices: [
          OwlChoice(
            label: 'Eigentlich ganz gut',
            reply: OwlLine(
              'Das freut mich. Dann schau dir die nächsten Seiten in Ruhe an. Sie helfen dir, wenn doch mal ein müder Tag kommt.',
              mood: OwlMood.pleased,
            ),
          ),
          OwlChoice(
            label: 'Ich bin oft müde, komme aber zurecht',
            reply: OwlLine(
              'Das ist anstrengend, und du machst trotzdem weiter. Gleich schauen wir uns an, was dir durch solche Tage hilft.',
              mood: OwlMood.comforting,
            ),
          ),
          OwlChoice(
            label: 'Mir fallen ungewollt die Augen zu',
            reply: OwlLine(
              'Danke, dass du das sagst. Setz dich so bitte nicht ans Steuer. Sag es auch im nächsten Check-in, und sprich mit deiner Ärztin oder deinem Arzt darüber.',
              mood: OwlMood.comforting,
            ),
          ),
        ],
      ),
    ),
    KnowledgeSlide(
      title: 'Der Tag nach einer schlechten Nacht',
      paragraphs: [
        'Nach einer schlechten Nacht möchte man sich schonen: länger liegen bleiben, Termine absagen, viel Kaffee trinken. Das ist verständlich. Einiges davon macht aber die nächste Nacht schwerer, weil am Abend Schlafdruck fehlt oder das Koffein noch wirkt.',
        'Hilfreicher ist ein möglichst normaler Tag in etwas ruhigerem Tempo: zur festen Zeit aufstehen, nach draußen ans Licht gehen, zwischendurch bewegen und Pausen im Sitzen machen statt im Liegen.',
        'Begleite Jonas durch so einen Tag und entscheide an jeder Stelle mit.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Schonen liegt nahe, hilft aber nicht immer.',
            OwlLine(
              'Die Nacht war schlecht, und der Wecker klingelt. Am liebsten würdest du liegen bleiben, alles absagen und Kaffee trinken, bis es wieder geht. Das kann ich gut verstehen. Leider macht einiges davon die nächste Nacht schwerer.',
              mood: OwlMood.comforting,
            ),
          ),
          TalkSection(
            'Was du nachholst, fehlt dir am Abend.',
            OwlLine(
              'Du weißt ja schon, wie Schlafdruck entsteht. Schläfst du morgens länger oder nachmittags eine Stunde, dann fehlt er dir am Abend. Und Kaffee am späten Nachmittag kann noch wirken, wenn du ins Bett gehst.',
              mood: OwlMood.thinking,
            ),
          ),
          TalkSection(
            'Ein normaler Tag, nur etwas ruhiger.',
            OwlLine(
              'Versuch, den Tag ungefähr so zu lassen, wie er geplant war, nur etwas ruhiger. Steh zu deiner festen Zeit auf und geh kurz nach draußen. Wenn du eine Pause brauchst, setz dich hin, statt dich hinzulegen.',
              mood: OwlMood.encouraging,
            ),
          ),
          TalkSection(
            'Entscheide mit Jonas durch seinen Tag.',
            OwlLine(
              'Jonas hat heute so einen Tag. Du entscheidest an jeder Stelle mit. Überleg dir dabei: Was hilft ihm jetzt, und was hilft ihm heute Abend? Probier ruhig auch die anderen Antworten aus.',
              mood: OwlMood.curious,
            ),
          ),
        ],
        simpler: OwlLine(
          'Nach einer schlechten Nacht hilft ein fast normaler Tag. Steh auf wie immer, geh raus und leg dich tagsüber möglichst nicht hin. Dann bist du am Abend schläfrig genug.',
        ),
      ),
      owl: OwlLine(
        'Überleg bei jeder Entscheidung: Was hilft Jonas jetzt, und was hilft ihm heute Abend?',
        mood: OwlMood.thinking,
      ),
      activity: DecisionActivity(
        title: 'Jonas’ Tag nach einer schlechten Nacht',
        instruction: 'Entscheide an jeder Stelle, was Jonas tun soll.',
        learningGoal:
            'Du kannst nach einer schlechten Nacht so entscheiden, dass die nächste leichter wird.',
        hint:
            'Den Schlaf nachholen zu wollen ist verständlich. Frag dich aber jedes Mal, wie viel Schlafdruck dann am Abend noch da ist.',
        situation:
            'Jonas hat nur etwa vier Stunden geschlafen. Um 6:30 Uhr klingelt der Wecker.',
        steps: [
          DecisionStep(
            prompt: 'Der Wecker klingelt. Was macht Jonas?',
            options: [
              DecisionOption(
                text: 'Er stellt den Wecker auf 8 Uhr und schläft weiter',
                consequence:
                    'Das tut im Moment gut. Am Abend fehlt ihm dann aber Schlafdruck, und seine innere Uhr verschiebt sich. Die nächste Nacht wird eher schwerer.',
              ),
              DecisionOption(
                text: 'Er steht auf und geht kurz nach draußen ans Licht',
                consequence:
                    'Das fällt ihm schwer. Dafür bleibt seine innere Uhr im Takt, und bis zum Abend sammelt sich genug Schlafdruck an.',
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
                    'Heute ist er die Besprechung los. Im Bett grübelt er aber über die Nacht, und wenn er einschläft, fehlt ihm das am Abend.',
              ),
              DecisionOption(
                text: 'Er geht hin und plant den Nachmittag etwas ruhiger',
                consequence:
                    'Das meiste klappt auch müde, nur mit mehr Mühe. Für den Nachmittag nimmt er sich Dinge vor, die leichter gehen.',
                isRecommended: true,
                mood: OwlMood.pleased,
              ),
            ],
          ),
          DecisionStep(
            prompt: 'Um 15 Uhr kommt das große Tief. Was hilft ihm?',
            options: [
              DecisionOption(
                text: 'Ein kurzer Spaziergang',
                consequence:
                    'Bewegung und Tageslicht machen ihn etwas wacher, und sein Schlafdruck bleibt erhalten.',
                isRecommended: true,
                mood: OwlMood.pleased,
              ),
              DecisionOption(
                text: 'Eine Stunde schlafen in der Pause',
                consequence:
                    'Danach ist er vielleicht wacher, aber am Abend fehlt ihm der Schlafdruck. Anders ist es, wenn er fahren muss und ihm die Augen zufallen. Dann geht Sicherheit vor. Dazu kommen wir gleich.',
              ),
            ],
          ),
          DecisionStep(
            prompt: 'Um 17 Uhr bietet ihm ein Kollege einen Kaffee an.',
            options: [
              DecisionOption(
                text: 'Gern, sonst schafft er den Abend nicht',
                consequence:
                    'Koffein wirkt viele Stunden nach. Ein Kaffee um 17 Uhr kann ihn noch wach halten, wenn er ins Bett geht.',
              ),
              DecisionOption(
                text: 'Lieber ein Wasser oder einen Tee ohne Koffein',
                consequence:
                    'So stört ihn am Abend kein Koffein. Die Pause mit dem Kollegen macht er trotzdem.',
                isRecommended: true,
                mood: OwlMood.pleased,
              ),
            ],
          ),
          DecisionStep(
            prompt:
                'Um 20 Uhr ist er erschöpft. Nach seinem Schlaffenster geht er frühestens um 0:30 Uhr ins Bett.',
            options: [
              DecisionOption(
                text: 'Er geht schon jetzt ins Bett',
                consequence:
                    'Erschöpft ist er, aber noch nicht schläfrig. Wahrscheinlich liegt er dann lange wach oder wacht mitten in der Nacht auf.',
              ),
              DecisionOption(
                text: 'Er bleibt auf und macht etwas Ruhiges',
                consequence:
                    'So nimmt er viel Schlafdruck mit in die Nacht. Sollte er an mehreren Abenden kaum die Augen offen halten können, sagt er das im Wochen-Check-in.',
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
        // Wochen der Bettzeitrestriktion; AWMF 2025, S. 21.
        'In den ersten Wochen mit einem Schlaffenster kann die Aufmerksamkeit messbar nachlassen. Gefährlich wird das überall, wo ein kurzer Aussetzer schlimme Folgen hat: beim Autofahren, an Maschinen oder in der Höhe.',
        // Quelle: Reyner & Horne 1998: kalte Luft und Radio helfen am Steuer
        // höchstens kurz.
        'Wenn du schläfrig bist, fahr nicht selbst. Nimm Bus oder Bahn, lass dich fahren oder verschieb die Fahrt. Ein offenes Fenster oder laute Musik helfen höchstens für kurze Zeit.',
        // Quelle: Reyner & Horne 1997: Kurzschlaf unter 15 Minuten und Koffein
        // verringerten Fehler im Fahrsimulator.
        // TODO(fachlich): Empfehlung für den Notfall unterwegs prüfen.
        'Wirst du unterwegs schläfrig, halte an der nächsten sicheren Stelle an und schlaf etwa eine Viertelstunde. Hier ist das Nickerchen wichtiger als der Schlafdruck am Abend. Fahr erst weiter, wenn du wieder richtig wach bist.',
        // TODO(fachlich): Formulierung zu „ungewollt einnicken“ und ärztlicher
        // Rücksprache prüfen.
        'Nickst du tagsüber ungewollt ein, etwa beim Fernsehen oder im Gespräch, sag es im nächsten Check-in und sprich mit deiner Ärztin oder deinem Arzt. Vielleicht brauchst du dann mehr Zeit im Bett, oder es steckt etwas anderes dahinter.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Schläfrigkeit kann gefährlich werden.',
            OwlLine(
              'Jetzt kommt ein Punkt, der mir wichtig ist. Mit einem Schlaffenster kann deine Aufmerksamkeit in den ersten Wochen nachlassen. Das hat man in Studien gemessen. Beim Fernsehen macht das nichts. Am Steuer, an einer Maschine oder auf einer Leiter kann es gefährlich werden.',
              mood: OwlMood.thinking,
            ),
          ),
          TalkSection(
            'Schläfrig? Dann fahr nicht selbst.',
            OwlLine(
              'Wenn du schläfrig bist, fahr bitte nicht selbst. Nimm den Bus, lass dich fahren oder verschieb den Termin. Das Fenster aufzumachen oder laute Musik zu hören, hilft höchstens für kurze Zeit. Darauf solltest du dich nicht verlassen.',
              mood: OwlMood.comforting,
            ),
          ),
          TalkSection(
            'Unterwegs schläfrig: anhalten und kurz schlafen.',
            OwlLine(
              'Und wenn du schon unterwegs bist und dir die Augen schwer werden? Dann halte an der nächsten sicheren Stelle an und schlaf etwa eine Viertelstunde. Hier ist ein Nickerchen genau richtig. Fahr erst weiter, wenn du wieder richtig wach bist.',
            ),
          ),
          TalkSection(
            'Du nickst ungewollt ein? Hol dir Rat.',
            OwlLine(
              'Nickst du tagsüber ein, ohne es zu wollen, dann sag es im nächsten Check-in. Sprich auch mit deiner Ärztin oder deinem Arzt. Vielleicht brauchst du mehr Zeit im Bett, oder es steckt etwas anderes dahinter.',
              mood: OwlMood.comforting,
            ),
          ),
          TalkSection(
            'Was sollte Helga tun?',
            OwlLine(
              'Helga steht heute vor so einer Entscheidung. Sie freut sich auf ihre Schwester, aber beim Lesen sind ihr gerade die Augen zugefallen. Was würdest du an ihrer Stelle tun?',
              mood: OwlMood.curious,
            ),
          ),
        ],
        simpler: OwlLine(
          'Fallen dir die Augen zu, dann fahr nicht Auto. Passiert es unterwegs, halte an und schlaf kurz. Und wenn du tagsüber oft einnickst, sprich mit deiner Ärztin oder deinem Arzt.',
        ),
      ),
      owl: OwlLine(
        'Wenn du schläfrig bist, lass das Auto bitte stehen. Kein Termin ist wichtiger, als dass du heil ankommst.',
        mood: OwlMood.comforting,
      ),
      activity: DecisionActivity(
        title: 'Schläfrig, und eine Fahrt steht an',
        instruction: 'Wähle, was du an Helgas Stelle tun würdest.',
        learningGoal:
            'Du weißt, was du tust, wenn du für eine Fahrt zu schläfrig bist.',
        hint:
            'Stell dir vor, Helga fallen auf der Landstraße für zwei Sekunden die Augen zu.',
        situation:
            'Helga hat in den letzten Nächten wenig geschlafen. Beim Lesen sind ihr eben die Augen zugefallen. Am Nachmittag will sie mit dem Auto ihre Schwester besuchen, 40 Minuten über Land.',
        steps: [
          DecisionStep(
            prompt: 'Was macht Helga?',
            options: [
              DecisionOption(
                text: 'Sie fährt los und macht das Fenster auf, falls sie müde wird',
                consequence:
                    'Frische Luft hilft höchstens kurz. Wer schon beim Lesen einnickt, sollte nicht selbst fahren.',
              ),
              DecisionOption(
                text: 'Sie nimmt den Bus, lässt sich abholen oder verschiebt den Besuch',
                consequence:
                    'Das ist die sichere Lösung. Ihre Schwester versteht es bestimmt. Im nächsten Check-in gibt Helga an, dass sie tagsüber eingenickt ist.',
                isRecommended: true,
                mood: OwlMood.pleased,
              ),
              DecisionOption(
                text: 'Sie trinkt vorher zwei Tassen Kaffee und fährt',
                consequence:
                    'Koffein kann eine Weile wacher machen, aber den Schlaf ersetzt es nicht. Ob es für die ganze Fahrt reicht, weiß sie vorher nicht. So bleibt es riskant.',
              ),
            ],
          ),
        ],
      ),
    ),
    KnowledgeSlide(
      title: 'Wenn eine schlechte Nacht dazwischenkommt',
      paragraphs: [
        'Auch mitten im Training gibt es schlechte Nächte. Die hat fast jeder, auch Menschen ohne Schlafprobleme. Ob dein Training wirkt, lässt sich an einer einzelnen Nacht nicht ablesen.',
        'Deshalb schaust du in den Wochen-Check-ins auf sieben Nächte zusammen. Dann fällt eine einzelne schlechte Nacht weniger ins Gewicht, und du siehst besser, wohin es sich entwickelt.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Schlechte Nächte gibt es auch im Training.',
            OwlLine(
              'Stell dir vor, drei Nächte liefen gut, und dann liegst du wieder lange wach. Das ist enttäuschend. Aber solche Nächte hat fast jeder, auch wer sonst gut schläft. Ob dein Training wirkt, siehst du daran nicht.',
              mood: OwlMood.comforting,
            ),
          ),
          TalkSection(
            'Mara denkt: Es bringt ja doch nichts.',
            OwlLine(
              'Mara ist genau das passiert. Sie lag mitten in der Nacht wach und dachte: Es bringt ja doch nichts. Am Morgen ist sie trotzdem zur festen Zeit aufgestanden und hat die Nacht ehrlich ins Tagebuch eingetragen.',
              mood: OwlMood.thinking,
            ),
          ),
          TalkSection(
            'Sie macht weiter wie geplant.',
            OwlLine(
              'Ihren Tag hat sie so gelassen, wie er geplant war. Als sie am Nachmittag müde wurde, ging sie eine Runde spazieren, statt sich hinzulegen. Und abends blieb sie bei ihrer Zubettgehzeit.',
            ),
          ),
          TalkSection(
            'Die ganze Woche zeigt dir mehr als eine Nacht.',
            OwlLine(
              'Ein paar Tage später hatte sie ihren Wochen-Check-in. Die Woche war insgesamt besser als die, mit der sie angefangen hatte, trotz dieser einen Nacht. Deshalb schauen wir auch bei dir immer auf sieben Nächte zusammen.',
              mood: OwlMood.encouraging,
            ),
          ),
        ],
        simpler: OwlLine(
          'Eine schlechte Nacht kommt vor. Mach am nächsten Tag weiter wie geplant. Ob es besser wird, sehen wir an der ganzen Woche.',
        ),
      ),
      owl: OwlLine(
        'Nach einer schlechten Nacht ist man schnell enttäuscht. Lass uns auf die ganze Woche schauen, bevor du ein Urteil fällst.',
        mood: OwlMood.encouraging,
      ),
      example: KnowledgeExample(
        situation:
            'Mara hatte drei gute Nächte. In der vierten lag sie wieder lange wach. Sie denkt: „Es bringt ja doch nichts.“',
        solutionSteps: [
          'Sie steht zur festen Zeit auf, auch wenn es schwerfällt.',
          'Sie trägt die Nacht ehrlich ins Tagebuch ein. Auch schlechte Nächte gehören in den Wochenschnitt.',
          'Sie lässt den Tag, wie er geplant war, und geht am Nachmittag spazieren, statt sich hinzulegen.',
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
              'Wenn du ausschläfst, fehlt dir am Abend Schlafdruck, und deine innere Uhr verschiebt sich.',
        ),
        QuizOption(
          text: 'Zur festen Zeit aufstehen und den Tag möglichst normal gestalten',
          feedback:
              'So sammelt sich bis zum Abend genug Schlafdruck an. Etwas ruhiger darf der Tag trotzdem sein.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'Alles absagen und dich tagsüber hinlegen',
          feedback:
              'Im Liegen nickst du leicht ein, und das fehlt dir am Abend. Meist reicht es, den Tag etwas ruhiger zu planen.',
        ),
      ],
    ),
    KnowledgeQuestion(
      prompt: 'Beim Lesen sind dir die Augen zugefallen, und gleich müsstest du Auto fahren. Was tust du?',
      options: [
        QuizOption(
          text: 'Mit offenem Fenster und lauter Musik fahren',
          feedback:
              'Beides hilft höchstens kurz. Gegen Sekundenschlaf kannst du dich darauf nicht verlassen.',
        ),
        QuizOption(
          text: 'Nicht selbst fahren und es im nächsten Check-in angeben',
          feedback:
              'Sicherheit geht vor. Nickst du öfter ungewollt ein, sprich auch mit deiner Ärztin oder deinem Arzt.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'Vorher einen starken Kaffee trinken und losfahren',
          feedback:
              'Koffein kann eine Weile wacher machen, aber den Schlaf ersetzt es nicht.',
        ),
      ],
    ),
    KnowledgeQuestion(
      prompt: 'Nach drei guten Nächten folgt eine schlechte. Was bedeutet das?',
      options: [
        QuizOption(
          text: 'Das Training wirkt bei mir nicht',
          feedback:
              'An einer einzelnen Nacht lässt sich das nicht ablesen. Schau auf die ganze Woche.',
        ),
        QuizOption(
          text: 'Das kommt vor, ich schaue auf den Wochenschnitt',
          feedback:
              'Deshalb geht es in den Check-ins immer um sieben Nächte zusammen.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'Ich sollte das Bettzeit-Ziel sofort verlängern',
          feedback:
              'Darüber entscheidest du im Wochen-Check-in, wenn du eine ganze Woche vor dir hast. Bist du tagsüber sehr schläfrig, warte nicht und hol dir ärztlichen Rat.',
        ),
      ],
    ),
  ],
  dailyTask: DailyTask(
    title: 'Plan für den Tag danach',
    instruction:
        'Überleg dir heute, was du nach der nächsten schlechten Nacht machst. Wann stehst du auf, wann gehst du nach draußen, und was darf an so einem Tag ausfallen? Denk auch daran, wie du ohne eigenes Auto ans Ziel kommst.',
  ),
  takeaways: [
    'In den ersten Wochen sind viele tagsüber müder. Meist lässt das wieder nach.',
    'Nach einer schlechten Nacht hilft ein möglichst normaler Tag in ruhigerem Tempo.',
    'Wenn du schläfrig bist, fahr nicht. Wirst du es unterwegs, halte an und schlaf kurz.',
    'Nickst du ungewollt ein, sag es im Check-in und sprich mit deiner Ärztin oder deinem Arzt.',
  ],
  sources: [kyle2014, awmf2025, reynerHorne1997, reynerHorne1998, edinger2021],
);
