import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:just_audio/just_audio.dart';

import 'voice/speech_pace.dart';
import 'voice/voice_library.dart';

/// Ellis Stimme. Zuerst spielt sie die mitgelieferten Aufnahmen
/// ([VoiceLibrary]), die vorab mit einer Cloud-Stimme erzeugt wurden. Fehlt
/// eine Aufnahme, spricht die Sprachausgabe des Geräts. Beides läuft lokal;
/// die App schickt keinen Text an einen Dienst.
///
/// Ohne Aufnahme und ohne deutsche Gerätestimme bleibt Elli stumm und beim
/// Text ([available] wird `false`), statt den deutschen Text mit einer
/// fremden Stimme vorzulesen.
class OwlVoice {
  OwlVoice({
    this._tts,
    SpeechPace Function()? pace,
    Future<VoiceLibrary> Function()? library,
    this._clips,
  }) : _pace = pace ?? (() => SpeechPace.normal),
       _library = library ?? VoiceLibrary.shared {
    muted.addListener(_onMutedChanged);
  }

  final ValueNotifier<bool> isSpeaking = ValueNotifier<bool>(false);
  final ValueNotifier<bool> muted = ValueNotifier<bool>(false);

  /// `null`, solange noch nicht geprüft wurde; danach, ob eine deutsche
  /// Gerätestimme zur Verfügung steht.
  final ValueNotifier<bool?> available = ValueNotifier<bool?>(null);

  final SpeechPace Function() _pace;
  final Future<VoiceLibrary> Function() _library;
  ClipPlayer? _clips;
  FlutterTts? _tts;
  Future<FlutterTts?>? _prepared;
  double? _appliedRate;
  bool _disposed = false;

  // Meldet, ob der laufende Satz bis zum Ende gesprochen wurde.
  Completer<bool>? _ending;
  Completer<bool>? _nextEnding;

  // Lets a newer speak or stop call cancel an older call that is still waiting.
  int _request = 0;

  // Platform calls can stay open if no speech engine answers, so each one is bounded.
  static const Duration _callTimeout = Duration(seconds: 5);

  /// Wie [speak], aber das Ergebnis kommt erst am Ende: `true`, wenn der
  /// Satz ganz gesprochen wurde, `false`, wenn er abbrach oder keine Stimme
  /// da ist.
  Future<bool> speakToEnd(String text, {List<String>? parts}) {
    final ending = Completer<bool>();
    _nextEnding = ending;
    unawaited(speak(text, parts: parts));
    return ending.future;
  }

  /// Spricht [text]. Besteht der Satz aus festen Teilen und eingesetzten
  /// Werten, kommen die Teile als [parts]; dann setzt Elli die Aufnahmen
  /// der Teile zusammen.
  Future<void> speak(String text, {List<String>? parts}) async {
    _end(false);
    _ending = _nextEnding;
    _nextEnding = null;
    if (_disposed || muted.value) {
      _end(false);
      return;
    }
    if (text.trim().isEmpty) {
      await stop();
      return;
    }
    final int request = ++_request;
    final library = await _loadLibrary();
    if (_disposed || request != _request) return;
    final assets =
        (parts == null ? null : library.assetsFor(parts)) ??
        library.assetsFor([text]);
    if (assets != null) {
      await _stopTts();
      if (_disposed || request != _request) return;
      final clips = _clips ??= JustAudioClipPlayer();
      clips
        ..onSpeaking = _setSpeaking
        ..onDone = (() => _end(true))
        ..onFailed = () => _end(false);
      final played = await _attempt(
        () => clips.play(assets, speed: _pace().clipSpeed),
      );
      if (played || _disposed || request != _request) return;
      // Aufnahme lässt sich nicht laden: Die Gerätestimme springt ein.
      _setSpeaking(false);
    }
    await _stopClips();
    final FlutterTts? tts = await (_prepared ??= _prepare());
    if (_disposed || request != _request) return;
    if (tts == null) {
      _end(false);
      return;
    }
    await _attempt(tts.stop);
    final rate = _pace().ttsRate;
    if (rate != _appliedRate) {
      await _attempt(() => tts.setSpeechRate(rate));
      _appliedRate = rate;
    }
    if (_disposed || request != _request) return;
    if (!await _attempt(() => tts.speak(text))) {
      if (request != _request) return;
      _setSpeaking(false);
      _end(false);
    }
  }

  Future<void> stop() async {
    if (_disposed) return;
    _request++;
    _setSpeaking(false);
    _end(false);
    await _stopClips();
    await _stopTts();
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _request++;
    _end(false);
    muted.removeListener(_onMutedChanged);
    muted.dispose();
    final FlutterTts? tts = _tts;
    if (tts != null) {
      unawaited(_attempt(tts.stop));
    }
    _clips?.dispose();
    isSpeaking.dispose();
    available.dispose();
  }

