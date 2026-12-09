import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../app_theme.dart';
import '../activity_frame.dart';
import '../course_session.dart';
import '../knowledge_model.dart';
import '../soft_transitions.dart';

/// Auswahl über sich selbst (Nachttyp, Ziele). Mehrfachauswahl ist erlaubt;
/// jede Wahl wird sofort im Kurszustand gespeichert und zeigt ihre
/// Erklärung. Ändern ist jederzeit möglich, auch beim Wiederholen.
class ProfileChoiceActivityView extends StatefulWidget {
  const ProfileChoiceActivityView({
    super.key,
    required this.activity,
    required this.session,
    required this.onCompleted,
  });

  final ProfileChoiceActivity activity;
  final CourseSession session;
  final VoidCallback onCompleted;

  @override
  State<ProfileChoiceActivityView> createState() =>
      _ProfileChoiceActivityViewState();
}

class _ProfileChoiceActivityViewState extends State<ProfileChoiceActivityView> {
  late final Set<String> _selected = {
    ...widget.session.profileSelection(widget.activity.kind),
  };

  void _toggle(String id, bool selected) {
    setState(() => selected ? _selected.add(id) : _selected.remove(id));
    // In der Reihenfolge der Optionen speichern, nicht in Klick-Reihenfolge.
    final ordered = [
      for (final option in widget.activity.options)
        if (_selected.contains(option.id)) option.id,
    ];
    unawaited(widget.session.saveProfileSelection(widget.activity.kind, ordered));
    if (_selected.isNotEmpty) widget.onCompleted();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final activity = widget.activity;
    final chosen = [
      for (final option in activity.options)
        if (_selected.contains(option.id)) option,
    ];
    return ActivityFrame(
      title: activity.title,
      instruction: activity.instruction,
      learningGoal: activity.learningGoal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final option in activity.options)
                FilterChip(
                  label: Text(option.label),
                  selected: _selected.contains(option.id),
                  onSelected: (value) => _toggle(option.id, value),
                ),
            ],
          ),
          SoftSize(
            child: chosen.isEmpty
                ? Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      'Du kannst mehreres auswählen und es später ändern.',
                      style: TextStyle(color: palette.textMuted, fontSize: 13),
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final option in chosen)
                        Container(
                          margin: const EdgeInsets.only(top: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: palette.accent.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                option.label,
                                style: TextStyle(
                                  color: palette.text,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                option.explanation,
                                style: TextStyle(color: palette.text, height: 1.45),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
