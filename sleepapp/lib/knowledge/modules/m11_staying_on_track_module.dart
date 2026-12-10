import '../knowledge_model.dart';
import 'course_sources.dart';

/// Felder der Erste-Hilfe-Karte. Die Kursübersicht zeigt die Karte, sobald
/// etwas eingetragen ist; die Ids werden gespeichert.
const firstAidPrompts = [
  NotePrompt(
    id: 'm11-warning-signs',
    label: 'Meine frühen Warnzeichen',
    example:
        'z. B. ich gehe wieder früher ins Bett, ich schaue nachts auf die Uhr, ich grüble abends mehr',
  ),
  NotePrompt(
    id: 'm11-first-steps',
    label: 'Meine ersten Schritte',
    example:
        'z. B. Aufstehzeit 6:30 Uhr halten, Tagebuch wieder führen, Grübelzeit um 18:30 Uhr',
  ),
  NotePrompt(
    id: 'm11-support',
    label: 'Wer oder was mich unterstützt',
    example: 'z. B. Spaziergang mit Anna, Hausarztpraxis, dieser Kurs',
  ),
];

const firstAidTitle = 'Deine Erste-Hilfe-Karte';

/// M11 Dranbleiben: eigener Verlauf, Rückschläge, frühe Warnzeichen und ein
/// Plan für schwierige Phasen.
// Quellen: van der Zweerde et al. 2019 (Wirkung der KVT-I bis zu einem Jahr
// belegt, mit der Zeit schwächer); AWMF S3 Insomnie 2025, S. 16; Edinger et
// al. 2021.
const stayingOnTrackModule = KnowledgeModule(
  id: 'm11-staying-on-track',
  title: 'Dranbleiben',
  subtitle: 'Dein Plan für schwierige Phasen',
  estimatedMinutes: 14,
  slides: [
    KnowledgeSlide(
      title: 'Dein Weg bis hierher',
      paragraphs: [
        'Du hast wochenlang Tagebuch geführt, deine Zeiten umgestellt und neue Gewohnheiten ausprobiert, auch an Tagen, an denen du müde warst. Das war viel Arbeit. Nimm dir einen Moment, um zurückzuschauen.',
        'Unten siehst du deinen Verlauf Woche für Woche: wie lange du geschlafen hast und wie viel von deiner Zeit im Bett das war.',
        'Ein solcher Verlauf geht selten gerade nach oben. Gute und schlechtere Wochen wechseln sich ab.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Du bist schon weit gekommen.',
            OwlLine(
              'Schau mal, wie weit du schon gekommen bist. Du hast wochenlang Tagebuch geführt, deine Zeiten umgestellt und Neues ausprobiert. Und das oft an Tagen, an denen du müde warst. Das war viel Arbeit.',
              mood: OwlMood.pleased,
            ),
          ),
          TalkSection(
            'Hier stehst du gerade.',
            OwlLine(
              'In deinen letzten {averagedNights} Nächten lag deine Schlafeffizienz im Schnitt bei {avgEfficiency}. So viel von deiner Zeit im Bett hast du also geschlafen. Wie sich das entwickelt hat, siehst du unten.',
              mood: OwlMood.thinking,
              fallback: OwlLine(
                'Unten siehst du, wie sich deine Nächte entwickelt haben, sobald genug Einträge da sind. Dort steht, wie lange du geschlafen hast und wie viel von deiner Zeit im Bett das war.',
                mood: OwlMood.thinking,
              ),
            ),
          ),
          TalkSection(
            'Es geht selten gerade nach oben.',
            OwlLine(
              'Wundere dich nicht, wenn es dabei mal auf und mal ab geht. Das ist bei fast allen so. Und wenn sich bisher wenig getan hat, darfst du enttäuscht sein. Dann schauen wir, was dir als Nächstes helfen kann.',
              mood: OwlMood.comforting,
            ),
          ),
        ],
        simpler: OwlLine(
          'Hier siehst du, wie deine Nächte am Anfang waren und wie sie jetzt sind. Es ist normal, dass es dazwischen auf und ab geht.',
        ),
      ),
      owl: OwlLine(
        'In deinen letzten {averagedNights} Nächten lag deine Schlafeffizienz im Schnitt bei {avgEfficiency}. Unten siehst du, wie sie sich entwickelt hat.',
        mood: OwlMood.pleased,
        fallback: OwlLine(
          'Schau dir an, wie sich deine Nächte über die Wochen entwickelt haben.',
          mood: OwlMood.pleased,
        ),
      ),
      activity: DiaryInsightActivity(
        kind: DiaryInsightKind.ownTimeline,
        title: 'Dein Verlauf',
        instruction: 'Sieh dir deine Wochen nacheinander an.',
        learningGoal:
            'Du siehst an deinen eigenen Daten, wie sich dein Schlaf über die Wochen entwickelt hat.',
        fallback:
            'Für den Verlauf braucht es mindestens zwei Wochen mit je drei eingetragenen Nächten. Trag weiter ein, dann siehst du hier bald deine Wochen.',
      ),
    ),
    KnowledgeSlide(
      title: 'Wenn es wieder schwerer wird',
      paragraphs: [
        // Quelle: van der Zweerde et al. 2019 (30 Studien, bis zwölf Monate).
        'Die KVT-I wirkt bei vielen auch noch ein Jahr nach dem Ende. Mit der Zeit lässt die Wirkung aber etwas nach. Deshalb lohnt es sich, einen Plan für später zu haben.',
        'In anstrengenden Zeiten kann der Schlaf wieder schlechter werden, zum Beispiel bei Krankheit, Stress, Sorgen oder nach einer Reise. Ein paar schlechte Nächte bedeuten nicht, dass alles umsonst war.',
        'Pass dann vor allem auf die alten Gewohnheiten auf: früher ins Bett gehen, länger liegen bleiben, tagsüber schlafen. Sie schleichen sich leicht wieder ein und können die Schlafprobleme zurückbringen.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Schlechte Nächte können wiederkommen.',
            OwlLine(
              'Ich will dir nichts vormachen: Es werden wieder schlechte Nächte kommen. Wenn du krank bist, viel Stress hast oder nach einer Reise. Das passiert auch Menschen, die sonst wunderbar schlafen.',
              mood: OwlMood.comforting,
            ),
          ),
          TalkSection(
            'Was du gelernt hast, kannst du wieder nutzen.',
            OwlLine(
              'Aber es ist dann anders als am Anfang. Du weißt jetzt, was deinen Schlaf stört und was ihm hilft. In Studien ging es vielen auch ein Jahr nach so einem Training noch besser als vorher. Mit der Zeit lässt das etwas nach, deshalb machen wir heute einen Plan.',
              mood: OwlMood.encouraging,
            ),
          ),
          TalkSection(
            'Pass auf die alten Gewohnheiten auf.',
            OwlLine(
              'Nach ein paar schlechten Nächten melden sich gern die alten Gewohnheiten. Früher ins Bett, länger liegen bleiben, am Nachmittag kurz hinlegen. Du weißt ja, wohin das führt. Je früher du das merkst, desto leichter kommst du wieder heraus.',
              mood: OwlMood.thinking,
            ),
          ),
          TalkSection(
            'Was tust du wann?',
            OwlLine(
              'Was du dann tust, hängt davon ab, wie lange es schon schwierig ist. Tipp dich unten durch die drei Stufen. Jonas, Helga und Mara zeigen dir, wie das aussehen kann.',
              mood: OwlMood.curious,
            ),
          ),
        ],
        simpler: OwlLine(
          'Schlechte Nächte können wiederkommen. Dann machst du einfach wieder das, was dir jetzt geholfen hat. Und wenn es lange nicht besser wird, holst du dir Hilfe.',
        ),
      ),
      owl: OwlLine(
        'Du fängst dann nicht wieder von vorn an. Du weißt jetzt viel mehr über deinen Schlaf als zu Beginn.',
        mood: OwlMood.comforting,
      ),
      activity: TimelineActivity(
        title: 'Was tue ich wann?',
        instruction: 'Tippe dich durch die Stufen.',
        learningGoal:
            'Du weißt, was du bei den ersten schlechten Nächten tust und wann du Hilfe suchst.',
        hint: 'Überleg bei jeder Stufe, was du selbst zuerst tun würdest.',
        // TODO(fachlich): Zeitangaben der Stufen (einige Nächte, etwa zwei
        // Wochen, mehrere Wochen) prüfen.
        phases: [
          TimelinePhase(
            label: 'Einige schlechte Nächte',
            explanation:
                'Bleib bei deiner Aufstehzeit, geh erst ins Bett, wenn du schläfrig bist, und hol den Schlaf möglichst nicht am Tag nach. Oft gibt es sich dann von selbst.',
            example:
                'Jonas schläft vor einer wichtigen Präsentation drei Nächte schlecht. Er steht trotzdem um 6:30 Uhr auf und legt sich nachmittags nicht hin.',
          ),
          TimelinePhase(
            label: 'Etwa zwei Wochen schlechter',
            explanation:
                'Führ wieder jeden Tag Tagebuch und hol die Regeln hervor, die dir geholfen haben. Hast du mit einem Schlaffenster gearbeitet, kannst du es wieder aufnehmen. Die Wochen-Check-ins helfen dir beim Anpassen.',
            example:
                'Helga schläft nach einer Grippe schlecht. Solange sie krank ist, ruht sie sich aus. Danach trägt sie wieder ein und geht zurück zu ihren festen Zeiten.',
          ),
          TimelinePhase(
            label: 'Länger anhaltend oder sehr belastend',
            explanation:
                'Dann sprich mit deiner Ärztin oder deinem Arzt. Es gibt dieses Training auch mit therapeutischer Begleitung. Dort kann jemand gemeinsam mit dir schauen, was noch dahintersteckt.',
            example:
                'Mara merkt nach mehreren Wochen, dass sie allein nicht weiterkommt. Sie nimmt ihr Tagebuch mit in die Hausarztpraxis.',
          ),
        ],
      ),
    ),
    KnowledgeSlide(
      title: 'Deine Erste-Hilfe-Karte',
      paragraphs: [
        'Wenn man müde und angespannt ist, fällt einem oft nicht ein, was beim letzten Mal geholfen hat. Deshalb schreibst du es jetzt auf.',
        'Drei Dinge gehören auf die Karte: Woran merkst du, dass es wieder schwieriger wird? Was tust du dann als Erstes? Und wer oder was unterstützt dich dabei?',
        'Du findest die Karte danach in der Kursübersicht und kannst sie jederzeit ändern. Sie bleibt auf deinem Gerät.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Schreib jetzt auf, was dir hilft.',
            OwlLine(
              'Wenn man müde und angespannt ist, fällt einem oft nicht ein, was beim letzten Mal geholfen hat. Deshalb schreiben wir es jetzt auf. Dann hast du es griffbereit, wenn du es brauchst.',
              mood: OwlMood.encouraging,
            ),
          ),
          TalkSection(
            'Woran merkst du, dass es schwieriger wird?',
            OwlLine(
              'Überleg zuerst, woran du merken würdest, dass es wieder schwieriger wird. Bei Mara ist es der Blick auf die Uhr. Jonas legt sich am Wochenende wieder hin. Und bei dir?',
              mood: OwlMood.curious,
            ),
          ),
          TalkSection(
            'Was tust du dann als Erstes?',
            OwlLine(
              'Dann schreibst du auf, was du als Erstes tust. Nimm das, was dir in den letzten Wochen am meisten geholfen hat. Zwei oder drei Schritte reichen, am besten so einfach, dass du sie auch müde schaffst.',
              mood: OwlMood.thinking,
            ),
          ),
          TalkSection(
            'Wer oder was unterstützt dich?',
            OwlLine(
              'Und zuletzt: Wer oder was tut dir gut, wenn es schwierig ist? Das kann ein Mensch sein, ein Spaziergang oder deine Hausarztpraxis. Du findest die Karte später in der Kursübersicht und kannst sie jederzeit ändern.',
              mood: OwlMood.comforting,
            ),
          ),
        ],
        simpler: OwlLine(
          'Schreib dir auf, was dir bei schlechten Nächten hilft. Dann musst du später nicht lange überlegen.',
        ),
      ),
      owl: OwlLine(
        'Stell dir vor, du liest die Karte nach einer schlechten Woche. Was würde dir dann helfen?',
        mood: OwlMood.encouraging,
      ),
      activity: NotesActivity(
        title: 'Erste-Hilfe-Karte',
        instruction: 'Schreib in deinen eigenen Worten auf, woran du eine schwierige Phase erkennst und was du dann tust.',
        learningGoal:
            'Du hast einen persönlichen Plan mit Warnzeichen, ersten Schritten und Unterstützung.',
        hint: 'Denk an die Werkzeuge, die dir im Kurs am meisten geholfen haben.',
        summaryTitle: firstAidTitle,
        prompts: firstAidPrompts,
      ),
    ),
  ],
  questions: [
    KnowledgeQuestion(
      prompt: 'Nach Wochen mit gutem Schlaf hast du drei schlechte Nächte. Was tust du?',
      options: [
        QuizOption(
          text: 'Früher ins Bett gehen, um den Schlaf nachzuholen',
          feedback:
              'Das ist eine der alten Gewohnheiten. Dann liegst du wahrscheinlich wieder länger wach.',
        ),
        QuizOption(
          text: 'Zur festen Zeit aufstehen und erst schläfrig ins Bett gehen',
          feedback: 'Oft gibt es sich dann nach einigen Nächten von selbst.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'Den Kurs komplett von vorn beginnen',
          feedback:
              'Das brauchst du nicht. Nimm dir einfach die Regeln vor, die dir geholfen haben.',
        ),
      ],
    ),
    KnowledgeQuestion(
      prompt: 'Wann ist es sinnvoll, ärztliche Hilfe zu suchen?',
      options: [
        QuizOption(
          text: 'Nach jeder schlechten Nacht',
          feedback: 'Einzelne schlechte Nächte hat fast jeder. Dafür brauchst du keine Hilfe.',
        ),
        QuizOption(
          text: 'Wenn es länger anhält oder dich sehr belastet',
          feedback: 'Nimm dein Tagebuch mit. Es hilft deiner Ärztin oder deinem Arzt, sich ein Bild zu machen.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'Nie, der Kurs muss reichen',
          feedback:
              'Der Kurs hilft vielen, aber nicht in jeder Lage. Du darfst dir jederzeit Unterstützung holen.',
        ),
      ],
    ),
    KnowledgeQuestion(
      prompt: 'Wozu dient die Erste-Hilfe-Karte?',
      options: [
        QuizOption(
          text: 'Sie erinnert dich daran, was du in einer schwierigen Phase tun kannst',
          feedback: 'So musst du nicht lange überlegen, wenn du müde und angespannt bist.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'Sie ersetzt das Schlaftagebuch',
          feedback: 'Das Tagebuch brauchst du weiterhin, gerade wenn es wieder schwieriger wird.',
        ),
        QuizOption(
          text: 'Sie wird an deine Ärztin oder deinen Arzt geschickt',
          feedback: 'Sie bleibt auf deinem Gerät. Du entscheidest selbst, wem du sie zeigst.',
        ),
      ],
    ),
  ],
  dailyTask: DailyTask(
    title: 'Karte griffbereit machen',
    instruction:
        'Lies deine Erste-Hilfe-Karte heute noch einmal durch. Wenn du magst, schreib sie auf einen Zettel und leg ihn dorthin, wo du ihn leicht findest.',
  ),
  takeaways: [
    'Ein paar schlechte Nächte bedeuten nicht, dass alles umsonst war.',
    'Achte darauf, ob sich alte Gewohnheiten wie frühes Zubettgehen wieder einschleichen.',
    'Auf deiner Erste-Hilfe-Karte steht, was du dann als Erstes tust.',
    'Hält es länger an oder belastet es dich sehr, hol dir ärztliche Hilfe.',
  ],
  sources: [vanDerZweerde2019, awmf2025, edinger2021],
);