  void _end(bool finished) {
    final ending = _ending;
    _ending = null;
    if (ending != null && !ending.isCompleted) ending.complete(finished);
  }

  Future<VoiceLibrary> _loadLibrary() async {
    try {
      return await _library().timeout(_callTimeout);
    } catch (_) {
      return VoiceLibrary.empty;
    }
  }

  Future<void> _stopClips() async {
    final clips = _clips;
    if (clips != null) await _attempt(clips.stop);
  }

  Future<void> _stopTts() async {
    final FlutterTts? tts = _tts;
    if (tts != null) await _attempt(tts.stop);
  }

  void _onMutedChanged() {
    if (muted.value) {
      unawaited(stop());
    }
  }

  // FlutterTts shares one platform channel, so only the newest instance
  // receives callbacks. It is therefore created on the first speak.
  FlutterTts? _create() {
    try {
      return _tts ??= FlutterTts();
    } catch (_) {
      return null;
    }
  }

  Future<FlutterTts?> _prepare() async {
    final FlutterTts? tts = _create();
    if (tts == null || !await _isGermanAvailable(tts)) {
      _setAvailable(false);
      return null;
    }
    await _attempt(() {
      tts
        ..setStartHandler(() => _setSpeaking(true))
        ..setCompletionHandler(() {
          _setSpeaking(false);
          _end(true);
        })
        ..setCancelHandler(() => _setSpeaking(false))
        ..setErrorHandler((_) {
          _setSpeaking(false);
          _end(false);
        });
    });
    await _attempt(() => tts.setLanguage('de-DE'));
    await _attempt(() => tts.setPitch(1.0));
    await _attempt(() => tts.awaitSpeakCompletion(false));
    _setAvailable(true);
    return tts;
  }

  Future<bool> _attempt(FutureOr<void> Function() call) async {
    try {
      await Future<void>.sync(call).timeout(_callTimeout);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> _isGermanAvailable(FlutterTts tts) async {
    try {
      final Object? available =
          await tts.isLanguageAvailable('de-DE').timeout(_callTimeout);
      return available == true;
    } catch (_) {
      return false;
    }
  }

  void _setSpeaking(bool value) {
    if (!_disposed) {
      isSpeaking.value = value;
    }
  }

  void _setAvailable(bool value) {
    if (!_disposed) {
      available.value = value;
    }
  }
}

/// Spielt Aufnahmen nacheinander ab. Eigene Schnittstelle, damit Tests ohne
/// Audio-Plugin auskommen.
abstract class ClipPlayer {
  ValueChanged<bool>? onSpeaking;

  /// Alle Aufnahmen sind bis zum Ende gespielt.
  VoidCallback? onDone;

  /// Das Abspielen wurde verweigert, etwa weil ein Browser Ton erst nach
  /// einem Antippen erlaubt.
  VoidCallback? onFailed;

  Future<void> play(List<String> assets, {required double speed});
  Future<void> stop();
  void dispose();
}

class JustAudioClipPlayer implements ClipPlayer {
  @override
  ValueChanged<bool>? onSpeaking;
  @override
  VoidCallback? onDone;
  @override
  VoidCallback? onFailed;

  AudioPlayer? _player;

  // Beim Laden meldet der Player noch den Endstand des vorigen Satzes.
  bool _loaded = false;

  // Ein neuer Aufruf oder stop() bricht ein noch ladendes play() ab.
  int _run = 0;
  StreamSubscription<PlayerState>? _state;

  AudioPlayer get _ready {
    final player = _player ??= AudioPlayer();
    _state ??= player.playerStateStream.listen(
      (state) {
        final completed = state.processingState == ProcessingState.completed;
        onSpeaking?.call(_loaded && state.playing && !completed);
        if (completed && _loaded) {
          _loaded = false;
          onDone?.call();
        }
      },
      onError: (Object _) => onSpeaking?.call(false),
    );
    return player;
  }

  @override
  Future<void> play(List<String> assets, {required double speed}) async {
    final player = _ready;
    final run = ++_run;
    _loaded = false;
    await player.stop();
    if (run != _run) return;
    await player.setAudioSources([
      for (final asset in assets) AudioSource.asset(asset),
    ]);
    if (run != _run) return;
    await player.setSpeed(speed);
    if (run != _run) return;
    _loaded = true;
    // play() endet erst mit dem Abspielen; nicht darauf warten.
    unawaited(
      player.play().catchError((Object _) {
        if (run != _run) return;
        _loaded = false;
        onSpeaking?.call(false);
        onFailed?.call();
      }),
    );
  }

  @override
  Future<void> stop() async {
    _run++;
    _loaded = false;
    await _player?.stop();
  }

  @override
  void dispose() {
    _run++;
    unawaited(_state?.cancel());
    unawaited(_player?.dispose());
  }
}
