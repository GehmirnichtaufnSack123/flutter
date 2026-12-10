import 'dart:async';

import 'package:flutter/foundation.dart';

import 'course_session.dart';
import 'owl_voice.dart';

enum TalkStatus {
  /// Noch nicht gestartet.
  ready,
  playing,
  paused,
  finished,

  /// Es gibt weder Aufnahme noch deutsche Gerätestimme.
  unavailable,
}

/// Führt durch Ellis Vortrag auf einer Folie: ein Abschnitt nach dem
/// anderen, mit kurzer Atempause dazwischen. Am Ende der Folie bleibt er
/// stehen; weitergeblättert wird nur von Hand.
///
/// Pause hält den laufenden Abschnitt an, und Weiterhören beginnt ihn von
/// vorn. So funktioniert es mit Aufnahmen und jeder Gerätestimme gleich, und
/// man steigt nicht mitten im Satz wieder ein.
class TalkPlayer extends ChangeNotifier {
  TalkPlayer({
    required this.voice,
    required this.sections,
    this.breath = const Duration(milliseconds: 600),
  });

  final OwlVoice voice;
  final List<ResolvedOwlLine> sections;
  final Duration breath;

  int _index = 0;
  TalkStatus _status = TalkStatus.ready;
  ResolvedOwlLine? _aside;
  Timer? _pause;
  bool _disposed = false;

  // Jeder neue Befehl macht einen noch laufenden Ablauf ungültig.
  int _run = 0;

  int get index => _index;
  TalkStatus get status => _status;
  bool get isPlaying => _status == TalkStatus.playing;

  /// Einschub zwischen den Abschnitten, etwa die einfachere Erklärung.
  ResolvedOwlLine? get aside => _aside;

  /// Beginnt oder setzt fort; nach dem Ende beginnt der Vortrag von vorn.
  void play() {
    if (_status == TalkStatus.finished) _index = 0;
    _aside = null;
    unawaited(_playFrom(_index));
  }

  /// Wiederholt den aktuellen Abschnitt.
  void repeatSection() {
    _aside = null;
    unawaited(_playFrom(_index));
  }

  /// Spricht einen Einschub. Danach wartet Elli, bis man weiterhört.
  void playAside(ResolvedOwlLine line) {
    _aside = line;
    unawaited(_playAside(line));
  }

  void closeAside() {
    if (_aside == null) return;
    _aside = null;
    _halt(TalkStatus.paused);
  }

  void pause() {
    if (isPlaying) _halt(TalkStatus.paused);
  }

  void _halt(TalkStatus status) {
    _run++;
    _pause?.cancel();
    _set(status);
    unawaited(voice.stop());
  }

  Future<void> _playAside(ResolvedOwlLine line) async {
    final run = ++_run;
    _pause?.cancel();
    _set(TalkStatus.playing);
    final finished = await voice.speakToEnd(
      line.spoken,
      parts: line.spokenParts,
    );
    if (run != _run || _disposed) return;
    _set(finished ? TalkStatus.paused : _interrupted);
  }

  Future<void> _playFrom(int start) async {
    final run = ++_run;
    _pause?.cancel();
    _index = start;
    _set(TalkStatus.playing);
    final section = sections[start];
    final finished = await voice.speakToEnd(
      section.spoken,
      parts: section.spokenParts,
    );
    if (run != _run || _disposed) return;
    if (!finished) {
      _set(_interrupted);
    } else if (start == sections.length - 1) {
      _set(TalkStatus.finished);
    } else {
      _pause = Timer(breath, () {
        if (run == _run && !_disposed) unawaited(_playFrom(start + 1));
      });
    }
  }

  TalkStatus get _interrupted => voice.available.value == false
      ? TalkStatus.unavailable
      : TalkStatus.paused;

  void _set(TalkStatus status) {
    _status = status;
    if (!_disposed) notifyListeners();
  }

  /// Hält den Ablauf an, ohne die Stimme zu stoppen; das macht die Seite,
  /// der sie gehört.
  @override
  void dispose() {
    _disposed = true;
    _run++;
    _pause?.cancel();
    super.dispose();
  }
}
