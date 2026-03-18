import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../user/user_detail_screen.dart';

class LoadingScreen extends StatefulWidget {
  final String username;

  const LoadingScreen({super.key, required this.username});

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen>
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

    // Navigate to user detail after 5-6 seconds
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => UserDetailScreen(username: widget.username),
          ),
        );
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
      body: Stack(
        children: [
          // Background with lifestyle photos
          _buildBackground(),
          // Dark overlay
          Container(
            color: const Color(0xCC0D0B14),
          ),
          // Content
          SafeArea(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(),
                  // App name
                  const Text(
                    'Spygram',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 42,
                      fontWeight: FontWeight.w400,
                      letterSpacing: 2,
                      fontFamily: 'serif',
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Gold underline
                  Container(
                    width: 80,
                    height: 2,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          const Color(0xFFD4AF37),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  // Searching text
                  Text(
                    'Searching for @${widget.username}',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Loading spinner
                  RotationTransition(
                    turns: _rotationAnimation,
                    child: _buildLoadingSpinner(),
                  ),
                  const Spacer(),
                  // Privacy text
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.shield_outlined,
                        color: AppColors.inactive,
                        size: 16,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'We do not collect any of your data.',
                        style: TextStyle(
                          color: AppColors.inactive,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackground() {
    return Container(
      color: AppColors.background,
      child: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.4,
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.8,
                ),
                itemCount: 6,
                itemBuilder: (context, index) {
                  return Container(
                    color: AppColors.surfaceLight,
                    margin: const EdgeInsets.all(1),
                    child: const Icon(
                      Icons.person,
                      size: 60,
                      color: AppColors.inactive,
                    ),
                  );
                },
              ),
            ),
          ),
        ],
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

    const dashCount = 12;
    const dashLength = 20.0;
    const gapLength = 10.0;

    final colors = [
      const Color(0xFF7B2CBF),
      const Color(0xFFE91E8C),
      const Color(0xFFFF5722),
      const Color(0xFFFFEB3B),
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
