import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:schlaf_tracker/knowledge/course/course_progress.dart';
import 'package:schlaf_tracker/knowledge/course/course_store.dart';
import 'package:schlaf_tracker/knowledge/knowledge_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

final now = DateTime(2026, 12, 20, 9, 30);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('Kursfortschritt', () {
    test('übersteht Speichern und Laden unverändert', () {
      final progress = CourseProgress(
        completions: {
          'm1-welcome': [DateTime(2026, 12, 1, 20)],
          'checkin-weekly': [DateTime(2026, 12, 8), DateTime(2026, 12, 15)],
        },
        unlockedAt: {'m2-diary': DateTime(2026, 12, 1)},
        sleepWindow: SleepWindowState(
          status: SleepWindowStatus.paused,
          startNight: '2026-12-02',
          targetMinutes: 375,
          wakeTime: '06:30',
          pausedAt: DateTime(2026, 12, 10),
        ),
        goals: const ['schneller einschlafen'],
        nightTypes: const ['grübeln'],
        intake: const {
          ProfileKind.since: ['years'],
          ProfileKind.diaryFocus: ['stayingAsleep'],
        },
        readAloud: true,
        certificateDate: DateTime(2026, 11, 1),
        latestQuizScore: 7,
      );

      final restored = CourseProgress.fromJson(
        jsonDecode(jsonEncode(progress.toJson())) as Map<String, dynamic>,
      );

      expect(restored.toJson(), progress.toJson());
      expect(restored.profile(ProfileKind.since), ['years']);
      expect(restored.latestCompletion(['checkin-weekly']), DateTime(2026, 12, 15));
    });

    test('Vorlesen ist standardmäßig aus', () {
      expect(const CourseProgress().readAloud, isFalse);
    });

    test('meldet Fortschritt einer neueren App-Version', () {
      expect(
        () => CourseProgress.fromJson({'schemaVersion': 99}),
        throwsFormatException,
      );
    });

    test('Freischaltzeitpunkte werden nicht überschrieben', () {
      final first = const CourseProgress().withUnlocked(['m2-diary'], DateTime(2026, 1, 1));
      final again = first.withUnlocked(['m2-diary', 'm1-welcome'], DateTime(2026, 2, 1));

      expect(again.unlockedAt['m2-diary'], DateTime(2026, 1, 1));
      expect(again.unlockedAt['m1-welcome'], DateTime(2026, 2, 1));
    });
  });

  group('Übernahme aus dem früheren Lernbereich', () {
    test('ordnet alte Module den neuen Schritten zu', () {
      final progress = migrateLegacyProgress(
        completedModuleIds: const [
          'start',
          'journal',
          'three-p',
          'sleep-window',
          'thoughts',
          'unbekannt',
        ],
        certificateDate: null,
        latestQuizScore: null,
        legacyBedTargetMinutes: null,
        now: now,
      );

      expect(progress.isCompleted('m1-welcome'), isTrue);
      expect(progress.isCompleted('m2-diary'), isTrue);
      expect(progress.isCompleted('m8-thoughts'), isTrue);
      // Nur ein Teil von M4: frei, aber nicht abgeschlossen.
      expect(progress.isCompleted('m4-why-it-persists'), isFalse);
      expect(progress.unlockedAt, contains('m4-why-it-persists'));
      // Das Schlaffenster startet erst nach den Sicherheitsfragen.
      expect(progress.isCompleted('m5-sleep-window'), isFalse);
      expect(progress.unlockedAt, contains('m5-sleep-window'));
      expect(progress.sleepWindow.status, SleepWindowStatus.notStarted);
    });

    test('M4 gilt als abgeschlossen, wenn beide früheren Teile erledigt sind', () {
      final progress = migrateLegacyProgress(
        completedModuleIds: const ['three-p', 'insomnia-cycle'],
        certificateDate: null,
        latestQuizScore: null,
        legacyBedTargetMinutes: null,
        now: now,
      );

      expect(progress.isCompleted('m4-why-it-persists'), isTrue);
    });

    test('ein altes Bettzeit-Ziel wird in M5 nur angeboten', () {
      final progress = migrateLegacyProgress(
        completedModuleIds: const [],
        certificateDate: DateTime(2026, 6, 1),
        latestQuizScore: 7,
        legacyBedTargetMinutes: 390,
        now: now,
      );

      expect(progress.sleepWindow.status, SleepWindowStatus.pendingLegacy);
      expect(progress.sleepWindow.legacyTargetMinutes, 390);
      expect(progress.sleepWindow.targetMinutes, isNull);
      expect(progress.certificateDate, DateTime(2026, 6, 1));
      expect(progress.latestQuizScore, 7);
    });

    test('der Speicher übernimmt einmalig und danach den eigenen Stand', () async {
      SharedPreferences.setMockInitialValues({
        'sleepKnowledgeCompletedModules': ['start', 'sleep-behavior'],
        'sleepKnowledgeCertificateDate': '2026-05-01T10:00:00.000',
        'sleepKnowledgeLatestScore': 8,
      });
      final store = CourseStore();

      final migrated = await store.load(legacyBedTargetMinutes: 360, now: now);
      expect(migrated.isCompleted('m1-welcome'), isTrue);
      expect(migrated.isCompleted('m6-bed-and-sleep'), isTrue);
      expect(migrated.sleepWindow.legacyTargetMinutes, 360);

      await store.save(migrated.withCompletion('m2-diary', now));
      final reloaded = await store.load(legacyBedTargetMinutes: 360, now: now);
      expect(reloaded.isCompleted('m2-diary'), isTrue);
    });

    test('ohne frühere Daten beginnt der Kurs leer', () async {
      final progress = await CourseStore().load(
        legacyBedTargetMinutes: null,
        now: now,
      );

      expect(progress.completions, isEmpty);
      final preferences = await SharedPreferences.getInstance();
      expect(preferences.getString(CourseStore.progressKey), isNull);
    });
  });
}
