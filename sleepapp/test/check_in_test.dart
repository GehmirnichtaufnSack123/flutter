import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:schlaf_tracker/knowledge/checkin/check_in_content.dart';
import 'package:schlaf_tracker/knowledge/checkin/check_in_model.dart';
import 'package:schlaf_tracker/knowledge/checkin/diary_metrics.dart';
import 'package:schlaf_tracker/knowledge/checkin/tips.dart';
import 'package:schlaf_tracker/knowledge/course/check_in_record.dart';
import 'package:schlaf_tracker/knowledge/course/sleep_focus.dart';
import 'package:schlaf_tracker/knowledge/course/course_progress.dart';
import 'package:schlaf_tracker/sleep_entry.dart';
import 'package:schlaf_tracker/sleep_report.dart';

final _now = DateTime(2026, 12, 20, 9);

/// Eine Nacht: 23:00 ins Bett, 07:00 aufgestanden (8 Stunden im Bett).
SleepEntry _night(
  String date, {
  int latency = 30,
  int waso = 30,
  String bedTime = '23:00',
  String lightsOut = '23:00',
  String finalWake = '07:00',
  String outOfBed = '07:00',
  int? quality,
  int? nap,
  bool? caffeine,
  bool? alcohol,
}) => SleepEntry(
  id: date.hashCode,
  date: date,
  bedTime: bedTime,
  lightsOutTime: lightsOut,
  sleepLatencyMinutes: latency,
  awakeningCount: waso > 0 ? 1 : 0,
  wakeAfterSleepOnsetMinutes: waso,
  finalWakeTime: finalWake,
  outOfBedTime: outOfBed,
  quality: quality,
  napMinutes: nap,
  caffeineAfter14: caffeine,
  alcoholEvening: alcohol,
);

List<SleepEntry> _nights(
  List<String> dates, {
  int latency = 30,
  int waso = 30,
  String lightsOut = '23:00',
  int? nap,
  bool? caffeine,
  bool? alcohol,
}) => [
  for (final date in dates)
    _night(
      date,
      latency: latency,
      waso: waso,
      bedTime: lightsOut,
      lightsOut: lightsOut,
      nap: nap,
      caffeine: caffeine,
      alcohol: alcohol,
    ),
];

const _three = ['2026-12-15', '2026-12-16', '2026-12-17'];

TipContext _context(
  List<SleepEntry> nights, {
  Map<String, Set<String>> answers = const {},
  Set<String> nightTypes = const {},
}) => TipContext(nights: nights, answers: answers, nightTypes: nightTypes);

CourseTip _tip(String id, TipCondition condition, {int priority = 1}) =>
    CourseTip(
      id: id,
      title: id,
      text: id,
      source: 'Test',
      condition: condition,
      priority: priority,
    );

CheckInRecord _record(
  DateTime at, {
  bool userStarted = false,
  Map<String, double> metrics = const {},
}) => CheckInRecord(
  definitionId: 'manual',
  at: at,
  userStarted: userStarted,
  metrics: metrics,
);

