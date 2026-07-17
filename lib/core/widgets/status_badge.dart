import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';

enum BadgeType { success, warning, error, info, neutral }

class StatusBadge extends StatelessWidget {
  final String label;
  final BadgeType type;

  const StatusBadge({super.key, required this.label, required this.type});

  Color get _bgColor {
    return switch (type) {
      BadgeType.success => AppColors.success.withValues(alpha: 0.12),
      BadgeType.warning => AppColors.warning.withValues(alpha: 0.12),
      BadgeType.error => AppColors.error.withValues(alpha: 0.12),
      BadgeType.info => AppColors.blueAccent.withValues(alpha: 0.12),
      BadgeType.neutral => AppColors.lightBrown.withValues(alpha: 0.2),
    };
  }

  Color get _textColor {
    return switch (type) {
      BadgeType.success => AppColors.success,
      BadgeType.warning => AppColors.warning,
      BadgeType.error => AppColors.error,
      BadgeType.info => AppColors.blueAccent,
      BadgeType.neutral => AppColors.textSecondary,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: _bgColor,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 11.sp,
          fontWeight: FontWeight.w600,
          color: _textColor,
        ),
      ),
    );
  }
}
