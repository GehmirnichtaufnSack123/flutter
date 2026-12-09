import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'course_progress.dart';

/// Speichert den Kursfortschritt lokal. Die Schlüssel beginnen mit
/// `course_`, damit „Schlafdaten löschen“ sie mit entfernt.
class CourseStore {
  static const progressKey = 'course_progress';
  static const debugUnlockAllKey = 'course_debugUnlockAll';

  // Schlüssel des früheren Lernbereichs.
  static const legacyCompletedKey = 'sleepKnowledgeCompletedModules';
  static const legacyCertificateKey = 'sleepKnowledgeCertificateDate';
  static const legacyScoreKey = 'sleepKnowledgeLatestScore';

  /// Lädt den Fortschritt. Gibt es noch keinen, wird er einmalig aus dem
  /// früheren Lernbereich und einem vorhandenen Bettzeit-Ziel aufgebaut.
  Future<CourseProgress> load({
    required int? legacyBedTargetMinutes,
    required DateTime now,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(progressKey);
    if (raw != null) {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Der Kursfortschritt ist ungültig.');
      }
      return CourseProgress.fromJson(decoded);
    }
    final legacyCompleted =
        preferences.getStringList(legacyCompletedKey) ?? const [];
    final certificate = preferences.getString(legacyCertificateKey);
    final hasLegacy =
        legacyCompleted.isNotEmpty ||
        certificate != null ||
        legacyBedTargetMinutes != null;
    if (!hasLegacy) return const CourseProgress();
    final migrated = migrateLegacyProgress(
      completedModuleIds: legacyCompleted,
      certificateDate: certificate == null
          ? null
          : DateTime.tryParse(certificate),
      latestQuizScore: preferences.getInt(legacyScoreKey),
      legacyBedTargetMinutes: legacyBedTargetMinutes,
      now: now,
    );
    await save(migrated);
    return migrated;
  }

  Future<void> save(CourseProgress progress) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      progressKey,
      jsonEncode(progress.toJson()),
    );
    if (!saved) {
      throw StateError('Der Kursfortschritt konnte nicht gespeichert werden.');
    }
  }

  Future<bool> loadDebugUnlockAll() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(debugUnlockAllKey) ?? false;
  }

  Future<void> saveDebugUnlockAll(bool value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(debugUnlockAllKey, value);
  }
}