void main() {
  // Der PDF-Bericht lädt seine Schrift aus den App-Assets.
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() => initializeDateFormatting('de_DE'));

  group('Tipp-Bedingungen', () {
    test('datenbasierte Bedingungen brauchen mindestens drei Nächte', () {
      final two = _nights(['2026-12-15', '2026-12-16'], latency: 90, nap: 30);
      expect(const LongSleepLatency().matches(_context(two)), isFalse);
      expect(const NapsOnDays(days: 2).matches(_context(two)), isFalse);
      expect(_context(two).average((night) => night.sleepLatency), isNull);
    });

    test('Einschlafdauer und Wachzeit in der Nacht ab 30 Minuten', () {
      final long = _context(_nights(_three, latency: 45, waso: 40));
      final short = _context(_nights(_three, latency: 15, waso: 10));
      expect(const LongSleepLatency().matches(long), isTrue);
      expect(const LongSleepLatency().matches(short), isFalse);
      expect(const LongWakeAfterSleepOnset().matches(long), isTrue);
      expect(const LongWakeAfterSleepOnset().matches(short), isFalse);
      expect(
        const LongSleepLatency().reasonFor(long),
        contains('30 Minuten oder länger zum Einschlafen'),
      );
      expect(const LongSleepLatency().reasonFor(short), isNull);
    });

    test('Zeit im Bett vor „Licht aus“ und nach dem Aufwachen', () {
      final nights = [
        for (final date in _three)
          _night(
            date,
            bedTime: '22:15',
            lightsOut: '23:00',
            finalWake: '06:15',
            outOfBed: '07:00',
          ),
      ];
      expect(const LongBeforeLightsOut().matches(_context(nights)), isTrue);
      expect(const LongAfterFinalWake().matches(_context(nights)), isTrue);
      final tidy = _context(_nights(_three));
      expect(const LongBeforeLightsOut().matches(tidy), isFalse);
      expect(const LongAfterFinalWake().matches(tidy), isFalse);
    });

    test('Nickerchen, Koffein und Alkohol zählen Tage', () {
      final dates = [..._three, '2026-12-18'];
      expect(const NapsOnDays().matches(_context(_nights(dates, nap: 20))), isTrue);
      expect(const NapsOnDays().matches(_context(_nights(dates, nap: 0))), isFalse);
      expect(
        const CaffeineAfternoons().matches(_context(_nights(dates, caffeine: true))),
        isTrue,
      );
      expect(
        const CaffeineAfternoons().matches(_context(_nights(dates, caffeine: false))),
        isFalse,
      );
      final twoEvenings = [
        ..._nights(_three.take(2).toList(), alcohol: true),
        ..._nights(['2026-12-17', '2026-12-18'], alcohol: false),
      ];
      expect(const AlcoholEvenings().matches(_context(twoEvenings)), isTrue);
      expect(
        const AlcoholEvenings().reasonFor(_context(twoEvenings)),
        contains('Alkohol'),
      );
    });

    test('spätes Aufstehen am Wochenende (Nächte von Freitag und Samstag)', () {
      // 14.–17.12. sind Montag bis Donnerstag, 18./19.12. Freitag und Samstag.
      List<SleepEntry> week(String weekendOutOfBed) => [
        for (final date in ['2026-12-14', '2026-12-15', '2026-12-16', '2026-12-17'])
          _night(date),
        for (final date in ['2026-12-18', '2026-12-19'])
          _night(date, finalWake: weekendOutOfBed, outOfBed: weekendOutOfBed),
      ];
      expect(const WeekendSleepIn().matches(_context(week('08:30'))), isTrue);
      expect(const WeekendSleepIn().matches(_context(week('07:30'))), isFalse);
      // Ohne Werktage kein Vergleich.
      expect(
        const WeekendSleepIn().matches(
          _context([_night('2026-12-18'), _night('2026-12-19')]),
        ),
        isFalse,
      );
    });

    test('unregelmäßiges „Licht aus“, auch über Mitternacht hinweg', () {
      final irregular = [
        _night('2026-12-15', bedTime: '21:30', lightsOut: '21:30'),
        _night('2026-12-16', bedTime: '00:30', lightsOut: '00:30'),
        _night('2026-12-17', bedTime: '22:00', lightsOut: '22:00'),
      ];
      final regular = [
        _night('2026-12-15', bedTime: '23:30', lightsOut: '23:30'),
        _night('2026-12-16', bedTime: '00:10', lightsOut: '00:10'),
        _night('2026-12-17', bedTime: '23:50', lightsOut: '23:50'),
      ];
      expect(const IrregularLightsOut().matches(_context(irregular)), isTrue);
      expect(const IrregularLightsOut().matches(_context(regular)), isFalse);
    });

    test('Antworten, Nachttypen und Kombinationen', () {
      final context = _context(
        const [],
        answers: {
          'difficult': {'thoughts', 'tired'},
        },
        nightTypes: {'racing-thoughts'},
      );
      expect(const AnswerIs('difficult', 'thoughts').matches(context), isTrue);
      expect(const AnswerIs('difficult', 'falling-asleep').matches(context), isFalse);
      expect(const AnswerIs('clock', 'often').matches(context), isFalse);
      expect(const NightTypeIs('racing-thoughts').matches(context), isTrue);
      expect(const TipAlways().matches(context), isTrue);
      expect(const TipAlways().reasonFor(context), isNull);

      const all = TipAllOf([
        AnswerIs('difficult', 'thoughts'),
        NightTypeIs('racing-thoughts'),
      ]);
      expect(all.matches(context), isTrue);
      expect(all.reasonFor(context), contains('Antwort'));
      expect(all.reasonFor(context), contains('am Anfang des Kurses'));
      expect(
        const TipAllOf([TipAlways(), AnswerIs('clock', 'often')]).matches(context),
        isFalse,
      );

      const any = TipAnyOf([AnswerIs('clock', 'often'), NightTypeIs('racing-thoughts')]);
      expect(any.matches(context), isTrue);
      expect(any.reasonFor(context), contains('am Anfang des Kurses'));
      expect(
        const TipAnyOf([AnswerIs('clock', 'often')]).reasonFor(context),
        isNull,
      );
    });
  });

  group('selectTips', () {
    final library = [
      _tip('general', const TipAlways(), priority: 0),
      _tip('low', const TipAlways(), priority: 1),
      _tip('high-a', const TipAlways(), priority: 5),
      _tip('never', const AnswerIs('x', 'y'), priority: 9),
      _tip('high-b', const TipAlways(), priority: 5),
      _tip('mid', const TipAlways(), priority: 3),
    ];

    test('wählt höchstens drei passende Tipps, wichtigste zuerst', () {
      final tips = selectTips(library, _context(const []));
      expect(tips.map((tip) => tip.id), ['high-a', 'high-b', 'mid']);
    });

    test('ein passender Tipp zum eigenen Schwerpunkt kommt zuerst', () {
      const thoughts = CourseTip(
        id: 'focus',
        title: 'Titel',
        text: 'Text',
        source: 'Quelle',
        condition: TipAlways(),
        focuses: {SleepFocus.thoughts},
      );
      List<String> ids(Set<SleepFocus> focuses) => selectTips(
        [...library, thoughts],
        TipContext(nights: const [], focuses: focuses),
      ).map((tip) => tip.id).toList();

      expect(ids({SleepFocus.thoughts}), ['focus', 'high-a', 'high-b']);
      expect(ids({SleepFocus.days}), ['high-a', 'high-b', 'mid']);
    });

    test('Tipps vom letzten Check-in kommen erst, wenn nichts anderes passt', () {
      final tips = selectTips(
        library,
        _context(const []),
        recentlyShown: {'high-a', 'high-b'},
      );
      expect(tips.map((tip) => tip.id), ['mid', 'low', 'general']);

      final onlyRepeats = selectTips(
        library.take(3).toList(),
        _context(const []),
        recentlyShown: {'general', 'low', 'high-a'},
        max: 2,
      );
      expect(onlyRepeats.map((tip) => tip.id), ['high-a', 'low']);
    });

    test('die Bibliothek hat eindeutige Ids und immer einen passenden Tipp', () {
      final ids = tipLibrary.map((tip) => tip.id).toList();
      expect(ids.toSet(), hasLength(ids.length));
      expect(selectTips(tipLibrary, _context(const [])), isNotEmpty);
      for (final tip in tipLibrary) {
        expect(tip.source, isNotEmpty, reason: tip.id);
        expect(tipTitle(tip.id), tip.title);
      }
    });

    test('Daten und Antworten bestimmen die Tipps der Bibliothek', () {
      final tips = selectTips(
        tipLibrary,
        _context(
          _nights(_three, latency: 50, waso: 10),
          answers: {
            'clock': {'often'},
          },
        ),
      );
      expect(tips.map((tip) => tip.id), ['buffer-time', 'clock-away', 'keep-going']);

      // Der allgemeine Tipp füllt nur auf, wenn weniger als drei passen.
      final specific = selectTips(
        tipLibrary,
        _context(
          _nights(_three, latency: 50, waso: 10),
          answers: {
            'clock': {'often'},
            'difficult': {'tired'},
          },
        ),
      );
      expect(specific.map((tip) => tip.id), ['buffer-time', 'clock-away', 'tired-days']);
    });
  });

  group('Kennzahlen im Vergleich', () {
    // Ausgangswoche 1.–7.12. mit je 60 Minuten Einschlafen und Wachliegen,
    // letzte Woche (ab 13.12.) mit je 30 Minuten.
    final baseline = _nights([
      for (var day = 1; day <= 7; day++) '2026-12-0$day',
    ], latency: 60, waso: 60);
    final recent = _nights(['2026-12-14', ..._three, '2026-12-19']);

    test('vergleicht die letzte Woche mit den ersten Nächten', () {
      final comparison = compareToBaseline([...recent, ...baseline], _now);
      expect(comparison.recentNights, 5);
      expect(comparison.baselineNights, 7);
      final efficiency = comparison.metrics[DiaryMetric.efficiency]!;
      expect(efficiency.recentAverage, closeTo(88, 0.01));
      expect(efficiency.baselineAverage, closeTo(75, 0.01));
      expect(efficiency.improvement, closeTo(13, 0.01));
      expect(efficiency.isNotable, isTrue);
      final latency = comparison.metrics[DiaryMetric.sleepLatency]!;
      expect(latency.improvement, closeTo(30, 0.01));
      expect(latency.nights.map((night) => night.date).first, '2026-12-14');
      // Schlafqualität wurde nicht eingetragen.
      expect(comparison.metrics, isNot(contains(DiaryMetric.quality)));
    });

    test('ohne drei Nächte in der letzten Woche keine Kennzahlen', () {
      final comparison = compareToBaseline(
        [...baseline, ..._nights(['2026-12-18', '2026-12-19'])],
        _now,
      );
      expect(comparison.metrics, isEmpty);
    });

    test('ohne frühere Nächte gibt es keinen Vergleich', () {
      final comparison = compareToBaseline(recent, _now);
      expect(comparison.hasBaseline, isFalse);
      expect(comparison.metrics[DiaryMetric.efficiency]!.baselineAverage, isNull);
      expect(comparison.metrics[DiaryMetric.efficiency]!.isNotable, isFalse);
    });

    test('wählt die Effizienz und dann die auffälligsten Kennzahlen', () {
      final withBaseline = selectMetrics(
        compareToBaseline([...recent, ...baseline], _now),
      );
      expect(withBaseline, hasLength(3));
      expect(withBaseline.first.metric, DiaryMetric.efficiency);
      expect(
        withBaseline.map((metric) => metric.metric),
        isNot(contains(DiaryMetric.sleepDuration)),
      );

      final byNightType = selectMetrics(
        compareToBaseline(recent, _now),
        nightTypes: ['staying-asleep'],
        count: 2,
      );
      expect(byNightType.map((metric) => metric.metric), [
        DiaryMetric.efficiency,
        DiaryMetric.wakeAfterSleepOnset,
      ]);
      expect(selectMetrics(compareToBaseline(const [], _now)), isEmpty);
    });

    test('benennt Fortschritte konkret und ordnet Rückschläge ein', () {
      final progress = compareToBaseline([...recent, ...baseline], _now)
          .metrics[DiaryMetric.efficiency]!;
      final better = describeMetric(progress);
      expect(better.text, 'Schlafeffizienz ist von 75 % auf 88 % gestiegen. Das ist ein echter Schritt.');
      expect(better.spoken, contains('75 Prozent auf 88 Prozent'));

      final setback = compareToBaseline([
        ..._nights(['2026-12-01', '2026-12-02', '2026-12-03'], latency: 20),
        ..._nights(_three, latency: 50),
      ], _now).metrics[DiaryMetric.sleepLatency]!;
      expect(describeMetric(setback).text, contains('gestiegen'));
      expect(describeMetric(setback).text, contains('Schwankungen gehören dazu'));
      expect(describeMetric(setback).text, isNot(contains('echter Schritt')));

      final steady = compareToBaseline([
        ..._nights(['2026-12-01', '2026-12-02', '2026-12-03'], latency: 30),
        ..._nights(_three, latency: 32),
      ], _now).metrics[DiaryMetric.sleepLatency]!;
      expect(describeMetric(steady).text, contains('ungefähr wie zu Beginn'));

      final first = compareToBaseline(recent, _now).metrics[DiaryMetric.efficiency]!;
      expect(
        describeMetric(first).text,
        'Schlafeffizienz im Schnitt der letzten Nächte: 88 %.',
      );
    });
  });

  group('Warnzeichen', () {
    const poor = {'efficiency': 65.0, 'sleepDuration': 280.0};
    const fine = {'efficiency': 85.0, 'sleepDuration': 400.0};

    test('Antworten führen zu Hinweisen, Hoffnungslosigkeit zur Krise', () {
      final warnings = checkInWarnings(
        answers: {
          moodQuestionId: {lowMoodOptionId},
          hopelessQuestionId: {yesOptionId},
          sleepinessQuestionId: {yesOptionId},
        },
        metrics: fine,
        previous: null,
        now: _now,
      );
      expect(warnings, [
        CheckInWarning.crisis,
        CheckInWarning.lowMood,
        CheckInWarning.daytimeSleepiness,
      ]);
      expect(
        checkInWarnings(
          answers: {
            moodQuestionId: {'good'},
            sleepinessQuestionId: {'no'},
          },
          metrics: fine,
          previous: null,
          now: _now,
        ),
        isEmpty,
      );
    });

    test('sehr niedrige Werte erst in zwei getrennten Check-ins', () {
      List<CheckInWarning> warn(CheckInRecord? previous) => checkInWarnings(
        answers: const {},
        metrics: poor,
        previous: previous,
        now: _now,
      );
      expect(warn(null), isEmpty);
      expect(
        warn(_record(_now.subtract(const Duration(days: 7)), metrics: poor)),
        [CheckInWarning.persistentlyPoor],
      );
      // Zu kurz danach: dieselben Nächte.
      expect(
        warn(_record(_now.subtract(const Duration(days: 2)), metrics: poor)),
        isEmpty,
      );
      expect(
        warn(_record(_now.subtract(const Duration(days: 7)), metrics: fine)),
        isEmpty,
      );
    });
  });

  group('Drei-Tage-Regel', () {
    test('höchstens ein angebotener Check-in in drei Tagen', () {
      const empty = CourseProgress();
      expect(mayOfferCheckIn(empty, _now), isTrue);

      final recent = empty.withCheckIn(
        _record(_now.subtract(const Duration(days: 2))),
      );
      expect(mayOfferCheckIn(recent, _now), isFalse);

      final older = empty.withCheckIn(
        _record(_now.subtract(const Duration(days: 3))),
      );
      expect(mayOfferCheckIn(older, _now), isTrue);
    });

    test('selbst gestartete Check-ins zählen nicht mit', () {
      final progress = const CourseProgress()
          .withCheckIn(_record(_now.subtract(const Duration(days: 4))))
          .withCheckIn(
            _record(_now.subtract(const Duration(hours: 5)), userStarted: true),
          );
      expect(mayOfferCheckIn(progress, _now), isTrue);
    });
  });

  group('Gespeicherte Check-ins', () {
    final record = CheckInRecord(
      definitionId: 'first-look',
      stepId: 'checkin-first-look',
      at: DateTime(2026, 12, 18, 8, 15),
      userStarted: false,
      answers: const {
        'mood': ['mixed'],
        'difficult': ['thoughts', 'tired'],
        'sleepiness': ['no'],
      },
      metrics: const {'efficiency': 82.5, 'sleepLatency': 25},
      baselineMetrics: const {'efficiency': 74},
      tipIds: const ['worry-time', 'tired-days'],
      warnings: const ['lowMood'],
    );

    test('JSON hin und zurück', () {
      final copy = CheckInRecord.fromJson(record.toJson())!;
      expect(copy.definitionId, 'first-look');
      expect(copy.stepId, 'checkin-first-look');
      expect(copy.at, record.at);
      expect(copy.userStarted, isFalse);
      expect(copy.answers, record.answers);
      expect(copy.metrics, record.metrics);
      expect(copy.baselineMetrics, record.baselineMetrics);
      expect(copy.tipIds, record.tipIds);
      expect(copy.warnings, record.warnings);
    });

    test('unbrauchbare Einträge werden übersprungen', () {
      expect(CheckInRecord.fromJson(null), isNull);
      expect(CheckInRecord.fromJson({'definitionId': 'manual'}), isNull);
      expect(CheckInRecord.fromJson({'at': '2026-12-18T08:00:00'}), isNull);

      final progress = CourseProgress.fromJson({
        ...const CourseProgress().withCheckIn(record).toJson(),
        'checkIns': [
          'kaputt',
          record.toJson(),
          {'definitionId': 'manual'},
        ],
      });
      expect(progress.checkIns, hasLength(1));
    });

    test('der Kursstand hält Check-ins zeitlich sortiert', () {
      final earlier = _record(DateTime(2026, 12, 10));
      final progress = const CourseProgress().withCheckIn(record).withCheckIn(earlier);
      expect(progress.checkIns.map((r) => r.at), [earlier.at, record.at]);
      expect(progress.lastCheckIn?.at, record.at);

      final copy = CourseProgress.fromJson(progress.toJson());
      expect(copy.checkIns, hasLength(2));
      expect(copy.lastCheckIn?.definitionId, 'first-look');
    });

    test('Beschreibung für Verlauf und Bericht ohne Krisenantwort', () {
      final lines = {
        for (final line in describeCheckIn(record)) line.label: line.value,
      };
      expect(lines['Befinden'], 'Durchwachsen');
      expect(lines['Kennzahlen'], contains('Schlafeffizienz 83 %'));
      expect(lines['Schwierig war'], 'Grübeln, Müdigkeit am Tag');
      expect(lines['Tipps'], contains(tipTitle('worry-time')));
      expect(lines['Hinweise'], 'Gedrückte Stimmung angesprochen');

      final withCrisisAnswer = CheckInRecord(
        definitionId: 'manual',
        at: record.at,
        userStarted: true,
        answers: const {
          'mood': ['low'],
          'hopeless': ['yes'],
        },
      );
      expect(
        describeCheckIn(withCrisisAnswer).map((line) => line.label),
        isNot(contains('hopeless')),
      );
      expect(checkInTitle('first-look'), 'Erster Blick');
      expect(checkInTitle('unbekannt'), 'Check-in');
    });

    test('der Bericht nimmt Check-ins nur auf Wunsch auf', () async {
      final nights = _nights(['2026-12-16', '2026-12-17', '2026-12-18']);
      final without = await createSleepReportPdf(
        nights,
        includeComments: false,
        generatedAt: _now,
      );
      final withCheckIns = await createSleepReportPdf(
        nights,
        includeComments: false,
        generatedAt: _now,
        checkIns: [record],
      );
      final outsidePeriod = await createSleepReportPdf(
        nights,
        includeComments: false,
        generatedAt: _now,
        checkIns: [_record(DateTime(2026, 11, 1))],
      );
      expect(withCheckIns.length, greaterThan(without.length));
      expect(outsidePeriod.length, without.length);
    });
  });
}
