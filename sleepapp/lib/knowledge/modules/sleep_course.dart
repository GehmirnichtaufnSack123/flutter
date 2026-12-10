import '../course/course_model.dart';
import 'm1_welcome_module.dart';
import 'm2_diary_module.dart';
import 'm3_how_sleep_works_module.dart';
import 'm4_why_it_persists_module.dart';
import 'm5_sleep_window_module.dart';
import 'm6_bed_and_sleep_module.dart';
import 'm7_difficult_days_module.dart';
import 'm8_thoughts_module.dart';
import 'm9_wind_down_module.dart';
import 'm10_habits_module.dart';
import 'm11_staying_on_track_module.dart';
import 'm12_my_path_module.dart';

// Ablauf nach einer CBT-I-Behandlung: beobachten → verstehen → Schlaffenster
// starten → begleitend weitere Werkzeuge (AWMF S3 Insomnie 2025; Edinger et
// al. 2021; Riemann et al. 2023).
//
// Abweichungen vom ursprünglichen Entwurf:
// - Wochen-Check-in 1 setzt M5 voraus, nicht M7: Die Anpassung des
//   Schlaffensters soll nicht warten, nur weil ein Modul offen ist. M8 setzt
//   dafür zusätzlich M7 voraus.
// - Nach Wochen-Check-in 2 folgen weitere Wochen-Check-ins im 7-Nächte-Takt,
//   damit M12 („nach mindestens vier Wochen“) erreichbar ist.
// - M10 setzt neben Wochen-Check-in 2 auch M9 voraus.

const String sleepWindowStepId = 'm5-sleep-window';

