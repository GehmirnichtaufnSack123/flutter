import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:schlaf_tracker/app_theme.dart';
import 'package:schlaf_tracker/knowledge/course/course_model.dart';
import 'package:schlaf_tracker/knowledge/course_session.dart';
import 'package:schlaf_tracker/knowledge/knowledge_model.dart';
import 'package:schlaf_tracker/knowledge/module_player.dart';
import 'package:schlaf_tracker/knowledge/modules/sleep_course.dart';
import 'package:schlaf_tracker/knowledge/owl_voice.dart';

class _SilentVoice extends OwlVoice {
  @override
  Future<void> speak(String text, {List<String>? parts}) async {}

  @override
  Future<void> stop() async {}
}

/// Jede Folie jedes Moduls einmal auf einem schmalen Telefon, hell und
/// dunkel: Kein Inhalt darf überlaufen oder eine Ausnahme auslösen.
void main() {
  final modules = [
    for (final step in sleepCourse.steps)
      if (step case ModuleStep(:final module?)) module,
  ];

  for (final module in modules) {
    for (final (brightness, textScale) in [
      (Brightness.light, 1.0),
      (Brightness.dark, 1.0),
      // Große Schrift aus den Systemeinstellungen.
      (Brightness.light, 2.0),
    ]) {
      testWidgets(
          '${module.title} (${brightness.name}, Schrift ${textScale}x) zeigt jede Folie', (
        tester,
      ) async {
        await tester.binding.setSurfaceSize(const Size(360, 780));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        for (final slide in module.slides) {
          // Ein Modul mit nur dieser Folie: Die Folie steht dann auf der
          // ersten Seite, ohne die Übungen davor lösen zu müssen.
          final single = KnowledgeModule(
            id: module.id,
            title: module.title,
            subtitle: module.subtitle,
            estimatedMinutes: module.estimatedMinutes,
            slides: [slide],
            questions: module.questions,
            dailyTask: module.dailyTask,
            takeaways: module.takeaways,
            sources: module.sources,
          );
          await tester.pumpWidget(
            MaterialApp(
              key: ValueKey('${module.id}-${slide.title}'),
              theme: buildSleepTheme(brightness),
              home: MediaQuery(
                data: MediaQueryData(
                  size: const Size(360, 780),
                  disableAnimations: true,
                  textScaler: TextScaler.linear(textScale),
                ),
                child: ModulePlayerPage(
                  module: single,
                  session: MemoryCourseSession(clock: () => DateTime(2026, 12, 9, 10)),
                  voice: _SilentVoice(),
                  clock: () => DateTime(2026, 12, 9, 10),
                  onFinished: () async {},
                ),
              ),
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 700));
          expect(tester.takeException(), isNull, reason: slide.title);
          expect(find.text(slide.title), findsWidgets, reason: slide.title);
        }
      });
    }
  }
}
