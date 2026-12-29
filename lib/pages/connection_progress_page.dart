import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../localization/app_strings.dart';

class ConnectionProgressPage extends StatefulWidget {
  const ConnectionProgressPage({super.key});

  @override
  State<ConnectionProgressPage> createState() =>
      _ConnectionProgressPageState();
}

class _ConnectionProgressPageState extends State<ConnectionProgressPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _rotation;

  @override
  void initState() {
    super.initState();
    _rotation = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat();
  }

  @override
  void dispose() {
    _rotation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<void>(
      canPop: false,
      child: Scaffold(
        backgroundColor: const Color(0xFF06130F),
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0, -0.12),
              radius: 1.08,
              colors: [
                Color(0xFF153D2E),
                Color(0xFF0A241A),
                Color(0xFF06130F),
              ],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 34),
                const Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '9090',
                        style: TextStyle(color: Color(0xFFE8BE74)),
                      ),
                      TextSpan(
                        text: ' VPN',
                        style: TextStyle(color: Color(0xFFF2F1E7)),
                      ),
                    ],
                  ),
                  textDirection: TextDirection.ltr,
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                  ),
                ),
                const Spacer(flex: 2),
                SizedBox(
                  width: 320,
                  height: 320,
                  child: _AnimatedGlobe(rotation: _rotation),
                ),
                const SizedBox(height: 34),
                ValueListenableBuilder<String>(
                  valueListenable: AppStrings.languageNotifier,
                  builder: (context, languageCode, _) => Semantics(
                    liveRegion: true,
                    child: Text(
                      AppStrings.of(languageCode).connecting,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFFE8BE74),
                        fontSize: 21,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                const SizedBox(
                  width: 138,
                  child: LinearProgressIndicator(
                    minHeight: 3,
                    color: Color(0xFFE8BE74),
                    backgroundColor: Color(0xFF294035),
                  ),
                ),
                const Spacer(flex: 3),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AnimatedGlobe extends StatelessWidget {
  const _AnimatedGlobe({required this.rotation});

  final Animation<double> rotation;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: rotation,
        builder: (context, _) => CustomPaint(
          painter: _GlobePainter(turn: rotation.value),
          size: Size.infinite,
        ),
      );
}

class _GlobePainter extends CustomPainter {
  const _GlobePainter({required this.turn});

  final double turn;

  static const List<List<Offset>> _continents = [
    // North America
    [
      Offset(-168, 70), Offset(-145, 72), Offset(-128, 60),
      Offset(-112, 56), Offset(-101, 48), Offset(-83, 48),
      Offset(-78, 32), Offset(-96, 18), Offset(-111, 25),
      Offset(-118, 33), Offset(-132, 52), Offset(-155, 58),
    ],
    // South America
    [
      Offset(-81, 12), Offset(-60, 8),
      Offset(-48, -5), Offset(-38, -18), Offset(-50, -35),
      Offset(-57, -55), Offset(-70, -48), Offset(-76, -20),
    ],
    // Europe and Asia
    [
      Offset(-10, 36), Offset(5, 48), Offset(22, 56),
      Offset(40, 54), Offset(58, 62), Offset(82, 58),
      Offset(105, 52), Offset(128, 48), Offset(145, 58),
      Offset(160, 52), Offset(150, 38), Offset(132, 30),
      Offset(115, 20), Offset(100, 8), Offset(78, 8),
      Offset(60, 22), Offset(42, 30), Offset(28, 36),
      Offset(15, 34),
    ],
    // Africa
    [
      Offset(-17, 35), Offset(10, 37), Offset(32, 25),
      Offset(42, 8), Offset(34, -12), Offset(22, -35),
      Offset(8, -34), Offset(-4, -20), Offset(-15, 4),
    ],
    // Australia
    [
      Offset(112, -11), Offset(132, -10), Offset(153, -25),
      Offset(145, -40), Offset(124, -43), Offset(114, -30),
    ],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) * 0.355;
    final sphere = Rect.fromCircle(center: center, radius: radius);
    final angle = turn * math.pi * 2;

    // Soft atmospheric halo and a tilted orbital ring.
    canvas.drawCircle(
      center,
      radius * 1.12,
      Paint()
        ..color = const Color(0x443FBE91)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 24),
    );
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-0.48);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: radius * 2.85,
        height: radius * 1.02,
      ),
      Paint()
        ..color = const Color(0x88E8BE74)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.15,
    );
    canvas.restore();

    // The globe is projected from a rotating 3D sphere, not a flat map.
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.38, -0.45),
          radius: 1.18,
          colors: [
            Color(0xFF83B98A),
            Color(0xFF347A5A),
            Color(0xFF0A3025),
          ],
          stops: [0, 0.52, 1],
        ).createShader(sphere),
    );

    canvas.save();
    canvas.clipPath(Path()..addOval(sphere));
    _drawContinents(canvas, center, radius, angle);
    _drawGraticule(canvas, center, radius, angle);

    // Directional light and terminator shading create spherical depth.
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.42, -0.5),
          radius: 1.22,
          colors: [
            Color(0x00FFFFFF),
            Color(0x18010A07),
            Color(0xB8000D09),
          ],
          stops: [0, 0.55, 1],
        ).createShader(sphere),
    );
    canvas.restore();

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = const Color(0x99B8D9A0)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );

    final orbitAngle = -0.48;
    final orbitX = radius * 1.425 * math.cos(angle);
    final orbitY = radius * 0.51 * math.sin(angle);
    final dot = Offset(
      center.dx +
          orbitX * math.cos(orbitAngle) -
          orbitY * math.sin(orbitAngle),
      center.dy +
          orbitX * math.sin(orbitAngle) +
          orbitY * math.cos(orbitAngle),
    );
    canvas.drawCircle(dot, 4.5, Paint()..color = const Color(0xFFF4D28E));
    canvas.drawCircle(
      dot,
      10,
      Paint()
        ..color = const Color(0x66F4D28E)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
  }

  Offset? _project(Offset coordinate, Offset center, double radius, double angle) {
    final longitude = coordinate.dx * math.pi / 180 + angle;
    final latitude = coordinate.dy * math.pi / 180;
    final cosLatitude = math.cos(latitude);
    final x = cosLatitude * math.sin(longitude);
    final y = -math.sin(latitude);
    final z = cosLatitude * math.cos(longitude);
    if (z < -0.015) return null;
    return Offset(center.dx + x * radius, center.dy + y * radius);
  }

  void _drawContinents(
    Canvas canvas,
    Offset center,
    double radius,
    double angle,
  ) {
    final land = Paint()
      ..color = const Color(0xFFBBD49A)
      ..style = PaintingStyle.fill;
    for (final continent in _continents) {
      final visible = continent
          .map((point) => _project(point, center, radius, angle))
          .whereType<Offset>()
          .toList();
      if (visible.length < 3) continue;
      final path = Path()..moveTo(visible.first.dx, visible.first.dy);
      for (final point in visible.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(path..close(), land);
    }
  }

  void _drawGraticule(
    Canvas canvas,
    Offset center,
    double radius,
    double angle,
  ) {
    final paint = Paint()
      ..color = const Color(0x55E6F3DC)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    for (var latitude = -60; latitude <= 60; latitude += 30) {
      final path = Path();
      var started = false;
      for (var longitude = -180; longitude <= 180; longitude += 4) {
        final point = _project(
          Offset(longitude.toDouble(), latitude.toDouble()),
          center,
          radius,
          angle,
        );
        if (point == null) {
          started = false;
          continue;
        }
        if (!started) {
          path.moveTo(point.dx, point.dy);
          started = true;
        } else {
          path.lineTo(point.dx, point.dy);
        }
      }
      canvas.drawPath(path, paint);
    }

    for (var longitude = -150; longitude <= 180; longitude += 30) {
      final path = Path();
      var started = false;
      for (var latitude = -88; latitude <= 88; latitude += 3) {
        final point = _project(
          Offset(longitude.toDouble(), latitude.toDouble()),
          center,
          radius,
          angle,
        );
        if (point == null) {
          started = false;
          continue;
        }
        if (!started) {
          path.moveTo(point.dx, point.dy);
          started = true;
        } else {
          path.lineTo(point.dx, point.dy);
        }
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GlobePainter oldDelegate) =>
      oldDelegate.turn != turn;
}
