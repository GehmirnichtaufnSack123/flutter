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
  Future<void> speak(String text) async => spoken.add(text);

  @override
  Future<void> stop() async => stops++;
}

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

      await _tapText(tester, 'Ja, bitte vorlesen');

      expect(session.readAloud, isTrue);
      expect(voice.spoken.single, contains('Ich lese ab jetzt vor'));
      // Ellis Antwort steht auch als Text da.
      expect(find.textContaining('Ich lese ab jetzt vor'), findsOneWidget);
    });

    testWidgets('stoppt beim Blättern und liest die nächste Seite vor', (tester) async {
      final voice = _FakeVoice();
      final session = MemoryCourseSession(readAloud: true);
      await _pumpPlayer(tester, module: welcomeModule, session: session, voice: voice);

      expect(voice.spoken.single, startsWith('Hallo, ich bin Elli'));
      final stopsBefore = voice.stops;

      await _next(tester);

      expect(voice.stops, greaterThan(stopsBefore));
      expect(voice.spoken.last, startsWith('Der Kurs geht in deinem Tempo'));
    });

    testWidgets('Ablehnen hält Elli an und bleibt beim Text', (tester) async {
      final voice = _FakeVoice();
      final session = MemoryCourseSession(readAloud: true);
      await _pumpPlayer(tester, module: welcomeModule, session: session, voice: voice);
      final spokenBefore = voice.spoken.length;

      await _tapText(tester, 'Nein, ich lese selbst');

      expect(session.readAloud, isFalse);
      expect(voice.spoken, hasLength(spokenBefore));
      expect(find.text('In Ordnung. Ich bleibe beim Text.'), findsOneWidget);
    });

    testWidgets('Lautsprecher-Knopf schaltet um', (tester) async {
      final voice = _FakeVoice();
      final session = MemoryCourseSession();
      await _pumpPlayer(tester, module: diaryModule, session: session, voice: voice);

      await tester.tap(find.byTooltip('Vorlesen einschalten'));
      await _settle(tester);

      expect(session.readAloud, isTrue);
      // Ohne eigene Daten liest Elli den Ersatztext vor.
      expect(voice.spoken.single, contains('Ab morgen früh füllt es sich'));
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
      await _pumpPlayer(tester, module: diaryModule, session: session, voice: voice);

      expect(find.textContaining('Bisher hast du 1 Nacht eingetragen.'), findsOneWidget);
      expect(voice.spoken.single, contains('Bisher hast du eine Nacht eingetragen.'));
    });
  });

  group('Elli reagiert', () {
    testWidgets('„Erklär\'s mir einfacher“ zeigt die einfache Fassung', (tester) async {
      await _pumpPlayer(
        tester,
        module: welcomeModule,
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
        module: diaryModule,
        session: MemoryCourseSession(),
        voice: _FakeVoice(),
      );
      await _next(tester);

      await tester.tap(find.bySemanticsLabel('Elli antippen: Erklär\'s mir einfacher'));
      await _settle(tester);

      expect(find.textContaining('Morgens grob schätzen'), findsOneWidget);
    });

    testWidgets('abends wirkt Elli in ruhigen Momenten schläfrig', (tester) async {
      await _pumpPlayer(
        tester,
        module: welcomeModule,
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
    testWidgets('Nachttyp wird gespeichert und erklärt', (tester) async {
      final session = MemoryCourseSession();
      await _pumpPlayer(tester, module: welcomeModule, session: session, voice: _FakeVoice());
      await _next(tester);
      await _next(tester);

      await _tapText(tester, 'Mein Kopf kommt nicht zur Ruhe');

      expect(session.profileSelection(ProfileKind.nightTypes), ['racing-thoughts']);
      expect(find.textContaining('In Modul 8 übst du'), findsOneWidget);
    });

    testWidgets('Sicherheitscheck zeigt bei der Krisenfrage sofort Hilfe', (tester) async {
      await _pumpPlayer(
        tester,
        module: welcomeModule,
        session: MemoryCourseSession(),
        voice: _FakeVoice(),
      );
      for (var i = 0; i < 4; i++) {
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

    await _tapText(tester, 'Ja, bitte vorlesen');
    for (var i = 0; i < 4; i++) {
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
