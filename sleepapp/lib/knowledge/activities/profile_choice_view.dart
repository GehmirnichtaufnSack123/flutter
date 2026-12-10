import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../app_theme.dart';
import '../activity_frame.dart';
import '../course/sleep_focus.dart';
import '../course_session.dart';
import '../focus_card.dart';
import '../knowledge_model.dart';
import '../soft_transitions.dart';

/// Auswahl über sich selbst (Ziele, eigene Faktoren). Mehrfachauswahl ist
/// erlaubt; jede Wahl wird sofort im Kurszustand gespeichert und zeigt ihre
/// Erklärung. Ändern ist jederzeit möglich, auch beim Wiederholen.
class ProfileChoiceActivityView extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return ActivityFrame(
      title: activity.title,
      instruction: activity.instruction,
      learningGoal: activity.learningGoal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (activity.showsFocus) ...[
            FocusCard(focuses: sleepFocuses(session.profileSelection)),
            const SizedBox(height: 18),
          ],
          ProfileOptionPicker(
            kind: activity.kind,
            options: activity.options,
            multiple: true,
            session: session,
            onChanged: (selected) {
              if (selected.isNotEmpty) onCompleted();
            },
            emptyHint: 'Du kannst mehreres auswählen und es später ändern.',
          ),
        ],
      ),
    );
  }
}

/// Antwort-Chips zu einer Frage über sich selbst, mit der Erklärung zu jeder
/// gewählten Antwort. Speichert jede Änderung sofort.
class ProfileOptionPicker extends StatefulWidget {
  const ProfileOptionPicker({
    super.key,
    required this.kind,
    required this.options,
    required this.multiple,
    required this.session,
    this.onChanged,
    this.emptyHint,
  });

  final ProfileKind kind;
  final List<ProfileOption> options;
  final bool multiple;
  final CourseSession session;
  final ValueChanged<Set<String>>? onChanged;

  /// Hinweis, solange nichts gewählt ist.
  final String? emptyHint;

  @override
  State<ProfileOptionPicker> createState() => _ProfileOptionPickerState();
}

class _ProfileOptionPickerState extends State<ProfileOptionPicker> {
  late final Set<String> _selected = {
    ...widget.session.profileSelection(widget.kind),
  };

  void _toggle(ProfileOption option, bool selected) {
    setState(() {
      if (!selected) {
        _selected.remove(option.id);
        return;
      }
      if (!widget.multiple || option.exclusive) {
        _selected.clear();
      } else {
        for (final other in widget.options) {
          if (other.exclusive) _selected.remove(other.id);
        }
      }
      _selected.add(option.id);
    });
    // In der Reihenfolge der Optionen speichern, nicht in Klick-Reihenfolge.
    final ordered = [
      for (final option in widget.options)
        if (_selected.contains(option.id)) option.id,
    ];
    unawaited(widget.session.saveProfileSelection(widget.kind, ordered));
    widget.onChanged?.call({..._selected});
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final hint = widget.emptyHint;
    final chosen = [
      for (final option in widget.options)
        if (_selected.contains(option.id)) option,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final option in widget.options)
              widget.multiple
                  ? FilterChip(
                      label: Text(option.label),
                      selected: _selected.contains(option.id),
                      onSelected: (value) => _toggle(option, value),
                    )
                  : ChoiceChip(
                      label: Text(option.label),
                      selected: _selected.contains(option.id),
                      onSelected: (value) => _toggle(option, value),
                    ),
          ],
        ),
        SoftSize(
          child: chosen.isEmpty
              ? hint == null
                    ? const SizedBox(width: double.infinity)
                    : Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(
                          hint,
                          style: TextStyle(
                            color: palette.textMuted,
                            fontSize: 13,
                          ),
                        ),
                      )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final option in chosen) _Explanation(option: option),
                  ],
                ),
        ),
      ],
    );
  }
}

class _Explanation extends StatelessWidget {
  const _Explanation({required this.option});

  final ProfileOption option;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    return Semantics(
      liveRegion: true,
      child: Container(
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
              style: TextStyle(color: palette.text, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              option.explanation,
              style: TextStyle(color: palette.text, height: 1.45),
            ),
          ],
        ),
      ),
    );
  }
}
