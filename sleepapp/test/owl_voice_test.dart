import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:schlaf_tracker/knowledge/course_session.dart';
import 'package:schlaf_tracker/knowledge/knowledge_model.dart';
import 'package:schlaf_tracker/knowledge/owl_voice.dart';
import 'package:schlaf_tracker/knowledge/voice/speech_pace.dart';
import 'package:schlaf_tracker/knowledge/voice/voice_key.dart';
import 'package:schlaf_tracker/knowledge/voice/voice_library.dart';
import 'package:schlaf_tracker/knowledge/voice/voice_script.dart';
import 'package:schlaf_tracker/sleep_entry.dart';

class _FakeClips implements ClipPlayer {
  @override
  ValueChanged<bool>? onSpeaking;
  @override
  VoidCallback? onDone;
  @override
  VoidCallback? onFailed;

  final List<(List<String>, double)> played = [];
  int stops = 0;

  @override
  Future<void> play(List<String> assets, {required double speed}) async =>
      played.add((assets, speed));

  @override
  Future<void> stop() async => stops++;

  @override
  void dispose() {}
}

SleepEntry _night(int id, String date, {int waso = 30}) => SleepEntry(
  id: id,
  date: date,
  bedTime: '23:00',
  lightsOutTime: '23:00',
  sleepLatencyMinutes: 30,
  awakeningCount: 1,
  wakeAfterSleepOnsetMinutes: waso,
  finalWakeTime: '07:00',
  outOfBedTime: '07:00',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Schlüssel für Aufnahmen', () {
    test('entspricht FNV-1a mit 64 Bit', () {
      expect(voiceKey(''), 'cbf29ce484222325');
      expect(voiceKey('a'), 'af63dc4c8601ec8c');
      expect(voiceKey('foobar'), '85944171f73967e8');
    });

    test('Leerraum zählt nicht, Umlaute schon', () {
      expect(voiceKey('  Gute   Nacht. '), voiceKey('Gute Nacht.'));
      expect(voiceKey('Nächte'), isNot(voiceKey('Nachte')));
    });
  });

  group('Teilung der Vorlese-Fassung', () {
    test('trennt feste Stücke und Werte und lässt Satzzeichen weg', () {
      final parts = splitSpokenTemplate(
        'In deinen letzten {averagedNights} Nächten lag sie bei {avgEfficiency}.',
      );
      expect(parts, [
        (isValue: false, text: 'In deinen letzten'),
        (isValue: true, text: 'averagedNights'),
        (isValue: false, text: 'Nächten lag sie bei'),
        (isValue: true, text: 'avgEfficiency'),
      ]);
    });

    test('eine aufgelöste Zeile liefert ihre Teile mit Werten', () {
      final data = CourseDataContext.fromEntries([
        _night(1, '2026-12-01'),
        _night(2, '2026-12-02'),
        _night(3, '2026-12-03'),
      ]);
      final resolved = resolveOwlLine(
        const OwlLine('Im Schnitt {avgEfficiency}. Weiter so.'),
        data,
      );
      expect(resolved.spokenParts, ['Im Schnitt', '88 Prozent', 'Weiter so.']);
    });

    test('jeder mögliche Wert hat einen Baustein', () {
      final values = voiceValueSegments().toSet();
      for (final waso in [0, 1, 17, 60, 61, 125]) {
        final data = CourseDataContext.fromEntries([
          for (var i = 1; i <= 7; i++) _night(i, '2026-12-0$i', waso: waso),
        ]);
        for (final value in data.values.values) {
          expect(values, contains(value.spoken), reason: value.spoken);
        }
      }
    });

    test('das Skript enthält Kurssätze und keine Platzhalter', () {
      final script = voiceScript();
      expect(script, isNotEmpty);
      expect(script.where((s) => s.contains('{')), isEmpty);
      expect(script.toSet(), hasLength(script.length));
    });
  });

  group('Ellis Stimme', () {
    test('spielt vorhandene Aufnahmen im gewählten Tempo', () async {
      final clips = _FakeClips();
      final voice = OwlVoice(
        library: () async => VoiceLibrary(
          voice: 'test',
          keys: {voiceKey('Im Schnitt'), voiceKey('88 Prozent')},
        ),
        clips: clips,
        pace: () => SpeechPace.brisk,
      );
      addTearDown(voice.dispose);

      await voice.speak(
        'Im Schnitt 88 Prozent',
        parts: ['Im Schnitt', '88 Prozent'],
      );

      expect(clips.played, hasLength(1));
      expect(clips.played.single.$1, [
        voiceClipAsset(voiceKey('Im Schnitt')),
        voiceClipAsset(voiceKey('88 Prozent')),
      ]);
      expect(clips.played.single.$2, SpeechPace.brisk.clipSpeed);
    });

    test('fehlt eine Aufnahme, spielt sie keine halben Sätze', () async {
      final clips = _FakeClips();
      final voice = OwlVoice(
        library: () async => VoiceLibrary(keys: {voiceKey('Im Schnitt')}),
        clips: clips,
      );
      addTearDown(voice.dispose);

      await voice.speak(
        'Im Schnitt 88 Prozent',
        parts: ['Im Schnitt', '88 Prozent'],
      );

      expect(clips.played, isEmpty);
      // Ohne Sprachausgabe im Test bleibt Elli dann stumm beim Text.
      expect(voice.available.value, isFalse);
    });

    test('stumm geschaltet spielt sie nichts', () async {
      final clips = _FakeClips();
      final voice = OwlVoice(
        library: () async => VoiceLibrary(keys: {voiceKey('Hallo.')}),
        clips: clips,
      )..muted.value = true;
      addTearDown(voice.dispose);

      await voice.speak('Hallo.');

      expect(clips.played, isEmpty);
    });

    test('die mitgelieferte Liste lässt sich lesen', () async {
      final library = await VoiceLibrary.shared();
      // Solange keine Aufnahmen erzeugt sind, ist sie leer.
      expect(library.keys, everyElement(matches(RegExp(r'^[0-9a-f]{16}$'))));
    });
  });

  test('Sprechtempo: unbekannte Werte werden zu „Normal“', () {
    expect(SpeechPace.fromName('brisk'), SpeechPace.brisk);
    expect(SpeechPace.fromName('schnell'), SpeechPace.normal);
    expect(SpeechPace.fromName(null), SpeechPace.normal);
  });
}
