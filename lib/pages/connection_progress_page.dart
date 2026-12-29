import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

class ConnectionProgressPage extends StatefulWidget {
  const ConnectionProgressPage({super.key});

  @override
  State<ConnectionProgressPage> createState() =>
      _ConnectionProgressPageState();
}

class _ConnectionProgressPageState extends State<ConnectionProgressPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion;
  Timer? _statusTimer;
  int _statusIndex = 0;

  static const List<String> _statuses = [
    'در حال بررسی سرور انتخاب‌شده',
    'در حال دریافت تنظیمات اتصال',
    'در حال آماده‌سازی تونل امن',
    'در حال مذاکره برای رمزگذاری ارتباط',
    'در حال برقراری مسیر ارتباطی',
    'در حال بررسی پایداری ارتباط',
    'در حال تکمیل اتصال امن',
  ];

  @override
  void initState() {
    super.initState();
    // A continuous phase animation: the last frame meets the first exactly.
    _motion = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 16),
    )..repeat();
    _statusTimer = Timer.periodic(const Duration(milliseconds: 2300), (_) {
      if (mounted) {
        setState(() => _statusIndex = (_statusIndex + 1) % _statuses.length);
      }
    });
  }

  @override
  void dispose() {
    _statusTimer?.cancel();
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<void>(
      canPop: false,
      child: Scaffold(
        backgroundColor: const Color(0xFF020713),
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0, -0.28),
              radius: 1.15,
              colors: [
                Color(0xFF102B50),
                Color(0xFF07162C),
                Color(0xFF020713),
              ],
            ),
          ),
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final globeSize =
                    math.min(constraints.maxWidth * 0.94, constraints.maxHeight * 0.49)
                        .clamp(230.0, 390.0);
                return Column(
                  children: [
                    const SizedBox(height: 22),
                    const _GlassBrand(),
                    const Spacer(flex: 1),
                    SizedBox(
                      width: globeSize,
                      height: globeSize,
                      child: AnimatedBuilder(
                        animation: _motion,
                        builder: (context, _) => CustomPaint(
                          painter: _PixelOrbitPainter(phase: _motion.value),
                          size: Size.infinite,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'در حال اتصال امن',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFFEAF7FF),
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        shadows: [
                          Shadow(color: Color(0xFF168DFF), blurRadius: 18),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 350),
                      child: Text(
                        _statuses[_statusIndex],
                        key: ValueKey<int>(_statusIndex),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFF9FC7E8),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    _ProgressDots(phase: _motion),
                    const Spacer(flex: 2),
                    const Padding(
                      padding: EdgeInsets.only(bottom: 24),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.shield_outlined,
                              color: Color(0xFF4BB8FF), size: 19),
                          SizedBox(width: 8),
                          Text(
                            'ارتباط امن',
                            style: TextStyle(
                              color: Color(0xFF77BDEB),
                              fontSize: 13,
                              letterSpacing: 1.1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassBrand extends StatelessWidget {
  const _GlassBrand();

  @override
  Widget build(BuildContext context) {
    const glass = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0xFFFFFFFF),
        Color(0xFF9FE5FF),
        Color(0xFF39A9F5),
        Color(0xFFE8FAFF),
      ],
      stops: [0, 0.32, 0.68, 1],
    );
    return Column(
      children: [
        ShaderMask(
          shaderCallback: (bounds) => glass.createShader(bounds),
          child: const Text(
            '9090',
            textDirection: TextDirection.ltr,
            style: TextStyle(
              color: Colors.white,
              fontSize: 54,
              height: 0.98,
              fontWeight: FontWeight.w900,
              letterSpacing: 2.2,
              shadows: [
                Shadow(color: Color(0xFF138BFF), blurRadius: 22),
              ],
            ),
          ),
        ),
        ShaderMask(
          shaderCallback: (bounds) => glass.createShader(bounds),
          child: const Text(
            'VPN',
            textDirection: TextDirection.ltr,
            style: TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.w800,
              letterSpacing: 8,
              shadows: [
                Shadow(color: Color(0xFF138BFF), blurRadius: 15),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ProgressDots extends StatelessWidget {
  const _ProgressDots({required this.phase});

  final Animation<double> phase;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: phase,
        builder: (context, _) {
          final active = (phase.value * 5).floor() % 5;
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              final lit = index == active || index == (active + 1) % 5;
              return Container(
                width: 7,
                height: 7,
                margin: const EdgeInsets.symmetric(horizontal: 5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: lit
                      ? const Color(0xFF6BD2FF)
                      : const Color(0xFF24415F),
                  boxShadow: lit
                      ? const [
                          BoxShadow(
                            color: Color(0x9950BFFF),
                            blurRadius: 9,
                            spreadRadius: 1,
                          ),
                        ]
                      : null,
                ),
              );
            }),
          );
        },
      );
}

class _PixelOrbitPainter extends CustomPainter {
  const _PixelOrbitPainter({required this.phase});

  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) * 0.335;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawCircle(
      center,
      radius * 1.12,
      Paint()
        ..color = const Color(0x4430AFFF)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30),
    );

    // Two elliptical light trails orbit an invisible spherical core.
    _drawOrbit(canvas, center, radius, -0.52, phase * math.pi * 2,
        const Color(0xFF35BFFF), 1.0);
    _drawOrbit(canvas, center, radius, 0.58, -phase * math.pi * 2,
        const Color(0xFFFFA64A), 0.72);

    // Pixel particles are projected on a sphere and rotate continuously.
    final angle = phase * math.pi * 2;
    for (var latitude = -72; latitude <= 72; latitude += 8) {
      final lat = latitude * math.pi / 180;
      for (var longitude = -180; longitude < 180; longitude += 8) {
        final lon = longitude * math.pi / 180 + angle;
        final cosLat = math.cos(lat);
        final x = cosLat * math.sin(lon);
        final y = -math.sin(lat);
        final z = cosLat * math.cos(lon);
        if (z <= 0.025) continue;

        final perspective = 0.72 + z * 0.28;
        final point = Offset(
          center.dx + x * radius,
          center.dy + y * radius,
        );
        final pulse = (math.sin(lon * 2.1 + lat * 3.0) + 1) / 2;
        final dotSize = (1.0 + pulse * 1.7) * perspective;
        final color = pulse > 0.76
            ? const Color(0xFFB4EFFF)
            : const Color(0xFF168EFF);
        canvas.drawRect(
          Rect.fromCenter(
            center: point,
            width: dotSize * 1.25,
            height: dotSize * 1.25,
          ),
          Paint()..color = color.withValues(alpha: 0.42 + z * 0.5),
        );
      }
    }

    // A fine atmospheric rim gives the particle sphere a glass-like edge.
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = const Color(0x6659BFFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    canvas.drawCircle(
      center,
      radius * 0.98,
      Paint()
        ..color = const Color(0x223AAEFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );

    // Small orbiting comet heads reinforce the continuous motion.
    _drawComet(canvas, center, radius, phase, -0.52,
        const Color(0xFF65D7FF));
    _drawComet(canvas, center, radius, 1 - phase, 0.58,
        const Color(0xFFFFB45C));

    // Keep the sphere geometry anchored to its intended visual bounds.
    canvas.drawRect(
      Rect.fromLTWH(0, 0, rect.width * 0, rect.height * 0),
      Paint(),
    );
  }

  void _drawOrbit(Canvas canvas, Offset center, double radius, double tilt,
      double rotation, Color color, double opacity) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(tilt);
    final orbit = Rect.fromCenter(
      center: Offset.zero,
      width: radius * 2.72,
      height: radius * 0.92,
    );
    final path = Path()..addOval(orbit);
    canvas.drawPath(
      path,
      Paint()
        ..color = color.withValues(alpha: 0.56 * opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
    );
    canvas.drawArc(
      orbit,
      rotation - 0.75,
      1.05,
      false,
      Paint()
        ..color = color.withValues(alpha: 0.95 * opacity)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 2.7
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
    canvas.restore();
  }

  void _drawComet(Canvas canvas, Offset center, double radius, double phase,
      double tilt, Color color) {
    final angle = phase * math.pi * 2;
    final x = radius * 1.36 * math.cos(angle);
    final y = radius * 0.46 * math.sin(angle);
    final rotated = Offset(
      x * math.cos(tilt) - y * math.sin(tilt),
      x * math.sin(tilt) + y * math.cos(tilt),
    );
    final point = center + rotated;
    canvas.drawCircle(
      point,
      4,
      Paint()
        ..color = color
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1),
    );
    canvas.drawCircle(
      point,
      12,
      Paint()
        ..color = color.withValues(alpha: 0.5)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
    );
  }

  @override
  bool shouldRepaint(covariant _PixelOrbitPainter oldDelegate) =>
      oldDelegate.phase != phase;
}
