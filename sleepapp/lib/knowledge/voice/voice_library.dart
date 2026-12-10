import 'dart:convert';

import 'package:flutter/services.dart';

import 'voice_key.dart';

/// Ordner der vorab erzeugten Aufnahmen. Das Skript tool/generate_voice.dart
/// legt sie dort an; die App liest nur.
const voiceAssetDirectory = 'assets/voice';
const voiceManifestAsset = '$voiceAssetDirectory/manifest.json';

String voiceClipAsset(String key) => '$voiceAssetDirectory/clips/$key.mp3';

/// Die mitgelieferten Aufnahmen von Ellis Stimme. Sie wurden einmalig mit
/// einer Cloud-Stimme erzeugt und liegen in der App; zur Laufzeit geht
/// nichts ins Netz. Was fehlt, spricht die Gerätestimme.
class VoiceLibrary {
  const VoiceLibrary({this.voice, this.keys = const {}});

  static const empty = VoiceLibrary();

  /// Name der Stimme, mit der die Aufnahmen erzeugt wurden.
  final String? voice;
  final Set<String> keys;

  bool get isEmpty => keys.isEmpty;

  /// Pfade der Aufnahmen für alle [parts] in Reihenfolge, oder `null`, wenn
  /// auch nur eine fehlt. Halb Aufnahme, halb Gerätestimme klänge unruhig.
  List<String>? assetsFor(List<String> parts) {
    final assets = <String>[];
    for (final part in parts) {
      if (normalizeVoiceText(part).isEmpty) continue;
      final key = voiceKey(part);
      if (!keys.contains(key)) return null;
      assets.add(voiceClipAsset(key));
    }
    return assets.isEmpty ? null : assets;
  }

  static VoiceLibrary fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return empty;
    final clips = json['clips'];
    return VoiceLibrary(
      voice: json['voice'] is String ? json['voice'] as String : null,
      keys: {
        if (clips is List)
          for (final key in clips)
            if (key is String) key,
      },
    );
  }

  static Future<VoiceLibrary>? _shared;

  /// Einmal pro App-Start geladen. Ohne gültige Liste bleibt sie leer.
  static Future<VoiceLibrary> shared() => _shared ??= load(rootBundle);

  static Future<VoiceLibrary> load(AssetBundle bundle) async {
    try {
      final raw = await bundle.loadString(voiceManifestAsset);
      return fromJson(jsonDecode(raw));
    } catch (_) {
      return empty;
    }
  }
}
