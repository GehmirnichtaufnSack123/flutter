import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'sleep_entry.dart';

class StoredSleepData {
  const StoredSleepData({
    required this.entries,
    required this.bedTargetMinutes,
    required this.bedTargetLastIncreaseDate,
  });

  final List<SleepEntry> entries;
  final int bedTargetMinutes;
  final String? bedTargetLastIncreaseDate;
}

class SleepStore {
  static const _entriesKey = 'sleepEntries';
  static const _bedTargetKey = 'sleepBedTargetMinutes';
  static const _bedTargetStateKey = 'sleepBedTargetState';
  static const _themeModeKey = 'sleepThemeMode';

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
    final rawEntries = preferences.getString(_entriesKey);
    final decoded = rawEntries == null ? <Object?>[] : jsonDecode(rawEntries);
    if (decoded is! List) {
      throw const FormatException('Die gespeicherten Nächte sind ungültig.');
    }
    final entries = decoded.map((value) {
      if (value is! Map<String, dynamic>) {
        throw const FormatException('Ein gespeicherter Eintrag ist ungültig.');
      }
      return SleepEntry.fromJson(value);
    }).toList()..sort((a, b) => b.date.compareTo(a.date));

    final rawTargetState = preferences.getString(_bedTargetStateKey);
    final int target;
    final String? lastIncreaseDate;
    if (rawTargetState != null) {
      final decodedState = jsonDecode(rawTargetState);
      if (decodedState is! Map<String, dynamic> ||
          decodedState['minutes'] is! num) {
        throw const FormatException('Das Bettzeit-Ziel ist ungültig.');
      }
      final rawIncreaseDate = decodedState['lastIncreaseDate'];
      if (rawIncreaseDate != null && rawIncreaseDate is! String) {
        throw const FormatException(
          'Das Datum der letzten Ziel-Erhöhung ist ungültig.',
        );
      }
      lastIncreaseDate = rawIncreaseDate as String?;
      if (lastIncreaseDate != null &&
          DateTime.tryParse(lastIncreaseDate) == null) {
        throw const FormatException(
          'Das Datum der letzten Ziel-Erhöhung ist ungültig.',
        );
      }
      target = _normalizeBedTarget((decodedState['minutes'] as num).toInt());
    } else {
      final savedTarget = preferences.getInt(_bedTargetKey);
      target = _normalizeBedTarget(savedTarget ?? minimumBedTargetMinutes);
      lastIncreaseDate = null;
    }

    return StoredSleepData(
      entries: entries,
      bedTargetMinutes: target,
      bedTargetLastIncreaseDate: lastIncreaseDate,
    );
  }

  Future<void> saveEntries(List<SleepEntry> entries) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      _entriesKey,
      jsonEncode(entries.map((entry) => entry.toJson()).toList()),
    );
    if (!saved) {
      throw StateError('Die Nächte konnten nicht gespeichert werden.');
    }
  }

  Future<void> saveBedTarget(
    int minutes, {
    required String? lastIncreaseDate,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      _bedTargetStateKey,
      jsonEncode({'minutes': minutes, 'lastIncreaseDate': lastIncreaseDate}),
    );
    if (!saved) {
      throw StateError('Das Bettzeit-Ziel konnte nicht gespeichert werden.');
    }
  }

  Future<void> clearSleepData() async {
    final preferences = await SharedPreferences.getInstance();
    for (final key in [
      _entriesKey,
      _bedTargetKey,
      _bedTargetStateKey,
      'sleepKnowledgeCompletedModules',
      'sleepKnowledgeCertificateDate',
      'sleepKnowledgeLatestScore',
    ]) {
      final removed = await preferences.remove(key);
      if (!removed) {
        throw StateError(
          'Gespeicherte Schlafdaten konnten nicht gelöscht werden.',
        );
      }
    }
  }

  int _normalizeBedTarget(int minutes) {
    if (minutes < minimumBedTargetMinutes) return minimumBedTargetMinutes;
    return (minutes / bedTargetStepMinutes).round() * bedTargetStepMinutes;
  }
}
