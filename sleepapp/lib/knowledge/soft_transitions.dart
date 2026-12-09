import 'package:material_ui/material_ui.dart';

// Gemeinsame, ruhige Übergänge für die Übungen.
//
// Bei „Bewegung reduzieren“ wird nicht mit Duration.zero animiert, sondern
// gar nicht: AnimatedSize mit Duration.zero löst im Debug-Build eine
// Layout-Assertion aus („RenderAnimatedSize was mutated in its own
// performLayout“).

const Duration softTransitionDuration = Duration(milliseconds: 600);

/// Passt die Höhe weich an den Inhalt an.
class SoftSize extends StatelessWidget {
  const SoftSize({
    super.key,
    required this.child,
    this.duration = softTransitionDuration,
  });

  final Widget child;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).disableAnimations) return child;
    return AnimatedSize(
      duration: duration,
      curve: Curves.easeInOut,
      alignment: Alignment.topLeft,
      child: child,
    );
  }
}

/// Blendet zwischen Inhalten über und passt dabei die Höhe an. Der Wechsel
/// richtet sich nach dem Key des Kindes.
class SoftSwitcher extends StatelessWidget {
  const SoftSwitcher({
    super.key,
    required this.child,
    this.duration = softTransitionDuration,
  });

  final Widget child;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).disableAnimations) return child;
    return AnimatedSize(
      duration: duration,
      curve: Curves.easeInOut,
      alignment: Alignment.topLeft,
      child: AnimatedSwitcher(
        duration: duration,
        switchInCurve: Curves.easeInOut,
        switchOutCurve: Curves.easeInOut,
        layoutBuilder: (currentChild, previousChildren) {
          return Stack(
            alignment: Alignment.topLeft,
            children: [...previousChildren, ?currentChild],
          );
        },
        child: child,
      ),
    );
  }
}
