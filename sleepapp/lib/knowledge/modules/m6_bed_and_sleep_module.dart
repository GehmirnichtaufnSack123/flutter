import '../knowledge_model.dart';
import '../safety_texts.dart';
import 'course_sources.dart';

/// M6 Bett und Schlaf neu verbinden: warum das Bett wach machen kann, müde
/// oder schläfrig, aufstehen bei langem Wachliegen und eine Beispielnacht.
/// Die Grundregeln stehen schon in M5; hier geht es um das Umsetzen nachts.
///
/// Jonas’ Zeiten passen zu M5 und M7: 6 Stunden Bettzeit-Ziel, Aufstehen um
/// 6:30 Uhr, also frühestens um 0:30 Uhr ins Bett.
// Quellen: AWMF S3 Insomnie 2025, S. 15 (Stimuluskontrolle, 15-Minuten-Regel)
// und S. 21 (Vorsicht); Edinger et al. 2021 (Stimuluskontrolle allein:
// bedingte Empfehlung; KVT-I: starke Empfehlung); Ebrahim et al. 2013
// (Alkohol).
const bedAndSleepModule = KnowledgeModule(
  id: 'm6-bed-and-sleep',
  title: 'Bett und Schlaf neu verbinden',
  subtitle: 'Wie dein Bett wieder zum Ort für Schlaf wird',
  estimatedMinutes: 14,
  slides: [
    KnowledgeSlide(
      title: 'Wenn das Bett wach macht',
      paragraphs: [
        'Jonas sitzt abends auf dem Sofa, und ihm fallen die Augen zu. Er putzt sich die Zähne, legt sich ins Bett, macht das Licht aus und ist hellwach. Vielleicht kennst du das auch.',
        // Quelle: AWMF 2025, S. 15 (Konditionierung als Erklärungsmodell).
        'Fachleute erklären das mit Gewöhnung. Was oft zusammen auftritt, verbindet der Kopf miteinander. Wer viele Nächte wach im Bett liegt, sich ärgert oder den nächsten Tag plant, verbindet das Bett mit Wachsein. Dann reicht es schon, sich hinzulegen, um munter zu werden.',
        'Diese Verbindung kann sich wieder ändern. Dafür sorgst du, dass du im Bett möglichst oft schläfst und möglichst selten wach liegst. Fachlich heißt das Stimuluskontrolle.',
        'Die Grundregeln kennst du schon aus Modul 5. Hier geht es darum, wie du sie mitten in der Nacht umsetzt.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Auf dem Sofa müde, im Bett hellwach.',
            OwlLine(
              'Jonas sitzt abends auf dem Sofa, und ihm fallen die Augen zu. Er putzt sich die Zähne, legt sich ins Bett, macht das Licht aus und ist hellwach. Vielleicht geht es dir manchmal genauso.',
              mood: OwlMood.thinking,
            ),
          ),
          TalkSection(
            'Der Kopf verbindet das Bett mit Wachsein.',
            OwlLine(
              'Das hat mit Gewöhnung zu tun. Was oft zusammen passiert, verbindet dein Kopf miteinander. Hast du viele Nächte wach im Bett gelegen und dich geärgert, dann gehört für deinen Kopf das Wachsein zum Bett. Es reicht schon, dass du dich hinlegst.',
            ),
          ),
          TalkSection(
            'Diese Verbindung kann sich ändern.',
            OwlLine(
              'Was dein Kopf gelernt hat, kann er auch umlernen. Dafür braucht er viele Nächte, in denen du im Bett wirklich schläfst und nur kurz wach liegst. Das geht nicht von heute auf morgen, und das muss es auch nicht.',
              mood: OwlMood.encouraging,
            ),
          ),
          TalkSection(
            'Heute geht es um das Umsetzen nachts.',
            OwlLine(
              'Die wichtigsten Regeln kennst du schon aus dem letzten Modul. Nur ist es nachts um drei etwas anderes, sie auch zu befolgen. Deshalb schauen wir uns jetzt an, wie du es dir leichter machen kannst.',
              mood: OwlMood.comforting,
            ),
          ),
        ],
        simpler: OwlLine(
          'Dein Kopf hat sich gemerkt: Im Bett bin ich wach. Wir bringen ihm wieder bei: Im Bett schlafe ich. Das klappt, wenn du im Bett möglichst wenig wach liegst.',
        ),
      ),
      owl: OwlLine(
        'Was dein Kopf gelernt hat, kann er auch umlernen. Heute geht es darum, wie das nachts geht.',
        mood: OwlMood.encouraging,
      ),
    ),
    KnowledgeSlide(
      title: 'Müde ist nicht schläfrig',
      paragraphs: [
        'Die erste Regel heißt: Geh erst ins Bett, wenn du schläfrig bist. Hast du ein Schlaffenster, gilt zusätzlich deine früheste Zubettgehzeit.',
        // Quelle: Shen et al. 2006 (Schläfrigkeit und Erschöpfung sind verwandte,
        // aber verschiedene Zustände).
        // TODO(fachlich): Die Anzeichen für Schläfrigkeit prüfen.
        'Dabei hilft es, zwei Gefühle auseinanderzuhalten. Müde bist du, wenn dir Kraft fehlt. Schläfrig bist du, wenn du gleich einschlafen könntest: Die Augen fallen dir zu, der Kopf sinkt nach vorn, du liest denselben Satz zum dritten Mal. Viele Menschen mit Schlafproblemen sind erschöpft und gleichzeitig hellwach. Wer dann ins Bett geht, liegt meist wieder wach.',
        // Quelle: AWMF 2025, S. 15; Edinger et al. 2021.
        'Die zweite Regel: Nutze dein Bett nur zum Schlafen und für Sex. Lesen, Fernsehen und Handy bekommen einen anderen Platz. Hast du nur ein Zimmer, genügt ein Sessel oder ein bequemer Stuhl. Wichtig ist nur, dass es nicht das Bett ist.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Erst ins Bett, wenn du schläfrig bist.',
            OwlLine(
              'Die erste Regel kennst du: Geh erst ins Bett, wenn du schläfrig bist. Und wenn du ein Schlaffenster hast, nicht vor deiner Zubettgehzeit. Aber woran merkst du eigentlich, dass du schläfrig bist?',
              mood: OwlMood.curious,
            ),
          ),
          TalkSection(
            'Müde: Dir fehlt Kraft. Schläfrig: Du schläfst gleich ein.',
            OwlLine(
              'Müde bist du, wenn dir die Kraft fehlt. Schläfrig bist du, wenn du gleich einschlafen könntest. Dir fallen die Augen zu, dein Kopf sinkt nach vorn, oder du liest denselben Satz zum dritten Mal. Man kann sehr müde sein und trotzdem kein bisschen schläfrig.',
              mood: OwlMood.thinking,
            ),
          ),
          TalkSection(
            'Das Bett ist nur für Schlaf und Sex da.',
            OwlLine(
              'Die zweite Regel: Dein Bett ist nur für Schlaf und Sex da. Lesen, Fernsehen und das Handy bekommen einen anderen Platz. Wenn du nur ein Zimmer hast, genügt ein Sessel oder ein bequemer Stuhl. Es soll nur nicht das Bett sein.',
            ),
          ),
          TalkSection(
            'Müde oder schläfrig? Probier es aus.',
            OwlLine(
              'Unten findest du ein paar Situationen. Überleg bei jeder: Ist das müde, oder ist das schläfrig? Wenn du den Unterschied kennst, fällt es dir abends leichter, den richtigen Moment zu finden.',
              mood: OwlMood.encouraging,
            ),
          ),
        ],
        simpler: OwlLine(
          'Müde heißt: Ich habe keine Kraft mehr. Schläfrig heißt: Mir fallen die Augen zu. Ins Bett gehst du erst, wenn dir die Augen zufallen.',
        ),
      ),
      owl: OwlLine(
        'Erschöpft zu sein ist noch nicht schläfrig. Den Unterschied kannst du hier üben.',
        mood: OwlMood.curious,
      ),
      activity: CategorizeActivity(
        title: 'Müde oder schläfrig?',
        instruction: 'Ordne jede Situation zu.',
        learningGoal:
            'Du erkennst, ob du nur müde oder wirklich schläfrig bist, und weißt, wann es Zeit fürs Bett ist.',
        hint:
            'Frag dich: Würde die Person in den nächsten Minuten einschlafen, wenn sie könnte?',
        categories: [
          CategoryLabel(label: 'Müde', verdict: 'Das ist müde, aber noch nicht schläfrig.'),
          CategoryLabel(label: 'Schläfrig', verdict: 'Das ist schläfrig.'),
        ],
        items: [
          CategorizeItem(
            label: 'Mara ist nach einem langen Tag erschöpft, aber ihre Gedanken kreisen.',
            category: 0,
            explanation:
                'Ihr fehlt Kraft, doch ihr Kopf ist wach. Im Bett würde sie jetzt weitergrübeln. Besser ist noch etwas Ruhiges im Sessel.',
          ),
          CategorizeItem(
            label: 'Jonas liest denselben Satz zum dritten Mal, und das Buch sinkt ihm aus der Hand.',
            category: 1,
            explanation:
                'Er könnte jeden Moment einschlafen. Ist seine Zubettgehzeit erreicht, ist das der richtige Moment fürs Bett.',
          ),
          CategorizeItem(
            label: 'Helga tun nach der Gartenarbeit die Beine weh, und sie möchte sich ausruhen.',
            category: 0,
            explanation:
                'Ihr Körper braucht eine Pause. Dafür reicht der Sessel, am besten sitzend, damit sie nicht einnickt.',
          ),
          CategorizeItem(
            label: 'Helga fallen beim Hörbuch die Augen zu, und sie hat den Faden verloren.',
            category: 1,
            explanation:
                'Das sind deutliche Zeichen. Ist es noch zu früh fürs Bett, hilft es ihr, kurz aufzustehen und ein paar Schritte zu gehen.',
          ),
        ],
      ),
    ),
    KnowledgeSlide(
      title: 'Aufstehen, wenn der Schlaf nicht kommt',
      paragraphs: [
        // Quelle: AWMF 2025, S. 15: nach etwa 15 Minuten; Edinger et al. 2021
        // nennt keine feste Zeit.
        'Liegst du länger wach, steh auf. Als Richtwert gilt etwa eine Viertelstunde, nach Gefühl und ohne Blick auf die Uhr. Auch wenn du merkst, dass du dich ärgerst oder grübelst, ist das ein guter Zeitpunkt.',
        'Geh an deinen Platz außerhalb des Betts. Mach wenig Licht an und tu etwas Ruhiges, das dich nicht aufregt. Du musst dort nicht schläfrig werden. Es geht nur darum, dass du die wache Zeit nicht im Bett verbringst. Fallen dir die Augen zu, gehst du zurück. Liegst du wieder wach, fängst du von vorn an, auch mehrmals in einer Nacht.',
        getUpRuleCaution,
        // TODO(fachlich): Anpassung bei Sturzrisiko mit Quelle belegen.
        'Auch wenn du nachts unsicher auf den Beinen bist oder leicht stürzt, ist Aufstehen nicht das Richtige. Setz dich dann lieber im Bett auf, mach ein kleines Licht an und beschäftige dich ruhig, bis du schläfrig wirst. Sprich mit deiner Ärztin oder deinem Arzt darüber, was für dich passt.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Liegst du lange wach, steh auf.',
            OwlLine(
              'Jetzt kommt die Regel, die den meisten am schwersten fällt: Liegst du länger wach, steh auf. Ungefähr nach einer Viertelstunde, nach Gefühl und ohne Uhr. Merkst du schon vorher, dass du dich ärgerst oder grübelst, darfst du auch früher aufstehen.',
              mood: OwlMood.comforting,
            ),
          ),
          TalkSection(
            'Etwas Ruhiges, wenig Licht, kein Ziel.',
            OwlLine(
              'Geh an einen gemütlichen Platz, mach wenig Licht an und tu etwas Ruhiges. Du musst dort nicht schläfrig werden, und du musst dich auch nicht anstrengen. Wichtig ist nur, dass du die wache Zeit nicht im Bett verbringst.',
            ),
          ),
          TalkSection(
            'Zurück, wenn dir die Augen zufallen.',
            OwlLine(
              'Fallen dir die Augen zu, gehst du zurück ins Bett. Liegst du dort wieder wach, stehst du noch einmal auf. Das kann in einer Nacht mehrmals vorkommen, und es heißt nicht, dass du etwas falsch machst.',
              mood: OwlMood.encouraging,
            ),
          ),
          TalkSection(
            'Nicht für alle passt diese Regel.',
            OwlLine(
              'Bei einer Epilepsie, einer bipolaren Störung oder wenn du schlafwandelst, besprich diese Regel bitte zuerst ärztlich. Und wenn du nachts leicht stürzt, steh nicht extra auf. Setz dich dann lieber im Bett auf, mach ein kleines Licht an und beschäftige dich ruhig, bis du schläfrig wirst.',
              mood: OwlMood.comforting,
            ),
          ),
          TalkSection(
            'Richte dir deinen Platz schon heute ein.',
            OwlLine(
              'Nachts hat niemand Lust, erst eine Decke zu suchen. Deshalb richtest du dir deinen Platz am besten schon am Tag ein. Schau dir an, was du dafür brauchst, und hak ab, was du dir vornimmst.',
              mood: OwlMood.curious,
            ),
          ),
        ],
        simpler: OwlLine(
          'Kannst du nicht schlafen, dann quäl dich nicht im Bett. Steh auf, setz dich gemütlich hin und geh erst zurück, wenn dir die Augen zufallen.',
        ),
      ),
      owl: OwlLine(
        'Aufzustehen heißt nicht, dass die Nacht gescheitert ist. Es ist ein Teil des Trainings.',
        mood: OwlMood.comforting,
      ),
      activity: PlanActivity(
        title: 'Mein Platz für wache Zeiten',
        instruction:
            'Geh die Punkte durch und hak ab, was du dir vornimmst.',
        learningGoal:
            'Du hast einen Platz vorbereitet, an den du nachts gehen kannst, ohne lange zu überlegen.',
        hint:
            'Je weniger du nachts suchen musst, desto leichter fällt das Aufstehen.',
        items: [
          PlanItem(
            id: 'm6-seat',
            label: 'Einen bequemen Platz aussuchen',
            explanation:
                'Ein Sessel oder ein Stuhl mit Kissen. Auf dem Sofa schläfst du leicht ein, und dann lernt dein Kopf, dort zu schlafen statt im Bett.',
          ),
          PlanItem(
            id: 'm6-warm',
            label: 'Decke und warme Socken hinlegen',
            explanation:
                'Nachts ist es oft kühl. Mit einer Decke am Platz fällt es leichter, das warme Bett zu verlassen.',
          ),
          PlanItem(
            id: 'm6-light',
            label: 'Für wenig Licht sorgen',
            explanation:
                'Eine kleine Lampe reicht. Helles Licht kann wacher machen.',
          ),
          PlanItem(
            id: 'm6-quiet-thing',
            label: 'Etwas Ruhiges bereitlegen',
            explanation:
                'Ein Buch, ein Hörbuch oder eine Handarbeit. Gut ist alles, was du jederzeit weglegen kannst.',
          ),
          PlanItem(
            id: 'm6-clear-way',
            label: 'Den Weg frei räumen',
            explanation:
                'Damit du im Halbdunkel nicht stolperst. Ein kleines Nachtlicht im Flur hilft dabei.',
          ),
        ],
      ),
    ),
    KnowledgeSlide(
      title: 'Eine Nacht mit Jonas',
      paragraphs: [
        'Jonas hat seit ein paar Tagen ein Schlaffenster. Er steht jeden Morgen um 6:30 Uhr auf und geht frühestens um 0:30 Uhr ins Bett. Heute probiert er zum ersten Mal, bei langem Wachliegen aufzustehen.',
        'Leicht fällt ihm das nicht. Im Bett ist es warm, und er denkt: Vielleicht schlafe ich ja doch gleich ein. Trotzdem steht er auf, weil er weiß, was sonst passiert.',
        'Das ist ein Beispiel. Bei dir kann eine Nacht ganz anders verlaufen, und manchmal braucht es mehrere Anläufe.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Jonas probiert es zum ersten Mal aus.',
            OwlLine(
              'Wie so eine Nacht aussehen kann, siehst du bei Jonas. Er hat seit ein paar Tagen ein Schlaffenster und geht frühestens um halb eins ins Bett. Heute will er zum ersten Mal aufstehen, wenn er lange wach liegt.',
              mood: OwlMood.curious,
            ),
          ),
          TalkSection(
            'Leicht fällt ihm das nicht.',
            OwlLine(
              'Leicht fällt es ihm nicht. Im Bett ist es warm, und er denkt: Vielleicht schlafe ich ja doch gleich ein. Das hat er schon oft gedacht und dann noch lange wach gelegen. Also steht er auf.',
              mood: OwlMood.thinking,
            ),
          ),
          TalkSection(
            'Tipp dich durch seine Nacht.',
            OwlLine(
              'Tipp dich durch seine Nacht und achte darauf, wann er wach ist und wann schläfrig. Die Uhrzeiten stehen nur für dich dabei. Jonas schaut nicht auf die Uhr. Und bei dir darf es natürlich anders laufen.',
            ),
          ),
        ],
        simpler: OwlLine(
          'Jonas kann nicht schlafen. Er steht auf, hört im Sessel ein Hörbuch und geht zurück ins Bett, als ihm die Augen zufallen.',
        ),
      ),
      owl: OwlLine(
        'Die Uhrzeiten stehen nur für dich dabei. Jonas schaut nachts nicht auf die Uhr.',
        mood: OwlMood.curious,
      ),
      // TODO(fachlich): Beispielnacht prüfen. Die Zeiten folgen Jonas’
      // Schlaffenster (6 Stunden, Aufstehen um 6:30 Uhr).
      activity: SceneActivity(
        title: 'Jonas’ Nacht',
        instruction: 'Geh Szene für Szene durch seine Nacht.',
        learningGoal:
            'Du weißt, wie eine Nacht mit Aufstehen und Zurückgehen ablaufen kann.',
        hint:
            'Achte bei jeder Szene darauf, ob Jonas wach oder schläfrig ist. Davon hängt ab, wo er ist.',
        beats: [
          SceneBeat(
            place: ScenePlace.bedAwake,
            clockTime: '0:30',
            narration:
                'Auf dem Sofa war Jonas schläfrig, aber kaum liegt er im Bett, plant sein Kopf den nächsten Arbeitstag. Er dreht sich hin und her. Als er merkt, dass er sich ärgert, steht er auf.',
          ),
          SceneBeat(
            place: ScenePlace.chairDimLight,
            clockTime: '0:50',
            narration:
                'Jonas sitzt im Sessel, die Decke über den Beinen. Nur eine kleine Lampe brennt, und er hört leise ein Hörbuch. Erst ist er genervt. Nach einer Weile hört er einfach zu.',
          ),
          SceneBeat(
            place: ScenePlace.bedSleepy,
            clockTime: '1:20',
            narration:
                'Ihm fallen die Augen zu, und er weiß nicht mehr, was zuletzt passiert ist. Jetzt geht er zurück ins Bett.',
          ),
          SceneBeat(
            place: ScenePlace.bedAsleep,
            clockTime: '1:30',
            narration:
                'Jonas schläft ein. Um 6:30 Uhr klingelt der Wecker, und er steht auf, obwohl die Nacht kurz war. So nimmt er genug Schlafdruck mit in den nächsten Abend.',
          ),
        ],
      ),
    ),
    KnowledgeSlide(
      title: 'Am Anfang kostet es Kraft',
      paragraphs: [
        // Quelle: AWMF 2025 (vorübergehender, teilweiser Schlafentzug).
        'Wenn du nachts aufstehst, schläfst du in den ersten Nächten vielleicht noch etwas weniger. Das gehört dazu und ist meist vorübergehend. Nimm dir in dieser Zeit weniger vor, und fahr nicht Auto, wenn du schläfrig bist.',
        'Vermeide möglichst, den Schlaf am Tag nachzuholen. Was du nachmittags schläfst, fehlt dir abends an Schlafdruck.',
        // Quelle: Edinger et al. 2021 (Stimuluskontrolle allein: bedingte
        // Empfehlung, niedrige Evidenz; KVT-I: starke Empfehlung).
        'Du musst dich auch nicht allein auf diese Regeln verlassen. Am besten belegt ist das ganze Training, also die Regeln zusammen mit dem Schlaffenster und den Werkzeugen aus den nächsten Modulen.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Die ersten Nächte können kürzer sein.',
            OwlLine(
              'Eines sage ich dir lieber gleich: Wenn du nachts aufstehst, schläfst du in den ersten Nächten vielleicht noch etwas weniger. Das gehört dazu und lässt meist wieder nach. Nimm dir in dieser Zeit weniger vor, und fahr nicht Auto, wenn du schläfrig bist.',
              mood: OwlMood.comforting,
            ),
          ),
          TalkSection(
            'Schlaf am Tag fehlt dir am Abend.',
            OwlLine(
              'Am nächsten Tag ist die Versuchung groß, den Schlaf nachzuholen. Versuch, das möglichst zu lassen. Was du nachmittags schläfst, fehlt dir abends an Schlafdruck. Wie du gut durch solche Tage kommst, schauen wir uns im nächsten Modul an.',
            ),
          ),
          TalkSection(
            'Es muss nicht jede Nacht klappen.',
            OwlLine(
              'Du musst das nicht perfekt machen. Bist du mal liegen geblieben, versuchst du es in der nächsten Nacht wieder. Und die Regeln sind nur ein Teil deines Trainings. Am besten wirken sie zusammen mit allem anderen, was du hier lernst.',
              mood: OwlMood.encouraging,
            ),
          ),
        ],
        simpler: OwlLine(
          'Am Anfang bist du vielleicht etwas müder. Das wird meist wieder besser. Schlaf möglichst nicht am Tag, und mach einfach weiter, auch wenn eine Nacht mal nicht klappt.',
        ),
      ),
      owl: OwlLine(
        'Es muss nicht jede Nacht klappen. Fang mit einer an.',
        mood: OwlMood.encouraging,
      ),
      ask: OwlAsk(
        prompt: OwlLine(
          'Was könnte dich nachts davon abhalten, aufzustehen?',
          mood: OwlMood.curious,
        ),
        choices: [
          OwlChoice(
            label: 'Im Bett ist es warm und gemütlich',
            reply: OwlLine(
              'Das geht vielen so. Leg dir Decke und Socken schon abends an deinen Platz. Und du musst nur den ersten Schritt schaffen: Füße auf den Boden.',
              mood: OwlMood.encouraging,
            ),
          ),
          OwlChoice(
            label: 'Die Angst, dann gar nicht mehr zu schlafen',
            reply: OwlLine(
              'Das verstehe ich gut. Liegen zu bleiben fühlt sich sicherer an. Aber wach liegst du dann auch, nur mit mehr Ärger. Und jede wache Stunde baut Schlafdruck auf, der dir in der nächsten Nacht hilft.',
              mood: OwlMood.comforting,
            ),
          ),
          OwlChoice(
            label: 'Ich möchte niemanden wecken',
            reply: OwlLine(
              'Sprich am Tag darüber, was du vorhast. Oft macht es dem anderen weniger aus, als man denkt. Mit vorbereitetem Platz und Nachtlicht bist du auch schnell und leise draußen.',
              mood: OwlMood.encouraging,
            ),
          ),
        ],
      ),
    ),
    KnowledgeSlide(
      title: 'Verlockende Abkürzungen',
      paragraphs: [
        'Mitten in der Nacht klingt manches vernünftig, was den Schlaf später stört. Drei Auswege kennen fast alle: liegen bleiben und es weiter versuchen, aufs Handy schauen oder ein Glas Wein trinken.',
        'Wer liegen bleibt und sich anstrengt, wird meist wacher, denn Schlaf lässt sich nicht erzwingen. Wer im Bett aufs Handy schaut, übt wieder, dort wach zu sein.',
        // Quelle: Ebrahim et al. 2013: Alkohol verkürzt das Einschlafen und
        // stört die zweite Nachthälfte.
        'Alkohol kann das Einschlafen erleichtern, stört aber oft die zweite Nachthälfte. Man wacht dann häufiger auf.',
      ],
      talk: SlideTalk(
        sections: [
          TalkSection(
            'Schlaf lässt sich nicht erzwingen.',
            OwlLine(
              'Nachts klingt vieles vernünftig, was den Schlaf später stört. Zum Beispiel: Ich bleibe jetzt einfach liegen und versuche es weiter. Nur lässt sich Schlaf nicht erzwingen. Je mehr du dich anstrengst, desto wacher wirst du meist.',
              mood: OwlMood.thinking,
            ),
          ),
          TalkSection(
            'Das Handy im Bett übt Wachsein.',
            OwlLine(
              'Oder das Handy. Ein bisschen schauen, bis die Augen zufallen, das klingt harmlos. Aber damit übst du wieder, im Bett wach zu sein. Und oft findest du etwas, das dich noch länger wach hält.',
            ),
          ),
          TalkSection(
            'Alkohol stört die zweite Nachthälfte.',
            OwlLine(
              'Und dann gibt es noch das Glas Wein. Damit schläft man oft schneller ein. In der zweiten Nachthälfte wird der Schlaf aber unruhiger, und man wacht häufiger auf.',
            ),
          ),
          TalkSection(
            'Was würdest du Jonas raten?',
            OwlLine(
              'Jonas kennt alle drei Auswege. Überleg mal, was ihm in dieser Nacht am meisten hilft. Du kannst auch mehrere Antworten ausprobieren und schauen, was dann passiert.',
              mood: OwlMood.curious,
            ),
          ),
        ],
        simpler: OwlLine(
          'Liegen bleiben, Handy oder Wein klingen nachts verlockend. Auf Dauer machen sie den Schlaf schlechter. Besser ist: aufstehen, etwas Ruhiges tun und schläfrig zurück ins Bett.',
        ),
      ),
      owl: OwlLine(
        'Frag dich bei jeder Möglichkeit: Was lernt mein Kopf dabei über mein Bett?',
        mood: OwlMood.thinking,
      ),
      activity: DecisionActivity(
        title: 'Jonas liegt wach',
        instruction: 'Wähle, was Jonas in dieser Nacht am meisten hilft.',
        learningGoal:
            'Du kannst erklären, warum Aufstehen mehr hilft als Liegenbleiben, Handy oder Alkohol.',
        hint:
            'Frag dich bei jeder Antwort: Was lernt Jonas’ Kopf dabei, und wie geht die Nacht weiter?',
        situation:
            'Es ist mitten in der Nacht. Jonas ist aufgewacht und liegt nach seinem Gefühl schon eine ganze Weile wach. Schläfrig ist er nicht.',
        steps: [
          DecisionStep(
            prompt: 'Was hilft Jonas am meisten?',
            options: [
              DecisionOption(
                text: 'Liegen bleiben und sich aufs Einschlafen konzentrieren',
                consequence:
                    'Jonas prüft alle paar Minuten, ob er schon schläft, und wird dabei immer wacher. Sein Kopf lernt wieder: Im Bett liege ich wach.',
              ),
              DecisionOption(
                text: 'Im Bett aufs Handy schauen, bis er schläfrig wird',
                consequence:
                    'Eigentlich wollte er nur kurz das Wetter nachsehen, dann liest er eine Mail aus dem Büro. Jetzt ist er wach, und sein Bett ist wieder ein Ort für alles Mögliche.',
              ),
              DecisionOption(
                text:
                    'Aufstehen, im Sessel ein Hörbuch hören und schläfrig zurückgehen',
                consequence:
                    'Jonas liegt nicht länger wach im Bett, und der Druck lässt nach. Als ihm die Augen zufallen, geht er zurück. Wie lange das dauert, ist jede Nacht anders.',
                isRecommended: true,
                mood: OwlMood.pleased,
              ),
              DecisionOption(
                text: 'Ein Glas Wein trinken, um schneller einzuschlafen',
                consequence:
                    'Vielleicht schläft Jonas damit schneller ein. Dafür wird der Rest der Nacht unruhiger. Und wenn er sich daran gewöhnt, braucht er den Wein irgendwann, um überhaupt einzuschlafen.',
              ),
            ],
          ),
        ],
      ),
    ),
  ],
  questions: [
    KnowledgeQuestion(
      prompt:
          'Deine Zubettgehzeit ist erreicht. Du bist erschöpft, aber deine Gedanken kreisen. Was passt?',
      options: [
        QuizOption(
          text: 'Ins Bett gehen, weil du müde bist',
          feedback:
              'Müde ist noch nicht schläfrig. Mit kreisenden Gedanken liegst du im Bett wahrscheinlich wach.',
        ),
        QuizOption(
          text: 'Noch etwas Ruhiges tun, bis dir die Augen zufallen',
          feedback:
              'Deine Zubettgehzeit ist die früheste Zeit, keine Pflicht. Ins Bett gehst du erst, wenn du schläfrig bist.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'Im Bett lesen, bis du schläfrig wirst',
          feedback:
              'Lesen ist eine gute Idee, nur besser im Sessel. So bleibt das Bett der Ort, an dem du schläfst.',
        ),
      ],
    ),
    KnowledgeQuestion(
      prompt: 'Du liegst nachts wach. Woran merkst du, dass es Zeit ist aufzustehen?',
      options: [
        QuizOption(
          text: 'Am Wecker: Genau nach 15 Minuten',
          feedback:
              'Die Viertelstunde ist nur ein Richtwert. Der Blick auf die Uhr macht eher wacher.',
        ),
        QuizOption(
          text: 'An deinem Gefühl: Es dauert schon länger, oder du ärgerst dich',
          feedback:
              'Eine grobe Schätzung genügt. Und wenn du dich ärgerst, darfst du auch früher aufstehen.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'Gar nicht, Liegenbleiben ist wenigstens erholsam',
          feedback:
              'Das denken viele. Langes Wachliegen stärkt aber die Verbindung zwischen Bett und Wachsein.',
        ),
      ],
    ),
    KnowledgeQuestion(
      prompt:
          'Seit du nachts aufstehst, waren ein paar Nächte kürzer als vorher. Wie gehst du damit um?',
      options: [
        QuizOption(
          text: 'Weitermachen, weil das am Anfang vorkommen kann',
          feedback:
              'Das lässt meist wieder nach. Wirst du tagsüber sehr schläfrig, fahr nicht Auto und sprich mit deiner Ärztin oder deinem Arzt.',
          isCorrect: true,
          mood: OwlMood.pleased,
        ),
        QuizOption(
          text: 'Aufhören, weil es bei dir nicht wirkt',
          feedback:
              'Nach ein paar Nächten lässt sich das noch nicht sagen. Im Wochen-Check-in schauen wir gemeinsam darauf.',
        ),
        QuizOption(
          text: 'Morgens länger liegen bleiben, um Schlaf nachzuholen',
          feedback:
              'Das liegt nahe, senkt aber den Schlafdruck für den nächsten Abend. Die feste Aufstehzeit hilft dir mehr.',
        ),
      ],
    ),
  ],
  dailyTask: DailyTask(
    title: 'Deinen Platz einrichten',
    instruction:
        'Such dir heute einen Platz außerhalb des Betts aus. Leg dir eine Decke und etwas Ruhiges für die Nacht bereit. Handy und Uhr kommen weg vom Bett.',
  ),
  takeaways: [
    'Geh erst ins Bett, wenn dir die Augen zufallen. Müde allein reicht nicht.',
    'Dein Bett ist nur für Schlaf und Sex da. Alles andere bekommt einen anderen Platz.',
    'Liegst du lange wach, steh auf, tu etwas Ruhiges und geh schläfrig zurück ins Bett.',
    'Am Anfang können die Nächte kürzer sein. Es muss nicht jede Nacht klappen.',
  ],
  sources: [awmf2025, edinger2021, shen2006, ebrahim2013],
);
