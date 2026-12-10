// Schritt 2 für Ellis Aufnahmen: erzeugt mit Google Cloud Text-to-Speech
// eine MP3 je Satz aus build/voice_script.json und legt sie mit
// assets/voice/manifest.json in der App ab. Die App selbst spricht nie mit
// Google; nur dieses Skript auf dem Entwicklungsrechner.
//
// Der API-Schlüssel kommt aus %USERPROFILE%\.sleepai\google_tts_api_key
// oder der Umgebungsvariable GOOGLE_TTS_API_KEY und gehört nie ins
// Repository.
//
// Aufrufe (aus dem Ordner sleepapp):
//   ..\bin\dart.bat run tool\generate_voice.dart --list-voices
//   ..\bin\dart.bat run tool\generate_voice.dart --samples
//   ..\bin\dart.bat run tool\generate_voice.dart --dry-run
//   ..\bin\dart.bat run tool\generate_voice.dart --voice de-DE-Chirp3-HD-Sulafat
//
// Optionen:
//   --voice NAME    Stimme für alle Aufnahmen (Standard: siehe _defaultVoice)
//   --dry-run       nur zählen, was erzeugt würde, ohne Anfrage an Google
//   --prune         Aufnahmen löschen, die zu keinem Satz mehr gehören; nur
//                   nach einem Export des ganzen Kurses verwenden
//   --list-voices   deutsche Stimmen auflisten
//   --samples       Hörprobe aller deutschen Chirp-3-HD-Frauenstimmen nach
//                   build/voice_samples/
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:schlaf_tracker/knowledge/voice/voice_key.dart';

const _defaultVoice = 'de-DE-Chirp3-HD-Sulafat';
const _scriptFile = 'build/voice_script.json';
const _manifestFile = 'assets/voice/manifest.json';
const _clipDirectory = 'assets/voice/clips';
const _sampleText =
    'Hallo, ich bin Elli. Schön, dass du da bist. In den nächsten Wochen '
    'begleite ich dich durch dein Schlaftraining. Wir gehen es ruhig an, '
    'Schritt für Schritt.';
const _parallel = 4;

Future<void> main(List<String> args) async {
  final options = args.toSet();
  final voiceIndex = args.indexOf('--voice');
  final voice = voiceIndex >= 0 && voiceIndex + 1 < args.length
      ? args[voiceIndex + 1]
      : _defaultVoice;
  final dryRun = options.contains('--dry-run');

  final apiKey = _apiKey();
  if (!dryRun && (apiKey == null || apiKey.isEmpty)) {
    stderr.writeln(
      'Kein API-Schlüssel gefunden. Leg ihn in die Datei\n'
      '  %USERPROFILE%\\.sleepai\\google_tts_api_key\n'
      'oder setze die Umgebungsvariable GOOGLE_TTS_API_KEY.',
    );
    exitCode = 2;
    return;
  }
  final client = _GoogleTts(apiKey ?? '');
  try {
    if (options.contains('--list-voices')) {
      for (final v in await client.voices()) {
        stdout.writeln('${v.name}  (${v.gender})');
      }
    } else if (options.contains('--samples')) {
      await _samples(client);
    } else {
      await _generate(
        client,
        voice: voice,
        dryRun: dryRun,
        prune: options.contains('--prune'),
      );
    }
  } finally {
    client.close();
  }
}

/// Schlüssel aus der Umgebungsvariable oder aus einer Datei im
/// Benutzerordner, außerhalb des Repositorys. Er wird nie ausgegeben.
String? _apiKey() {
  final fromEnvironment = Platform.environment['GOOGLE_TTS_API_KEY'];
  if (fromEnvironment != null && fromEnvironment.trim().isNotEmpty) {
    return fromEnvironment.trim();
  }
  final home =
      Platform.environment['USERPROFILE'] ?? Platform.environment['HOME'];
  if (home == null) return null;
  // Der Editor hängt beim Speichern gern .txt an; beides gilt.
  for (final name in ['google_tts_api_key', 'google_tts_api_key.txt']) {
    final file = File('$home/.sleepai/$name');
    if (file.existsSync()) return file.readAsStringSync().trim();
  }
  return null;
}

Future<void> _samples(_GoogleTts client) async {
  final voices = (await client.voices())
      .where((v) => v.name.contains('Chirp3-HD') && v.gender == 'FEMALE')
      .toList();
  final directory = Directory('build/voice_samples')..createSync(recursive: true);
  for (final v in voices) {
    final audio = await client.synthesize(_sampleText, voice: v.name);
    File('${directory.path}/${v.name}.mp3').writeAsBytesSync(audio);
    stdout.writeln('Hörprobe: ${directory.path}/${v.name}.mp3');
  }
}

