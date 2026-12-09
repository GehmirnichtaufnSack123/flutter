import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:schlaf_tracker/app_theme.dart';
import 'package:schlaf_tracker/knowledge/activity_view.dart';
import 'package:schlaf_tracker/knowledge/course_session.dart';
import 'package:schlaf_tracker/knowledge/knowledge_model.dart';
import 'package:schlaf_tracker/knowledge/sleep_window_diary.dart';
import 'package:schlaf_tracker/knowledge/activities/sleep_window_view.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  bool reduceMotion = false,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: buildSleepTheme(Brightness.light),
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduceMotion),
        child: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    ),
  );
}

const _loop = LoopActivity(
  title: 'Der Kreislauf',
  instruction: 'Öffne die Stationen und unterbrich den Kreislauf.',
  learningGoal: 'Lernziel der Testübung.',
  nodes: [
    LoopNode(label: 'Schlechte Nacht', explanation: 'Du schläfst wenig.'),
    LoopNode(label: 'Länger liegen', explanation: 'Du bleibst im Bett.'),
    LoopNode(label: 'Weniger Schlafdruck', explanation: 'Abends nicht müde.'),
  ],
  breaks: [
    LoopBreak(
      nodeIndex: 1,
      idea: 'Feste Aufstehzeit',
      explanation: 'Der Schlafdruck baut sich wieder auf.',
    ),
  ],
);

const _thought = ThoughtActivity(
  title: 'Gedanken prüfen',
  instruction: 'Wähle eine Fassung.',
  learningGoal: 'Lernziel der Testübung.',
  situation: 'Es ist 2 Uhr.',
  thought: 'Morgen geht gar nichts.',
  reframes: [
    ThoughtReframe(
      text: 'Ich muss sofort einschlafen.',
      explanation: 'Druck hält wach.',
      isHelpful: false,
    ),
    ThoughtReframe(
      text: 'Nach schlechten Nächten habe ich den Tag meist geschafft.',
      explanation: 'Das stützt sich auf Erfahrung.',
      isHelpful: true,
    ),
  ],
);

const _window = SleepWindowActivity(
  title: 'Schlaffenster',
  instruction: 'Verschiebe den Regler.',
  learningGoal: 'Lernziel der Testübung.',
  scenario: 'Mara liegt 9 Stunden im Bett und schläft 6 Stunden.',
  bedMinutes: 540,
  sleepMinutes: 360,
);

const _sort = SortActivity(
  title: 'Sortieren',
  instruction: 'Ordne zu.',
  learningGoal: 'Lernziel der Testübung.',
  items: [
    SortItem(
      label: 'Kaffee am Abend',
      category: SortCategory.hurts,
      explanation: 'Koffein wirkt lange nach.',
    ),
  ],
);

const _decision = DecisionActivity(
  title: 'Entscheiden',
  instruction: 'Wähle.',
  learningGoal: 'Lernziel der Testübung.',
  situation: 'Es ist 3 Uhr.',
  steps: [
    DecisionStep(
      prompt: 'Was tust du?',
      options: [
        DecisionOption(
          text: 'Aufstehen',
          consequence: 'Das Bett bleibt ein Ort für Schlaf.',
          isRecommended: true,
        ),
      ],
    ),
  ],
);

const _pressure = PressureActivity(
  title: 'Schlafdruck',
  instruction: 'Wähle.',
  learningGoal: 'Lernziel der Testübung.',
  scenario: 'Ein langer Tag.',
  groups: [
    ChoiceGroup(
      prompt: 'Nachmittags?',
      options: [
        ChoiceOption(
          text: 'Langes Nickerchen',
          effect: PressureChange.lowers,
          explanation: 'Das baut Schlafdruck ab.',
        ),
      ],
      answer: PressureChange.lowers,
    ),
  ],
);

const _hypnogram = HypnogramActivity(
  title: 'Eine Nacht',
  instruction: 'Sieh dir die Phasen an.',
  learningGoal: 'Lernziel der Testübung.',
  nightStages: [
    SleepStage.light,
    SleepStage.deep,
    SleepStage.rem,
    SleepStage.awake,
    SleepStage.light,
  ],
  stageNotes: [
    StageNote(
      stage: SleepStage.awake,
      title: 'Kurz wach',
      explanation: 'Kurze Wachphasen sind normal.',
    ),
  ],
);

