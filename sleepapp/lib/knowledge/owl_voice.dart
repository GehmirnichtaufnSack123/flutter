import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Ellis Stimme über die Sprachausgabe des Geräts. Alles läuft lokal; die
/// App schickt keinen Text an einen Dienst.
///
/// Ohne deutsche Stimme bleibt Elli stumm und beim Text ([available] wird
/// `false`), statt den deutschen Text mit einer fremden Stimme vorzulesen.
class OwlVoice {
  OwlVoice({this._tts}) {
    muted.addListener(_onMutedChanged);
  }

  final ValueNotifier<bool> isSpeaking = ValueNotifier<bool>(false);
  final ValueNotifier<bool> muted = ValueNotifier<bool>(false);

  /// `null`, solange noch nicht geprüft wurde; danach, ob eine deutsche
  /// Stimme zur Verfügung steht.
  final ValueNotifier<bool?> available = ValueNotifier<bool?>(null);

  FlutterTts? _tts;
  Future<FlutterTts?>? _prepared;
  bool _disposed = false;

  // Lets a newer speak or stop call cancel an older call that is still waiting.
  int _request = 0;

  // Platform calls can stay open if no speech engine answers, so each one is bounded.
  static const Duration _callTimeout = Duration(seconds: 5);

  // Ruhiges, leicht reduziertes Tempo: Bei flutter_tts entspricht 0.5 auf
  // Android und iOS dem normalen Sprechtempo.
  // TODO(fachlich): Tempo mit Nutzerinnen und Nutzern auf beiden Plattformen prüfen.
  static const double _speechRate = 0.45;

  Future<void> speak(String text) async {
    if (_disposed || muted.value) return;
    if (text.trim().isEmpty) {
      await stop();
      return;
    }
    final int request = ++_request;
    final FlutterTts? tts = await (_prepared ??= _prepare());
    if (tts == null || _disposed || request != _request) return;
    await _attempt(tts.stop);
    if (_disposed || request != _request) return;
    if (!await _attempt(() => tts.speak(text))) {
      _setSpeaking(false);
    }
  }

  Future<void> stop() async {
    if (_disposed) return;
    _request++;
    _setSpeaking(false);
    final FlutterTts? tts = _tts;
    if (tts != null) {
      await _attempt(tts.stop);
    }
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _request++;
    muted.removeListener(_onMutedChanged);
    muted.dispose();
    final FlutterTts? tts = _tts;
    if (tts != null) {
      unawaited(_attempt(tts.stop));
    }
    isSpeaking.dispose();
    available.dispose();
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
        ..setCompletionHandler(() => _setSpeaking(false))
        ..setCancelHandler(() => _setSpeaking(false))
        ..setErrorHandler((_) => _setSpeaking(false));
    });
    await _attempt(() => tts.setLanguage('de-DE'));
    await _attempt(() => tts.setSpeechRate(_speechRate));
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
