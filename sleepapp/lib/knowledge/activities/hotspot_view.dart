import 'package:material_ui/material_ui.dart';

import '../../app_theme.dart';
import '../activity_frame.dart';
import '../knowledge_model.dart';
import '../soft_transitions.dart';

/// Ein Raum mit Stellen zum Antippen. Jede Stelle ist ein Knopf mit
/// Beschriftung für Screenreader; die Erklärung erscheint unter dem Bild.
/// Erledigt, wenn jede Stelle einmal angesehen wurde.
class HotspotActivityView extends StatefulWidget {
  const HotspotActivityView({
    super.key,
    required this.activity,
    required this.onCompleted,
  });

  final HotspotActivity activity;
  final VoidCallback onCompleted;

  @override
  State<HotspotActivityView> createState() => _HotspotActivityViewState();
}

class _HotspotActivityViewState extends State<HotspotActivityView> {
  final Set<int> _seen = {};
  int? _selected;
  bool _completed = false;

  @override
  void didUpdateWidget(HotspotActivityView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.activity, widget.activity)) {
      _seen.clear();
      _selected = null;
      _completed = false;
    }
  }

  void _select(int index) {
    setState(() {
      _selected = index;
      _seen.add(index);
    });
    if (!_completed && _seen.length == widget.activity.spots.length) {
      _completed = true;
      widget.onCompleted();
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final theme = Theme.of(context);
    final spots = widget.activity.spots;
    final selected = _selected;
    return ActivityFrame(
      title: widget.activity.title,
      instruction: widget.activity.instruction,
      learningGoal: widget.activity.learningGoal,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 4 / 3,
            child: LayoutBuilder(
              builder: (context, constraints) {
                const size = 52.0;
                return DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        palette.violet.withValues(alpha: 0.18),
                        palette.bed.withValues(alpha: 0.35),
                      ],
                    ),
                  ),
                  child: Stack(
                    children: [
                      // Boden
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        height: constraints.maxHeight * 0.28,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: palette.bed.withValues(alpha: 0.35),
                            borderRadius: const BorderRadius.vertical(
                              bottom: Radius.circular(16),
                            ),
                          ),
                        ),
                      ),
                      for (var i = 0; i < spots.length; i++)
                        Positioned(
                          left: (constraints.maxWidth - size) * spots[i].x,
                          top: (constraints.maxHeight - size) * spots[i].y,
                          width: size,
                          height: size,
                          child: _SpotButton(
                            spot: spots[i],
                            seen: _seen.contains(i),
                            selected: selected == i,
                            onTap: () => _select(i),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Angesehen: ${_seen.length} von ${spots.length}',
            style: theme.textTheme.bodySmall?.copyWith(color: palette.textMuted),
          ),
          SoftSwitcher(
            child: selected == null
                ? const SizedBox.shrink(key: ValueKey('none'))
                : Padding(
                    key: ValueKey(selected),
                    padding: const EdgeInsets.only(top: 10),
                    child: Semantics(
                      container: true,
                      liveRegion: true,
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: palette.surfaceRaised,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              spots[selected].label,
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: palette.text,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              spots[selected].explanation,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: palette.text,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _SpotButton extends StatelessWidget {
  const _SpotButton({
    required this.spot,
    required this.seen,
    required this.selected,
    required this.onTap,
  });

  final Hotspot spot;
  final bool seen;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    return Semantics(
      button: true,
      selected: selected,
      label: seen ? '${spot.label}, angesehen' : spot.label,
      excludeSemantics: true,
      child: Tooltip(
        message: spot.label,
        child: Material(
          color: selected
              ? palette.accent.withValues(alpha: 0.25)
              : palette.surfaceRaised,
          shape: CircleBorder(
            side: BorderSide(
              color: seen ? palette.accent : palette.violet.withValues(alpha: 0.5),
              width: 2,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Center(
              child: Icon(_icon(spot.icon), color: palette.text),
            ),
          ),
        ),
      ),
    );
  }
}

IconData _icon(HotspotIcon icon) => switch (icon) {
  HotspotIcon.clock => Icons.schedule,
  HotspotIcon.phone => Icons.smartphone,
  HotspotIcon.thermometer => Icons.thermostat,
  HotspotIcon.lamp => Icons.light_outlined,
  HotspotIcon.window => Icons.window_outlined,
  HotspotIcon.bed => Icons.bed_outlined,
};
