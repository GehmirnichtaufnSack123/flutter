import '../knowledge_model.dart';
import 'course_sources.dart';

/// M1 Willkommen: warum man müde ist und trotzdem wach liegt, was das
/// Training dagegen tut und wie es abläuft. Danach Anamnese, Warnzeichen,
/// Schwerpunkt und Ziele.
///
/// Die Anamnese besteht aus eigenen, einfachen Fragen und ist kein
/// Fragebogen im Sinne der Diagnostik. Die Antworten bleiben auf dem Gerät.
// Quellen: AWMF S3 Insomnie 2025, S. 9–16 und 21; Spielman et al. 1987;
// Maurer et al. 2018 (Wirkweise) und 2021 (Wirksamkeit); Kyle et al. 2014
// (Nebenwirkungen); Edinger et al. 2021.
const welcomeModule = KnowledgeModule(
  id: 'm1-welcome',
  title: 'Willkommen',
  subtitle: 'Warum du wach liegst und wie dein Schlaftraining abläuft',
  estimatedMinutes: 15,
  slides: [
    KnowledgeSlide(
      title: 'Schön, dass du da bist',
      paragraphs: [
        // Quelle: AWMF 2025 (Empfehlung T1) und Riemann et al. 2023: KVT-I
        // ist die Behandlung der ersten Wahl.
        'Dieser Kurs ist ein Schlaftraining. Er folgt der kognitiven Verhaltenstherapie für Insomnie, kurz KVT-I. Die deutsche und die europäische Leitlinie empfehlen sie bei anhaltenden Schlafproblemen als erste Behandlung, noch vor Schlafmitteln.',
        'Ich bin Elli und begleite dich dabei. Ich erkläre dir, was hinter den einzelnen Schritten steckt, und schaue mit dir auf deine Nächte. Eine ärztliche Behandlung ersetze ich nicht.',
        'In diesem ersten Modul geht es darum, warum du müde sein und trotzdem wach liegen kannst, und was wir dagegen tun. Danach erzählst du mir von deinem Schlaf.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Ich bin Elli und begleite dich.',
            OwlLine(
              'Hallo, ich bin Elli. Schön, dass du da bist. Vielleicht hast du schon einiges versucht, um wieder besser zu schlafen. Hier gehen wir es Schritt für Schritt an, und ich begleite dich dabei.',
              mood: OwlMood.pleased,
            ),
          ),
          TalkSection(
            'Ein Schlaftraining, das Leitlinien empfehlen.',
            OwlLine(
              'Dieser Kurs ist ein Schlaftraining. Er folgt der kognitiven Verhaltenstherapie für Insomnie, kurz KVT-I. Die Leitlinien empfehlen sie bei anhaltenden Schlafproblemen als erste Behandlung, noch vor Schlafmitteln. Eine ärztliche Behandlung ersetze ich aber nicht.',
            ),
          ),
          TalkSection(
            'Erst verstehen, dann erzählst du.',
            OwlLine(
              'Heute zeige ich dir, warum du müde sein und trotzdem wach liegen kannst, und was wir dagegen tun. Danach erzählst du mir von deinem Schlaf. Nimm dir dafür so viel Zeit, wie du brauchst.',
              mood: OwlMood.encouraging,
            ),
          ),
        ],
        simpler: OwlLine(
          'Du lernst hier Schritt für Schritt, wie dein Schlaf wieder fester wird. Ich erkläre dir alles und bin die ganze Zeit dabei.',
          mood: OwlMood.pleased,
        ),
      ),
      owl: OwlLine(
        'Hallo, ich bin Elli. Ich begleite dich durch dein Schlaftraining, Schritt für Schritt.',
        mood: OwlMood.pleased,
      ),
      ask: OwlAsk(
        prompt: OwlLine(
          'Soll ich dir den Kurs vorlesen? Du kannst jederzeit zwischen Anhören und Lesen wechseln.',
          mood: OwlMood.curious,
        ),
        choices: [
          OwlChoice(
            label: 'Ja, bitte vorlesen (empfohlen)',
            reply: OwlLine(
              'Gern. Ich lese ab jetzt vor.',
              mood: OwlMood.pleased,
            ),
            effect: OwlEffect.readAloudOn,
          ),
          OwlChoice(
            label: 'Nein, ich lese selbst',
            reply: OwlLine(
              'In Ordnung. Du findest alles zum Lesen auf jeder Seite.',
            ),
            effect: OwlEffect.readAloudOff,
          ),
        ],
      ),
    ),
    KnowledgeSlide(
      title: 'Warum du müde bist und trotzdem wach liegst',
      paragraphs: [
        'Wer schlecht schläft, will Schlaf nachholen. Man geht früher ins Bett, bleibt morgens länger liegen oder legt sich am Nachmittag hin. Das ist verständlich. Nur wird der Schlaf davon kaum länger. Länger wird vor allem die Zeit, in der man wach liegt.',
        // Quelle: Zwei-Prozess-Modell (Borbély et al. 2016); AWMF 2025, S. 15.
        'Ein Grund ist der Schlafdruck. Er wächst, solange du wach bist, und macht dich abends schläfrig. Gehst du sehr früh ins Bett, ist oft noch nicht genug davon da. Dann dauert das Einschlafen länger, und der Schlaf zerfällt leichter in Stücke.',
        // Quelle: AWMF 2025, S. 15 (Stimuluskontrolle, Konditionierung).
        'Der andere Grund ist Gewöhnung. Wer viele Stunden wach im Bett liegt, sich ärgert oder grübelt, verbindet das Bett irgendwann mit Wachsein. Manche sind auf dem Sofa todmüde und im Bett auf einmal hellwach.',
        'So entsteht ein Kreislauf: schlecht geschlafen, länger im Bett, mehr Wachliegen, wieder schlecht geschlafen. Niemand macht das mit Absicht. Und was sich eingespielt hat, lässt sich auch wieder ändern.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Früher ins Bett bringt kaum mehr Schlaf.',
            OwlLine(
              'Kennst du das? Du bist müde, also gehst du früh ins Bett. Vielleicht bleibst du morgens auch länger liegen. Das ist sehr verständlich. Nur wird der Schlaf davon kaum länger. Länger wird vor allem die Zeit, in der du wach liegst.',
              mood: OwlMood.comforting,
            ),
          ),
          TalkSection(
            'Schlafdruck braucht Zeit, um zu wachsen.',
            OwlLine(
              'Ein Grund dafür ist der Schlafdruck. Er wächst, solange du wach bist, und macht dich abends schläfrig. Gehst du sehr früh ins Bett, ist oft noch nicht genug davon da. Dann liegst du lange wach, und dein Schlaf zerfällt leichter in Stücke.',
              mood: OwlMood.thinking,
            ),
          ),
          TalkSection(
            'Der Kopf lernt: Im Bett bin ich wach.',
            OwlLine(
              'Dazu kommt die Gewöhnung. Wer viele Stunden wach im Bett liegt, sich ärgert oder grübelt, verbindet das Bett irgendwann mit Wachsein. Vielleicht bist du auf dem Sofa todmüde, und kaum liegst du im Bett, bist du hellwach. Dann hat dein Kopf genau das gelernt.',
            ),
          ),
          TalkSection(
            'Was sich eingespielt hat, lässt sich ändern.',
            OwlLine(
              'So entsteht ein Kreislauf: schlecht geschlafen, länger im Bett, mehr Wachliegen, und wieder schlecht geschlafen. Das macht niemand mit Absicht. Und die gute Nachricht ist: Was sich eingespielt hat, lässt sich auch wieder ändern.',
              mood: OwlMood.encouraging,
            ),
          ),
        ],
        simpler: OwlLine(
          'Stell dir vor, du hast Schlaf für sechs Stunden und verteilst ihn auf neun Stunden im Bett. Dann entstehen Lücken. In den Lücken liegst du wach. Und je öfter das passiert, desto mehr gewöhnt sich dein Kopf daran, im Bett wach zu sein.',
        ),
      ),
      owl: OwlLine(
        'Müde sein und trotzdem wach liegen: Das passt besser zusammen, als man denkt.',
        mood: OwlMood.thinking,
      ),
    ),
    KnowledgeSlide(
      title: 'Was wir dagegen tun',
      paragraphs: [
        // Quelle: AWMF 2025, S. 14–15 (Bettzeitrestriktion). Verbreitet ist
        // auch der Begriff Schlafrestriktion.
        'Wir drehen den Kreislauf um. Für einige Wochen verbringst du weniger Zeit im Bett, ungefähr so viel, wie du im Moment tatsächlich schläfst. Diese Zeit nennen wir dein Schlaffenster. Fachlich heißt die Methode Bettzeitrestriktion.',
        // TODO(fachlich): Wirkweise ist ein gängiges Modell, im Einzelnen
        // noch nicht nachgewiesen (Maurer et al. 2018). Formulierung prüfen.
        'Du bist dann abends schläfriger und schläfst leichter ein. Dein Schlaf rückt zusammen und wird fester. Und dein Kopf erlebt wieder: Im Bett schlafe ich. Fachleute sagen dazu, die Schlafeffizienz steigt. Das ist der Anteil der Zeit im Bett, in dem du schläfst.',
        'Das Ziel ist fester Schlaf, nicht möglichst wenig Schlaf. Sobald dein Schlaf fester ist, wird dein Schlaffenster Schritt für Schritt wieder länger.',
        // Quelle: AWMF 2025, S. 21 (vorübergehend mehr Müdigkeit, eingeschränkte
        // Aufmerksamkeit); Kyle et al. 2014 (anfangs kürzerer Schlaf).
        'Der Anfang ist anstrengend. In den ersten Wochen bist du tagsüber oft müder und schläfst vielleicht erst einmal etwas weniger. Deshalb ist dein Schlaffenster nie kürzer als fünf Stunden. Vorher prüfen wir, ob die Methode für dich sicher ist, und du entscheidest selbst. Wenn du sehr müde bist, fahr nicht Auto.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Für einige Wochen weniger Zeit im Bett.',
            OwlLine(
              'Deshalb drehen wir den Kreislauf um. Für einige Wochen verbringst du weniger Zeit im Bett, ungefähr so viel, wie du im Moment tatsächlich schläfst. Das klingt erst einmal verkehrt, ich weiß. Aber es hat einen guten Grund.',
              mood: OwlMood.curious,
            ),
          ),
          TalkSection(
            'Dein Schlaf rückt zusammen und wird fester.',
            OwlLine(
              'Du bist abends schläfriger und schläfst leichter ein. Die Lücken werden kleiner, und dein Schlaf rückt zusammen. Und dein Kopf erlebt wieder: Im Bett schlafe ich. Darum geht es, um festen Schlaf und nicht um möglichst wenig Schlaf.',
              mood: OwlMood.encouraging,
            ),
          ),
          TalkSection(
            'Danach wird die Zeit wieder länger.',
            OwlLine(
              'So kurz bleibt es nicht. Sobald dein Schlaf fester ist, verlängern wir deine Zeit im Bett wieder, Schritt für Schritt, bis sie zu dir passt.',
            ),
          ),
          TalkSection(
            'Der Anfang ist anstrengend.',
            OwlLine(
              'Ich will dir nichts vormachen: Der Anfang ist anstrengend. In den ersten Wochen bist du tagsüber oft müder, und vielleicht schläfst du erst einmal etwas weniger. Darauf bereiten wir dich vor. Wenn du sehr müde bist, fahr bitte nicht Auto.',
              mood: OwlMood.comforting,
            ),
          ),
          TalkSection(
            'Du entscheidest, ob du es machst.',
            OwlLine(
              'Bevor es losgeht, prüfen wir gemeinsam, ob die Methode für dich sicher ist. Und du entscheidest selbst, ob du mitmachst. Schau dir jetzt an, wie das bei Mara aussieht. Tipp dich dafür durch ihre Wochen.',
              mood: OwlMood.curious,
            ),
          ),
        ],
        simpler: OwlLine(
          'Du gehst eine Weile später ins Bett. Dann bist du richtig schläfrig, schläfst schneller ein und wachst seltener auf. Wenn das gut klappt, bleibst du nach und nach wieder länger im Bett.',
        ),
      ),
      owl: OwlLine(
        'Weniger Zeit im Bett, damit dein Schlaf fester wird. Bei Mara kannst du sehen, wie das geht.',
        mood: OwlMood.curious,
      ),
      // TODO(fachlich): Beispielwerte prüfen. Sie folgen den Regeln der App
      // (Ziel = Schlafdauer, ab 90 % Schlafeffizienz 15 Minuten mehr) und
      // zeigen in Woche 1 bewusst weniger Schlaf (Kyle et al. 2014).
      activity: NightStagesActivity(
        title: 'Maras Wochen',
        instruction:
            'Mara, 41, liegt neun Stunden im Bett und schläft davon sechs. Tipp dich durch ihre Wochen und schau, was mit den Lücken passiert.',
        learningGoal:
            'Du siehst, warum weniger Zeit im Bett den Schlaf fester machen kann und dass die Zeit danach wieder länger wird.',
        hint:
            'Achte auf die flachen Stücke im Balken. Dort liegt Mara wach im Bett.',
        stages: [
          NightStage(
            label: 'Vorher',
            bedTime: '21:30',
            segments: [60, 90, 30, 120, 45, 75, 15, 75, 30],
            explanation:
                'Mara geht früh ins Bett, weil sie müde ist. Ihre sechs Stunden Schlaf verteilen sich auf neun Stunden. Dazwischen liegt sie immer wieder wach.',
          ),
          NightStage(
            label: 'Woche 1',
            bedTime: '00:30',
            segments: [10, 170, 25, 135, 20],
            explanation:
                'Mara geht jetzt erst um halb eins ins Bett. Sie schläft schneller ein, insgesamt aber etwas weniger. Tagsüber ist sie müder als vorher. Das ist die anstrengendste Zeit.',
          ),
          NightStage(
            label: 'Woche 3',
            bedTime: '00:15',
            segments: [10, 230, 15, 110, 10],
            explanation:
                'Ihr Schlaf ist fester geworden, und sie liegt kaum noch wach. Deshalb kann sie schon eine Viertelstunde früher ins Bett gehen.',
          ),
          NightStage(
            label: 'Später',
            bedTime: '23:30',
            segments: [15, 240, 15, 140, 10],
            explanation:
                'Nach und nach wird das Schlaffenster länger. Mara liegt jetzt zwei Stunden kürzer im Bett als am Anfang. Sie schläft ungefähr so lange wie vorher, aber fast am Stück. Wie schnell das geht, ist bei jedem anders.',
          ),
        ],
      ),
    ),
    KnowledgeSlide(
      title: 'Dein Weg durch das Training',
      paragraphs: [
        'Das Training beginnt mit Beobachten. Etwa eine Woche lang trägst du jeden Morgen kurz deine Nacht ins Schlaftagebuch ein. In dieser Zeit öffnen sich schon zwei Module, in denen du deinen Schlaf besser verstehst.',
        'Nach frühestens sieben Nächten planen wir dein Schlaffenster. Dann beginnt der Teil, auf den es am meisten ankommt: Du hältst deine neuen Zeiten ein, und einmal pro Woche schauen wir im Check-in, wie es läuft. Nebenbei kommen Hilfen für müde Tage, gegen Grübeln und zum Runterkommen dazu.',
        'Neue Schritte öffnen sich mit deinen Einträgen im Tagebuch und mit den Check-ins. Insgesamt dauert der Kurs mindestens fünf Wochen. Du darfst dir gern mehr Zeit lassen. Pausen sind erlaubt, und was offen ist, bleibt offen.',
        'Passt das Schlaffenster nicht für dich, gehst du den Kurs ohne es weiter.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Zuerst beobachten wir deinen Schlaf.',
            OwlLine(
              'Jetzt weißt du, worum es geht. Schauen wir uns an, wie dein Weg aussieht. Zuerst beobachten wir. Etwa eine Woche lang trägst du jeden Morgen kurz ein, wie deine Nacht war. Das dauert ungefähr eine Minute.',
            ),
          ),
          TalkSection(
            'Währenddessen lernst du deinen Schlaf verstehen.',
            OwlLine(
              'Während du beobachtest, öffnen sich schon zwei Module. Darin geht es darum, wie Schlaf entsteht und warum Schlafprobleme bleiben. Wenn du das verstehst, kannst du mit schlechten Nächten oft schon etwas gelassener umgehen.',
              mood: OwlMood.thinking,
            ),
          ),
          TalkSection(
            'Dann planen wir dein Schlaffenster.',
            OwlLine(
              'Nach frühestens sieben Nächten planen wir dein Schlaffenster. Aus deinem Tagebuch berechnen wir, wann du ins Bett gehst und wann du aufstehst. Passt das nicht für dich, gehst du den Kurs ohne Schlaffenster weiter.',
              mood: OwlMood.encouraging,
            ),
          ),
          TalkSection(
            'Jede Woche schauen wir gemeinsam hin.',
            OwlLine(
              'Dann beginnt der Teil, auf den es am meisten ankommt. Du hältst deine neuen Zeiten ein, und einmal pro Woche schauen wir im Check-in, wie es dir geht. Nebenbei lernst du, gut durch müde Tage zu kommen, Grübeln zu beruhigen und abends runterzukommen.',
            ),
          ),
          TalkSection(
            'Mindestens fünf Wochen, in deinem Tempo.',
            OwlLine(
              'Das Ganze dauert mindestens fünf Wochen, und du darfst dir gern mehr Zeit lassen. Neue Schritte öffnen sich mit deinen Einträgen und den Check-ins. Machst du mal Pause, geht nichts verloren. Was offen ist, bleibt offen.',
              mood: OwlMood.pleased,
            ),
          ),
        ],
        simpler: OwlLine(
          'Erst schreibst du eine Woche lang auf, wie du schläfst. Dann bekommst du feste Zeiten fürs Bett. Danach schauen wir jede Woche zusammen, wie es läuft, und passen die Zeiten an.',
        ),
      ),
      owl: OwlLine(
        'Beobachten, verstehen, umsetzen: So gehen wir vor.',
        mood: OwlMood.encouraging,
      ),
      activity: TimelineActivity(
        title: 'Deine sechs Etappen',
        instruction: 'Geh die Etappen nacheinander durch.',
        learningGoal:
            'Du weißt, was dich erwartet und warum das Tagebuch am Anfang steht.',
        hint:
            'Jede Etappe baut auf der vorigen auf. Das Schlaffenster zum Beispiel braucht die Nächte aus dem Tagebuch.',
        phases: [
          TimelinePhase(
            label: 'Beobachten',
            explanation:
                'Du trägst jeden Morgen deine Nacht ins Schlaftagebuch ein. So sehen wir, wie du im Moment schläfst.',
            example: 'Morgens nach dem Aufstehen, in etwa einer Minute.',
          ),
          TimelinePhase(
            label: 'Verstehen',
            explanation:
                'Nach den ersten Nächten schauen wir gemeinsam ins Tagebuch. Dann öffnen sich Modul 3 und 4: wie Schlaf funktioniert und was Schlafprobleme am Laufen hält.',
            example:
                'Warum ein langes Nickerchen das Einschlafen am Abend schwerer machen kann.',
          ),
          TimelinePhase(
            label: 'Schlaffenster planen',
            explanation:
                'Aus mindestens sieben Nächten berechnen wir deine Zeit im Bett. Vorher stelle ich dir Fragen zu deiner Sicherheit.',
            example:
                'Zum Beispiel jeden Tag um 6:30 Uhr aufstehen und nicht vor 0:15 Uhr ins Bett gehen.',
          ),
          TimelinePhase(
            label: 'Umsetzen',
            explanation:
                'Du hältst dich an deine Zeiten. Einmal pro Woche schauen wir im Check-in, ob dein Schlaffenster länger werden kann.',
            example:
                'Schläfst du fast die ganze Zeit, die du im Bett bist, schlage ich 15 Minuten mehr vor.',
          ),
          TimelinePhase(
            label: 'Werkzeuge sammeln',
            explanation:
                'Währenddessen öffnen sich weitere Module: das Bett wieder mit Schlaf verbinden, müde Tage, Grübeln, Entspannung und Gewohnheiten.',
            example: 'Eine feste Grübelzeit am frühen Abend.',
          ),
          TimelinePhase(
            label: 'Dranbleiben',
            explanation:
                'Am Ende hältst du fest, was dir geholfen hat, und planst für schwierige Phasen vor.',
            example: 'Eine persönliche Erste-Hilfe-Karte für schlechte Wochen.',
          ),
        ],
      ),
    ),
    KnowledgeSlide(
      title: 'Erzähl mir von deinem Schlaf',
      paragraphs: [
        'Jetzt bist du dran. Ich stelle dir sechs kurze Fragen zu deinen Nächten, deinen Tagen und dem, was du schon versucht hast.',
        'Daraus leite ich ab, worauf wir im Kurs besonders achten. Du kannst jede Frage überspringen und deine Antworten später ändern. Sie bleiben auf deinem Gerät.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Sechs kurze Fragen zu dir.',
            OwlLine(
              'Jetzt bist du dran. Ich möchte verstehen, wie es dir mit deinem Schlaf geht. Dafür habe ich sechs kurze Fragen. Denk dabei an die letzten Wochen, nicht an eine einzelne Nacht.',
              mood: OwlMood.curious,
            ),
          ),
          TalkSection(
            'Deine Antworten bleiben auf deinem Gerät.',
            OwlLine(
              'Es gibt kein Richtig und kein Falsch. Magst du etwas nicht beantworten, überspring es einfach. Deine Antworten bleiben auf deinem Gerät. Ich nutze sie, um dir zu zeigen, was für dich besonders wichtig ist.',
              mood: OwlMood.comforting,
            ),
          ),
        ],
        simpler: OwlLine(
          'Tipp einfach an, was auf dich zutrifft. Wenn du unsicher bist, nimm das, was am ehesten passt.',
        ),
      ),
      owl: OwlLine(
        'Erzähl mir ein bisschen von dir. Überspringen ist auch in Ordnung.',
        mood: OwlMood.curious,
      ),
      // TODO(fachlich): Fragen und Rückmeldungen der Anamnese prüfen.
      activity: IntakeActivity(
        title: 'Deine Schlafgeschichte',
        instruction:
            'Tippe an, was auf dich zutrifft. Zu jeder Antwort bekommst du eine kurze Einordnung.',
        learningGoal:
            'Du weißt, was bei dir im Vordergrund steht und wo der Kurs dafür ansetzt.',
        hint:
            'Denk an die letzten zwei, drei Wochen, nicht an eine einzelne Nacht.',
        questions: [
          IntakeQuestion(
            kind: ProfileKind.nightTypes,
            prompt: 'Wie sehen deine Nächte aus?',
            multiple: true,
            options: [
              ProfileOption(
                id: 'falling-asleep',
                label: 'Ich liege abends lange wach',
                explanation:
                    'Beim Einschlafen helfen vor allem genug Schlafdruck und eine ruhige Zeit vor dem Bett. Daran arbeiten wir mit dem Schlaffenster und in Modul 9.',
              ),
              ProfileOption(
                id: 'staying-asleep',
                label: 'Ich wache nachts auf und liege wach',
                explanation:
                    'Kurz aufzuwachen ist normal. Belastend ist langes Wachliegen. Dafür gibt es in Modul 6 eine klare Regel.',
              ),
              ProfileOption(
                id: 'early-waking',
                label: 'Ich wache morgens viel zu früh auf',
                explanation:
                    'Frühes Aufwachen kann mit der inneren Uhr zusammenhängen. Licht zur richtigen Tageszeit und eine feste Aufstehzeit spielen dabei eine Rolle. Darum geht es in Modul 3.',
              ),
              ProfileOption(
                id: 'racing-thoughts',
                label: 'Mein Kopf kommt nicht zur Ruhe',
                explanation:
                    'Grübeln hält wach. In Modul 8 übst du, Gedanken zu prüfen und ihnen tagsüber einen festen Platz zu geben.',
              ),
            ],
          ),
          IntakeQuestion(
            kind: ProfileKind.since,
            prompt: 'Seit wann schläfst du schlecht?',
            options: [
              ProfileOption(
                id: 'weeks',
                label: 'Seit weniger als drei Monaten',
                // TODO(fachlich): Aussage zu kurz bestehenden Schlafproblemen
                // belegen.
                explanation:
                    'Nach einer belastenden Zeit schlafen viele schlecht, und oft legt sich das wieder. Im Training lernst du, worauf du achten kannst, damit sich keine ungünstigen Gewohnheiten einspielen.',
              ),
              ProfileOption(
                id: 'months',
                label: 'Seit drei Monaten oder länger',
                explanation:
                    'In dieser Zeit haben sich oft Gewohnheiten eingespielt, die den Schlaf stören. Genau dort setzt das Training an.',
              ),
              ProfileOption(
                id: 'years',
                label: 'Seit Jahren',
                explanation:
                    'Auch dann kann das Training helfen, denn es setzt an dem an, was heute stört. Hast du deinen Schlaf noch nie ärztlich abklären lassen, ist jetzt ein guter Zeitpunkt dafür.',
              ),
              ProfileOption(
                id: 'unsure',
                label: 'Das weiß ich nicht genau',
                explanation:
                    'Das ist in Ordnung. Dein Tagebuch zeigt uns, wie es im Moment ist.',
              ),
            ],
          ),
          // Quelle: ICD-11 nach AWMF 2025, S. 9: mehrmals pro Woche über
          // mindestens drei Monate, mit Beeinträchtigung am Tag.
          IntakeQuestion(
            kind: ProfileKind.frequency,
            prompt: 'In wie vielen Nächten pro Woche ist das so?',
            options: [
              ProfileOption(
                id: 'few',
                label: 'In ein oder zwei Nächten',
                explanation:
                    'Einzelne schlechte Nächte kennt fast jeder. Achte im Tagebuch darauf, was an diesen Tagen anders war.',
              ),
              ProfileOption(
                id: 'several',
                label: 'In drei oder vier Nächten',
                explanation:
                    'Dauert das schon mindestens drei Monate und leidet auch der Tag darunter, kann eine Insomnie dahinterstecken. Feststellen kann das nur eine Fachperson, zum Beispiel in deiner Hausarztpraxis.',
              ),
              ProfileOption(
                id: 'most',
                label: 'In fast jeder Nacht',
                explanation:
                    'Das kostet viel Kraft. Dauert es schon mindestens drei Monate und leidet auch der Tag darunter, kann eine Insomnie dahinterstecken. Feststellen kann das nur eine Fachperson, zum Beispiel in deiner Hausarztpraxis.',
              ),
            ],
          ),
          IntakeQuestion(
            kind: ProfileKind.daytime,
            prompt: 'Wie geht es dir tagsüber damit?',
            multiple: true,
            options: [
              ProfileOption(
                id: 'tired',
                label: 'Ich bin oft erschöpft',
                explanation:
                    'Das ist bei Schlafproblemen häufig. In Modul 7 geht es darum, wie du gut durch solche Tage kommst. Nickst du ungewollt ein, lass das bitte ärztlich abklären.',
              ),
              ProfileOption(
                id: 'concentration',
                label: 'Ich kann mich schlecht konzentrieren',
                explanation:
                    'Auch das kommt oft vor. Wie du mit müden Tagen umgehst, ist Thema in Modul 7.',
              ),
              ProfileOption(
                id: 'irritable',
                label: 'Ich bin schneller gereizt',
                explanation:
                    'Nach schlechten Nächten geht das vielen so. Es kann helfen, wenn Menschen in deiner Nähe wissen, was gerade los ist.',
              ),
              ProfileOption(
                id: 'worry',
                label: 'Ich mache mir Sorgen um meinen Schlaf',
                explanation:
                    'Das ist verständlich. Die Sorge setzt aber unter Druck, und Druck hält wach. In Modul 8 arbeitest du daran.',
              ),
              ProfileOption(
                id: 'fine',
                label: 'Tagsüber geht es mir gut',
                explanation:
                    'Das ist gut zu wissen. Dann schauen wir vor allem auf deine Nächte.',
                exclusive: true,
              ),
            ],
          ),
          IntakeQuestion(
            kind: ProfileKind.tried,
            prompt: 'Was nimmst du für deinen Schlaf, oder was hast du probiert?',
            multiple: true,
            options: [
              // TODO(fachlich): Hinweise zu Schlafmitteln und pflanzlichen
              // Mitteln prüfen.
              ProfileOption(
                id: 'sleeping-pills',
                label: 'Schlafmittel',
                explanation:
                    'Bitte setz Schlafmittel nicht auf eigene Faust ab. Sprich mit deiner Ärztin oder deinem Arzt darüber, wie sie zu diesem Training passen.',
              ),
              ProfileOption(
                id: 'herbal',
                label: 'Pflanzliches oder Melatonin',
                explanation:
                    'Das Training kommt ohne solche Mittel aus. Nimmst du noch andere Medikamente, frag in der Apotheke nach Wechselwirkungen.',
              ),
              ProfileOption(
                id: 'alcohol',
                label: 'Alkohol zum Einschlafen',
                explanation:
                    'Alkohol macht zuerst müde, stört aber oft die zweite Nachthälfte. Mehr dazu in Modul 10.',
              ),
              ProfileOption(
                id: 'relaxation',
                label: 'Entspannung oder Apps',
                explanation:
                    'Was dir guttut, kannst du gern weiter nutzen. In Modul 9 kommen Übungen dazu.',
              ),
              ProfileOption(
                id: 'therapy',
                label: 'Eine Schlaftherapie',
                explanation:
                    'Dann kennst du vielleicht schon einiges. Überleg, was dir damals geholfen hat und woran es gehakt hat. Das hilft dir auch hier.',
              ),
              ProfileOption(
                id: 'nothing',
                label: 'Noch nichts',
                explanation: 'Dann fangen wir hier gemeinsam an.',
                exclusive: true,
              ),
            ],
          ),
          IntakeQuestion(
            kind: ProfileKind.circumstances,
            prompt: 'Gibt es etwas, das deine Nächte prägt?',
            multiple: true,
            options: [
              ProfileOption(
                id: 'shift-work',
                label: 'Schichtarbeit',
                explanation:
                    'Mit wechselnden Arbeitszeiten passt ein festes Schlaffenster oft nicht. Darüber sprechen wir in Modul 5, bevor du etwas veränderst.',
              ),
              ProfileOption(
                id: 'caring',
                label: 'Kinder oder Pflege',
                explanation:
                    'Solche Unterbrechungen lassen sich oft nicht vermeiden. Im Training geht es vor allem darum, dass du danach leichter wieder einschläfst.',
              ),
              ProfileOption(
                id: 'pain',
                label: 'Schmerzen oder eine Krankheit',
                // Quelle: AWMF 2025, S. 16 (KVT-I bei chronischen Schmerzen).
                explanation:
                    'Das Training kann auch dann helfen, zum Beispiel bei chronischen Schmerzen. Wichtig ist, dass auch die Ursache behandelt wird. Sprich mit deiner Ärztin oder deinem Arzt darüber.',
              ),
              ProfileOption(
                id: 'menopause',
                label: 'Wechseljahre',
                // Quelle: AWMF 2025, S. 12.
                explanation:
                    'In den Wechseljahren sind Schlafprobleme häufiger. Das Training kannst du trotzdem nutzen. Welche Behandlung dir zusätzlich hilft, klärst du am besten in deiner gynäkologischen Praxis.',
              ),
              ProfileOption(
                id: 'bedroom',
                label: 'Unruhe im Schlafzimmer',
                explanation:
                    'Lärm, Licht oder Schnarchen neben dir können den Schlaf stören. In Modul 10 schauen wir uns dein Schlafzimmer an.',
              ),
              ProfileOption(
                id: 'nothing',
                label: 'Nichts davon',
                explanation: 'Gut, dann gehen wir direkt weiter.',
                exclusive: true,
              ),
            ],
          ),
        ],
      ),
    ),
    KnowledgeSlide(
      title: 'Kurz zur Sicherheit',
      paragraphs: [
        'Manche Schlafprobleme haben Ursachen, die eine Ärztin oder ein Arzt abklären sollte, zum Beispiel nächtliche Atemaussetzer. Dann hilft ein Training allein nicht weiter.',
        'Anders als eben speichere ich diese Antworten nicht. Sie bleiben nur auf dieser Seite.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Manche Ursachen gehören ärztlich abgeklärt.',
            OwlLine(
              'Danke, dass du dir die Zeit nimmst. Eine Sache ist mir noch wichtig. Manche Schlafprobleme haben Ursachen, die eine Ärztin oder ein Arzt abklären sollte, zum Beispiel Atemaussetzer in der Nacht. Dann hilft ein Training allein nicht weiter.',
              mood: OwlMood.comforting,
            ),
          ),
          TalkSection(
            'Diese Antworten speichere ich nicht.',
            OwlLine(
              'Beantworte bitte die Fragen hier unten mit Ja oder Nein. Diese Antworten speichere ich nicht, sie bleiben nur auf dieser Seite. Trifft etwas zu, siehst du gleich, warum es wichtig ist.',
            ),
          ),
        ],
        simpler: OwlLine(
          'Ich frage nach ein paar Warnzeichen. Trifft eines zu, sprich bitte mit deiner Ärztin oder deinem Arzt darüber.',
          mood: OwlMood.comforting,
        ),
      ),
      owl: OwlLine(
        'Wir schauen kurz auf ein paar Warnzeichen. Das dauert nur eine Minute.',
        mood: OwlMood.comforting,
      ),
      // TODO(fachlich): Liste der Warnzeichen mit AWMF S3 Insomnie 2025
      // (Diagnostik, Differenzialdiagnosen) abgleichen.
      activity: SafetyCheckActivity(
        title: 'Warnzeichen',
        instruction:
            'Beantworte jede Frage mit Ja oder Nein. Bei einem Ja erfährst du, warum es wichtig ist.',
        learningGoal:
            'Du weißt, bei welchen Anzeichen du deinen Schlaf ärztlich abklären lassen solltest.',
        items: [
          SafetyItem(
            question:
                'Schnarchst du laut, oder hat jemand bei dir Atemaussetzer im Schlaf bemerkt?',
            reason:
                'Das kann auf eine Schlafapnoe hinweisen. Sie ist gut behandelbar, braucht aber eine ärztliche Untersuchung.',
          ),
          SafetyItem(
            question:
                'Nickst du tagsüber ungewollt ein, etwa beim Lesen, beim Fernsehen oder am Steuer?',
            reason:
                'Starke Tagesschläfrigkeit sollte ärztlich abgeklärt werden. Bis dahin gilt: Fahr nicht Auto, wenn du dich schläfrig fühlst.',
          ),
          SafetyItem(
            question:
                'Spürst du abends oder nachts ein unangenehmes Kribbeln oder einen Bewegungsdrang in den Beinen?',
            reason:
                'Das kann auf ein Restless-Legs-Syndrom hinweisen, das sich gezielt behandeln lässt.',
          ),
          SafetyItem(
            question:
                'Hast du Schmerzen, Atemnot oder eine andere körperliche Beschwerde, die dich nachts wach hält?',
            reason:
                'Dann lohnt es sich, auch die Ursache behandeln zu lassen. Sprich mit deiner Ärztin oder deinem Arzt darüber.',
          ),
          SafetyItem(
            question:
                'Fühlst du dich seit mehr als zwei Wochen fast jeden Tag niedergeschlagen, oder hast du an kaum etwas Freude?',
            reason:
                'Schlafprobleme und gedrückte Stimmung hängen oft zusammen. Eine Ärztin, ein Arzt oder eine Psychotherapeutin kann einschätzen, was dir hilft.',
          ),
          SafetyItem(
            question:
                'Hast du Gedanken, dass das Leben keinen Sinn hat, oder daran, dir etwas anzutun?',
            reason:
                'Danke, dass du ehrlich antwortest. Bitte hol dir heute noch Unterstützung. Die Nummern stehen direkt hier.',
            crisis: true,
          ),
        ],
        allClear:
            'Nichts davon trifft gerade zu. Wenn sich das ändert, sprich mit deiner Ärztin oder deinem Arzt. Bevor du ein Schlaffenster planst, stelle ich dir in Modul 5 noch ein paar genauere Fragen.',
        concern:
            'Mindestens ein Warnzeichen trifft zu. Bitte lass das ärztlich abklären. Mit dem Kurs kannst du trotzdem weitermachen, denn Beobachten und Verstehen schaden nicht. Ob ein Schlaffenster für dich passt, besprichst du am besten vorher mit deiner Ärztin oder deinem Arzt.',
      ),
    ),
    KnowledgeSlide(
      title: 'Dein Schwerpunkt und deine Ziele',
      paragraphs: [
        'Aus deinen Antworten ergibt sich, worauf wir besonders achten. Die passenden Module sind in der Übersicht mit „Für dich wichtig“ markiert. Die anderen lohnen sich trotzdem, denn die Schritte bauen aufeinander auf.',
        'Das Schlaffenster ist für alle der zentrale Schritt, wenn es für dich passt. Nach deinen ersten Nächten schauen wir gemeinsam, ob dein Tagebuch dasselbe zeigt.',
        'Such dir jetzt noch ein bis drei Ziele aus. Am Ende des Kurses schauen wir, was sich getan hat.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Darauf achten wir bei dir besonders.',
            OwlLine(
              'Aus deinen Antworten ergibt sich, worauf wir bei dir besonders achten. Du siehst es hier unten. Die passenden Module sind in der Übersicht markiert. Die anderen lohnen sich trotzdem, denn die Schritte bauen aufeinander auf.',
              mood: OwlMood.thinking,
            ),
          ),
          TalkSection(
            'Dein Tagebuch zeigt, ob es stimmt.',
            OwlLine(
              'Das ist erst einmal ein Anfang. Nach deinen ersten Nächten schauen wir gemeinsam, ob dein Tagebuch dasselbe zeigt. Wenn nicht, kannst du deinen Schwerpunkt anpassen.',
            ),
          ),
          TalkSection(
            'Was soll sich für dich ändern?',
            OwlLine(
              'Zum Schluss noch eine Frage: Was soll sich für dich ändern? Such dir ein bis drei Ziele aus, die dir wirklich wichtig sind. Sie helfen dir, wenn es mal anstrengend wird. Am Ende des Kurses schauen wir, was sich getan hat.',
              mood: OwlMood.encouraging,
            ),
          ),
        ],
        simpler: OwlLine(
          'Hier siehst du, was für dich am wichtigsten ist. Such dir dazu ein Ziel aus. Eine falsche Wahl gibt es nicht.',
        ),
      ),
      owl: OwlLine(
        'Darauf achten wir bei dir besonders. Und was möchtest du erreichen?',
        mood: OwlMood.encouraging,
      ),
      activity: ProfileChoiceActivity(
        kind: ProfileKind.goals,
        showsFocus: true,
        title: 'Was möchtest du erreichen?',
        instruction:
            'Sieh dir deinen Schwerpunkt an und wähle dann ein bis drei Ziele, die dir wichtig sind.',
        learningGoal:
            'Du weißt, worauf du im Kurs besonders achtest und woran du später merkst, dass sich etwas verbessert hat.',
        options: welcomeGoalOptions,
      ),
    ),
  ],
  questions: [
    KnowledgeQuestion(
      prompt:
          'Mara liegt neun Stunden im Bett und schläft davon sechs. Warum verkürzt sie zuerst ihre Zeit im Bett?',
      options: [
        QuizOption(
          text: 'Damit sie lernt, mit weniger Schlaf auszukommen',
          feedback:
              'Das Ziel ist fester Schlaf, nicht weniger Schlaf. Sobald er fester ist, wird die Zeit im Bett wieder länger.',
        ),
        QuizOption(
          text: 'Damit sie abends schläfriger ist und ihr Schlaf zusammenrückt',
          feedback:
              'So werden die Lücken kleiner, in denen sie wach liegt, und ihr Kopf verbindet das Bett wieder mit Schlaf.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'Damit sie abends mehr Zeit für andere Dinge hat',
          feedback:
              'Der Grund ist der Schlafdruck: Mara ist länger wach, wird dadurch schläfriger und schläft fester.',
        ),
      ],
    ),
    KnowledgeQuestion(
      prompt:
          'Du bist in der ersten Woche mit dem Schlaffenster müder als vorher. Was heißt das?',
      options: [
        QuizOption(
          text: 'Das Training wirkt bei dir nicht',
          feedback:
              'Das lässt sich nach einer Woche noch nicht sagen. Mehr Müdigkeit gehört am Anfang dazu und lässt meist nach.',
        ),
        QuizOption(
          text: 'Du solltest morgens länger liegen bleiben',
          feedback:
              'Das liegt nahe, senkt aber den Schlafdruck für die nächste Nacht. Die feste Aufstehzeit hilft dir mehr.',
        ),
        QuizOption(
          text: 'Das ist am Anfang zu erwarten und lässt meist wieder nach',
          feedback:
              'Nimm dir in dieser Zeit weniger vor und fahr nicht Auto, wenn du sehr müde bist. Nickst du tagsüber ungewollt ein, sag es im Check-in.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
      ],
    ),
    KnowledgeQuestion(
      prompt: 'Wann ist eine ärztliche Abklärung besonders wichtig?',
      options: [
        QuizOption(
          text: 'Wenn du eine Nacht schlecht geschlafen hast',
          feedback:
              'Einzelne schlechte Nächte kennt fast jeder. Sie sind für sich allein kein Warnzeichen.',
        ),
        QuizOption(
          text: 'Nur wenn du Schlafmittel nimmst',
          feedback:
              'Auch ohne Schlafmittel gibt es Warnzeichen, die eine Abklärung brauchen, etwa Atemaussetzer im Schlaf.',
        ),
        QuizOption(
          text:
              'Bei lautem Schnarchen mit Atemaussetzern oder ungewolltem Einnicken am Tag',
          feedback:
              'Beides kann auf eine Erkrankung hinweisen, die eine Untersuchung braucht.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
      ],
    ),
  ],
  dailyTask: DailyTask(
    title: 'Morgen früh: dein erster Eintrag',
    instruction:
        'Trag morgen nach dem Aufstehen deine Nacht im Schlaftagebuch ein. Schätzen reicht, und es dauert etwa eine Minute. Wie es geht, zeigt dir Modul 2.',
  ),
  takeaways: [
    'Mehr Zeit im Bett bringt kaum mehr Schlaf, sondern vor allem mehr Wachliegen.',
    'Im Training verbringst du für einige Wochen weniger Zeit im Bett, damit dein Schlaf fester wird. Danach wird die Zeit wieder länger.',
    'Zuerst beobachtest du mindestens sieben Nächte im Schlaftagebuch. Daraus entsteht dein Schlaffenster.',
    'Bei Warnzeichen wie Atemaussetzern oder ungewolltem Einnicken lässt du deinen Schlaf ärztlich abklären.',
  ],
  sources: [
    awmf2025,
    riemann2023,
    edinger2021,
    spielman1987,
    maurer2018,
    maurer2021,
    kyle2014,
    borbely2016,
  ],
);

/// Die Ziele aus M1. M12 greift sie im Rückblick wieder auf; die Ids
/// werden gespeichert und dürfen sich nicht ändern.
const welcomeGoalOptions = [
  ProfileOption(
    id: 'fall-asleep-easier',
    label: 'Leichter einschlafen',
    explanation:
        'Daran erkennst du es später: Deine geschätzte Einschlafdauer im Tagebuch wird kürzer.',
  ),
  ProfileOption(
    id: 'less-awake-at-night',
    label: 'Nachts weniger wach liegen',
    explanation:
        'Daran erkennst du es später: Die Wachzeit in der Nacht im Tagebuch wird kürzer.',
  ),
  ProfileOption(
    id: 'feel-rested',
    label: 'Erholter in den Tag starten',
    explanation:
        'Daran erkennst du es später: Deine Bewertung der Erholung im Tagebuch steigt.',
  ),
  ProfileOption(
    id: 'less-worry',
    label: 'Weniger Sorgen um den Schlaf',
    explanation:
        'Daran erkennst du es später: Eine schlechte Nacht bringt dich weniger aus der Ruhe. Darüber sprechen wir in den Check-ins.',
  ),
  ProfileOption(
    id: 'more-energy',
    label: 'Tagsüber mehr Energie',
    explanation:
        'Daran erkennst du es später: Du schaffst im Alltag wieder mehr von dem, was dir wichtig ist. Auch darauf schauen wir in den Check-ins.',
  ),
  ProfileOption(
    id: 'without-sleeping-pills',
    label: 'Ohne Schlafmittel auskommen',
    // TODO(fachlich): Aussage zur Unterstützung beim Absetzen mit AWMF S3 2025 abgleichen.
    explanation:
        'Bitte setz Schlafmittel nicht auf eigene Faust ab. Sprich mit deiner Ärztin oder deinem Arzt darüber, wie du sie begleitet verringern kannst. Die KVT-I kann dich dabei unterstützen.',
  ),
];
