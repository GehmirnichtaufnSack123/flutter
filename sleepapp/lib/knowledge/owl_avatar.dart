import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import 'knowledge_model.dart';

const double _degree = math.pi / 180;
const double _discRadius = 15.5;
const double _eyeRadius = 10.5;

// Each row starts with its y position, followed by the x centres of its feathers.
const List<List<double>> _featherRows = <List<double>>[
  <double>[68.5, 43, 50, 57],
  <double>[75.5, 39.5, 46.5, 53.5, 60.5],
  <double>[82.5, 43, 50, 57],
];

const _EyeLook _encouragingEye = _EyeLook(
  upperY: -1.3,
  lowerY: 0.8,
  lowerBulge: -0.35,
  pupilSize: 0.6,
  shine: 1.25,
  cheek: 1,
  browLift: 0.85,
  browArch: 0.42,
);

const _EyeLook _pleasedEye = _EyeLook(
  upperY: -0.1,
  upperBulge: -1.1,
  lowerY: -0.1,
  lowerBulge: -1.1,
  closeY: -0.1,
  closeBulge: -1.1,
  browLift: 0.9,
  browArch: 0.38,
);

const _EyeLook _comfortingEye = _EyeLook(
  upperY: -1.3,
  lowerY: 1.3,
  pupilSize: 0.72,
  shine: 1.4,
  browLift: 0.2,
  browTilt: 1,
  browArch: 0.18,
);

// Schwere Lider: Das Oberlid hängt bis kurz über die Pupille.
const _EyeLook _sleepyEye = _EyeLook(
  upperY: -0.25,
  upperBulge: -0.15,
  lowerY: 1.35,
  pupilY: 0.35,
  pupilSize: 0.48,
  browLift: -0.35,
  browTilt: 0.4,
  browArch: 0.12,
);

double _lerp(double a, double b, double t) => a + (b - a) * t;

double _clamp(double value, double lower, double upper) =>
    value < lower ? lower : (value > upper ? upper : value);