void main() {
  group('Bewegung reduzieren', () {
    for (final (name, activity, tapLabel, expectedText) in [
      ('Sortieren', _sort as KnowledgeActivity, 'Stört meistens', 'Koffein wirkt lange nach.'),
      ('Entscheiden', _decision, 'Aufstehen', 'Das Bett bleibt ein Ort für Schlaf.'),
      ('Schlafdruck', _pressure, 'Langes Nickerchen', 'Das baut Schlafdruck ab.'),
      ('Schlafphasen', _hypnogram, 'Kurz wach', 'Kurze Wachphasen sind normal.'),
    ]) {
      testWidgets('$name zeigt Rückmeldung ohne Animation', (tester) async {
        await _pump(
          tester,
          ActivityView(activity: activity, session: _session, onCompleted: () {}),
          reduceMotion: true,
        );
        final target = find.text(tapLabel);
        await tester.ensureVisible(target);
        await tester.tap(target);
        await tester.pump();

        expect(tester.takeException(), isNull);
        expect(find.textContaining(expectedText), findsWidgets);
      });
    }
  });

  testWidgets('Kreislauf zeigt Erklärungen und meldet Abschluss beim Unterbrechen', (
    tester,
  ) async {
    var completed = 0;
    await _pump(
      tester,
      ActivityView(activity: _loop, session: _session, onCompleted: () => completed++),
    );

    expect(find.text('Du bleibst im Bett.'), findsNothing);
    await tester.tap(find.text('Länger liegen'));
    await tester.pumpAndSettle();
    expect(find.text('Du bleibst im Bett.'), findsOneWidget);
    expect(completed, 0);

    await tester.tap(find.text('Feste Aufstehzeit'));
    await tester.pumpAndSettle();
    expect(find.text('Unterbrochen bei: Länger liegen'), findsOneWidget);
    expect(find.text('Der Schlafdruck baut sich wieder auf.'), findsOneWidget);
    expect(completed, 1);
  });

  testWidgets('Kreislauf funktioniert mit reduzierter Bewegung', (
    tester,
  ) async {
    await _pump(
      tester,
      ActivityView(activity: _loop, session: _session, onCompleted: () {}),
      reduceMotion: true,
    );
    await tester.tap(find.text('Schlechte Nacht'));
    await tester.pump();
    await tester.tap(find.text('Feste Aufstehzeit'));
    await tester.pump();
    expect(find.text('Du schläfst wenig.'), findsOneWidget);
    expect(find.text('Unterbrochen bei: Länger liegen'), findsOneWidget);
  });

  testWidgets('Gedankenübung ist erst mit einer hilfreichen Fassung abgeschlossen', (
    tester,
  ) async {
    var completed = 0;
    await _pump(
      tester,
      ActivityView(activity: _thought, session: _session, onCompleted: () => completed++),
      reduceMotion: true,
    );

    await tester.tap(find.text('Ich muss sofort einschlafen.'));
    await tester.pump();
    expect(find.text('Hält das Grübeln eher am Laufen'), findsOneWidget);
    expect(completed, 0);

    await tester.tap(
      find.text('Nach schlechten Nächten habe ich den Tag meist geschafft.'),
    );
    await tester.pump();
    expect(find.text('Hilfreichere Sicht'), findsOneWidget);
    expect(completed, 1);
  });

  testWidgets('Schlaffenster rechnet die Effizienz live und nie unter 5 Stunden', (
    tester,
  ) async {
    var completed = 0;
    await _pump(
      tester,
      ActivityView(activity: _window, session: _session, onCompleted: () => completed++),
      reduceMotion: true,
    );

    expect(find.textContaining('Schlafeffizienz: 67 %'), findsOneWidget);
    expect(find.textContaining('wäre 6 Std'), findsOneWidget);

    final slider = tester.widget<Slider>(find.byType(Slider));
    expect(slider.min, 300);
    slider.onChanged!(360);
    await tester.pump();
    expect(find.textContaining('Schlafeffizienz: 100 %'), findsOneWidget);
    expect(completed, 1);
  });

  testWidgets('Schlaffenster kann die eigenen Nächte zeigen', (tester) async {
    await _pump(
      tester,
      SleepWindowActivityView(
        activity: _window,
        onCompleted: () {},
        diary: const SleepWindowDiary(
          nights: 7,
          averageBedMinutes: 480,
          averageSleepMinutes: 400,
        ),
      ),
      reduceMotion: true,
    );

    expect(find.textContaining('In deinen letzten 7 Nächten'), findsOneWidget);
    expect(find.textContaining('Schlafeffizienz: 83 %'), findsOneWidget);

    await tester.tap(find.text('Beispiel'));
    await tester.pump();
    expect(find.textContaining('Mara liegt 9 Stunden'), findsOneWidget);
  });
}

final _session = MemoryCourseSession();
