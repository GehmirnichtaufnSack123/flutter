import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:schlaf_tracker/app_theme.dart';
import 'package:schlaf_tracker/knowledge/course_session.dart';
import 'package:schlaf_tracker/knowledge/knowledge_model.dart';
import 'package:schlaf_tracker/knowledge/module_player.dart';
import 'package:schlaf_tracker/knowledge/modules/m1_welcome_module.dart';
import 'package:schlaf_tracker/knowledge/modules/m2_diary_module.dart';
import 'package:schlaf_tracker/knowledge/owl_avatar.dart';
import 'package:schlaf_tracker/knowledge/owl_voice.dart';
import 'package:schlaf_tracker/knowledge/safety_texts.dart';

/// Hält fest, was Elli sagen soll, ohne die Sprachausgabe anzusprechen.
class _FakeVoice extends OwlVoice {
  final List<String> spoken = [];
  int stops = 0;

  @override
  Future<void> speak(String text, {List<String>? parts}) async =>
      spoken.add(text);

  @override
  Future<void> stop() async => stops++;
}

/// Ein Modul ohne Vortrag: Hier führt die Sprechblase durch die Folien.
const _bubbleModule = KnowledgeModule(
  id: 'test-bubbles',
  title: 'Sprechblasen',
  subtitle: '',
  estimatedMinutes: 1,
  slides: [
    KnowledgeSlide(
      title: 'Eins',
      paragraphs: ['Text eins.'],
      owl: OwlLine(
        'Bisher hast du {nightCount} eingetragen.',
        mood: OwlMood.pleased,
        fallback: OwlLine('Ab morgen füllt es sich.', mood: OwlMood.pleased),
        simpler: OwlLine('Kurz gesagt: eintragen.'),
      ),
    ),
    KnowledgeSlide(
      title: 'Zwei',
      paragraphs: ['Text zwei.'],
      owl: OwlLine('Das ist die zweite Folie.'),
      activity: DecisionActivity(
        title: 'Übung',
        instruction: 'Wähle.',
        learningGoal: 'Ziel.',
        hint: 'Hier ist der Hinweis.',
        situation: 'Situation.',
        steps: [],
      ),
    ),
  ],
  questions: [],
  dailyTask: DailyTask(title: '', instruction: ''),
  takeaways: [],
  sources: [],
);

Future<void> _pumpPlayer(
  WidgetTester tester, {
  required KnowledgeModule module,
  required CourseSession session,
  required OwlVoice voice,
  DateTime Function()? clock,
  bool reduceMotion = false,
}) async {
  await tester.binding.setSurfaceSize(const Size(500, 1400));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MaterialApp(
      theme: buildSleepTheme(Brightness.light),
      home: MediaQuery(
        data: MediaQueryData(
          size: const Size(500, 1400),
          disableAnimations: reduceMotion,
        ),
        child: ModulePlayerPage(
          module: module,
          session: session,
          voice: voice,
          clock: clock ?? () => DateTime(2026, 12, 9, 10),
          onFinished: () async {},
        ),
      ),
    ),
  );
  await _settle(tester);
}

// Elli atmet dauerhaft, daher kein pumpAndSettle.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> _next(WidgetTester tester) async {
  final next = find.widgetWithText(FilledButton, 'Weiter');
  await tester.ensureVisible(next);
  await tester.tap(next);
  await _settle(tester);
}

Future<void> _tapText(WidgetTester tester, String text) async {
  final finder = find.text(text);
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await _settle(tester);
}

OwlMood _avatarMood(WidgetTester tester) =>
    tester.widget<OwlAvatar>(find.byType(OwlAvatar).first).mood;

