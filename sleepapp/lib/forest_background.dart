import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';

class AnimatedForestBackground extends StatefulWidget {
  const AnimatedForestBackground({super.key});

  @override
  State<AnimatedForestBackground> createState() =>
      _AnimatedForestBackgroundState();
}

class _AnimatedForestBackgroundState extends State<AnimatedForestBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 42),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.sleepPalette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (MediaQuery.disableAnimationsOf(context)) {
      return CustomPaint(
        painter: _ForestPainter(0, palette, isDark),
        size: Size.infinite,
      );
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => CustomPaint(
        painter: _ForestPainter(_controller.value, palette, isDark),
        size: Size.infinite,
      ),
    );
  }
}

class _ForestPainter extends CustomPainter {
  const _ForestPainter(this.progress, this.palette, this.isDark);

  final double progress;
  final SleepPalette palette;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isDark
              ? const [Color(0xFF21172B), Color(0xFF0D0A14), Color(0xFF100D17)]
              : [
                  const Color(0xFFE9E2F2),
                  palette.background,
                  const Color(0xFFF7F4FA),
                ],
          stops: [0, 0.58, 1],
        ).createShader(bounds),
    );

    final glow = Paint()
      ..color = (isDark ? const Color(0xFFBFA1E8) : palette.accent).withValues(
        alpha: 0.07,
      );
    canvas.drawCircle(
      Offset(size.width * 0.78, size.height * 0.2),
      size.width * 0.23,
      glow,
    );

    final drift = math.sin(progress * math.pi * 2) * size.width * 0.06;
    _drawMist(
      canvas,
      size,
      Offset(size.width * 0.28 + drift, size.height * 0.56),
      size.width * 0.9,
      size.height * 0.12,
      isDark ? 0.045 : 0.035,
      isDark,
    );
    _drawMist(
      canvas,
      size,
      Offset(size.width * 0.72 - drift, size.height * 0.72),
      size.width * 1.1,
      size.height * 0.1,
      isDark ? 0.035 : 0.025,
      isDark,
    );

    final treeBase = size.height * 1.04;
    _drawPine(
      canvas,
      -size.width * 0.04 - drift * 0.12,
      treeBase,
      size.height * 0.63,
      isDark ? const Color(0xFF30233C) : const Color(0xFFB6A9C6),
      isDark,
    );
    _drawPine(
      canvas,
      size.width * 0.18 - drift * 0.08,
      treeBase,
      size.height * 0.43,
      isDark ? const Color(0xFF241A30) : const Color(0xFFC5B9D2),
      isDark,
    );
    _drawPine(
      canvas,
      size.width * 1.02 - drift * 0.12,
      treeBase,
      size.height * 0.7,
      isDark ? const Color(0xFF30233C) : const Color(0xFFB6A9C6),
      isDark,
    );
    _drawPine(
      canvas,
      size.width * 0.84 - drift * 0.08,
      treeBase,
      size.height * 0.47,
      isDark ? const Color(0xFF241A30) : const Color(0xFFC5B9D2),
      isDark,
    );
  }

  void _drawMist(
    Canvas canvas,
    Size size,
    Offset center,
    double width,
    double height,
    double opacity,
    bool isDark,
  ) {
    canvas.drawOval(
      Rect.fromCenter(center: center, width: width, height: height),
      Paint()
        ..color = (isDark ? const Color(0xFFC9ADEA) : const Color(0xFF9078A8))
            .withValues(alpha: opacity),
    );
  }

  void _drawPine(
    Canvas canvas,
    double x,
    double baseY,
    double height,
    Color color,
    bool isDark,
  ) {
    final paint = Paint()
      ..color = color.withValues(alpha: isDark ? 0.48 : 0.28);
    for (var layer = 0; layer < 3; layer++) {
      final tipY = baseY - height * (0.98 - layer * 0.25);
      final edgeY = baseY - height * (0.52 - layer * 0.22);
      final halfWidth = height * (0.18 + layer * 0.065);
      final path = Path()
        ..moveTo(x, tipY)
        ..lineTo(x - halfWidth, edgeY)
        ..lineTo(x - halfWidth * 0.48, edgeY)
        ..lineTo(x - halfWidth * 1.22, baseY - height * (0.28 - layer * 0.1))
        ..lineTo(x + halfWidth * 1.22, baseY - height * (0.28 - layer * 0.1))
        ..lineTo(x + halfWidth * 0.48, edgeY)
        ..lineTo(x + halfWidth, edgeY)
        ..close();
      canvas.drawPath(path, paint);
    }
    canvas.drawRect(
      Rect.fromLTWH(
        x - height * 0.025,
        baseY - height * 0.16,
        height * 0.05,
        height * 0.16,
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(_ForestPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.palette != palette ||
      oldDelegate.isDark != isDark;
}
