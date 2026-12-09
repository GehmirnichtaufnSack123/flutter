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
// Quellen: van Straten et al. 2018 (anhaltende Wirkung der KVT-I);
// AWMF S3 Insomnie 2025; Riemann et al. 2023; Edinger et al. 2021.
const stayingOnTrackModule = KnowledgeModule(
  id: 'm11-staying-on-track',
  title: 'Dranbleiben',
  subtitle: 'Dein Plan für schwierige Phasen',
  estimatedMinutes: 13,
  slides: [
    KnowledgeSlide(
      title: 'Dein Weg bis hierher',
      paragraphs: [
        'Du hast über Wochen Tagebuch geführt, ein Schlaffenster ausprobiert und neue Gewohnheiten aufgebaut. Das ist viel Arbeit, und sie verdient einen Blick zurück.',
        'Hier siehst du deinen Verlauf Woche für Woche: wie viel der Zeit im Bett du geschlafen hast und wie lange.',
      ],
      owl: OwlLine(
        'In deinen letzten {averagedNights} Nächten lag deine Schlafeffizienz im Schnitt bei {avgEfficiency}. Schau dir an, wie du dahin gekommen bist.',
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
            'Für den Verlauf braucht es mindestens zwei Wochen mit je drei eingetragenen Nächten. Trag weiter ein, dann wird hier dein Weg sichtbar.',
      ),
    ),
    KnowledgeSlide(
      title: 'Rückschläge gehören dazu',
      paragraphs: [
        'Die Wirkung der KVT-I hält bei vielen über Monate und Jahre an. Trotzdem können in stressigen Zeiten wieder schlechte Nächte kommen: bei Krankheit, Sorgen, Schichtwechsel oder nach einer Reise.',
        'Ein paar schlechte Nächte sind noch kein Rückfall. Wichtig ist, wie du darauf reagierst. Die alten Ausgleichsversuche – länger liegen, früher ins Bett, Nickerchen – können das Problem wieder festigen. Die Werkzeuge aus dem Kurs helfen dir, schneller zurückzufinden.',
      ],
      owl: OwlLine(
        'Ein Rückschlag ist kein Neuanfang bei null. Du weißt jetzt, was hilft.',
        mood: OwlMood.comforting,
      ),
      activity: TimelineActivity(
        title: 'Wenn es wieder schwerer wird',
        instruction: 'Tippe dich durch die Stufen.',
        learningGoal:
            'Du weißt, was du bei den ersten schlechten Nächten tust und wann du Hilfe suchst.',
        hint: 'Je früher du reagierst, desto kleiner bleibt der Schritt zurück.',
        // TODO(fachlich): Zeitangaben der Stufen (einige Nächte, etwa zwei
        // Wochen, mehrere Wochen) prüfen.
        phases: [
          TimelinePhase(
            label: 'Einige schlechte Nächte',
            explanation:
                'Ruhig bleiben und nicht ausgleichen: zur festen Zeit aufstehen, kein Nickerchen, erst bei Schläfrigkeit ins Bett.',
            example:
                'Jonas schläft vor einer wichtigen Präsentation drei Nächte schlecht. Er steht trotzdem um 6:30 Uhr auf und geht abends erst müde ins Bett.',
          ),
          TimelinePhase(
            label: 'Etwa zwei Wochen schlechter',
            explanation:
                'Wieder Tagebuch führen und das Schlaffenster für ein, zwei Wochen aufnehmen. Die Wochen-Check-ins helfen beim Anpassen.',
            example:
                'Helga schläft nach einer Grippe schlecht. Sie trägt wieder ein und setzt ihr Schlaffenster fort, sobald sie gesund ist.',
          ),
          TimelinePhase(
            label: 'Länger anhaltend oder sehr belastend',
            explanation:
                'Sprich mit deiner Ärztin oder deinem Arzt. Eine KVT-I mit therapeutischer Begleitung kann dann der nächste Schritt sein.',
            example:
                'Mara merkt nach mehreren Wochen, dass sie es allein nicht schafft. Sie bringt ihr Tagebuch in die Hausarztpraxis mit.',
          ),
        ],
      ),
    ),
    KnowledgeSlide(
      title: 'Deine Erste-Hilfe-Karte',
      paragraphs: [
        'In einer schwierigen Phase fällt es schwer, sich zu erinnern, was hilft. Darum schreibst du es jetzt auf, solange es dir gut geht.',
        'Deine Karte erscheint danach in der Kursübersicht. Du kannst sie jederzeit ansehen und ändern.',
      ],
      owl: OwlLine(
        'Was du jetzt aufschreibst, ist ein Brief an dich selbst für schwierige Tage.',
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
          feedback: 'Das ist einer der alten Ausgleichsversuche. Er kann das Problem wieder festigen.',
        ),
        QuizOption(
          text: 'Ruhig bleiben, zur festen Zeit aufstehen und erst bei Schläfrigkeit ins Bett gehen',
          feedback: 'Genau. Ein paar schlechte Nächte sind noch kein Rückfall.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'Den Kurs komplett von vorn beginnen',
          feedback: 'Das ist nicht nötig. Du weißt, was hilft, und kannst gezielt einzelne Werkzeuge nutzen.',
        ),
      ],
    ),
    KnowledgeQuestion(
      prompt: 'Wann ist es sinnvoll, ärztliche Hilfe zu suchen?',
      options: [
        QuizOption(
          text: 'Nach jeder schlechten Nacht',
          feedback: 'Einzelne schlechte Nächte sind normal und brauchen keine ärztliche Hilfe.',
        ),
        QuizOption(
          text: 'Wenn die Schlafprobleme länger anhalten oder dich sehr belasten',
          feedback: 'Genau. Dann ist eine Begleitung durch Fachleute der nächste Schritt.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'Nie, die Werkzeuge aus dem Kurs reichen immer',
          feedback: 'Die Werkzeuge helfen vielen, aber nicht in jeder Lage. Hilfe zu suchen ist ein guter Schritt.',
        ),
      ],
    ),
    KnowledgeQuestion(
      prompt: 'Wozu dient die Erste-Hilfe-Karte?',
      options: [
        QuizOption(
          text: 'Sie erinnert dich in schwierigen Phasen an deine Warnzeichen und ersten Schritte',
          feedback: 'Genau. Du schreibst sie, wenn es dir gut geht, für Tage, an denen es schwerer ist.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'Sie ersetzt das Schlaftagebuch',
          feedback: 'Das Tagebuch bleibt wichtig, gerade wenn es wieder schwerer wird.',
        ),
        QuizOption(
          text: 'Sie wird an deine Ärztin oder deinen Arzt geschickt',
          feedback: 'Die Karte bleibt auf deinem Gerät. Du entscheidest selbst, wem du sie zeigst.',
        ),
      ],
    ),
  ],
  dailyTask: DailyTask(
    title: 'Karte griffbereit machen',
    instruction:
        'Lies deine Erste-Hilfe-Karte heute Abend noch einmal durch. Wenn du magst, mach einen Screenshot oder schreib sie auf einen Zettel.',
  ),
  takeaways: [
    'Ein paar schlechte Nächte sind kein Rückfall. Entscheidend ist, wie du reagierst.',
    'Die alten Ausgleichsversuche können Schlafprobleme wieder festigen.',
    'Deine Erste-Hilfe-Karte erinnert dich an Warnzeichen, erste Schritte und Unterstützung.',
  ],
  sources: [vanStraten2018, awmf2025, riemann2023, edinger2021],
);
