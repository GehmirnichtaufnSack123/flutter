import '../knowledge_model.dart';

/// Worauf der Kurs bei einem Menschen besonders achtet. Der Schwerpunkt hebt
/// Module und Tipps hervor; er sperrt nichts und ist keine Diagnose.
enum SleepFocus {
  fallingAsleep(
    label: 'Leichter einschlafen',
    description:
        'Bei dir geht es vor allem um den Abend: genug Schlafdruck sammeln, zur Ruhe kommen und erst ins Bett gehen, wenn du schläfrig bist.',
    stepIds: ['m6-bed-and-sleep', 'm9-wind-down'],
  ),
  stayingAsleep(
    label: 'Fester durchschlafen',
    description:
        'Bei dir geht es vor allem um die wachen Zeiten in der Nacht oder am frühen Morgen. Dein Schlaf soll fester werden, und du sollst weniger wach im Bett liegen.',
    stepIds: ['m3-how-sleep-works', 'm6-bed-and-sleep'],
  ),
  thoughts(
    label: 'Ruhe im Kopf',
    description:
        'Bei dir halten vor allem Gedanken und Sorgen wach. Du übst, ihnen tagsüber einen festen Platz zu geben und nachts weniger Druck zu haben.',
    stepIds: ['m8-thoughts', 'm9-wind-down'],
  ),
  days(
    label: 'Besser durch den Tag',
    description:
        'Bei dir leidet vor allem der Tag. Du lernst, gut durch müde Tage zu kommen, ohne dass die nächste Nacht darunter leidet.',
    stepIds: ['m7-difficult-days', 'm10-habits'],
  );

  const SleepFocus({
    required this.label,
    required this.description,
    required this.stepIds,
  });

  final String label;
  final String description;

  /// Kursschritte, die für diesen Schwerpunkt hervorgehoben werden. Das
  /// Schlaffenster (M5) fehlt, weil es für alle der zentrale Schritt ist.
  final List<String> stepIds;

  static SleepFocus? byName(String name) {
    for (final focus in values) {
      if (focus.name == name) return focus;
    }
    return null;
  }
}

/// Höchstens so viele Schwerpunkte gleichzeitig, sonst hebt sich nichts ab.
const int maximumFocuses = 2;

/// Ab so vielen Minuten im Schnitt gilt eine Wachzeit im Tagebuch als
/// auffällig, wie bei den Tipps im Check-in.
// TODO(fachlich): 30 Minuten (übliches Kriterium für Ein- und
// Durchschlafprobleme) prüfen.
const int focusMinutes = 30;

/// Leitet die Schwerpunkte aus der Anamnese ab, wichtigster zuerst.
///
/// Antworten zu den Nächten zählen doppelt, Antworten zum Tag einfach. Was
/// man nach dem Blick ins Tagebuch übernommen hat, steht immer vorn.
// TODO(fachlich): Eigene Heuristik, kein geprüftes Instrument. Gewichtung
// prüfen.
List<SleepFocus> sleepFocuses(
  List<String> Function(ProfileKind kind) profile,
) {
  final scores = <SleepFocus, int>{};
  void count(SleepFocus focus, int points) =>
      scores[focus] = (scores[focus] ?? 0) + points;

  final nights = profile(ProfileKind.nightTypes).toSet();
  if (nights.contains('falling-asleep')) count(SleepFocus.fallingAsleep, 2);
  // Durchschlafen und frühes Erwachen brauchen dieselben Werkzeuge und
  // zählen deshalb zusammen nur einmal.
  if (nights.contains('staying-asleep') || nights.contains('early-waking')) {
    count(SleepFocus.stayingAsleep, 2);
  }
  if (nights.contains('racing-thoughts')) count(SleepFocus.thoughts, 2);
  // Frühere Fassungen fragten die Erschöpfung bei den Nächten ab.
  if (nights.contains('tired-days')) count(SleepFocus.days, 2);

  for (final id in profile(ProfileKind.daytime)) {
    switch (id) {
      case 'worry':
        count(SleepFocus.thoughts, 1);
      case 'tired' || 'concentration' || 'irritable':
        count(SleepFocus.days, 1);
    }
  }

  final fromDiary = [
    for (final name in profile(ProfileKind.diaryFocus))
      ?SleepFocus.byName(name),
  ];
  final ranked = scores.keys.toList()
    ..sort((a, b) {
      final byScore = scores[b]!.compareTo(scores[a]!);
      return byScore != 0 ? byScore : a.index.compareTo(b.index);
    });
  return [
    ...fromDiary,
    for (final focus in ranked)
      if (!fromDiary.contains(focus)) focus,
  ].take(maximumFocuses).toList();
}

/// Was im Tagebuch am meisten auffällt: langes Einschlafen oder lange
/// Wachzeiten in der Nacht. Null, wenn beides unauffällig ist oder Werte
/// fehlen.
SleepFocus? focusFromDiary({
  required double? sleepLatency,
  required double? wakeAfterSleepOnset,
}) {
  final latency = sleepLatency ?? 0;
  final awake = wakeAfterSleepOnset ?? 0;
  if (latency < focusMinutes && awake < focusMinutes) return null;
  return latency >= awake ? SleepFocus.fallingAsleep : SleepFocus.stayingAsleep;
}