double _contrast(Color a, Color b) {
  final double la = a.computeLuminance();
  final double lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

Paint _fill(Color color) => Paint()..color = color;

Paint _stroke(Color color, double width) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

// Runs [draw] once as is and once mirrored across the vertical centre line.
void _mirrored(Canvas canvas, void Function() draw) {
  draw();
  canvas.save();
  canvas.translate(100, 0);
  canvas.scale(-1, 1);
  draw();
  canvas.restore();
}

// A parabola y = y - bulge * x^2: bulge > 0 curves like a smile, bulge < 0 like an arch.
Path _lidLine(double y, double bulge, double span) {
  final double edge = y - bulge * span * span;
  return Path()
    ..moveTo(-span, edge)
    ..quadraticBezierTo(0, 2 * y - edge, span, edge);
}

Path _aperture(
  double upperY,
  double upperBulge,
  double lowerY,
  double lowerBulge,
) {
  const double reach = 1.5;
  final double upperEdge = upperY - upperBulge * reach * reach;
  final double lowerEdge = lowerY - lowerBulge * reach * reach;
  return Path()
    ..moveTo(-reach, upperEdge)
    ..quadraticBezierTo(0, 2 * upperY - upperEdge, reach, upperEdge)
    ..lineTo(reach, lowerEdge)
    ..quadraticBezierTo(0, 2 * lowerY - lowerEdge, -reach, lowerEdge)
    ..close();
}

class OwlAvatar extends StatefulWidget {
  const OwlAvatar({
    super.key,
    required this.mood,
    required this.speaking,
    this.size = 120,
  });

  final OwlMood mood;
  final bool speaking;
  final double size;

  @override
  State<OwlAvatar> createState() => _OwlAvatarState();
}

class _OwlAvatarState extends State<OwlAvatar> with TickerProviderStateMixin {
  static const Duration _moodDuration = Duration(milliseconds: 400);
  static const Duration _blinkDuration = Duration(milliseconds: 180);
  static const Duration _breathDuration = Duration(seconds: 4);
  static const Duration _beakDuration = Duration(milliseconds: 340);

  final math.Random _random = math.Random();

  late final AnimationController _mood;
  late final AnimationController _blink;
  late final AnimationController _breath;
  late final AnimationController _beak;
  late _OwlLook _from;
  late _OwlLook _to;
  Timer? _blinkTimer;
  bool? _motionAllowed;

  bool get _motion => _motionAllowed ?? false;

  @override
  void initState() {
    super.initState();
    _from = _to = _OwlLook.forMood(widget.mood);
    _mood = AnimationController(vsync: this, duration: _moodDuration, value: 1);
    _blink = AnimationController(vsync: this, duration: _blinkDuration)
      ..addStatusListener(_onBlinkStatus);
    _breath = AnimationController(vsync: this, duration: _breathDuration);
    _beak = AnimationController(vsync: this, duration: _beakDuration);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _applyMotion(!(MediaQuery.maybeDisableAnimationsOf(context) ?? false));
  }

  @override
  void didUpdateWidget(OwlAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.mood != oldWidget.mood) {
      final _OwlLook next = _OwlLook.forMood(widget.mood);
      if (_motion) {
        // Start from what is on screen now, so a change in mid-transition does not jump.
        _from = _OwlLook.lerp(
          _from,
          _to,
          Curves.easeInOut.transform(_mood.value),
        );
        _to = next;
        _mood.forward(from: 0);
      } else {
        _from = _to = next;
      }
    }
    if (widget.speaking != oldWidget.speaking) {
      _syncBeak();
    }
  }

  @override
  void dispose() {
    _blinkTimer?.cancel();
    _mood.dispose();
    _blink.dispose();
    _breath.dispose();
    _beak.dispose();
    super.dispose();
  }

  void _applyMotion(bool allowed) {
    if (_motionAllowed == allowed) return;
    _motionAllowed = allowed;
    if (allowed) {
      _breath.repeat(reverse: true);
      _scheduleBlink();
      _syncBeak();
      return;
    }
    _blinkTimer?.cancel();
    _blinkTimer = null;
    _mood.value = 1;
    _blink.value = 0;
    _breath.value = 0;
    _beak.value = 0;
    _from = _to;
  }

  void _onBlinkStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _scheduleBlink();
    }
  }

  void _scheduleBlink() {
    _blinkTimer?.cancel();
    if (!_motion) return;
    _blinkTimer = Timer(
      Duration(milliseconds: 4000 + _random.nextInt(2001)),
      () {
        if (mounted && _motion) {
          _blink.forward(from: 0);
        }
      },
    );
  }

  void _syncBeak() {
    if (widget.speaking && _motion) {
      _beak.repeat();
    } else if (_beak.isAnimating) {
      // The beak is closed at both ends of the cycle, so finish it the short way.
      final double target = _beak.value < 0.5 ? 0 : 1;
      _beak.animateTo(
        target,
        duration: _beakDuration * (target - _beak.value).abs(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Elli, die Eule',
      child: RepaintBoundary(
        child: SizedBox.square(
          dimension: widget.size,
          child: CustomPaint(
            painter: _OwlPainter(
              palette: context.sleepPalette,
              from: _from,
              to: _to,
              mood: _mood,
              blink: _blink,
              breath: _breath,
              beak: _beak,
            ),
          ),
        ),
      ),
    );
  }
}

class _EyeLook {
  const _EyeLook({
    this.size = 1,
    this.upperY = -1.6,
    this.upperBulge = 0,
    this.lowerY = 1.6,
    this.lowerBulge = 0,
    this.closeY = 0.12,
    this.closeBulge = 0.35,
    this.pupilX = 0,
    this.pupilY = 0.04,
    this.pupilSize = 0.5,
    this.shine = 1,
    this.cheek = 0,
    this.browLift = 0,
    this.browTilt = 0,
    this.browArch = 0.22,
  });

  // Lengths are in units of the eye radius, y grows downwards from the eye centre.
  final double size;
  final double upperY;
  final double upperBulge;
  final double lowerY;
  final double lowerBulge;
  final double closeY;
  final double closeBulge;
  final double pupilX;
  final double pupilY;
  final double pupilSize;
  final double shine;
  final double cheek;
  final double browLift;
  final double browTilt;
  final double browArch;

  static _EyeLook lerp(_EyeLook a, _EyeLook b, double t) {
    return _EyeLook(
      size: _lerp(a.size, b.size, t),
      upperY: _lerp(a.upperY, b.upperY, t),
      upperBulge: _lerp(a.upperBulge, b.upperBulge, t),
      lowerY: _lerp(a.lowerY, b.lowerY, t),
      lowerBulge: _lerp(a.lowerBulge, b.lowerBulge, t),
      closeY: _lerp(a.closeY, b.closeY, t),
      closeBulge: _lerp(a.closeBulge, b.closeBulge, t),
      pupilX: _lerp(a.pupilX, b.pupilX, t),
      pupilY: _lerp(a.pupilY, b.pupilY, t),
      pupilSize: _lerp(a.pupilSize, b.pupilSize, t),
      shine: _lerp(a.shine, b.shine, t),
      cheek: _lerp(a.cheek, b.cheek, t),
      browLift: _lerp(a.browLift, b.browLift, t),
      browTilt: _lerp(a.browTilt, b.browTilt, t),
      browArch: _lerp(a.browArch, b.browArch, t),
    );
  }
}

class _OwlLook {
  const _OwlLook({
    this.left = const _EyeLook(),
    this.right = const _EyeLook(),
    this.tilt = 0,
    this.blush = 0,
    this.beakScale = 1,
  });

  final _EyeLook left;
  final _EyeLook right;
  final double tilt;
  final double blush;
  final double beakScale;

  static _OwlLook forMood(OwlMood mood) {
    return switch (mood) {
      OwlMood.calm => const _OwlLook(),
      OwlMood.curious => const _OwlLook(
        tilt: 6 * _degree,
        left: _EyeLook(
          pupilX: 0.12,
          pupilY: -0.06,
          browLift: 0.25,
          browArch: 0.3,
        ),
        right: _EyeLook(
          size: 1.17,
          pupilX: 0.12,
          pupilY: -0.06,
          browLift: 0.9,
          browArch: 0.36,
        ),
        beakScale: 0.95,
      ),
      OwlMood.thinking => const _OwlLook(
        tilt: -3.5 * _degree,
        left: _EyeLook(
          pupilX: -0.26,
          pupilY: -0.5,
          pupilSize: 0.44,
          browLift: -0.1,
          browTilt: -0.5,
          browArch: 0.15,
        ),
        right: _EyeLook(
          pupilX: -0.26,
          pupilY: -0.5,
          pupilSize: 0.44,
          browLift: 1,
          browTilt: 0.2,
          browArch: 0.34,
        ),
        beakScale: 0.88,
      ),
      OwlMood.encouraging => const _OwlLook(
        left: _encouragingEye,
        right: _encouragingEye,
        blush: 0.3,
        beakScale: 1.06,
      ),
      OwlMood.pleased => const _OwlLook(
        left: _pleasedEye,
        right: _pleasedEye,
        blush: 0.5,
        beakScale: 1.08,
      ),
      OwlMood.comforting => const _OwlLook(
        tilt: -4 * _degree,
        left: _comfortingEye,
        right: _comfortingEye,
        blush: 0.25,
        beakScale: 0.94,
      ),
      OwlMood.sleepy => const _OwlLook(
        tilt: 5 * _degree,
        left: _sleepyEye,
        right: _sleepyEye,
        blush: 0.15,
        beakScale: 0.92,
      ),
    };
  }

  static _OwlLook lerp(_OwlLook a, _OwlLook b, double t) {
    if (t <= 0) return a;
    if (t >= 1) return b;
    return _OwlLook(
      left: _EyeLook.lerp(a.left, b.left, t),
      right: _EyeLook.lerp(a.right, b.right, t),
      tilt: _lerp(a.tilt, b.tilt, t),
      blush: _lerp(a.blush, b.blush, t),
      beakScale: _lerp(a.beakScale, b.beakScale, t),
    );
  }
}

class _OwlPainter extends CustomPainter {
  _OwlPainter({
    required this.palette,
    required this.from,
    required this.to,
    required this.mood,
    required this.blink,
    required this.breath,
    required this.beak,
  }) : super(
         repaint: Listenable.merge(<Listenable>[mood, blink, breath, beak]),
       );

  final SleepPalette palette;
  final _OwlLook from;
  final _OwlLook to;
  final Animation<double> mood;
  final Animation<double> blink;
  final Animation<double> breath;
  final Animation<double> beak;

  late final bool _dark =
      palette.text.computeLuminance() > palette.surface.computeLuminance();
  late final Color _paper = _dark ? palette.text : palette.surface;
  late final Color _ink = _dark ? palette.surface : palette.text;
  late final Color _body = palette.violet;
  late final Color _deep = palette.accent;
  late final Color _belly = Color.lerp(palette.violet, _paper, 0.5)!;
  late final Color _face = Color.lerp(palette.accent, _ink, 0.3)!;
  late final Color _cheek = Color.lerp(_face, _body, 0.55)!;
  late final Color _brow = Color.lerp(palette.accent, _ink, 0.45)!;
  late final Color _beakTop = palette.awake;
  late final Color _beakLow = Color.lerp(palette.awake, _ink, 0.15)!;
  late final Color _mouth = Color.lerp(palette.awake, _ink, 0.6)!;
  late final Color _blush = palette.awake;
  late final Color _shadow = palette.accent.withValues(alpha: 0.16);
  late final Color _mark = palette.accent.withValues(alpha: 0.45);
  // Closed lids are drawn in whichever of paper and ink contrasts more with the face.
  late final Color _lid = _contrast(_face, _paper) >= _contrast(_face, _ink)
      ? _paper
      : _ink;

  @override
  void paint(Canvas canvas, Size size) {
    final double blinkAmount = math.sin(math.pi * blink.value);
    final double breathAmount = Curves.easeInOut.transform(breath.value);
    final double beakOpen = 0.5 - 0.5 * math.cos(2 * math.pi * beak.value);
    final _OwlLook look = _OwlLook.lerp(
      from,
      to,
      Curves.easeInOut.transform(mood.value),
    );

    canvas.save();
    canvas.scale(size.shortestSide / 100);
    canvas.drawOval(const Rect.fromLTRB(24, 93.6, 76, 98.4), _fill(_shadow));

    canvas.save();
    canvas.translate(50, 95);
    canvas.scale(1 + 0.02 * breathAmount);
    canvas.translate(-50, -95);
    _paintBody(canvas);

    canvas.save();
    canvas.translate(50, 60);
    canvas.rotate(look.tilt);
    canvas.translate(-50, -60);
    _paintHead(canvas, look, blinkAmount, beakOpen);
    canvas.restore();

    canvas.restore();
    canvas.restore();
  }

  void _paintBody(Canvas canvas) {
    final Paint feet = _fill(_beakTop);
    _mirrored(canvas, () {
      canvas.drawOval(const Rect.fromLTRB(33, 91.5, 45, 97.2), feet);
    });

    canvas.drawPath(
      Path()
        ..moveTo(50, 44)
        ..cubicTo(70, 44, 81, 58, 81, 74)
        ..cubicTo(81, 87, 68, 94, 50, 94)
        ..cubicTo(32, 94, 19, 87, 19, 74)
        ..cubicTo(19, 58, 30, 44, 50, 44)
        ..close(),
      _fill(_body),
    );

    final Paint wing = _fill(_deep);
    _mirrored(canvas, () {
      canvas.drawPath(
        Path()
          ..moveTo(25.5, 55)
          ..cubicTo(18, 63, 18, 80, 29, 88.5)
          ..cubicTo(33.5, 79, 33.5, 64, 25.5, 55)
          ..close(),
        wing,
      );
    });

    canvas.drawOval(const Rect.fromLTRB(32, 59, 68, 93), _fill(_belly));

    final Paint mark = _stroke(_mark, 1.3);
    for (final List<double> row in _featherRows) {
      final double y = row.first;
      for (final double x in row.skip(1)) {
        canvas.drawPath(
          Path()
            ..moveTo(x - 3.2, y)
            ..quadraticBezierTo(x, y + 3.6, x + 3.2, y),
          mark,
        );
      }
    }
  }

  void _paintHead(
    Canvas canvas,
    _OwlLook look,
    double blinkAmount,
    double beakOpen,
  ) {
    final Paint outer = _fill(_body);
    final Paint inner = _fill(_deep);
    _mirrored(canvas, () {
      canvas.drawPath(
        Path()
          ..moveTo(18.5, 31)
          ..quadraticBezierTo(13.5, 16, 19.5, 6.5)
          ..quadraticBezierTo(31, 9, 41.5, 15.5)
          ..close(),
        outer,
      );
      canvas.drawPath(
        Path()
          ..moveTo(21.5, 27)
          ..quadraticBezierTo(19, 17, 22, 11.5)
          ..quadraticBezierTo(29, 14, 35.5, 18.5)
          ..close(),
        inner,
      );
    });

    canvas.drawOval(const Rect.fromLTRB(16, 12, 84, 62), outer);

    if (look.blush > 0.01) {
      final Paint blush = _fill(_blush.withValues(alpha: 0.6 * look.blush));
      canvas.drawOval(const Rect.fromLTRB(23.3, 49.1, 31.7, 53.9), blush);
      canvas.drawOval(const Rect.fromLTRB(68.3, 49.1, 76.7, 53.9), blush);
    }

    final Paint disc = _fill(_face);
    canvas.drawCircle(const Offset(34, 37), _discRadius, disc);
    canvas.drawCircle(const Offset(66, 37), _discRadius, disc);

    _paintEye(canvas, look.left, 34, 37, blinkAmount);
    _paintEye(canvas, look.right, 66, 37, blinkAmount);
    _paintBrow(canvas, look.left, -1, 34, 37);
    _paintBrow(canvas, look.right, 1, 66, 37);
    _paintBeak(canvas, look.beakScale, beakOpen);
  }

  void _paintEye(
    Canvas canvas,
    _EyeLook eye,
    double cx,
    double cy,
    double blinkAmount,
  ) {
    final double upperY = _lerp(eye.upperY, eye.closeY, blinkAmount);
    final double upperBulge = _lerp(
      eye.upperBulge,
      eye.closeBulge,
      blinkAmount,
    );
    final double lowerY = _lerp(eye.lowerY, eye.closeY, blinkAmount);
    final double lowerBulge = _lerp(
      eye.lowerBulge,
      eye.closeBulge,
      blinkAmount,
    );
    final double gap = lowerY - upperY;
    final double closure = _clamp(1 - gap / 0.9, 0, 1);

    if (eye.cheek > 0.01) {
      _paintCheek(canvas, eye, cx, cy, lowerY, lowerBulge);
    }

    canvas.save();
    canvas.translate(cx, cy);
    canvas.scale(_eyeRadius * eye.size);

    if (gap > 0.03) {
      canvas.save();
      canvas.clipPath(Path()..addOval(const Rect.fromLTRB(-1, -1, 1, 1)));
      canvas.clipPath(_aperture(upperY, upperBulge, lowerY, lowerBulge));
      // Slightly larger than the clip, so the clip alone defines the soft edge.
      canvas.drawCircle(Offset.zero, 1.05, _fill(_paper));
      final double pupil = eye.pupilSize;
      final Offset center = Offset(eye.pupilX, eye.pupilY);
      canvas.drawCircle(center, pupil, _fill(_ink));
      canvas.drawCircle(
        center + const Offset(-0.38, -0.4) * pupil,
        0.34 * pupil * eye.shine,
        _fill(_paper),
      );
      final double second = _clamp((eye.shine - 1) * 4, 0, 1);
      if (second > 0.01) {
        canvas.drawCircle(
          center + const Offset(0.42, 0.44) * pupil,
          0.14 * pupil * eye.shine,
          _fill(_paper.withValues(alpha: 0.9 * second)),
        );
      }
      canvas.restore();
    }

    final double lineAlpha = _clamp(closure * 1.7 - 0.2, 0, 1);
    if (lineAlpha > 0.01) {
      canvas.clipPath(
        Path()..addOval(const Rect.fromLTRB(-1.04, -1.04, 1.04, 1.04)),
      );
      final double span = _lerp(1.2, 0.82, closure);
      final Paint lid = _stroke(
        _lid.withValues(alpha: lineAlpha),
        _lerp(0.1, 0.24, closure),
      );
      canvas.drawPath(_lidLine(upperY, upperBulge, span), lid);
      canvas.drawPath(_lidLine(lowerY, lowerBulge, span), lid);
    }

    canvas.restore();
  }

  void _paintCheek(
    Canvas canvas,
    _EyeLook eye,
    double cx,
    double cy,
    double lowerY,
    double lowerBulge,
  ) {
    canvas.save();
    canvas.clipPath(
      Path()
        ..addOval(Rect.fromCircle(center: Offset(cx, cy), radius: _discRadius)),
    );
    canvas.translate(cx, cy);
    canvas.scale(_eyeRadius * eye.size);
    const double reach = 2.4;
    // Starts a little above the lower lid, so no seam shows between lid and cheek.
    final double top = lowerY - 0.06;
    final double edge = top - lowerBulge * reach * reach;
    canvas.drawPath(
      Path()
        ..moveTo(-reach, edge)
        ..quadraticBezierTo(0, 2 * top - edge, reach, edge)
        ..lineTo(reach, 4)
        ..lineTo(-reach, 4)
        ..close(),
      _fill(Color.lerp(_face, _cheek, eye.cheek)!),
    );
    canvas.restore();
  }

  // side is -1 for the left eye and 1 for the right eye.
  void _paintBrow(
    Canvas canvas,
    _EyeLook eye,
    double side,
    double cx,
    double cy,
  ) {
    final double r = _eyeRadius * eye.size;
    final double yb = cy - r * (1.38 + 0.28 * eye.browLift);
    final double xi = cx - side * r * 0.6;
    final double xo = cx + side * r * 0.95;
    final double yi = yb - eye.browTilt * 0.25 * r;
    final double yo = yb + eye.browTilt * 0.25 * r;
    canvas.drawPath(
      Path()
        ..moveTo(xi, yi)
        ..quadraticBezierTo(
          (xi + xo) / 2,
          (yi + yo) / 2 - eye.browArch * r * 2,
          xo,
          yo,
        ),
      _stroke(_brow, 0.26 * r),
    );
  }

  void _paintBeak(Canvas canvas, double scale, double open) {
    const double top = 41.4;
    final double cut = top + 6.2 * scale;
    final double drop = open * 2.5 * scale;
    final double edge = 0.9 * scale;
    final Path shape = Path()
      ..moveTo(50 - 4.2 * scale, top + 0.6 * scale)
      ..quadraticBezierTo(
        50,
        top - 1.2 * scale,
        50 + 4.2 * scale,
        top + 0.6 * scale,
      )
      ..quadraticBezierTo(
        50 + 3.1 * scale,
        top + 6.2 * scale,
        50,
        top + 10 * scale,
      )
      ..quadraticBezierTo(
        50 - 3.1 * scale,
        top + 6.2 * scale,
        50 - 4.2 * scale,
        top + 0.6 * scale,
      )
      ..close();

    void draw(Color color) {
      canvas.drawPath(shape, _fill(color));
      canvas.drawPath(shape, _stroke(color, edge));
    }

    // One continuous beak: the lower part slides down and the mouth fills the gap.
    draw(_beakTop);
    if (drop > 0.01) {
      canvas.save();
      canvas.clipRect(Rect.fromLTRB(0, cut, 100, cut + drop));
      draw(_mouth);
      canvas.translate(0, drop);
      draw(_mouth);
      canvas.restore();
    }
    canvas.save();
    canvas.translate(0, drop);
    canvas.clipRect(Rect.fromLTRB(0, cut, 100, 100));
    draw(_beakLow);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_OwlPainter oldDelegate) {
    return oldDelegate.palette != palette ||
        oldDelegate.from != from ||
        oldDelegate.to != to ||
        oldDelegate.mood != mood ||
        oldDelegate.blink != blink ||
        oldDelegate.breath != breath ||
        oldDelegate.beak != beak;
  }
}
