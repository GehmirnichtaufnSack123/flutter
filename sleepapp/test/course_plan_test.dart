import 'package:flutter_test/flutter_test.dart';
import 'package:schlaf_tracker/knowledge/course/course_plan.dart';
import 'package:schlaf_tracker/knowledge/course/course_progress.dart';

void main() {
  test('ohne Notizen gibt es keinen Plan', () {
    expect(coursePlanNotes(const CourseProgress()), isEmpty);
  });

  test('Plan folgt der Reihenfolge Erste Hilfe, Pufferzeit, Grübelzeit', () {
    final progress = const CourseProgress().withNotes({
      'm8-worry-time': '18 Uhr am Küchentisch',
      'm9-buffer-start': '21:30',
      'm11-first-steps': 'Aufstehzeit halten',
      'm11-warning-signs': '',
    });

    final notes = coursePlanNotes(progress);

    expect(notes.map((n) => n.section), [
      'Erste-Hilfe-Karte',
      'Pufferzeit',
      'Grübelzeit',
    ]);
    expect(notes.first.label, 'Meine ersten Schritte');
    expect(notes.first.text, 'Aufstehzeit halten');
    expect(notes.last.text, '18 Uhr am Küchentisch');
  });

  test('der Gedankenparkplatz bleibt privat und kommt nie in den Bericht', () {
    final progress = const CourseProgress().withNotes({
      'm8-parking': 'Sorge um die Arbeit',
      'm8-worry-time': '18 Uhr',
    });

    final notes = coursePlanNotes(progress);

    expect(notes, hasLength(1));
    expect(notes.any((n) => n.text.contains('Sorge')), isFalse);
  });
}
