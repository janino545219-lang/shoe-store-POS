import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnim;
  late Animation<double> _scaleAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _initAnimations();
  }

  void _initAnimations() {
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.65, curve: Curves.easeIn)),
    );

    _scaleAnim = Tween<double>(begin: 0.55, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.65, curve: Curves.elasticOut)),
    );

    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.35), end: Offset.zero).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.3, 0.85, curve: Curves.easeOut)),
    );

    _controller.forward();
  }

  // Navigation is handled by GoRouter's redirect (driven by AuthBloc state).
  // No manual navigation needed from splash.

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.darkBrown, AppColors.primary, AppColors.primaryLight],
            stops: [0.0, 0.55, 1.0],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(flex: 2),
                FadeTransition(
                  opacity: _fadeAnim,
                  child: ScaleTransition(scale: _scaleAnim, child: _buildLogo()),
                ),
                SizedBox(height: 28.h),
                SlideTransition(
                  position: _slideAnim,
                  child: FadeTransition(opacity: _fadeAnim, child: _buildText()),
                ),
                const Spacer(flex: 2),
                FadeTransition(opacity: _fadeAnim, child: _buildLoader()),
                SizedBox(height: 48.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Container(
      width: 116.w,
      height: 116.w,
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.14),
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.white.withValues(alpha: 0.28), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Center(
        child: Icon(Icons.shopping_bag_rounded, size: 60.sp, color: AppColors.white),
      ),
    );
  }

  Widget _buildText() {
    return Column(
      children: [
        Text(
          AppStrings.appName,
          style: GoogleFonts.poppins(
            fontSize: 26.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.white,
            letterSpacing: 0.4,
          ),
        ),
        SizedBox(height: 8.h),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 5.h),
          decoration: BoxDecoration(
            color: AppColors.secondary.withValues(alpha: 0.22),
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(color: AppColors.secondary.withValues(alpha: 0.3), width: 1),
          ),
          child: Text(
            AppStrings.appSubtitle,
            style: GoogleFonts.poppins(
              fontSize: 12.sp,
              fontWeight: FontWeight.w400,
              color: AppColors.secondary,
              letterSpacing: 0.3,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLoader() {
    return Column(
      children: [
        SizedBox(
          width: 30.w,
          height: 30.w,
          child: CircularProgressIndicator(
            color: AppColors.secondary,
            strokeWidth: 2.8,
            backgroundColor: AppColors.white.withValues(alpha: 0.2),
          ),
        ),
        SizedBox(height: 10.h),
        Text(
          AppStrings.loading,
          style: GoogleFonts.poppins(
            fontSize: 11.sp,
            color: AppColors.white.withValues(alpha: 0.65),
          ),
        ),
      ],
    );
  }
}