Future<void> _generate(
  _GoogleTts client, {
  required String voice,
  required bool dryRun,
  required bool prune,
}) async {
  final scriptFile = File(_scriptFile);
  if (!scriptFile.existsSync()) {
    stderr.writeln(
      'Fehlt: $_scriptFile. Zuerst ausführen:\n'
      '  ..\\bin\\flutter.bat test tool\\export_voice_script_test.dart',
    );
    exitCode = 2;
    return;
  }
  final segments = [
    for (final s in (jsonDecode(scriptFile.readAsStringSync())
        as Map<String, dynamic>)['segments'] as List)
      s as String,
  ];

  // Mit einer anderen Stimme wird alles neu erzeugt, damit Elli nicht mit
  // zwei Stimmen spricht.
  final manifest = File(_manifestFile);
  final previous = manifest.existsSync()
      ? jsonDecode(manifest.readAsStringSync()) as Map<String, dynamic>
      : const <String, dynamic>{};
  final sameVoice = previous['voice'] == voice;
  final clips = Directory(_clipDirectory)..createSync(recursive: true);

  final keys = <String, String>{
    for (final segment in segments) voiceKey(segment): segment,
  };
  final todo = [
    for (final MapEntry(key: key, value: text) in keys.entries)
      if (!sameVoice || !File('${clips.path}/$key.mp3').existsSync()) (key, text),
  ];
  final characters = todo.fold<int>(0, (sum, item) => sum + item.$2.length);
  stdout.writeln(
    '${keys.length} Sätze insgesamt, ${todo.length} neu zu erzeugen '
    '($characters Zeichen) mit $voice.',
  );
  if (dryRun) return;

  // Die neue Stimme gleich vermerken: Bricht der Lauf ab, macht der nächste
  // dort weiter, statt alles noch einmal zu erzeugen.
  if (!sameVoice) {
    for (final file in clips.listSync().whereType<File>()) {
      if (file.path.endsWith('.mp3')) file.deleteSync();
    }
    _writeManifest(manifest, voice, const []);
  }

  var done = 0;
  final queue = List.of(todo);
  Future<void> worker() async {
    while (queue.isNotEmpty) {
      final (key, text) = queue.removeLast();
      final audio = await client.synthesize(text, voice: voice);
      File('${clips.path}/$key.mp3').writeAsBytesSync(audio);
      done++;
      if (done % 50 == 0 || done == todo.length) {
        stdout.writeln('  $done / ${todo.length}');
      }
    }
  }

  await Future.wait([for (var i = 0; i < _parallel; i++) worker()]);

  if (prune) {
    for (final file in clips.listSync().whereType<File>()) {
      final name = file.uri.pathSegments.last;
      if (name.endsWith('.mp3') && !keys.containsKey(name.replaceAll('.mp3', ''))) {
        file.deleteSync();
        stdout.writeln('Entfernt: $name');
      }
    }
  }

  // Aufnahmen aus früheren Läufen bleiben gültig, etwa nach einem Export
  // für ein einzelnes Modul.
  final known = {
    ...keys.keys,
    if (sameVoice && !prune)
      for (final key in previous['clips'] as List? ?? const []) key as String,
  };
  final present = [
    for (final key in known)
      if (File('${clips.path}/$key.mp3').existsSync()) key,
  ]..sort();
  _writeManifest(manifest, voice, present);
  stdout.writeln('Fertig: ${present.length} Aufnahmen in $_manifestFile.');
}

void _writeManifest(File file, String voice, List<String> clips) {
  final json = const JsonEncoder.withIndent('  ').convert({
    'voice': voice,
    'clips': clips,
  });
  file.writeAsStringSync('$json\n');
}

typedef _Voice = ({String name, String gender});

class _GoogleTts {
  _GoogleTts(this._apiKey);

  final String _apiKey;
  final HttpClient _http = HttpClient();

  static final _base = Uri.parse('https://texttospeech.googleapis.com/v1/');

  Future<List<_Voice>> voices() async {
    final json = await _request(
      'GET',
      _base.resolve('voices?languageCode=de-DE'),
    );
    return [
      for (final v in json['voices'] as List)
        (name: v['name'] as String, gender: v['ssmlGender'] as String),
    ]..sort((a, b) => a.name.compareTo(b.name));
  }

  Future<List<int>> synthesize(String text, {required String voice}) async {
    final json = await _request('POST', Uri.parse('${_base}text:synthesize'), {
      'input': {'text': text},
      'voice': {'languageCode': 'de-DE', 'name': voice},
      'audioConfig': {'audioEncoding': 'MP3', 'sampleRateHertz': 24000},
    });
    return base64Decode(json['audioContent'] as String);
  }

  Future<Map<String, dynamic>> _request(
    String method,
    Uri uri, [
    Object? body,
  ]) async {
    for (var attempt = 1; ; attempt++) {
      final request = await _http.openUrl(method, uri);
      request.headers.set('X-Goog-Api-Key', _apiKey);
      if (body != null) {
        request.headers.contentType = ContentType.json;
        request.write(jsonEncode(body));
      }
      final response = await request.close();
      final text = await response.transform(utf8.decoder).join();
      if (response.statusCode == 200) {
        return jsonDecode(text) as Map<String, dynamic>;
      }
      final retry = response.statusCode == 429 || response.statusCode >= 500;
      if (!retry || attempt >= 8) {
        throw HttpException('Google TTS ${response.statusCode}: $text', uri: uri);
      }
      await Future<void>.delayed(Duration(seconds: 5 * attempt));
    }
  }

  void close() => _http.close(force: true);
}