void main() {
  group('Vorlesen', () {
    testWidgets('ist aus, bis man in M1 zustimmt', (tester) async {
      final voice = _FakeVoice();
      final session = MemoryCourseSession();
      await _pumpPlayer(tester, module: welcomeModule, session: session, voice: voice);

      expect(find.textContaining('Hallo, ich bin Elli'), findsOneWidget);
      expect(voice.spoken, isEmpty);

      await _tapText(tester, 'Ja, bitte vorlesen (empfohlen)');

      expect(session.readAloud, isTrue);
      // Elli beginnt gleich mit ihrem Vortrag; die Frage ist erledigt.
      expect(voice.spoken.single, startsWith('Hallo, ich bin Elli. Schön'));
      expect(find.text('Nein, ich lese selbst'), findsNothing);
    });

    testWidgets('stoppt beim Blättern und liest die nächste Seite vor', (tester) async {
      final voice = _FakeVoice();
      final session = MemoryCourseSession(readAloud: true);
      await _pumpPlayer(tester, module: _bubbleModule, session: session, voice: voice);

      expect(voice.spoken.single, startsWith('Ab morgen füllt es sich'));
      final stopsBefore = voice.stops;

      await _next(tester);

      expect(voice.stops, greaterThan(stopsBefore));
      expect(voice.spoken.last, startsWith('Das ist die zweite Folie'));
    });

    testWidgets('Ablehnen lässt Elli beim Text', (tester) async {
      final voice = _FakeVoice();
      final session = MemoryCourseSession();
      await _pumpPlayer(tester, module: welcomeModule, session: session, voice: voice);

      await _tapText(tester, 'Nein, ich lese selbst');

      expect(session.readAloud, isFalse);
      expect(voice.spoken, isEmpty);
      expect(find.textContaining('alles zum Lesen'), findsOneWidget);
    });

    testWidgets('Lautsprecher-Knopf schaltet um', (tester) async {
      final voice = _FakeVoice();
      final session = MemoryCourseSession();
      await _pumpPlayer(tester, module: _bubbleModule, session: session, voice: voice);

      await tester.tap(find.byTooltip('Vorlesen einschalten'));
      await _settle(tester);

      expect(session.readAloud, isTrue);
      // Ohne eigene Daten liest Elli den Ersatztext vor.
      expect(voice.spoken.single, contains('Ab morgen füllt es sich'));
      expect(find.byTooltip('Vorlesen ausschalten'), findsOneWidget);
    });

    testWidgets('liest eigene Daten in aussprechbarer Form vor', (tester) async {
      final voice = _FakeVoice();
      final session = MemoryCourseSession(
        readAloud: true,
        data: const CourseDataContext({
          'nightCount': (text: '1 Nacht', spoken: 'eine Nacht'),
        }),
      );
      await _pumpPlayer(tester, module: _bubbleModule, session: session, voice: voice);

      expect(find.textContaining('Bisher hast du 1 Nacht eingetragen.'), findsOneWidget);
      expect(voice.spoken.single, contains('Bisher hast du eine Nacht eingetragen.'));
    });
  });

  group('Elli reagiert', () {
    testWidgets('„Erklär\'s mir einfacher“ zeigt die einfache Fassung', (tester) async {
      await _pumpPlayer(
        tester,
        module: _bubbleModule,
        session: MemoryCourseSession(),
        voice: _FakeVoice(),
      );

      await _tapText(tester, 'Erklär\'s mir einfacher');

      expect(find.textContaining('Kurz gesagt:'), findsOneWidget);
      expect(find.text('Ausblenden'), findsOneWidget);
    });

    testWidgets('Antippen von Elli öffnet den Hinweis zur Übung', (tester) async {
      await _pumpPlayer(
        tester,
        module: _bubbleModule,
        session: MemoryCourseSession(),
        voice: _FakeVoice(),
      );
      await _next(tester);

      await tester.tap(find.bySemanticsLabel('Elli antippen: Hinweis zur Übung'));
      await _settle(tester);

      expect(find.textContaining('Hier ist der Hinweis'), findsOneWidget);
    });

    testWidgets('abends wirkt Elli in ruhigen Momenten schläfrig', (tester) async {
      await _pumpPlayer(
        tester,
        module: _bubbleModule,
        session: MemoryCourseSession(),
        voice: _FakeVoice(),
        clock: () => DateTime(2026, 12, 9, 22, 30),
      );
      // Folie 1 ist erfreut, Folie 2 ruhig.
      expect(_avatarMood(tester), OwlMood.pleased);

      await _next(tester);

      expect(_avatarMood(tester), OwlMood.sleepy);
    });
  });

  group('Übungen in M1 und M2', () {
    testWidgets('Anamnese speichert, erklärt und führt zum Schwerpunkt', (tester) async {
      final session = MemoryCourseSession();
      await _pumpPlayer(tester, module: welcomeModule, session: session, voice: _FakeVoice());
      for (var i = 0; i < 4; i++) {
        await _next(tester);
      }
      expect(find.text('Frage 1 von 6'), findsOneWidget);

      await _tapText(tester, 'Mein Kopf kommt nicht zur Ruhe');

      expect(session.profileSelection(ProfileKind.nightTypes), ['racing-thoughts']);
      expect(find.textContaining('In Modul 8 übst du'), findsOneWidget);

      await _tapText(tester, 'Nächste Frage');
      // Einzelauswahl: Die zweite Antwort ersetzt die erste.
      await _tapText(tester, 'Seit Jahren');
      await _tapText(tester, 'Seit drei Monaten oder länger');
      expect(session.profileSelection(ProfileKind.since), ['months']);
      await _tapText(tester, 'Nächste Frage');
      await _tapText(tester, 'Frage überspringen');

      // „Tagsüber geht es mir gut“ schließt die anderen Antworten aus.
      await _tapText(tester, 'Ich bin oft erschöpft');
      await _tapText(tester, 'Tagsüber geht es mir gut');
      expect(session.profileSelection(ProfileKind.daytime), ['fine']);
      await _tapText(tester, 'Ich bin oft erschöpft');
      expect(session.profileSelection(ProfileKind.daytime), ['tired']);
      await _tapText(tester, 'Nächste Frage');
      await _tapText(tester, 'Frage überspringen');
      await _tapText(tester, 'Frage überspringen');
      expect(find.text('Danke für deine Antworten'), findsOneWidget);
      expect(find.text('Übersprungen'), findsNWidgets(3));

      await _next(tester);
      await _next(tester);
      expect(find.text('Deine Schwerpunkte'), findsOneWidget);
      expect(find.text('Ruhe im Kopf'), findsOneWidget);
      expect(find.text('Besser durch den Tag'), findsOneWidget);
    });

    testWidgets('Maras Wochen zeigt eine Station nach der anderen', (tester) async {
      final semantics = tester.ensureSemantics();
      await _pumpPlayer(
        tester,
        module: welcomeModule,
        session: MemoryCourseSession(),
        voice: _FakeVoice(),
      );
      await _next(tester);
      await _next(tester);

      expect(find.bySemanticsLabel(RegExp('Vorher: .*6 Std Schlaf, 3 Std wach')), findsOneWidget);
      expect(find.text('Woche 1'), findsNothing);
      for (final label in ['Woche 1', 'Woche 3', 'Später']) {
        await _tapText(tester, 'Weiter zu: $label');
        expect(find.text(label), findsOneWidget);
      }
      // Die früheren Nächte bleiben zum Vergleichen stehen.
      expect(find.text('Vorher'), findsOneWidget);
      await _tapText(tester, 'Noch einmal von vorn');
      expect(find.text('Später'), findsNothing);
      semantics.dispose();
    });

    testWidgets('Sicherheitscheck zeigt bei der Krisenfrage sofort Hilfe', (tester) async {
      await _pumpPlayer(
        tester,
        module: welcomeModule,
        session: MemoryCourseSession(),
        voice: _FakeVoice(),
      );
      for (var i = 0; i < 5; i++) {
        await _next(tester);
      }
      expect(find.text('Warnzeichen'), findsOneWidget);
      expect(find.text(crisisNotice), findsNothing);

      final yes = find.widgetWithText(ChoiceChip, 'Ja').last;
      await tester.ensureVisible(yes);
      await tester.tap(yes);
      await _settle(tester);

      expect(find.text(crisisNotice), findsOneWidget);
    });

    testWidgets('Probe-Eintrag rechnet live mit', (tester) async {
      await _pumpPlayer(
        tester,
        module: diaryModule,
        session: MemoryCourseSession(),
        voice: _FakeVoice(),
      );
      await _next(tester);
      await _next(tester);
      expect(find.text('76 %'), findsOneWidget);

      // Später aufstehen: mehr Bettzeit, gleicher Schlaf.
      final later = find.byTooltip('Aufgestanden: 15 Minuten später');
      await tester.ensureVisible(later);
      await tester.tap(later);
      await _settle(tester);

      expect(find.text('74 %'), findsOneWidget);
      expect(find.textContaining('nach dem Aufwachen 45 Min'), findsOneWidget);
    });
  });

  testWidgets('mit „Bewegung reduzieren“ bleibt Elli ruhig und alles bedienbar', (
    tester,
  ) async {
    final voice = _FakeVoice();
    final session = MemoryCourseSession();
    await _pumpPlayer(
      tester,
      module: welcomeModule,
      session: session,
      voice: voice,
      reduceMotion: true,
    );

    await _tapText(tester, 'Ja, bitte vorlesen (empfohlen)');
    for (var i = 0; i < 5; i++) {
      await _next(tester);
    }
    final no = find.widgetWithText(ChoiceChip, 'Nein');
    for (var i = 0; i < no.evaluate().length; i++) {
      await tester.ensureVisible(no.at(i));
      await tester.tap(no.at(i));
      await _settle(tester);
    }

    expect(find.text('Gut, dass du hingeschaut hast'), findsOneWidget);
    expect(tester.takeException(), isNull);
    // Ohne Bewegung gibt es keine Endlos-Animation, die Seite kommt zur Ruhe.
    await tester.pumpAndSettle();
  });
}
