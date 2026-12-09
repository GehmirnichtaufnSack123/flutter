import 'package:material_ui/material_ui.dart';

import '../../app_theme.dart';
import 'sleep_window_plan.dart';

/// Uhrzeit im 24-Stunden-Format mit getrennter Auswahl für Stunde und
/// Minute (5-Minuten-Schritte), wie im Tagebuch.
class ClockTimeField extends StatelessWidget {
  const ClockTimeField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;

  /// `HH:mm`.
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final minutes = clockMinutes(value) ?? 7 * 60;
    final hour = minutes ~/ 60;
    // Auf 5 Minuten, damit jeder gespeicherte Wert in der Auswahl vorkommt.
    final minute = (minutes % 60) ~/ 5 * 5;
    return Semantics(
      label: '$label: $value Uhr',
      container: true,
      child: Row(
        children: [
          Expanded(
            child: DropdownButtonFormField<int>(
              key: ValueKey('hour-$value'),
              initialValue: hour,
              // Füllt die Breite, damit große Schrift nicht überläuft.
              isExpanded: true,
              decoration: InputDecoration(labelText: '$label – Stunde'),
              items: [
                for (var h = 0; h < 24; h++)
                  DropdownMenuItem(value: h, child: Text(h.toString().padLeft(2, '0'))),
              ],
              onChanged: (h) {
                if (h != null) onChanged(formatClock(h * 60 + minute));
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(':', style: TextStyle(color: palette.text, fontSize: 20)),
          ),
          Expanded(
            child: DropdownButtonFormField<int>(
              key: ValueKey('minute-$value'),
              initialValue: minute,
              // Füllt die Breite, damit große Schrift nicht überläuft.
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Minute'),
              items: [
                for (var m = 0; m < 60; m += 5)
                  DropdownMenuItem(value: m, child: Text(m.toString().padLeft(2, '0'))),
              ],
              onChanged: (m) {
                if (m != null) onChanged(formatClock(hour * 60 + m));
              },
            ),
          ),
        ],
      ),
    );
  }
}
