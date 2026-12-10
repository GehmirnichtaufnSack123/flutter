import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:schlaf_tracker/app_theme.dart';
import 'package:schlaf_tracker/knowledge/course_session.dart';
import 'package:schlaf_tracker/knowledge/knowledge_model.dart';
import 'package:schlaf_tracker/knowledge/module_player.dart';
import 'package:schlaf_tracker/knowledge/modules/m1_welcome_module.dart';
import 'package:schlaf_tracker/knowledge/modules/m2_diary_module.dart';
import 'package:schlaf_tracker/knowledge/modules/m3_how_sleep_works_module.dart';
import 'package:schlaf_tracker/knowledge/modules/m4_why_it_persists_module.dart';
import 'package:schlaf_tracker/knowledge/modules/m5_sleep_window_module.dart';
import 'package:schlaf_tracker/knowledge/modules/m6_bed_and_sleep_module.dart';
import 'package:schlaf_tracker/knowledge/modules/m7_difficult_days_module.dart';
import 'package:schlaf_tracker/knowledge/modules/m8_thoughts_module.dart';
import 'package:schlaf_tracker/knowledge/modules/m9_wind_down_module.dart';
import 'package:schlaf_tracker/knowledge/modules/m10_habits_module.dart';
import 'package:schlaf_tracker/knowledge/modules/m11_staying_on_track_module.dart';
import 'package:schlaf_tracker/knowledge/modules/m12_my_path_module.dart';
import 'package:schlaf_tracker/knowledge/owl_voice.dart';
import 'package:schlaf_tracker/knowledge/talk_player.dart';

/// Eine Stimme, deren Sätze der Test selbst beendet.
class _StepVoice extends OwlVoice {
  final List<String> spoken = [];
  Completer<bool>? _open;

  @override
  Future<bool> speakToEnd(String text, {List<String>? parts}) {
    _finish(false);
    spoken.add(text);
    return (_open = Completer<bool>()).future;
  }

  @override
  Future<void> speak(String text, {List<String>? parts}) async {
    _finish(false);
    spoken.add(text);
  }

  @override
  Future<void> stop() async => _finish(false);

  void done() => _finish(true);

  void noVoice() {
    available.value = false;
    _finish(false);
  }

  void _finish(bool finished) {
    final open = _open;
    _open = null;
    open?.complete(finished);
  }
}

ResolvedOwlLine _line(String text) =>
    ResolvedOwlLine(text: text, spoken: text, mood: OwlMood.calm);

const _first = 'Zwei Kräfte entscheiden, ob du einschläfst.';
const _second = 'Schlafdruck: Er wächst, solange du wach bist.';

Future<void> _pump(
  WidgetTester tester,
  OwlVoice voice,
  CourseSession session, {
  Size size = const Size(500, 1400),
  double textScale = 1,
  bool screenReader = false,
}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MaterialApp(
      theme: buildSleepTheme(Brightness.light),
      home: MediaQuery(
        data: MediaQueryData(
          size: size,
          disableAnimations: true,
          accessibleNavigation: screenReader,
          textScaler: TextScaler.linear(textScale),
        ),
        child: ModulePlayerPage(
          module: howSleepWorksModule,
          session: session,
          voice: voice,
          clock: () => DateTime(2026, 12, 9, 10),
          onFinished: () async {},
        ),
      ),
    ),
  );
  await tester.pump();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await tester.pump();
  await tester.pump();
}

