import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/core/di/dependency_injection.dart';
import 'package:wrattel/core/routing/routes_name.dart';
import 'package:wrattel/core/theme/app_colors.dart';
import 'package:wrattel/features/home/logic/home_cubit.dart';
import 'package:wrattel/features/packages/data/models/payment_result_model.dart';

class PaymentResultScreen extends StatefulWidget {
  const PaymentResultScreen({super.key, required this.result});

  final PaymentResultModel result;

  @override
  State<PaymentResultScreen> createState() => _PaymentResultScreenState();
}

class _PaymentResultScreenState extends State<PaymentResultScreen>
    with TickerProviderStateMixin {
  late AnimationController _scaleController;
  late AnimationController _fadeController;
  late AnimationController _pulseController;
  late AnimationController _particleController;

  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();

    _scaleAnimation = CurvedAnimation(
      parent: _scaleController,
      curve: Curves.elasticOut,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Start animations in sequence
    _scaleController.forward();
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) _fadeController.forward();
    });

    // If success, refresh home data
    if (widget.result.isSuccess) {
      _refreshHomeData();
    }
  }

  void _refreshHomeData() {
    try {
      final homeCubit = getIt<HomeCubit>();
      homeCubit.isHomeDataLoaded = false;
      homeCubit.initHomeData();
    } catch (_) {}
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _fadeController.dispose();
    _pulseController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isSuccess = widget.result.isSuccess;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: Stack(
          children: [
            // --- Background gradient ---
            Positioned.fill(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 800),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isSuccess
                        ? [
                            const Color(0xFF0A2E27),
                            const Color(0xFF0D3D33),
                            const Color(0xFF0F5040),
                          ]
                        : [
                            const Color(0xFF2E0A0A),
                            const Color(0xFF3D1010),
                            const Color(0xFF501515),
                          ],
                  ),
                ),
              ),
            ),

            // --- Floating particles ---
            if (isSuccess) _buildParticles(),

            // --- Glow circles ---
            Positioned(
              top: -80,
              right: -80,
              child: _buildGlowCircle(
                size: 300,
                color: isSuccess
                    ? AppColors.primaryColor.withValues(alpha: 0.15)
                    : Colors.red.withValues(alpha: 0.1),
              ),
            ),
            Positioned(
              bottom: -100,
              left: -60,
              child: _buildGlowCircle(
                size: 250,
                color: isSuccess
                    ? AppColors.primaryColor.withValues(alpha: 0.1)
                    : Colors.red.withValues(alpha: 0.07),
              ),
            ),

            // --- Main content ---
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 28.w, vertical: 20.h),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(height: 20.h),

                      // Icon with pulse
                      ScaleTransition(
                        scale: _scaleAnimation,
                        child: AnimatedBuilder(
                          animation: _pulseAnimation,
                          builder: (_, child) => Transform.scale(
                            scale: _pulseAnimation.value,
                            child: child,
                          ),
                          child: _buildStatusIcon(isSuccess),
                        ),
                      ),

                      SizedBox(height: 36.h),

                      // Title
                      FadeTransition(
                        opacity: _fadeAnimation,
                        child: Text(
                          isSuccess ? '🎉 تمت العملية بنجاح!' : 'فشلت العملية',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 26.sp,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            height: 1.3,
                            fontFamily: 'Cairo',
                          ),
                        ),
                      ),

                      SizedBox(height: 14.h),

                      // Message
                      FadeTransition(
                        opacity: _fadeAnimation,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 24.w,
                            vertical: 16.h,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(20.r),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.12),
                            ),
                          ),
                          child: Text(
                            widget.result.message,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 15.sp,
                              color: Colors.white.withValues(alpha: 0.9),
                              height: 1.6,
                              fontFamily: 'Cairo',
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: 40.h),

                      // Info cards (only on success)
                      if (isSuccess) ...[
                        FadeTransition(
                          opacity: _fadeAnimation,
                          child: _buildSuccessInfoCards(),
                        ),
                        SizedBox(height: 40.h),
                      ] else
                        SizedBox(height: 40.h),

                      // Action button
                      FadeTransition(
                        opacity: _fadeAnimation,
                        child: _buildActionButton(isSuccess, context),
                      ),

                      if (!isSuccess) ...[
                        SizedBox(height: 16.h),
                        FadeTransition(
                          opacity: _fadeAnimation,
                          child: _buildRetryButton(context),
                        ),
                      ],

                      SizedBox(height: 30.h),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusIcon(bool isSuccess) {
    return Container(
      width: 130.w,
      height: 130.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: isSuccess
              ? [
                  AppColors.primaryColor.withValues(alpha: 0.4),
                  AppColors.primaryColor.withValues(alpha: 0.1),
                ]
              : [
                  Colors.red.withValues(alpha: 0.4),
                  Colors.red.withValues(alpha: 0.1),
                ],
        ),
        border: Border.all(
          color: isSuccess
              ? AppColors.primaryColor.withValues(alpha: 0.6)
              : Colors.red.withValues(alpha: 0.6),
          width: 2.5,
        ),
        boxShadow: [
          BoxShadow(
            color: isSuccess
                ? AppColors.primaryColor.withValues(alpha: 0.4)
                : Colors.red.withValues(alpha: 0.4),
            blurRadius: 40,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Icon(
        isSuccess ? Icons.check_rounded : Icons.close_rounded,
        size: 64.sp,
        color: Colors.white,
      ),
    );
  }

  Widget _buildSuccessInfoCards() {
    return Row(
      children: [
        Expanded(
          child: _buildInfoTile(
            icon: Icons.timer_outlined,
            label: 'الدقائق محدّثة',
            color: AppColors.primaryColor,
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: _buildInfoTile(
            icon: Icons.account_balance_wallet_outlined,
            label: 'الرصيد محدّث',
            color: const Color(0xFF2ED573),
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: _buildInfoTile(
            icon: Icons.verified_rounded,
            label: 'باقتك فعّالة',
            color: const Color(0xFF1E90FF),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoTile({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 8.w),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24.sp),
          SizedBox(height: 8.h),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11.sp,
              color: Colors.white.withValues(alpha: 0.85),
              fontWeight: FontWeight.w600,
              fontFamily: 'Cairo',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(bool isSuccess, BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Navigate to home layout and clear stack
        Navigator.of(context).pushNamedAndRemoveUntil(
          RoutesName.layoutScreen,
          (route) => false,
          arguments: 0,
        );
      },
      child: Container(
        width: double.infinity,
        height: 58.h,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isSuccess
                ? [AppColors.primaryColor, AppColors.primaryColorDark]
                : [const Color(0xFFE53935), const Color(0xFFB71C1C)],
          ),
          borderRadius: BorderRadius.circular(18.r),
          boxShadow: [
            BoxShadow(
              color: isSuccess
                  ? AppColors.primaryColor.withValues(alpha: 0.5)
                  : Colors.red.withValues(alpha: 0.5),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Center(
          child: Text(
            isSuccess ? 'رائع! العودة للرئيسية' : 'العودة للرئيسية',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              fontFamily: 'Cairo',
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRetryButton(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Pop back to checkout to try again
        Navigator.of(context).pop();
        Navigator.of(context).pop();
      },
      child: Container(
        width: double.infinity,
        height: 50.h,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(15.r),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.2),
          ),
        ),
        child: Center(
          child: Text(
            'المحاولة مرة أخرى',
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w700,
              color: Colors.white.withValues(alpha: 0.8),
              fontFamily: 'Cairo',
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGlowCircle({required double size, required Color color}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }

  Widget _buildParticles() {
    return AnimatedBuilder(
      animation: _particleController,
      builder: (context, _) {
        return CustomPaint(
          painter: _ParticlePainter(_particleController.value),
          size: Size(
            MediaQuery.of(context).size.width,
            MediaQuery.of(context).size.height,
          ),
        );
      },
    );
  }
}

class _ParticlePainter extends CustomPainter {
  final double progress;
  static const int _count = 15;
  static final List<_Particle> _particles = List.generate(
    _count,
    (i) => _Particle(
      x: (i * 73.0) % 1.0,
      y: ((i * 37.0 + 10) % 1.0),
      size: 2.0 + (i % 4),
      speed: 0.3 + (i % 3) * 0.2,
      color: i % 3 == 0
          ? AppColors.primaryColor
          : i % 3 == 1
              ? const Color(0xFF2ED573)
              : Colors.white,
    ),
  );

  _ParticlePainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in _particles) {
      final y = (p.y - progress * p.speed) % 1.0;
      final paint = Paint()
        ..color = p.color.withValues(alpha: 0.4)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(
        Offset(p.x * size.width, y * size.height),
        p.size,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_ParticlePainter old) => true;
}

class _Particle {
  final double x;
  final double y;
  final double size;
  final double speed;
  final Color color;

  const _Particle({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.color,
  });
}
