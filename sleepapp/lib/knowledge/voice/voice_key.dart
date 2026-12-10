// Reines Dart ohne Flutter: Das Skript tool/generate_voice.dart nutzt
// dieselbe Datei, damit App und Skript dieselben Schlüssel bilden.
import 'dart:convert';

/// Vereinheitlicht einen Satz für den Vergleich: Leerraum zusammenfassen,
/// Ränder abschneiden. Groß- und Kleinschreibung bleibt, weil sie die
/// Aussprache ändern kann.
String normalizeVoiceText(String text) =>
    text.replaceAll(RegExp(r'\s+'), ' ').trim();

/// Stabiler Schlüssel für einen gesprochenen Satz (FNV-1a, 64 Bit, über die
/// UTF-8-Bytes). Gleicher Text ergibt immer denselben Dateinamen.
String voiceKey(String text) {
  // 64 Bit als zwei 32-Bit-Hälften, damit kein Zwischenwert überläuft.
  var hi = 0xcbf29ce4;
  var lo = 0x84222325;
  const primeHi = 0x100;
  const primeLo = 0x1b3;
  for (final byte in utf8.encode(normalizeVoiceText(text))) {
    lo ^= byte;
    final low = lo * primeLo;
    // Teilen statt `>> 32`: Im Browser rechnen Bit-Operationen nur mit
    // 32 Bit, der Übertrag wäre dort immer 0 und der Schlüssel falsch.
    final carry = low ~/ 0x100000000;
    hi = (hi * primeLo + lo * primeHi + carry) & 0xffffffff;
    lo = low & 0xffffffff;
  }
  return '${hi.toRadixString(16).padLeft(8, '0')}'
      '${lo.toRadixString(16).padLeft(8, '0')}';
}
