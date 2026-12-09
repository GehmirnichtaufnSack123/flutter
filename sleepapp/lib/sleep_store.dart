import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'sleep_entry.dart';

class StoredSleepData {
  const StoredSleepData({
    required this.entries,
    required this.legacyBedTargetMinutes,
  });

  final List<SleepEntry> entries;

  /// Bettzeit-Ziel aus einer früheren App-Version. Wird nur noch gelesen,
  /// damit der Kurs es einmalig als Vorschlag in Modul 5 übernehmen kann;
  /// das geltende Ziel liegt im Kursfortschritt.
  final int? legacyBedTargetMinutes;
}

class SleepStore {
  static const _diaryKey = 'sleepDiary';
  static const _legacyEntriesKey = 'sleepEntries';
  static const _bedTargetKey = 'sleepBedTargetMinutes';
  static const _bedTargetStateKey = 'sleepBedTargetState';
  static const _themeModeKey = 'sleepThemeMode';
  // Merkzettel des früheren Lernbereichs; wird nur noch gelöscht.
  static const _knowledgePlanKey = 'sleepKnowledgePlanSteps';
  static const _coursePrefix = 'course_';
  static const _safetyNoticeKey = 'settings_safetyNoticeSeen';

  Future<String?> loadThemeMode() async {
    final preferences = await SharedPreferences.getInstance();
    final mode = preferences.getString(_themeModeKey);
    if (mode == null || mode == 'light' || mode == 'dark') return mode;
    throw const FormatException('Der gespeicherte Anzeigemodus ist ungültig.');
  }

  Future<void> saveThemeMode(String mode) async {
    if (mode != 'light' && mode != 'dark') {
      throw ArgumentError.value(mode, 'mode', 'Muss light oder dark sein.');
    }
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(_themeModeKey, mode);
    if (!saved) {
      throw StateError('Der Anzeigemodus konnte nicht gespeichert werden.');
    }
  }

  Future<StoredSleepData> load() async {
    final preferences = await SharedPreferences.getInstance();
    final decoded = _decodeDiary(preferences);
    final entries = decoded.map((value) {
      if (value is! Map<String, dynamic>) {
        throw const FormatException('Ein gespeicherter Eintrag ist ungültig.');
      }
      return SleepEntry.fromJson(value);
    }).toList()..sort((a, b) => b.date.compareTo(a.date));

    return StoredSleepData(
      entries: entries,
      legacyBedTargetMinutes: _legacyBedTarget(preferences),
    );
  }

  /// Liest das Bettzeit-Ziel einer früheren App-Version. Ein unlesbarer Wert
  /// zählt als nicht vorhanden: Er war nur ein Vorschlag, und das Tagebuch
  /// soll deswegen nicht unlesbar werden.
  int? _legacyBedTarget(SharedPreferences preferences) {
    final rawState = preferences.getString(_bedTargetStateKey);
    if (rawState != null) {
      try {
        final decoded = jsonDecode(rawState);
        if (decoded is Map<String, dynamic> && decoded['minutes'] is num) {
          return normalizeBedTargetMinutes((decoded['minutes'] as num).toInt());
        }
      } on FormatException {
        return null;
      }
      return null;
    }
    final saved = preferences.getInt(_bedTargetKey);
    return saved == null ? null : normalizeBedTargetMinutes(saved);
  }

  /// Liefert die gespeicherten Einträge als Rohdaten. Liegt nur das alte
  /// Format (Version 1, Liste unter [_legacyEntriesKey]) vor, wird es
  /// gelesen; [SleepEntry.fromJson] stellt die Einträge dann um. Der alte
  /// Schlüssel bleibt als Sicherung, bis [saveEntries] erfolgreich war.
  List<Object?> _decodeDiary(SharedPreferences preferences) {
    final rawDiary = preferences.getString(_diaryKey);
    if (rawDiary != null) {
      final decoded = jsonDecode(rawDiary);
      if (decoded is! Map<String, dynamic> ||
          decoded['schemaVersion'] is! num ||
          decoded['entries'] is! List) {
        throw const FormatException('Die gespeicherten Nächte sind ungültig.');
      }
      if ((decoded['schemaVersion'] as num) > sleepDiarySchemaVersion) {
        throw const FormatException(
          'Die Nächte stammen aus einer neueren App-Version.',
        );
      }
      return decoded['entries'] as List<Object?>;
    }
    final rawLegacy = preferences.getString(_legacyEntriesKey);
    if (rawLegacy == null) return const [];
    final decoded = jsonDecode(rawLegacy);
    if (decoded is! List) {
      throw const FormatException('Die gespeicherten Nächte sind ungültig.');
    }
    return decoded;
  }

  Future<void> saveEntries(List<SleepEntry> entries) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      _diaryKey,
      jsonEncode({
        'schemaVersion': sleepDiarySchemaVersion,
        'entries': entries.map((entry) => entry.toJson()).toList(),
      }),
    );
    if (!saved) {
      throw StateError('Die Nächte konnten nicht gespeichert werden.');
    }
    await preferences.remove(_legacyEntriesKey);
  }

  Future<bool> loadSafetyNoticeSeen() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_safetyNoticeKey) ?? false;
  }

  Future<void> markSafetyNoticeSeen() async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setBool(_safetyNoticeKey, true);
    if (!saved) {
      throw StateError(
        'Der Sicherheitshinweis konnte nicht gespeichert werden.',
      );
    }
  }

  // Einstellungen wie Abendmodus und Hinweisstatus bleiben erhalten.
  Future<void> clearSleepData() async {
    final preferences = await SharedPreferences.getInstance();
    final keys = [
      _diaryKey,
      _legacyEntriesKey,
      _bedTargetKey,
      _bedTargetStateKey,
      'sleepKnowledgeCompletedModules',
      'sleepKnowledgeCertificateDate',
      'sleepKnowledgeLatestScore',
      _knowledgePlanKey,
      ...preferences.getKeys().where((key) => key.startsWith(_coursePrefix)),
    ];
    for (final key in keys) {
      final removed = await preferences.remove(key);
      if (!removed) {
        throw StateError(
          'Gespeicherte Schlafdaten konnten nicht gelöscht werden.',
        );
      }
    }
  }
}
