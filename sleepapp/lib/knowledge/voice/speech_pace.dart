/// Wie schnell Elli spricht. Einstellbar in den Einstellungen.
enum SpeechPace {
  calm('Ruhiger', ttsRate: 0.5, clipSpeed: 0.9),
  normal('Normal', ttsRate: 0.56, clipSpeed: 1.0),
  brisk('Zügiger', ttsRate: 0.63, clipSpeed: 1.12);

  const SpeechPace(this.label, {required this.ttsRate, required this.clipSpeed});

  final String label;

  /// Wert für flutter_tts. Dort ist 0.5 auf Android und iOS das normale
  /// Tempo der Gerätestimme; die frühere feste Einstellung 0.45 wirkte im
  /// Test deutlich zu langsam. „Normal“ liegt deshalb etwas darüber.
  // TODO(fachlich): Tempo mit Nutzerinnen und Nutzern auf beiden Plattformen prüfen.
  final double ttsRate;

  /// Abspielgeschwindigkeit der vorab erzeugten Aufnahmen. Die Cloud-Stimme
  /// spricht schon in natürlichem Tempo; 1.0 ist unverändert.
  final double clipSpeed;

  static SpeechPace fromName(Object? name) => SpeechPace.values.firstWhere(
    (pace) => pace.name == name,
    orElse: () => SpeechPace.normal,
  );
}
