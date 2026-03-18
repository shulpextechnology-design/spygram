import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();

    // Animation for the loading spinner
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();

    _rotationAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(_controller);

    // Navigate to promo after 4 seconds
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) {
        context.go('/promo');
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(),
            // App name in cursive/script style
            const Text(
              'Spygram',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 48,
                fontWeight: FontWeight.w400,
                letterSpacing: 2,
                fontFamily: 'serif', // Using serif as cursive alternative
              ),
            ),
            const SizedBox(height: 40),
            // Loading indicator with gradient
            RotationTransition(
              turns: _rotationAnimation,
              child: _buildLoadingSpinner(),
            ),
            const Spacer(),
            // Bottom padding
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingSpinner() {
    return SizedBox(
      width: 50,
      height: 50,
      child: CustomPaint(
        painter: _GradientCirclePainter(),
      ),
    );
  }
}

class _GradientCirclePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;

    // Draw dashed circle with gradient colors
    const dashCount = 12;
    const dashLength = 20.0;
    const gapLength = 10.0;

    // Colors for gradient: purple, pink, orange, yellow
    final colors = [
      const Color(0xFF7B2CBF), // Purple
      const Color(0xFFE91E8C), // Pink
      const Color(0xFFFF5722), // Orange
      const Color(0xFFFFEB3B), // Yellow
    ];

    for (int i = 0; i < dashCount; i++) {
      final startAngle = (i * (dashLength + gapLength)) * 3.14159 / 180;
      final sweepAngle = dashLength * 3.14159 / 180;

      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..shader = SweepGradient(
          center: Alignment.center,
          startAngle: startAngle,
          endAngle: startAngle + sweepAngle,
          colors: colors,
          tileMode: TileMode.clamp,
        ).createShader(Rect.fromCircle(center: center, radius: radius));

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
