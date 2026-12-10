import '../knowledge_model.dart';
import 'course_sources.dart';

/// M9 Runterkommen: Anspannung und Schlaf, Atemübung, kurze progressive
/// Muskelentspannung und eine Pufferzeit vor dem Schlafen.
// Quellen: AWMF S3 Insomnie 2025, S. 14 (Entspannungsmethoden als Baustein
// der KVT-I, keine Methode eindeutig überlegen); Edinger et al. 2021
// (Entspannungsverfahren: bedingte Empfehlung); Riemann et al. 2023
// (Hyperarousal).
/// Plan für die Pufferzeit; die Ids werden gespeichert.
const bufferTimePrompts = [
  NotePrompt(
    id: 'm9-buffer-start',
    label: 'Ab wann beginnt deine Pufferzeit?',
    example: 'z. B. eine Stunde vor meiner Zubettgehzeit, Laptop zu',
  ),
  NotePrompt(
    id: 'm9-buffer-activities',
    label: 'Was tust du in dieser Zeit?',
    example: 'z. B. Licht dimmen, Tee ohne Koffein, ein paar Seiten lesen, Atemkreis',
  ),
  NotePrompt(
    id: 'm9-buffer-avoid',
    label: 'Was lässt du in dieser Zeit weg?',
    example: 'z. B. E-Mails, Nachrichten, Diskussionen über Geld',
  ),
];

