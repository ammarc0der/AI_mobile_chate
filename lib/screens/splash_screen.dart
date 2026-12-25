import 'dart:async';

import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import 'welcome_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();

    _timer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        PageRouteBuilder<void>(
          pageBuilder: (_, __, ___) => const WelcomeScreen(),
          transitionDuration: const Duration(milliseconds: 400),
          transitionsBuilder: (_, animation, __, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3FAF5),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeOut,
              builder: (context, value, child) {
                return Opacity(
                  opacity: value,
                  child: Transform.scale(
                    scale: 0.9 + (0.1 * value),
                    child: child,
                  ),
                );
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(26),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.2),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.health_and_safety_outlined,
                      color: Colors.white,
                      size: 52,
                    ),
                  ),

                  const SizedBox(height: 24),

                  const Text(
                    'Health Assistant',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryDark,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Diabetes & Blood Pressure',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: AppColors.textSecondary,
                    ),
                  ),

                  const SizedBox(height: 32),

                  const HeartbeatLoader(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Animated ECG heartbeat loading indicator
class HeartbeatLoader extends StatefulWidget {
  const HeartbeatLoader({super.key});

  @override
  State<HeartbeatLoader> createState() => _HeartbeatLoaderState();
}

class _HeartbeatLoaderState extends State<HeartbeatLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading',
      child: SizedBox(
        width: 180,
        height: 56,
        child: CustomPaint(
          painter: _HeartbeatPainter(
            animation: _controller,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}

class _HeartbeatPainter extends CustomPainter {
  final Animation<double> animation;
  final Color color;

  _HeartbeatPainter({required this.animation, required this.color})
    : super(repaint: animation);

  static const points = <Offset>[
    Offset(0.00, 0.00),
    Offset(0.15, 0.00),
    Offset(0.23, -0.12),
    Offset(0.30, 0.00),
    Offset(0.38, 0.20),
    Offset(0.45, -0.90),
    Offset(0.52, 0.55),
    Offset(0.60, 0.00),
    Offset(0.72, -0.20),
    Offset(0.82, 0.00),
    Offset(1.00, 0.00),
  ];

  double waveAt(double t) {
    for (int i = 1; i < points.length; i++) {
      final a = points[i - 1];
      final b = points[i];

      if (t <= b.dx) {
        final fraction = (t - a.dx) / (b.dx - a.dx);
        return a.dy + (b.dy - a.dy) * fraction;
      }
    }

    return 0;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    final path = Path();

    for (int x = 0; x <= size.width.ceil(); x++) {
      final t = (x / size.width + animation.value) % 1.0;
      final y = size.height / 2 + waveAt(t) * size.height * 0.45;

      if (x == 0) {
        path.moveTo(x.toDouble(), y);
      } else {
        path.lineTo(x.toDouble(), y);
      }
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _HeartbeatPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.animation != animation;
  }
}
