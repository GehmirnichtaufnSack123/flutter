import '../knowledge_model.dart';
import '../modules/m11_staying_on_track_module.dart';
import '../modules/m8_thoughts_module.dart';
import '../modules/m9_wind_down_module.dart';
import 'course_progress.dart';

/// Eine Notiz aus dem Kurs für den persönlichen Plan im PDF-Bericht.
typedef PlanNote = ({String section, String label, String text});

/// Was aus den Kursnotizen in den PDF-Bericht darf, wenn man es auswählt:
/// Erste-Hilfe-Karte, Pufferzeit und der Termin der Grübelzeit. Der
/// Gedankenparkplatz bleibt bewusst draußen, weil dort private Sorgen stehen.
const List<(String section, List<NotePrompt> prompts)> _planSections = [
  ('Erste-Hilfe-Karte', firstAidPrompts),
  ('Pufferzeit', bufferTimePrompts),
  ('Grübelzeit', worryTimePrompts),
];

/// Private Sorgen vom Gedankenparkplatz.
const _private = {'m8-parking'};

List<PlanNote> coursePlanNotes(CourseProgress progress) => [
  for (final (section, prompts) in _planSections)
    for (final prompt in prompts)
      if (!_private.contains(prompt.id))
        if (progress.notes[prompt.id] case final String text
            when text.isNotEmpty)
          (section: section, label: prompt.label, text: text),
];
