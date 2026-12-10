import 'package:material_ui/material_ui.dart';

import 'activities/caffeine_calc_view.dart';
import 'activities/categorize_view.dart';
import 'activities/circadian_view.dart';
import 'activities/decision_view.dart';
import 'activities/diary_insight_view.dart';
import 'activities/diary_practice_view.dart';
import 'activities/final_quiz_view.dart';
import 'activities/goals_review_view.dart';
import 'activities/guided_exercise_view.dart';
import 'activities/hotspot_view.dart';
import 'activities/hypnogram_view.dart';
import 'activities/intake_view.dart';
import 'activities/loop_view.dart';
import 'activities/night_stages_view.dart';
import 'activities/notes_view.dart';
import 'activities/plan_view.dart';
import 'activities/pressure_view.dart';
import 'activities/profile_choice_view.dart';
import 'activities/safety_check_view.dart';
import 'activities/scene_view.dart';
import 'activities/sleep_window_setup_view.dart';
import 'activities/sleep_window_view.dart';
import 'activities/sort_view.dart';
import 'activities/thought_view.dart';
import 'activities/timeline_view.dart';
import 'course_session.dart';
import 'knowledge_model.dart';
import 'sleep_window_diary.dart';

class ActivityView extends StatelessWidget {
  const ActivityView({
    super.key,
    required this.activity,
    required this.session,
    required this.onCompleted,
  });

  final KnowledgeActivity activity;

  /// Für Übungen, die etwas im Kurszustand ablegen (etwa Ziele).
  final CourseSession session;
  final VoidCallback onCompleted;

  @override
  Widget build(BuildContext context) {
    // Kein default: Ein neuer Aktivitätstyp bricht den Build ab, bis er hier eingetragen ist.
    final Widget view = switch (activity) {
      DecisionActivity a => DecisionActivityView(
        activity: a,
        onCompleted: onCompleted,
      ),
      SortActivity a => SortActivityView(activity: a, onCompleted: onCompleted),
      HypnogramActivity a => HypnogramActivityView(
        activity: a,
        onCompleted: onCompleted,
      ),
      PressureActivity a => PressureActivityView(
        activity: a,
        onCompleted: onCompleted,
      ),
      CircadianActivity a => CircadianActivityView(
        activity: a,
        onCompleted: onCompleted,
      ),
      LoopActivity a => LoopActivityView(activity: a, onCompleted: onCompleted),
      SleepWindowActivity a => SleepWindowActivityView(
        activity: a,
        diary: SleepWindowDiary.fromEntries(session.entries),
        onCompleted: onCompleted,
      ),
      DiaryInsightActivity a => DiaryInsightActivityView(
        activity: a,
        session: session,
        onCompleted: onCompleted,
      ),
      SleepWindowSetupActivity a => SleepWindowSetupView(
        activity: a,
        session: session,
        onCompleted: onCompleted,
      ),
      ThoughtActivity a => ThoughtActivityView(
        activity: a,
        onCompleted: onCompleted,
      ),
      GuidedExerciseActivity a => GuidedExerciseActivityView(
        activity: a,
        onCompleted: onCompleted,
      ),
      PlanActivity a => PlanActivityView(activity: a, onCompleted: onCompleted),
      TimelineActivity a => TimelineActivityView(
        activity: a,
        onCompleted: onCompleted,
      ),
      ProfileChoiceActivity a => ProfileChoiceActivityView(
        activity: a,
        session: session,
        onCompleted: onCompleted,
      ),
      IntakeActivity a => IntakeActivityView(
        activity: a,
        session: session,
        onCompleted: onCompleted,
      ),
      NightStagesActivity a => NightStagesActivityView(
        activity: a,
        onCompleted: onCompleted,
      ),
      SafetyCheckActivity a => SafetyCheckActivityView(
        activity: a,
        onCompleted: onCompleted,
      ),
      DiaryPracticeActivity a => DiaryPracticeActivityView(
        activity: a,
        onCompleted: onCompleted,
      ),
      SceneActivity a => SceneActivityView(
        activity: a,
        onCompleted: onCompleted,
      ),
      CategorizeActivity a => CategorizeActivityView(
        activity: a,
        onCompleted: onCompleted,
      ),
      NotesActivity a => NotesActivityView(
        activity: a,
        session: session,
        onCompleted: onCompleted,
      ),
      CaffeineCalcActivity a => CaffeineCalcActivityView(
        activity: a,
        session: session,
        onCompleted: onCompleted,
      ),
      HotspotActivity a => HotspotActivityView(
        activity: a,
        onCompleted: onCompleted,
      ),
      FinalQuizActivity a => FinalQuizActivityView(
        activity: a,
        session: session,
        onCompleted: onCompleted,
      ),
      GoalsReviewActivity a => GoalsReviewActivityView(
        activity: a,
        session: session,
        onCompleted: onCompleted,
      ),
    };
    return view;
  }
}
