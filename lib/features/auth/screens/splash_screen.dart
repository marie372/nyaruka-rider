import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/router/app_router.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // Glow pulse
  late AnimationController _glowController;
  late Animation<double> _glowAnim;

  // Logo fade + scale in
  late AnimationController _logoController;
  late Animation<double> _logoFade;
  late Animation<double> _logoScale;

  // Text slide up
  late AnimationController _textController;
  late Animation<double> _textFade;
  late Animation<Offset> _textSlide;

  // Dots
  late AnimationController _dotsController;
  late Animation<double> _dotsFade;

  // Road dashes scroll
  late AnimationController _roadController;

  @override
  void initState() {
    super.initState();

    // Glow — infinite pulse
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
    _glowAnim = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );

    // Logo — appears first
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _logoFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeOut),
    );
    _logoScale = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.elasticOut),
    );

    // Text — appears after logo
    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _textFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _textController, curve: Curves.easeOut),
    );
    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _textController, curve: Curves.easeOut),
    );

    // Dots — last
    _dotsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _dotsFade = Tween<double>(begin: 0, end: 1).animate(_dotsController);

    // Road scroll — infinite
    _roadController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();

    // Sequence
    _runSequence();
  }

  Future<void> _runSequence() async {
    await Future.delayed(const Duration(milliseconds: 200));
    _logoController.forward();
    await Future.delayed(const Duration(milliseconds: 500));
    _textController.forward();
    await Future.delayed(const Duration(milliseconds: 400));
    _dotsController.forward();

    // Navigate after 3s total
    await Future.delayed(const Duration(milliseconds: 1800));
    if (mounted) context.go(AppRoutes.login);
  }

  @override
  void dispose() {
    _glowController.dispose();
    _logoController.dispose();
    _textController.dispose();
    _dotsController.dispose();
    _roadController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: Stack(
        children: [
          // ── Glow orb ──────────────────────────────────
          Positioned(
            top: size.height * 0.18,
            left: 0,
            right: 0,
            child: AnimatedBuilder(
              animation: _glowAnim,
              builder: (_, __) => Center(
                child: Transform.scale(
                  scale: _glowAnim.value,
                  child: Container(
                    width: 260,
                    height: 260,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          AppColors.primary.withOpacity(0.22),
                          AppColors.primary.withOpacity(0.06),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.5, 1.0],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ── Scrolling road dashes (bottom) ────────────
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: 160,
            child: AnimatedBuilder(
              animation: _roadController,
              builder: (_, __) {
                return CustomPaint(
                  painter: _RoadPainter(_roadController.value),
                );
              },
            ),
          ),

          // ── Road gradient overlay ─────────────────────
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: 160,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    AppColors.bgDark,
                    AppColors.bgDark.withOpacity(0.0),
                  ],
                  stops: const [0.0, 0.7],
                ),
              ),
            ),
          ),

          // ── Main content ──────────────────────────────
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Logo box
                FadeTransition(
                  opacity: _logoFade,
                  child: ScaleTransition(
                    scale: _logoScale,
                    child: Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        color: AppColors.bgCard,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: AppColors.primary.withOpacity(0.35),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.25),
                            blurRadius: 24,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          'N',
                          style: AppTextStyles.displayLarge.copyWith(
                            color: AppColors.primary,
                            fontSize: 40,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                // Brand text
                FadeTransition(
                  opacity: _textFade,
                  child: SlideTransition(
                    position: _textSlide,
                    child: Column(
                      children: [
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: 'Nyaruka ',
                                style: AppTextStyles.displayMedium,
                              ),
                              TextSpan(
                                text: 'Transport',
                                style: AppTextStyles.displayMedium.copyWith(
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'YOUR RIDE, YOUR WAY',
                          style: AppTextStyles.caption.copyWith(
                            letterSpacing: 2.5,
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 48),

                // Onboarding dots
                FadeTransition(
                  opacity: _dotsFade,
                  child: const _OnboardingDots(activeIndex: 0, total: 3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Road painter ──────────────────────────────────────────
class _RoadPainter extends CustomPainter {
  final double progress;
  _RoadPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary.withOpacity(0.18)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    const dashH = 18.0;
    const gapH = 14.0;
    const total = dashH + gapH;
    final cx = size.width / 2;
    final offset = progress * total;

    double y = -offset;
    while (y < size.height) {
      canvas.drawLine(
        Offset(cx, y),
        Offset(cx, y + dashH),
        paint,
      );
      y += total;
    }

    // Side fade lines
    final sidePaint = Paint()
      ..color = AppColors.primary.withOpacity(0.06)
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(cx - 40, 0),
      Offset(cx - 40, size.height),
      sidePaint,
    );
    canvas.drawLine(
      Offset(cx + 40, 0),
      Offset(cx + 40, size.height),
      sidePaint,
    );
  }

  @override
  bool shouldRepaint(_RoadPainter old) => old.progress != progress;
}

// ── Onboarding dots ───────────────────────────────────────
class _OnboardingDots extends StatelessWidget {
  final int activeIndex;
  final int total;
  const _OnboardingDots({required this.activeIndex, required this.total});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(total, (i) {
        final isActive = i == activeIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: isActive ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: isActive ? AppColors.primary : AppColors.bgCardLight,
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }
}