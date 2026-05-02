import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math' as math;
import '../../core/theme/app_theme.dart';
import '../../main.dart';
import '../../core/services/firebase_auth_service.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> with TickerProviderStateMixin {
  late AnimationController _spinController;
  late AnimationController _fadeController;

  @override
  void initState() {
    super.initState();

    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _initializeApp();
  }

  Future<void> _initializeApp() async {
    final dbService = ref.read(localDbProvider);
    await dbService.db;

    final prefs = await SharedPreferences.getInstance();
    final bool isFirstTime = prefs.getBool('is_first_time') ?? true;

    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;

    if (isFirstTime) {
      await prefs.setBool('is_first_time', false);
      context.go('/onboarding');
    } else {
      final authService = ref.read(authServiceProvider);
      final user = authService.currentUser;

      if (user != null) {
        if (user.emailVerified == true) {
          context.go('/home');
        } else {
          context.go('/verify-email');
        }
      } else {
        context.go('/login');
      }
    }
  }

  @override
  void dispose() {
    _spinController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bg,
      body: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.07,
              child: CustomPaint(painter: GridPainter(color: context.text)),
            ),
          ),
          Center(
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: context.primary.withOpacity(0.15),
                boxShadow: [
                  BoxShadow(color: context.primary.withOpacity(0.2), blurRadius: 100, spreadRadius: 50),
                ],
              ),
            ),
          ),
          SafeArea(
            child: SizedBox(
              width: double.infinity,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Spacer(),
                  TweenAnimationBuilder(
                    tween: Tween<double>(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 800),
                    curve: Curves.easeOutBack,
                    builder: (context, value, child) {
                      return Transform.scale(
                        scale: value,
                        child: Transform.rotate(
                          angle: (1 - value) * -math.pi,
                          child: child,
                        ),
                      );
                    },
                    child: LogoWidget(primaryColor: context.primary, whiteColor: context.text),
                  ),
                  const SizedBox(height: 32),
                  TweenAnimationBuilder(
                    tween: Tween<double>(begin: 30, end: 0),
                    duration: const Duration(milliseconds: 600),
                    builder: (context, value, child) {
                      return Transform.translate(
                        offset: Offset(0, value),
                        child: Opacity(
                          opacity: 1 - (value / 30),
                          child: child,
                        ),
                      );
                    },
                    child: Text(
                      'GymCalc Pro',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        color: context.text,
                        letterSpacing: -1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TweenAnimationBuilder(
                    tween: Tween<double>(begin: 20, end: 0),
                    duration: const Duration(milliseconds: 600),
                    builder: (context, value, child) {
                      return Transform.translate(
                        offset: Offset(0, value),
                        child: Opacity(
                          opacity: 1 - (value / 20),
                          child: child,
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Text(
                        'Your Ultimate Gym Calories Counting App',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: context.textSecondary,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 40),
                    child: Column(
                      children: [
                        AnimatedBuilder(
                          animation: _spinController,
                          builder: (_, child) {
                            return Transform.rotate(
                              angle: _spinController.value * 2 * math.pi,
                              child: child,
                            );
                          },
                          child: SizedBox(
                            width: 32,
                            height: 32,
                            child: CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(context.primary),
                              backgroundColor: context.text.withOpacity(0.1),
                              strokeWidth: 2,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        FadeTransition(
                          opacity: _fadeController,
                          child: Text(
                            'LOADING DATA...',
                            style: TextStyle(
                              color: context.textSecondary,
                              fontSize: 12,
                              letterSpacing: 2,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class LogoWidget extends StatelessWidget {
  final Color primaryColor;
  final Color whiteColor;

  const LogoWidget({super.key, required this.primaryColor, required this.whiteColor});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 180,
      height: 180,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 170,
            height: 170,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: whiteColor.withOpacity(0.1), width: 3),
            ),
          ),
          TweenAnimationBuilder(
            tween: Tween<double>(begin: 0, end: 0.75),
            duration: const Duration(seconds: 2),
            curve: Curves.easeInOut,
            builder: (context, value, child) {
              return SizedBox(
                width: 170,
                height: 170,
                child: CircularProgressIndicator(
                  value: value,
                  strokeWidth: 3,
                  backgroundColor: Colors.transparent,
                  valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                ),
              );
            },
          ),
          CustomPaint(
            size: const Size(100, 100),
            painter: DumbbellPainter(color: primaryColor),
          ),
        ],
      ),
    );
  }
}

class DumbbellPainter extends CustomPainter {
  final Color color;

  DumbbellPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(5, 35, 15, 30), const Radius.circular(2)), paint);
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(15, 30, 8, 40), const Radius.circular(1)), paint);
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(23, 47, 54, 6), const Radius.circular(3)), paint);
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(77, 30, 8, 40), const Radius.circular(1)), paint);
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(80, 35, 15, 30), const Radius.circular(2)), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class GridPainter extends CustomPainter {
  final Color color;

  GridPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 0.5
      ..style = PaintingStyle.stroke;

    const double gridSize = 40.0;

    for (double i = 0; i <= size.width; i += gridSize) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }
    for (double i = 0; i <= size.height; i += gridSize) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}