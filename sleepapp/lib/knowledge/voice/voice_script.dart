import '../checkin/check_in_content.dart';
import '../course/course_model.dart';
import '../course_session.dart';
import '../knowledge_model.dart';
import '../modules/sleep_course.dart';
import 'voice_key.dart';

/// Höchste Zahl an Nächten, für die es eine Aufnahme gibt. Darüber spricht
/// die Gerätestimme den Satz.
const maxRecordedNightCount = 120;

/// Längste Dauer in Minuten, für die es eine Aufnahme gibt (16 Stunden).
const maxRecordedDurationMinutes = 16 * 60;

/// Ellis Hörprobe in den Einstellungen.
const voiceSampleText =
    'Hallo, ich bin Elli. So klinge ich, wenn ich dir im Kurs etwas erkläre.';

/// Alles, was Elli fest sagen kann, als einzelne Aufnahmen: Kurssätze,
/// Hinweise zu Übungen, feste Check-in-Sätze, die Hörprobe und die Bausteine
/// für eingesetzte Werte. Sortiert und ohne Doppelte; das Skript
/// tool/generate_voice.dart erzeugt daraus die Aufnahmen.
///
/// Sätze, die eine Seite erst zur Laufzeit zusammensetzt, fehlen hier und
/// werden von der Gerätestimme gesprochen.
///
/// Mit [moduleId] kommen nur die Sätze dieses Moduls, die Hörprobe und die
/// Wertebausteine, etwa um ein einzelnes Modul probezuhören.
List<String> voiceScript({String? moduleId}) {
  final segments = <String>{};

  void add(String text) {
    final normalized = normalizeVoiceText(text);
    if (normalized.isNotEmpty) segments.add(normalized);
  }

  void line(OwlLine? owl) {
    if (owl == null) return;
    for (final part in splitSpokenTemplate(
      owl.spokenText ?? spokenFallback(owl.text),
    )) {
      if (!part.isValue) add(part.text);
    }
    line(owl.simpler);
    line(owl.fallback);
  }

  for (final step in sleepCourse.steps) {
    if (step case ModuleStep(:final module?)
        when moduleId == null || module.id == moduleId) {
      for (final slide in module.slides) {
        // Auf Vortragsfolien steht Ellis Zeile nur in der Lesefassung.
        if (slide.talk == null) line(slide.owl);
        if (slide.talk case final talk?) {
          for (final section in talk.sections) {
            line(section.line);
          }
          line(talk.simpler);
        }
        if (slide.ask case final ask?) {
          line(ask.prompt);
          for (final choice in ask.choices) {
            line(choice.reply);
          }
        }
        if (slide.activity?.hint case final hint?) add(spokenFallback(hint));
      }
      for (final question in module.questions) {
        for (final option in question.options) {
          add(spokenFallback(quizReply(option)));
        }
      }
      line(moduleClosingLine(module));
    }
  }

  if (moduleId == null) {
    for (final checkIn in allCheckIns) {
      line(checkIn.greeting);
    }
    add(spokenFallback(moodQuestion.prompt));
    for (final option in moodQuestion.options) {
      line(option.reply);
    }
  }

  add(voiceSampleText);
  voiceValueSegments().forEach(add);
  return segments.toList()..sort();
}

/// Alle Werte, die `CourseDataContext` in Ellis Sätze einsetzen kann, in
/// der Vorlese-Fassung.
Iterable<String> voiceValueSegments() sync* {
  for (var percent = 0; percent <= 100; percent++) {
    yield '$percent Prozent';
  }
  for (var nights = 1; nights <= CourseDataContext.averageWindow; nights++) {
    yield '$nights';
  }
  yield 'eine Nacht';
  for (var nights = 2; nights <= maxRecordedNightCount; nights++) {
    yield '$nights Nächte';
  }
  for (var minutes = 0; minutes <= maxRecordedDurationMinutes; minutes++) {
    yield spokenDuration(minutes).spoken;
  }
}