const windDownModule = KnowledgeModule(
  id: 'm9-wind-down',
  title: 'Runterkommen',
  subtitle: 'Entspannung, Atmung und eine Pufferzeit vor dem Schlafen',
  estimatedMinutes: 16,
  slides: [
    KnowledgeSlide(
      title: 'Wenn der Körper nicht abschaltet',
      paragraphs: [
        // Quelle: Riemann et al. 2023 (Hyperarousal).
        'Viele Menschen mit Schlafproblemen sind abends auch körperlich angespannt. Die Schultern sind hochgezogen, der Kiefer ist fest, das Herz schlägt schneller. Fachleute nennen das Übererregung.',
        // Quelle: AWMF 2025, S. 14 und 16; Edinger et al. 2021.
        'Entspannungsübungen gehören deshalb zur KVT-I. Sie helfen vielen, aber nicht allen gleich gut. Dass eine Methode klar besser wäre als die anderen, ist nicht belegt. Du darfst also nehmen, was dir angenehm ist.',
        'Am besten übst du regelmäßig, auch an guten Tagen. Dann kennst du die Übung schon, wenn ein schwieriger Abend kommt.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Auch der Körper kann abends noch wach sein.',
            OwlLine(
              'Achte mal kurz auf deine Schultern. Sind sie locker oder ein bisschen hochgezogen? Und dein Kiefer? Viele Menschen mit Schlafproblemen sind abends auch im Körper angespannt, oft ohne es zu merken.',
              mood: OwlMood.curious,
            ),
          ),
          TalkSection(
            'Entspannung hilft vielen, aber nicht allen gleich gut.',
            OwlLine(
              'Deshalb gehören Entspannungsübungen zu deinem Training. Sie helfen vielen Menschen, aber nicht allen gleich gut. Und keine Methode ist nachweislich besser als die anderen. Du darfst also nehmen, was sich für dich gut anfühlt.',
            ),
          ),
          TalkSection(
            'Üben hilft, auch an guten Tagen.',
            OwlLine(
              'Entspannen kann man üben, so wie Radfahren oder Klavierspielen. Am besten übst du auch an Tagen, an denen es dir gut geht. Dann kennst du die Übung schon, wenn du sie an einem schwierigen Abend brauchst.',
              mood: OwlMood.encouraging,
            ),
          ),
          TalkSection(
            'Heute probierst du zwei Übungen aus.',
            OwlLine(
              'Wir probieren gleich zwei kurze Übungen aus, eine mit dem Atem und eine mit den Muskeln. Danach planst du, wie deine letzte Stunde vor dem Schlafen aussehen könnte. Setz dich ruhig schon mal bequem hin.',
              mood: OwlMood.calm,
            ),
          ),
        ],
        simpler: OwlLine(
          'Manchmal ist der Körper abends noch angespannt. Mit kurzen Übungen kannst du ihm helfen, ruhiger zu werden. Das klappt besser, wenn du öfter übst.',
        ),
      ),
      owl: OwlLine(
        'Achte mal kurz auf deine Schultern und deinen Kiefer. Darf da etwas lockerer werden?',
        mood: OwlMood.curious,
      ),
    ),
    KnowledgeSlide(
      title: 'Ruhig atmen',
      paragraphs: [
        'Langsam zu atmen und etwas länger auszuatmen, empfinden viele als beruhigend. Du brauchst nichts dafür und kannst es überall machen.',
        'Atme ohne Anstrengung. Ist dir der Takt zu langsam, atme in deinem eigenen. Wird dir schwindelig, atme normal weiter.',
        // TODO(fachlich): Hinweis für Menschen, denen Atemübungen unangenehm
        // sind, prüfen.
        'Manche Menschen werden unruhig, wenn sie auf ihren Atem achten. Geht es dir so, lass die Übung weg. Auf der nächsten Seite kommt eine andere.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Langsam atmen, etwas länger ausatmen.',
            OwlLine(
              'Die erste Übung ist ganz einfach. Du atmest langsam ein und noch etwas langsamer wieder aus. Viele Menschen empfinden das als beruhigend. Und du kannst es überall machen, auch im Bus oder im Wartezimmer.',
              mood: OwlMood.calm,
            ),
          ),
          TalkSection(
            'Atme so, wie es dir angenehm ist.',
            OwlLine(
              'Du musst dich dabei nicht anstrengen. Ist dir der Takt zu langsam, atme einfach in deinem eigenen. Und falls dir schwindelig wird, hör auf und atme ganz normal weiter.',
              mood: OwlMood.comforting,
            ),
          ),
          TalkSection(
            'Unangenehm? Dann lass die Übung weg.',
            OwlLine(
              'Manche Menschen werden eher unruhig, wenn sie auf ihren Atem achten. Wenn das bei dir so ist, lass diese Übung einfach weg. Auf der nächsten Seite habe ich noch eine andere für dich.',
            ),
          ),
          TalkSection(
            'Folge dem Kreis.',
            OwlLine(
              'Wenn du magst, starte jetzt den Atemkreis. Wird der Kreis größer, atmest du ein. Wird er kleiner, atmest du aus. Fünf Atemzüge, mehr nicht.',
              mood: OwlMood.encouraging,
            ),
          ),
        ],
        simpler: OwlLine(
          'Atme langsam ein und noch langsamer aus. Der Kreis zeigt dir, wann. Wenn es sich nicht gut anfühlt, hör einfach auf.',
        ),
      ),
      owl: OwlLine(
        'Wird der Kreis größer, atmest du ein. Wird er kleiner, atmest du aus.',
        mood: OwlMood.calm,
      ),
      // TODO(fachlich): Atemtakt (4 Sekunden ein, 6 Sekunden aus) und
      // Rundenzahl prüfen.
      activity: GuidedExerciseActivity(
        title: 'Atemkreis',
        instruction: 'Starte die Übung und atme im Takt des Kreises.',
        learningGoal:
            'Du kannst eine kurze Atemübung anwenden, um abends körperlich ruhiger zu werden.',
        hint: 'Du kannst nichts falsch machen. Atme so, dass es sich angenehm anfühlt.',
        rounds: 5,
        steps: [
          GuidedStep(
            label: 'Einatmen',
            instruction: 'Atme langsam durch die Nase ein.',
            seconds: 4,
            motion: BreathMotion.expand,
          ),
          GuidedStep(
            label: 'Ausatmen',
            instruction: 'Atme langsam und etwas länger aus.',
            seconds: 6,
            motion: BreathMotion.contract,
          ),
        ],
      ),
    ),
    KnowledgeSlide(
      title: 'Anspannen und loslassen',
      paragraphs: [
        // Quelle: AWMF 2025, S. 14 (progressive Muskelrelaxation gehört zu den
        // am häufigsten eingesetzten Verfahren).
        'Bei der progressiven Muskelentspannung spannst du nacheinander einzelne Muskeln kurz an und lässt sie dann wieder los. So spürst du den Unterschied deutlicher, und das Loslassen fällt leichter. Sie gehört zu den Verfahren, die bei Schlafproblemen am häufigsten eingesetzt werden.',
        'Hier ist eine kurze Fassung für Hände, Schultern und Gesicht. Spanne nur so fest an, dass es nicht wehtut. Hast du irgendwo Schmerzen oder eine Verletzung, lass diese Stelle aus.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Erst anspannen, dann loslassen.',
            OwlLine(
              'Entspann dich mal, das sagt sich so leicht. Oft geht es einfacher, wenn du einen Muskel erst kurz anspannst und dann loslässt. Dann spürst du den Unterschied. Das nennt sich progressive Muskelentspannung.',
              mood: OwlMood.thinking,
            ),
          ),
          TalkSection(
            'Nur so fest, dass es nicht wehtut.',
            OwlLine(
              'Wir machen eine kurze Fassung mit Händen, Schultern und Gesicht. Spann nur so fest an, dass es nicht wehtut. Und wenn du irgendwo Schmerzen hast oder verletzt bist, lass diese Stelle aus.',
              mood: OwlMood.comforting,
            ),
          ),
          TalkSection(
            'Achte vor allem auf das Loslassen.',
            OwlLine(
              'Achte vor allem auf den Moment, in dem du loslässt. Vielleicht wird die Stelle warm oder schwer, vielleicht merkst du auch erst mal nichts. Beides ist in Ordnung. Wenn du so weit bist, starte die Übung.',
              mood: OwlMood.calm,
            ),
          ),
        ],
        simpler: OwlLine(
          'Du machst zum Beispiel eine feste Faust und öffnest dann die Hand. Danach fühlt sie sich lockerer an. Das machen wir mit Händen, Schultern und Gesicht.',
        ),
      ),
      owl: OwlLine(
        'Achte vor allem auf den Moment, in dem du loslässt.',
        mood: OwlMood.calm,
      ),
      activity: GuidedExerciseActivity(
        title: 'Kurze Muskelentspannung',
        instruction: 'Starte die Übung und folge den Anweisungen.',
        learningGoal:
            'Du kannst Anspannung im Körper bemerken und gezielt loslassen.',
        hint: 'Das Anspannen ist kurz, das Loslassen dauert länger. Lass dir dafür Zeit.',
        rounds: 1,
        steps: [
          GuidedStep(
            label: 'Hände',
            instruction: 'Balle beide Hände zu Fäusten und halte die Spannung.',
            seconds: 5,
            motion: BreathMotion.none,
          ),
          GuidedStep(
            label: 'Loslassen',
            instruction: 'Öffne die Hände und spür, wie die Spannung nachlässt.',
            seconds: 10,
            motion: BreathMotion.none,
          ),
          GuidedStep(
            label: 'Schultern',
            instruction: 'Zieh die Schultern Richtung Ohren und halte sie dort.',
            seconds: 5,
            motion: BreathMotion.none,
          ),
          GuidedStep(
            label: 'Loslassen',
            instruction: 'Lass die Schultern sinken. Spür die Schwere.',
            seconds: 10,
            motion: BreathMotion.none,
          ),
          GuidedStep(
            label: 'Gesicht',
            instruction: 'Kneif die Augen zusammen und spanne die Stirn an.',
            seconds: 5,
            motion: BreathMotion.none,
          ),
          GuidedStep(
            label: 'Loslassen',
            instruction: 'Lass das Gesicht weich werden. Atme ruhig weiter.',
            seconds: 10,
            motion: BreathMotion.none,
          ),
        ],
      ),
    ),
    KnowledgeSlide(
      title: 'Deine Pufferzeit',
      paragraphs: [
        'Jonas arbeitet abends oft bis kurz vor dem Zubettgehen am Laptop. Dann liegt er im Bett und beantwortet in Gedanken weiter E-Mails.',
        // TODO(fachlich): Dauer der Pufferzeit (etwa eine Stunde) prüfen.
        'Ihm hilft eine Pufferzeit, also etwa die letzte Stunde vor dem Zubettgehen, in der nichts mehr erledigt werden muss. Was du in dieser Zeit machst, entscheidest du: Musik hören, lesen, die Sachen für morgen bereitlegen oder eine der Übungen von eben.',
        'Verbring diese Zeit nicht im Bett. Am besten sitzt du dabei, damit du nicht schon vorher einschläfst. Ins Bett gehst du, wenn du schläfrig bist, und mit einem Schlaffenster frühestens zu deiner Zubettgehzeit.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Jonas klappt den Laptop zu und soll schlafen.',
            OwlLine(
              'Jonas arbeitet abends oft bis kurz vor dem Zubettgehen. Laptop zu, Zähne putzen, Licht aus. Und dann liegt er da und beantwortet in Gedanken weiter E-Mails. So schnell kommt der Kopf nicht hinterher.',
              mood: OwlMood.thinking,
            ),
          ),
          TalkSection(
            'Die letzte Stunde gehört dir.',
            OwlLine(
              'Ihm hilft eine Pufferzeit. Das ist ungefähr die letzte Stunde vor dem Zubettgehen. In dieser Stunde muss nichts mehr erledigt werden. Keine Arbeit, keine Überweisungen, keine schwierigen Gespräche.',
              mood: OwlMood.comforting,
            ),
          ),
          TalkSection(
            'Was du machst, entscheidest du.',
            OwlLine(
              'Was du stattdessen machst, liegt ganz bei dir. Musik hören, ein paar Seiten lesen, ein warmes Getränk ohne Koffein oder eine Übung von eben. Es muss auch nicht jeden Abend das Gleiche sein.',
            ),
          ),
          TalkSection(
            'Nicht im Bett und am besten im Sitzen.',
            OwlLine(
              'Verbring die Pufferzeit nicht im Bett. Am besten sitzt du dabei, sonst schläfst du vielleicht schon vorher ein. Ins Bett gehst du erst, wenn du schläfrig bist. Und wenn du ein Schlaffenster hast, nicht vor deiner Zubettgehzeit.',
            ),
          ),
          TalkSection(
            'Plane deinen Abend.',
            OwlLine(
              'Jetzt bist du dran. Wann könnte deine Pufferzeit anfangen, und was würde dir guttun? Zwei oder drei Dinge reichen. Du kannst deinen Plan später jederzeit ändern.',
              mood: OwlMood.encouraging,
            ),
          ),
        ],
        simpler: OwlLine(
          'In der letzten Stunde vor dem Schlafen musst du nichts mehr erledigen. Mach etwas Ruhiges, das dir guttut, aber nicht im Bett.',
        ),
      ),
      owl: OwlLine(
        'Was würde dir am Abend guttun? Schreib es auf, auch wenn es nur eine Kleinigkeit ist.',
        mood: OwlMood.curious,
      ),
      activity: NotesActivity(
        title: 'Plan für deine Pufferzeit',
        instruction: 'Plane, wann deine Pufferzeit beginnt und was du darin machst.',
        learningGoal:
            'Du hast eine Pufferzeit geplant, die den Tag vom Schlafen trennt.',
        hint: 'Zwei oder drei ruhige Dinge reichen. Es muss nicht jeden Abend gleich sein.',
        summaryTitle: 'Deine Pufferzeit',
        prompts: bufferTimePrompts,
      ),
    ),
    KnowledgeSlide(
      title: 'Entspannung ohne Leistungsdruck',
      paragraphs: [
        'Manchmal wird Entspannung selbst zur Aufgabe: „Jetzt muss ich mich aber entspannen, damit ich schlafe.“ Und schon ist der Druck wieder da.',
        'Die Übungen sollen dir helfen, ruhiger zu werden. Ob du danach gleich einschläfst, kannst du nicht bestimmen, und das musst du auch nicht. Schau lieber, ob sich etwas in deinem Körper gelöst hat, und sei es nur ein wenig.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Auch Entspannung kann Druck machen.',
            OwlLine(
              'Eine Falle gibt es noch. Man macht die Übung und denkt dabei: So, jetzt muss ich mich aber entspannen, sonst schlafe ich wieder nicht. Und schon ist der Druck zurück.',
              mood: OwlMood.thinking,
            ),
          ),
          TalkSection(
            'Helga ist enttäuscht.',
            OwlLine(
              'Helga ist es so gegangen. Sie hat die Atemübung im Bett gemacht und lag danach trotzdem wach. Da dachte sie: Entspannung ist wohl nichts für mich.',
              mood: OwlMood.comforting,
            ),
          ),
          TalkSection(
            'Sie übt jetzt am Tag und ohne Ziel.',
            OwlLine(
              'Dann hat sie etwas geändert. Sie übt jetzt nachmittags, wenn nichts davon abhängt. Abends macht sie die Übung in ihrer Pufferzeit im Sessel. Und sie achtet darauf, ob ihre Schultern lockerer werden, statt darauf, ob sie einschläft.',
            ),
          ),
          TalkSection(
            'Nicht jeder Abend ist gleich.',
            OwlLine(
              'Nach zwei Wochen fällt ihr das Runterkommen leichter. Nicht jeden Abend, aber immer öfter. Vielleicht dauert es bei dir länger, oder eine andere Übung passt besser zu dir. Probier es in Ruhe aus.',
              mood: OwlMood.encouraging,
            ),
          ),
        ],
        simpler: OwlLine(
          'Die Übung soll dich nur ruhiger machen. Du musst davon nicht einschlafen. Übe am besten dann, wenn es um nichts geht.',
        ),
      ),
      owl: OwlLine(
        'Wenn eine Übung heute nichts bringt, ist das nicht schlimm. Versuch es an einem anderen Tag noch einmal.',
        mood: OwlMood.comforting,
      ),
      example: KnowledgeExample(
        situation:
            'Helga hat die Atemübung im Bett ausprobiert und lag danach trotzdem wach. Sie denkt: „Entspannung ist wohl nichts für mich.“',
        solutionSteps: [
          'Sie übt den Atemkreis nachmittags, wenn nichts davon abhängt.',
          'Abends macht sie ihn in der Pufferzeit im Sessel.',
          'Sie achtet darauf, ob ihre Schultern lockerer werden, statt darauf, ob sie einschläft.',
          'Nach zwei Wochen fällt ihr das Runterkommen an vielen Abenden leichter.',
        ],
      ),
    ),
  ],
  questions: [
    KnowledgeQuestion(
      prompt: 'Wie übst du Entspannung am besten?',
      options: [
        QuizOption(
          text: 'Nur in schlechten Nächten, wenn es nötig ist',
          feedback:
              'Dann ist die Übung noch ungewohnt, wenn du sie am dringendsten brauchst. Regelmäßig zu üben macht es leichter.',
        ),
        QuizOption(
          text: 'Regelmäßig, auch an guten Tagen',
          feedback: 'So kennst du die Übung schon, wenn ein schwieriger Abend kommt.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'So lange, bis du sicher einschläfst',
          feedback:
              'Damit setzt du dich unter Druck, und Druck hält wach. Die Übung soll dich nur ruhiger machen.',
        ),
      ],
    ),
    KnowledgeQuestion(
      prompt: 'Was gehört in die Pufferzeit vor dem Schlafen?',
      options: [
        QuizOption(
          text: 'Die letzten E-Mails des Tages beantworten',
          feedback:
              'Dann ist dein Kopf beim Zubettgehen noch bei der Arbeit. Die E-Mails haben bis morgen Zeit.',
        ),
        QuizOption(
          text: 'Etwas Ruhiges außerhalb des Betts, zum Beispiel Lesen im Sessel',
          feedback: 'So wird es vor dem Schlafen ruhiger, und das Bett bleibt für den Schlaf.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'Schon im Bett liegen und warten, bis du schläfrig wirst',
          feedback:
              'Dann liegst du wieder wach im Bett. Geh erst hinein, wenn du schläfrig bist.',
        ),
      ],
    ),
    KnowledgeQuestion(
      prompt: 'Du hast eine Atemübung gemacht und bist danach nicht eingeschlafen. Was heißt das?',
      options: [
        QuizOption(
          text: 'Entspannung funktioniert bei mir nicht',
          feedback:
              'Nach einem Versuch lässt sich das noch nicht sagen. Üb ein paar Tage weiter oder probier die andere Übung.',
        ),
        QuizOption(
          text: 'Das ist in Ordnung, die Übung soll mich nur ruhiger machen',
          feedback: 'Du musst davon nicht einschlafen. Schau lieber, ob sich etwas gelöst hat.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'Ich muss mich beim Üben mehr anstrengen',
          feedback: 'Mit Anstrengung wirst du eher angespannter. Mach es dir so leicht wie möglich.',
        ),
      ],
    ),
  ],
  dailyTask: DailyTask(
    title: 'Pufferzeit ausprobieren',
    instruction:
        'Fang heute Abend deine Pufferzeit so an, wie du sie geplant hast. Mach darin einmal den Atemkreis oder die Muskelentspannung, am besten im Sessel.',
  ),
  takeaways: [
    'Entspannung lässt sich üben, am besten auch an guten Tagen.',
    'Nimm die Übung, die dir angenehm ist. Keine ist klar besser als die anderen.',
    'In der letzten Stunde vor dem Zubettgehen musst du nichts mehr erledigen.',
    'Die Übungen sollen dich ruhiger machen. Einschlafen musst du davon nicht.',
  ],
  sources: [awmf2025, edinger2021, riemann2023],
);
