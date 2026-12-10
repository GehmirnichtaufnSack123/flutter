import '../knowledge_model.dart';
import '../safety_texts.dart';
import 'course_sources.dart';

/// M8 Gedanken und Sorgen: das Gedankenkarussell, belastende Gedanken
/// prüfen, die eigene Erholung nach kürzeren Nächten und eine Grübelzeit.
// Quellen: Harvey 2002 (kognitives Modell der Insomnie); AWMF S3 Insomnie
// 2025, S. 15–16 (Gedankenstuhl, Hinterfragen belastender Überzeugungen);
// Carney & Waters 2006 (strukturiertes Problemlösen am frühen Abend).
/// Grübelzeit und Gedankenparkplatz; die Ids werden gespeichert.
const worryTimePrompts = [
  NotePrompt(
    id: 'm8-worry-time',
    label: 'Wann und wo ist deine Grübelzeit?',
    example: 'z. B. 18:30 Uhr am Küchentisch, 15 Minuten',
  ),
  NotePrompt(
    id: 'm8-parking',
    label: 'Gedankenparkplatz: Was darf bis dahin warten?',
    example:
        'z. B. Gespräch mit der Chefin. Nächster Schritt: morgen drei Stichpunkte notieren',
  ),
];

const thoughtsModule = KnowledgeModule(
  id: 'm8-thoughts',
  title: 'Gedanken und Sorgen',
  subtitle: 'Was hilft, wenn das Gedankenkarussell losgeht',
  estimatedMinutes: 16,
  slides: [
    KnowledgeSlide(
      title: 'Das Gedankenkarussell',
      paragraphs: [
        'Mara wacht mitten in der Nacht auf, und sofort ist ihr Kopf hellwach. Sie denkt an das Gespräch mit der Chefin, an die Rechnung, die noch offen ist, und dann daran, wie sie den Tag mit so wenig Schlaf schaffen soll.',
        // Quelle: Harvey 2002 (kognitives Modell der Insomnie).
        'Fachleute beschreiben das als Kreislauf. Sorgen spannen den Körper an. Wer angespannt ist, achtet stärker darauf, ob er noch wach ist. Und jedes Zeichen von Wachsein bestätigt dann die Sorge, dass die Nacht schlecht wird.',
        // TODO(fachlich): „Nachts wirken Sorgen oft größer“ mit Quelle belegen.
        'Dazu kommt: Nachts wirken Sorgen oft größer als am Tag. Es ist dunkel und still, und tun kann man in diesem Moment wenig.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Mara wacht auf, und der Kopf legt los.',
            OwlLine(
              'Mara wacht mitten in der Nacht auf, und sofort ist ihr Kopf hellwach. Das Gespräch mit der Chefin. Die Rechnung, die noch offen ist. Und dann: Wie soll ich den Tag morgen nur schaffen?',
              mood: OwlMood.thinking,
            ),
          ),
          TalkSection(
            'Sorgen spannen den Körper an.',
            OwlLine(
              'Was da passiert, ist eine Art Kreislauf. Sorgen spannen den Körper an. Und wenn du angespannt bist, achtest du ganz genau darauf, ob du noch wach bist. Natürlich merkst du dann: Ja, ich bin wach. Und schon ist die nächste Sorge da.',
            ),
          ),
          TalkSection(
            'Nachts wirkt vieles größer als am Tag.',
            OwlLine(
              'Nachts fühlen sich Sorgen außerdem oft größer an als am Tag. Es ist dunkel und still, und du kannst gerade wenig tun. Vielleicht hast du das schon erlebt: Beim Frühstück sieht dieselbe Sache auf einmal halb so schlimm aus.',
              mood: OwlMood.comforting,
            ),
          ),
          TalkSection(
            'Du kannst an mehreren Stellen etwas tun.',
            OwlLine(
              'Das Grübeln einfach abzustellen, klappt leider nicht. Aber du kannst an mehreren Stellen etwas tun. Heute zeige ich dir, wie du einen Gedanken prüfst und wie deine Sorgen am Tag ihren Platz bekommen.',
              mood: OwlMood.encouraging,
            ),
          ),
        ],
        simpler: OwlLine(
          'Sorgen machen wach. Und wer wach liegt, macht sich noch mehr Sorgen. In diesem Modul lernst du, wie du da wieder herauskommst.',
        ),
      ),
      owl: OwlLine(
        'Wenn nachts die Gedanken kreisen, machst du nichts falsch. Das kennen sehr viele Menschen.',
        mood: OwlMood.comforting,
      ),
      ask: OwlAsk(
        prompt: OwlLine(
          'Kennst du das, dass nachts die Gedanken kreisen?',
          mood: OwlMood.curious,
        ),
        choices: [
          OwlChoice(
            label: 'Ja, ziemlich oft',
            reply: OwlLine(
              'Das ist anstrengend, gerade wenn du eigentlich nur schlafen willst. Wir gehen das heute in Ruhe an.',
              mood: OwlMood.comforting,
            ),
          ),
          OwlChoice(
            label: 'Ab und zu',
            reply: OwlLine(
              'Dann hast du nach diesem Modul etwas zur Hand, wenn es wieder so weit ist.',
              mood: OwlMood.encouraging,
            ),
          ),
          OwlChoice(
            label: 'Eher selten',
            reply: OwlLine(
              'Schön. Schau es dir trotzdem an. Für eine unruhige Nacht vor einem wichtigen Termin kann es nützlich sein.',
              mood: OwlMood.pleased,
            ),
          ),
        ],
      ),
    ),
    KnowledgeSlide(
      title: 'Einen Gedanken prüfen',
      paragraphs: [
        'Ein Gedanke kann sich sehr wahr anfühlen und trotzdem nur zum Teil stimmen. Deshalb lohnt es sich, ihn zu prüfen, am besten am Tag und in Ruhe.',
        // Quelle: AWMF 2025, S. 16 (Hinterfragen belastender Überzeugungen).
        'Drei Fragen helfen dabei: Was spricht dafür? Was spricht dagegen? Und was würde ich einer Freundin sagen, die so denkt?',
        'Du sollst dir nichts schönreden. Gesucht ist ein Satz, den du dir selbst glaubst und der dir etwas Druck nimmt.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Ein Gedanke kann sich wahr anfühlen und trotzdem nicht stimmen.',
            OwlLine(
              'Nachts klingt ein Gedanke schnell wie eine Tatsache. Morgen geht bestimmt alles schief, zum Beispiel. So ein Gedanke fühlt sich sehr wahr an. Oft stimmt er aber nur zum Teil. Deshalb schauen wir ihn uns einmal genauer an.',
              mood: OwlMood.thinking,
            ),
          ),
          TalkSection(
            'Drei Fragen helfen dir beim Prüfen.',
            OwlLine(
              'Dabei helfen dir drei Fragen. Was spricht dafür? Was spricht dagegen? Und was würdest du einer Freundin sagen, die so denkt? Bei der dritten Frage sind wir meist viel freundlicher als zu uns selbst.',
              mood: OwlMood.curious,
            ),
          ),
          TalkSection(
            'Gesucht ist ein Satz, den du dir glaubst.',
            OwlLine(
              'Du musst dir nichts schönreden. Alles wird wunderbar, das glaubt dir dein Kopf um drei Uhr nachts sowieso nicht. Such lieber einen Satz, der ehrlich ist und dir ein bisschen Druck nimmt.',
            ),
          ),
          TalkSection(
            'Hilf Mara, den passenden Satz zu finden.',
            OwlLine(
              'Probier es erst einmal bei Mara aus. Sie liegt wach und hat am nächsten Morgen ein wichtiges Gespräch. Tipp die Antworten an und schau, welche ihr wirklich weiterhelfen.',
              mood: OwlMood.encouraging,
            ),
          ),
        ],
        simpler: OwlLine(
          'Nicht alles, was wir nachts denken, stimmt. Frag dich: Was würde ich einer Freundin sagen? Das hilft oft schon weiter.',
        ),
      ),
      owl: OwlLine(
        'Was würdest du einer Freundin sagen, die so denkt? Mit dieser Frage fällt es oft leichter.',
        mood: OwlMood.thinking,
      ),
      activity: ThoughtActivity(
        title: 'Maras Gedanke mitten in der Nacht',
        instruction:
            'Tippe die Antworten an und schau, welche Mara wirklich weiterhelfen.',
        learningGoal:
            'Du kannst einen belastenden Gedanken über den Schlaf erkennen, prüfen und hilfreicher formulieren.',
        hint:
            'Frag dich bei jedem Satz: Würde Mara ihn sich nachts glauben? Und nimmt er ihr Druck?',
        situation:
            'Mara liegt nachts wach. Am nächsten Morgen hat sie ein wichtiges Gespräch.',
        thought: '„Wenn ich jetzt nicht sofort einschlafe, verpatze ich morgen alles.“',
        reframes: [
          ThoughtReframe(
            text: '„Ich muss jetzt unbedingt einschlafen.“',
            explanation:
                'Das macht noch mehr Druck, und Druck hält wach. Schlaf lässt sich nicht erzwingen.',
            isHelpful: false,
          ),
          ThoughtReframe(
            text:
                '„Ich habe schon oft nach kurzen Nächten Gespräche geführt. Es war anstrengend, aber es ging.“',
            explanation:
                'Das hat Mara selbst erlebt, deshalb kann sie es glauben. Und es verspricht nicht zu viel.',
            isHelpful: true,
          ),
          ThoughtReframe(
            text: '„Alles wird perfekt laufen, ich muss mir keine Gedanken machen.“',
            explanation:
                'Das klingt beruhigend, aber nachts glaubt Mara sich das kaum. Dann fängt das Grübeln gleich wieder an.',
            isHelpful: false,
          ),
          ThoughtReframe(
            text:
                '„Ich muss jetzt nicht schlafen. Liege ich noch länger wach, setze ich mich in den Sessel.“',
            explanation:
                'Damit hat Mara einen Plan und muss nichts erzwingen. Der Satz passt auch zu den Regeln aus Modul 6.',
            isHelpful: true,
          ),
        ],
      ),
    ),
    KnowledgeSlide(
      title: 'Wie ging es dir wirklich?',
      paragraphs: [
        'Viele befürchten nachts, dass der nächste Tag nach einer kurzen Nacht verloren ist. Ob das bei dir so war, kannst du in deinem Tagebuch nachschauen.',
        'SleepAI vergleicht dafür, wie erholt du dich nach deinen kürzeren und nach deinen längeren Nächten gefühlt hast.',
        'Vielleicht ist der Unterschied kleiner, als du denkst. Vielleicht merkst du auch, dass dich kurze Nächte wirklich viel Kraft kosten. Beides ist gut zu wissen.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Ist der Tag nach einer kurzen Nacht wirklich verloren?',
            OwlLine(
              'Nachts denken viele: Wenn ich jetzt nicht schlafe, ist der ganze Tag verloren. Bei dir müssen wir da nicht raten. Du hast ja schon eine Weile aufgeschrieben, wie erholt du dich morgens gefühlt hast.',
              mood: OwlMood.curious,
            ),
          ),
          TalkSection(
            'Kürzere und längere Nächte im Vergleich.',
            OwlLine(
              'Unten siehst du deine kürzeren und deine längeren Nächte nebeneinander. Schau dir an, wie groß der Unterschied bei der Erholung ist. Überleg vorher kurz, was du erwartest.',
              mood: OwlMood.thinking,
            ),
          ),
          TalkSection(
            'Beides ist gut zu wissen.',
            OwlLine(
              'Vielleicht ist der Unterschied kleiner, als du gedacht hast. Daran kannst du dich nachts erinnern. Vielleicht kosten dich kurze Nächte aber wirklich viel Kraft. Dann weißt du, dass du dir an solchen Tagen weniger vornehmen solltest.',
              mood: OwlMood.comforting,
            ),
          ),
        ],
        simpler: OwlLine(
          'Wir schauen in dein Tagebuch: Wie ging es dir nach kurzen Nächten? Und wie nach langen? So siehst du, ob deine Sorge stimmt.',
        ),
      ),
      owl: OwlLine(
        'Überleg kurz, was du erwartest, bevor du nachschaust. Manchmal überrascht einen das eigene Tagebuch.',
        mood: OwlMood.curious,
      ),
      activity: DiaryInsightActivity(
        kind: DiaryInsightKind.restAfterShortNights,
        title: 'Deine Erholung nach kürzeren Nächten',
        instruction:
            'Vergleiche, wie erholt du dich nach kürzeren und nach längeren Nächten gefühlt hast.',
        learningGoal:
            'Du kannst mit eigenen Daten prüfen, wie stark kurze Nächte deinen Tag wirklich beeinflussen.',
        fallback:
            'Dafür braucht es mindestens sechs Nächte mit einer Angabe zur Erholung. Ein Beispiel: Bei Mara lag die Erholung nach kürzeren Nächten bei 2,8 von 5, nach längeren bei 3,3 von 5. Der Unterschied war kleiner, als sie nachts befürchtet hatte. Trag die Erholung weiter ein, dann siehst du hier bald deine eigenen Werte.',
      ),
    ),
    KnowledgeSlide(
      title: 'Grübelzeit und Gedankenparkplatz',
      paragraphs: [
        // Quelle: AWMF 2025, S. 15–16 („Gedankenstuhl“: einige Stunden vor dem
        // Zubettgehen, 15 bis 20 Minuten, lösungsorientiert).
        'Viele Sorgen melden sich nachts, weil am Tag keine Zeit für sie war. Dagegen hilft eine feste Grübelzeit: etwa 15 Minuten, ein paar Stunden vor dem Zubettgehen und nicht im Bett.',
        'Schreib in dieser Zeit auf, was dich beschäftigt, und zu jedem Punkt einen kleinen nächsten Schritt. Gibt es gerade keinen Schritt, schreib genau das dazu: „Daran kann ich im Moment nichts ändern.“ Wenn die Zeit um ist, legst du den Zettel weg.',
        // Quelle: Carney & Waters 2006 (kleine Studie mit Studierenden).
        'In einer kleinen Studie waren Menschen mit Schlafproblemen gedanklich ruhiger vor dem Einschlafen, wenn sie ihre Sorgen am frühen Abend so aufgeschrieben hatten.',
        'Fällt dir nachts noch etwas ein, kommt es auf den Gedankenparkplatz. Das kann ein Zettel neben dem Bett sein. Ein Stichwort genügt, und in der nächsten Grübelzeit schaust du es dir an.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Sorgen brauchen Zeit, nur nicht nachts.',
            OwlLine(
              'Viele Sorgen melden sich nachts, weil am Tag keine Zeit für sie war. Dann wird es ruhig, und sie stehen alle auf einmal da. Deshalb geben wir ihnen einen festen Termin. Ich nenne ihn Grübelzeit.',
              mood: OwlMood.thinking,
            ),
          ),
          TalkSection(
            'Etwa 15 Minuten, ein paar Stunden vor dem Schlafen.',
            OwlLine(
              'Nimm dir dafür ungefähr eine Viertelstunde, ein paar Stunden bevor du ins Bett gehst. Setz dich an den Küchentisch oder wo du sonst gern sitzt. Nur bitte nicht ins Bett.',
            ),
          ),
          TalkSection(
            'Aufschreiben, dazu ein kleiner nächster Schritt.',
            OwlLine(
              'Schreib auf, was dich beschäftigt, und überleg dir zu jedem Punkt einen kleinen nächsten Schritt. Manchmal gibt es keinen. Dann schreib auch das auf: Daran kann ich gerade nichts ändern. Wenn die Zeit um ist, legst du den Zettel weg.',
              mood: OwlMood.encouraging,
            ),
          ),
          TalkSection(
            'Nachts genügt ein Stichwort auf dem Zettel.',
            OwlLine(
              'Und wenn dir nachts noch etwas einfällt? Dann notier ein Stichwort auf einem Zettel neben dem Bett. Das ist dein Gedankenparkplatz. Dort geht nichts verloren, und du musst es jetzt nicht lösen.',
              mood: OwlMood.comforting,
            ),
          ),
          TalkSection(
            'Such dir eine Zeit aus, die zu dir passt.',
            OwlLine(
              'Überleg dir jetzt, wann und wo deine Grübelzeit sein könnte. Und wenn dich gerade schon etwas beschäftigt, darfst du es gleich parken. Was du aufschreibst, bleibt auf deinem Gerät.',
              mood: OwlMood.curious,
            ),
          ),
        ],
        simpler: OwlLine(
          'Nimm dir am frühen Abend eine Viertelstunde für deine Sorgen und schreib sie auf. Kommen sie nachts wieder, sagst du dir: Das steht schon auf dem Zettel.',
        ),
      ),
      owl: OwlLine(
        'Such dir eine Zeit aus, die zu deinem Abend passt. Ein fester Platz hilft, daran zu denken.',
        mood: OwlMood.encouraging,
      ),
      activity: NotesActivity(
        title: 'Deine Grübelzeit',
        instruction: 'Plane deine Grübelzeit und parke, was dich gerade beschäftigt.',
        learningGoal:
            'Du hast eine feste Grübelzeit geplant und einen Ort, an dem Sorgen bis dahin warten können.',
        hint: 'Stichworte reichen. Es muss niemand außer dir verstehen.',
        prompts: worryTimePrompts,
      ),
    ),
    KnowledgeSlide(
      title: 'Wenn nachts die Gedanken kommen',
      paragraphs: [
        'Auch mit einer Grübelzeit tauchen nachts Gedanken auf. Wegdrücken hilft meist wenig, denn dann kommen sie oft gleich wieder. Es hilft eher, den Gedanken zu bemerken, ihn kurz zu benennen und auf den Parkplatz zu stellen.',
        'Liegst du trotzdem länger wach, gilt die Regel aus Modul 6: aufstehen, etwas Ruhiges tun und erst schläfrig zurück ins Bett.',
        // TODO(fachlich): Hinweis auf Hilfe bei anhaltenden Sorgen oder
        // gedrückter Stimmung prüfen.
        'Lassen dich deine Sorgen auch am Tag kaum los, oder fühlst du dich seit zwei Wochen oder länger niedergeschlagen? Dann sprich bitte mit deiner Hausärztin, deinem Hausarzt oder einer Psychotherapeutin. Dafür gibt es gute Hilfe, und das Schlaftraining kannst du meist trotzdem weitermachen.',
        crisisNotice,
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Wegdrücken hilft meist wenig.',
            OwlLine(
              'Auch mit Grübelzeit kommt nachts mal ein Gedanke. Versuch, nicht an einen rosa Elefanten zu denken, und schon ist er da. Mit Sorgen ist es ähnlich. Wenn du sie wegdrückst, kommen sie oft gleich wieder.',
              mood: OwlMood.thinking,
            ),
          ),
          TalkSection(
            'Bemerken, benennen, parken.',
            OwlLine(
              'Mara macht es inzwischen so. Sie merkt: Da ist wieder der Gedanke an das Gespräch. Dann sagt sie sich: Der steht schon auf meinem Zettel, morgen Abend ist Zeit dafür. Und sie atmet ein paar Mal langsam aus.',
            ),
          ),
          TalkSection(
            'Bleibst du wach, steh auf.',
            OwlLine(
              'Manchmal reicht das, und manchmal nicht. Heute ist Mara danach immer noch hellwach. Also setzt sie sich bei wenig Licht in den Sessel und liest. Als ihr die Augen zufallen, geht sie zurück ins Bett.',
              mood: OwlMood.encouraging,
            ),
          ),
          TalkSection(
            'Hol dir Hilfe, wenn es zu viel wird.',
            OwlLine(
              'Vielleicht lassen dich deine Sorgen auch am Tag kaum los, oder du bist seit Wochen niedergeschlagen. Dann sprich bitte mit deiner Hausarztpraxis oder einer Psychotherapeutin. Und wenn du in einer Krise steckst, erreichst du die Telefonseelsorge rund um die Uhr. Die Nummern stehen in der App auf der Startseite.',
              mood: OwlMood.comforting,
            ),
          ),
        ],
        simpler: OwlLine(
          'Kommt nachts eine Sorge, sag dir: Das steht auf dem Zettel, morgen kümmere ich mich darum. Bist du dann noch länger wach, steh auf und mach etwas Ruhiges.',
        ),
      ),
      owl: OwlLine(
        'Du musst den Gedanken nicht loswerden. Es reicht, wenn du ihn auf morgen verschiebst.',
        mood: OwlMood.comforting,
      ),
      example: KnowledgeExample(
        situation:
            'Mara wacht mitten in der Nacht auf, und sofort ist das Gespräch mit der Chefin da.',
        solutionSteps: [
          'Sie bemerkt: „Da ist wieder der Gedanke an das Gespräch.“',
          'Sie sagt sich: „Der steht schon auf meinem Zettel, morgen Abend ist Zeit dafür.“',
          'Sie atmet ein paar Mal langsam aus.',
          'Sie ist immer noch hellwach. Also setzt sie sich bei wenig Licht in den Sessel und liest. Als ihr die Augen zufallen, geht sie zurück ins Bett.',
        ],
      ),
    ),
  ],
  questions: [
    KnowledgeQuestion(
      prompt: 'Du liegst nachts wach und machst dir Sorgen um den nächsten Tag. Welcher Satz hilft am ehesten?',
      options: [
        QuizOption(
          text: '„Ich muss jetzt sofort einschlafen.“',
          feedback: 'Das macht Druck, und Druck hält wach.',
        ),
        QuizOption(
          text: '„Das wird morgen anstrengend, aber ich habe solche Tage schon geschafft.“',
          feedback:
              'Der Satz ist ehrlich, und du hast es selbst erlebt. Deshalb kannst du ihn dir auch nachts glauben.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: '„Morgen wird großartig, ich brauche keinen Schlaf.“',
          feedback:
              'Das glaubt man sich nachts kaum. Besser ist ein Satz, der realistisch bleibt.',
        ),
      ],
    ),
    KnowledgeQuestion(
      prompt: 'Wann ist eine gute Zeit für die Grübelzeit?',
      options: [
        QuizOption(
          text: 'Im Bett, kurz vor dem Einschlafen',
          feedback:
              'Dann lernt dein Kopf, im Bett zu grübeln. Besser ist ein anderer Platz, ein paar Stunden früher.',
        ),
        QuizOption(
          text: 'Am frühen Abend, einige Stunden vor dem Zubettgehen',
          feedback: 'So haben deine Sorgen schon Zeit bekommen, bevor du ins Bett gehst.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'Nachts, wenn die Gedanken ohnehin da sind',
          feedback:
              'Nachts wirken Sorgen oft größer und halten dich wach. Notier ein Stichwort und kümmere dich am nächsten Tag darum.',
        ),
      ],
    ),
    KnowledgeQuestion(
      prompt: 'Nachts taucht eine Sorge auf. Was hilft?',
      options: [
        QuizOption(
          text: 'So lange darüber nachdenken, bis sie gelöst ist',
          feedback: 'Nachts findet man selten eine Lösung. Meist wird man nur wacher.',
        ),
        QuizOption(
          text: 'Sie bemerken, auf den Zettel schreiben und bei längerem Wachliegen aufstehen',
          feedback: 'So geht nichts verloren, und du musst es nicht mitten in der Nacht lösen.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'Sie mit aller Kraft wegdrücken',
          feedback: 'Dann kommt sie oft gleich wieder. Es hilft eher, sie kurz zu notieren.',
        ),
      ],
    ),
  ],
  dailyTask: DailyTask(
    title: 'Erste Grübelzeit',
    instruction:
        'Nimm dir heute am frühen Abend 15 Minuten. Schreib auf, was dich beschäftigt, und zu jedem Punkt einen kleinen nächsten Schritt. Leg danach Zettel und Stift neben dein Bett.',
  ),
  takeaways: [
    'Nicht jeder Gedanke in der Nacht stimmt. Frag dich, was du einer Freundin sagen würdest.',
    'Dein Tagebuch zeigt dir, wie es dir nach kürzeren Nächten wirklich ging.',
    'Eine Grübelzeit am frühen Abend gibt deinen Sorgen einen festen Platz am Tag.',
    'Nachts genügt ein Stichwort auf dem Zettel. Bleibst du länger wach, steh auf.',
  ],
  sources: [harvey2002, awmf2025, carneyWaters2006, riemann2023],
);