const sleepCourse = CourseDefinition(
  sleepWindowStepId: sleepWindowStepId,
  steps: [
    ModuleStep(
      number: 1,
      id: 'm1-welcome',
      title: 'Willkommen',
      preview:
          'Warum du wach liegst, was das Training dagegen tut und worauf es '
          'bei dir besonders ankommt.',
      unlock: AlwaysUnlocked(),
      module: welcomeModule,
    ),
    ModuleStep(
      number: 2,
      id: 'm2-diary',
      title: 'Dein Schlaftagebuch',
      preview:
          'Warum das Tagebuch dein wichtigstes Werkzeug ist – mit einem '
          'geführten Probe-Eintrag.',
      unlock: AlwaysUnlocked(),
      module: diaryModule,
    ),
    CheckInStep(
      kind: CheckInKind.short,
      id: 'checkin-first-look',
      title: 'Erster Blick',
      preview: 'Elli schaut mit dir auf deine ersten Nächte.',
      unlock: AllOf([
        AfterStep('m2-diary'),
        NewDiaryEntries(3, sinceStep: 'm2-diary'),
      ]),
    ),
    ModuleStep(
      number: 3,
      id: 'm3-how-sleep-works',
      title: 'Wie Schlaf funktioniert',
      preview:
          'Schlafdruck, innere Uhr, Schlafphasen – und warum kurze '
          'Wachphasen normal sind.',
      unlock: AfterStep('checkin-first-look'),
      module: howSleepWorksModule,
    ),
    ModuleStep(
      number: 4,
      id: 'm4-why-it-persists',
      title: 'Warum Schlafprobleme bleiben',
      preview:
          'Was Schlafprobleme in Gang hält – und wo du den Kreislauf '
          'unterbrechen kannst.',
      unlock: AllOf([
        AfterStep('m3-how-sleep-works'),
        NewDiaryEntries(4, sinceStep: 'm3-how-sleep-works'),
      ]),
      module: whyItPersistsModule,
    ),
    ModuleStep(
      number: 5,
      id: sleepWindowStepId,
      title: 'Dein Schlaffenster',
      preview:
          'Aus deiner Ausgangswoche planst du gemeinsam mit Elli dein '
          'Schlaffenster.',
      unlock: AllOf([
        AfterStep('m4-why-it-persists'),
        ValidBaseline(nights: 7, withinDays: 14),
      ]),
      module: sleepWindowModule,
    ),
    ModuleStep(
      number: 6,
      id: 'm6-bed-and-sleep',
      title: 'Bett und Schlaf neu verbinden',
      preview: 'Wie dein Bett wieder zum Ort für Schlaf wird.',
      unlock: AllOf([
        AfterStep(sleepWindowStepId),
        NewDiaryEntries(2, sinceStep: sleepWindowStepId),
      ]),
      module: bedAndSleepModule,
    ),
    ModuleStep(
      number: 7,
      id: 'm7-difficult-days',
      title: 'Durch schwierige Tage',
      preview:
          'Müdigkeit in den ersten Wochen, schlechte Nächte und Sicherheit '
          'im Alltag.',
      unlock: AllOf([
        AfterStep('m6-bed-and-sleep'),
        NewDiaryEntries(3, sinceStep: 'm6-bed-and-sleep'),
      ]),
      module: difficultDaysModule,
    ),
    CheckInStep(
      kind: CheckInKind.weekly,
      id: 'checkin-week-1',
      title: 'Wochen-Check-in 1',
      preview:
          'Deine erste Woche im Schlaffenster – und ob eine Anpassung passt.',
      unlock: AllOf([
        AfterStep(sleepWindowStepId),
        NightsSinceWindowStart(7),
      ]),
    ),
    ModuleStep(
      number: 8,
      id: 'm8-thoughts',
      title: 'Gedanken und Sorgen',
      preview: 'Was hilft, wenn nachts das Gedankenkarussell losgeht.',
      unlock: AllOf([
        AfterStep('m7-difficult-days'),
        AfterStep('checkin-week-1'),
      ]),
      module: thoughtsModule,
    ),
    ModuleStep(
      number: 9,
      id: 'm9-wind-down',
      title: 'Runterkommen',
      preview: 'Entspannung, Atmung und eine Pufferzeit vor dem Schlafen.',
      unlock: AllOf([
        AfterStep('m8-thoughts'),
        NewDiaryEntries(4, sinceStep: 'm8-thoughts'),
      ]),
      module: windDownModule,
    ),
    CheckInStep(
      kind: CheckInKind.weekly,
      id: 'checkin-week-2',
      title: 'Wochen-Check-in 2',
      preview: 'Wie sich deine Nächte entwickeln – und was als Nächstes passt.',
      unlock: AllOf([
        AfterStep('checkin-week-1'),
        NightsSinceLatest(7, stepIds: ['checkin-week-1']),
      ]),
    ),
    ModuleStep(
      number: 10,
      id: 'm10-habits',
      title: 'Schlafumgebung und Gewohnheiten',
      preview:
          'Licht, Koffein, Alkohol, Bewegung – was belegt ist und was Mythos.',
      unlock: AllOf([AfterStep('m9-wind-down'), AfterStep('checkin-week-2')]),
      module: habitsModule,
    ),
    ModuleStep(
      number: 11,
      id: 'm11-staying-on-track',
      title: 'Dranbleiben',
      preview: 'Dein Plan für schwierige Phasen und frühe Warnzeichen.',
      unlock: AllOf([
        AfterStep('m10-habits'),
        NewDiaryEntries(4, sinceStep: 'm10-habits'),
      ]),
      module: stayingOnTrackModule,
    ),
    ModuleStep(
      number: 12,
      id: 'm12-my-path',
      title: 'Mein Weg und Abschluss',
      preview:
          'Was sich bei dir verändert hat – mit Abschlussquiz und '
          'Lernnachweis.',
      unlock: AllOf([
        AfterStep('m11-staying-on-track'),
        WeeklyCheckInAfterWeeks(4),
      ]),
      module: myPathModule,
    ),
  ],
  recurringWeeklyCheckIn: CheckInStep(
    kind: CheckInKind.weekly,
    id: 'checkin-weekly',
    title: 'Wochen-Check-in',
    preview: 'Elli schaut mit dir auf deine letzte Woche.',
    unlock: NightsSinceLatest(
      7,
      stepIds: ['checkin-week-2', 'checkin-weekly'],
    ),
  ),
);