void main() {
  group('Ablauf des Vortrags', () {
    testWidgets('spricht Abschnitte nacheinander und bleibt am Ende stehen', (
      tester,
    ) async {
      final voice = _StepVoice();
      final player = TalkPlayer(
        voice: voice,
        sections: [_line('Eins.'), _line('Zwei.')],
      );
      player.play();
      expect(voice.spoken, ['Eins.']);

      voice.done();
      await tester.pump();
      expect(voice.spoken, ['Eins.']);
      await tester.pump(const Duration(milliseconds: 700));
      expect(voice.spoken, ['Eins.', 'Zwei.']);

      voice.done();
      await tester.pump(const Duration(seconds: 5));
      expect(player.status, TalkStatus.finished);
      expect(voice.spoken, hasLength(2));

      player.play();
      expect(voice.spoken.last, 'Eins.');
      player.dispose();
    });

    testWidgets('Pause hält an, Weiterhören beginnt den Abschnitt neu', (
      tester,
    ) async {
      final voice = _StepVoice();
      final player = TalkPlayer(
        voice: voice,
        sections: [_line('Eins.'), _line('Zwei.')],
      );
      player.play();
      voice.done();
      await tester.pump();

      // Pause genau in der Atempause: Es geht nicht von selbst weiter.
      player.pause();
      await tester.pump(const Duration(seconds: 2));
      expect(player.status, TalkStatus.paused);
      expect(voice.spoken, ['Eins.']);

      player.play();
      expect(voice.spoken, ['Eins.', 'Eins.']);
      player.dispose();
    });
  });

  group('Vortrag in M3', () {
    testWidgets('zeigt beim Zuhören die Kernaussage statt des Textes', (
      tester,
    ) async {
      final voice = _StepVoice();
      await _pump(tester, voice, MemoryCourseSession(readAloud: true));

      expect(voice.spoken.single, startsWith('Lass uns in Ruhe anschauen'));
      expect(find.text(_first), findsOneWidget);
      expect(find.textContaining('Zwei-Prozess-Modell'), findsNothing);

      voice.done();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      expect(find.text(_second), findsOneWidget);
      expect(find.text('Abschnitt 2 von 4'), findsOneWidget);
    });

    testWidgets('Pause, Wiederholen und einfachere Erklärung', (tester) async {
      final voice = _StepVoice();
      await _pump(tester, voice, MemoryCourseSession(readAloud: true));

      await _tap(tester, find.byTooltip('Pause'));
      expect(find.byTooltip('Anhören'), findsOneWidget);
      await _tap(tester, find.byTooltip('Abschnitt wiederholen'));
      expect(voice.spoken, hasLength(2));

      await _tap(tester, find.text("Erklär's mir einfacher"));
      expect(voice.spoken.last, startsWith('Je länger du wach bist'));
      expect(find.textContaining('Je länger du wach bist'), findsOneWidget);

      await _tap(tester, find.text('Zurück zum Vortrag'));
      expect(find.text(_first), findsOneWidget);
    });

    testWidgets('Lesen und Anhören lassen sich umschalten', (tester) async {
      final voice = _StepVoice();
      final session = MemoryCourseSession(readAloud: true);
      await _pump(tester, voice, session);

      await _tap(tester, find.text('Lieber lesen'));
      expect(session.readAloud, isFalse);
      expect(find.textContaining('Zwei-Prozess-Modell'), findsOneWidget);
      final spoken = voice.spoken.length;
      await _tap(tester, find.text("Erklär's mir einfacher"));
      expect(find.textContaining('Je länger du wach bist'), findsWidgets);
      expect(voice.spoken, hasLength(spoken));

      await _tap(tester, find.text('Lieber anhören'));
      expect(session.readAloud, isTrue);
      expect(voice.spoken, hasLength(spoken + 1));
    });

    testWidgets('ohne Stimme erscheint der volle Text', (tester) async {
      final voice = _StepVoice();
      await _pump(tester, voice, MemoryCourseSession(readAloud: true));
      voice.noVoice();
      await tester.pump();
      await tester.pump();

      expect(find.textContaining('Zwei-Prozess-Modell'), findsOneWidget);
      expect(find.textContaining('keine deutsche Stimme'), findsOneWidget);
    });

    testWidgets('mit Screenreader startet Elli nicht von selbst', (
      tester,
    ) async {
      final voice = _StepVoice();
      final semantics = tester.ensureSemantics();
      await _pump(
        tester,
        voice,
        MemoryCourseSession(readAloud: true),
        screenReader: true,
      );

      expect(voice.spoken, isEmpty);
      expect(
        find.bySemanticsLabel(RegExp('Elli sagt: Lass uns in Ruhe')),
        findsOneWidget,
      );
      semantics.dispose();
    });

    testWidgets('jede Folie passt mit großer Schrift auf ein kleines Telefon', (
      tester,
    ) async {
      final voice = _StepVoice();
      await _pump(
        tester,
        voice,
        MemoryCourseSession(readAloud: true),
        size: const Size(360, 780),
        textScale: 2,
      );
      for (var i = 0; i < howSleepWorksModule.slides.length; i++) {
        expect(tester.takeException(), isNull);
        expect(find.text(howSleepWorksModule.slides[i].title), findsOneWidget);
        await _tap(tester, find.widgetWithText(FilledButton, 'Weiter'));
      }
      expect(tester.takeException(), isNull);
    });
  });

  for (final module in [
    welcomeModule,
    diaryModule,
    howSleepWorksModule,
    whyItPersistsModule,
    sleepWindowModule,
    bedAndSleepModule,
    difficultDaysModule,
    thoughtsModule,
    windDownModule,
    habitsModule,
    stayingOnTrackModule,
    myPathModule,
  ]) {
    test('Sprechtexte in „${module.title}“: kurz, ohne Klammern und Abkürzungen', () {
      for (final slide in module.slides) {
        final talk = slide.talk!;
        for (final section in talk.sections) {
          for (final line in [section.line, ?section.line.fallback]) {
            expect(line.text.length, lessThan(420), reason: section.keyPoint);
            expect(
              line.text,
              isNot(matches(RegExp(r'[()%–]|z\. ?B\.|bzw\.|ca\.'))),
              reason: section.keyPoint,
            );
          }
          expect(section.keyPoint.length, lessThan(70), reason: section.keyPoint);
        }
        // Die einfachere Fassung gehört zum Inhalt, nicht zur Sprechblase.
        expect(slide.owl.simpler, isNull);
      }
    });
  }
}
