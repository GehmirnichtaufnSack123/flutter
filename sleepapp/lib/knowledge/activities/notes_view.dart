import 'package:material_ui/material_ui.dart';

import '../../app_theme.dart';
import '../activity_frame.dart';
import '../course_session.dart';
import '../knowledge_model.dart';
import '../soft_transitions.dart';

/// Freie Notizen, gespeichert nur auf dem Gerät. Ausfüllen ist freiwillig:
/// „Später ausfüllen“ schließt die Übung ebenso ab wie „Speichern“.
class NotesActivityView extends StatefulWidget {
  const NotesActivityView({
    super.key,
    required this.activity,
    required this.session,
    required this.onCompleted,
  });

  final NotesActivity activity;
  final CourseSession session;
  final VoidCallback onCompleted;

  @override
  State<NotesActivityView> createState() => _NotesActivityViewState();
}

class _NotesActivityViewState extends State<NotesActivityView> {
  late List<TextEditingController> _controllers;
  bool _saved = false;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _controllers = _createControllers();
    _saved = _hasSavedNotes;
  }

  @override
  void didUpdateWidget(NotesActivityView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.activity, widget.activity)) {
      for (final controller in _controllers) {
        controller.dispose();
      }
      _controllers = _createControllers();
      _saved = _hasSavedNotes;
      _completed = false;
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  List<TextEditingController> _createControllers() => [
    for (final prompt in widget.activity.prompts)
      TextEditingController(text: widget.session.note(prompt.id)),
  ];

  bool get _hasSavedNotes => widget.activity.prompts.any(
    (prompt) => widget.session.note(prompt.id).isNotEmpty,
  );

  void _complete() {
    if (_completed) return;
    _completed = true;
    widget.onCompleted();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final prompts = widget.activity.prompts;
    await widget.session.saveNotes({
      for (var i = 0; i < prompts.length; i++)
        prompts[i].id: _controllers[i].text,
    });
    if (!mounted) return;
    setState(() => _saved = true);
    _complete();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final theme = Theme.of(context);
    final activity = widget.activity;
    final summaryTitle = activity.summaryTitle;
    final filled = [
      for (var i = 0; i < activity.prompts.length; i++)
        if (widget.session.note(activity.prompts[i].id).isNotEmpty)
          (activity.prompts[i].label, widget.session.note(activity.prompts[i].id)),
    ];
    return ActivityFrame(
      title: activity.title,
      instruction: activity.instruction,
      learningGoal: activity.learningGoal,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.lock_outline, size: 16, color: palette.textMuted),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Bleibt nur auf deinem Gerät. Du kannst es jederzeit ändern.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: palette.textMuted,
                  ),
                ),
              ),
            ],
          ),
          for (var i = 0; i < activity.prompts.length; i++) ...[
            const SizedBox(height: 14),
            TextField(
              controller: _controllers[i],
              minLines: 2,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) {
                if (_saved) setState(() => _saved = false);
              },
              decoration: InputDecoration(
                labelText: activity.prompts[i].label,
                hintText: activity.prompts[i].example,
                hintMaxLines: 3,
                alignLabelWithHint: true,
                border: const OutlineInputBorder(),
              ),
            ),
          ],
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.end,
            children: [
              TextButton(
                onPressed: _complete,
                child: const Text('Später ausfüllen'),
              ),
              FilledButton.icon(
                onPressed: _save,
                icon: Icon(_saved ? Icons.check : Icons.save_outlined),
                label: Text(_saved ? 'Gespeichert' : 'Speichern'),
              ),
            ],
          ),
          SoftSwitcher(
            child: summaryTitle == null || !_saved || filled.isEmpty
                ? const SizedBox.shrink(key: ValueKey('none'))
                : Padding(
                    key: const ValueKey('summary'),
                    padding: const EdgeInsets.only(top: 14),
                    child: NotesCard(title: summaryTitle, entries: filled),
                  ),
          ),
        ],
      ),
    );
  }
}

/// Karte mit gespeicherten Notizen, etwa die Erste-Hilfe-Karte aus M11.
class NotesCard extends StatelessWidget {
  const NotesCard({super.key, required this.title, required this.entries});

  final String title;
  final List<(String label, String text)> entries;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final theme = Theme.of(context);
    return Semantics(
      container: true,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: palette.accent.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: palette.accent.withValues(alpha: 0.4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(Icons.favorite_border, size: 18, color: palette.accent),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: palette.text,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            for (final (label, text) in entries) ...[
              const SizedBox(height: 10),
              Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: palette.textMuted,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                text,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: palette.text,
                  height: 1.45,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
