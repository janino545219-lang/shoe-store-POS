import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';

class CustomButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isOutlined;
  final Color? backgroundColor;
  final Color? textColor;
  final double? width;
  final double? height;
  final IconData? icon;

  const CustomButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.isOutlined = false,
    this.backgroundColor,
    this.textColor,
    this.width,
    this.height,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveBg = backgroundColor ?? AppColors.primary;
    final size = Size(width ?? double.infinity, height ?? 56.h);
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r));

    if (isOutlined) {
      return OutlinedButton(
        onPressed: isLoading ? null : onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: size,
          side: BorderSide(color: effectiveBg, width: 2),
          shape: shape,
        ),
        child: _buildChild(isOutlinedStyle: true, effectiveBg: effectiveBg),
      );
    }

    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: effectiveBg,
        disabledBackgroundColor: effectiveBg.withValues(alpha: 0.5),
        minimumSize: size,
        shape: shape,
      ),
      child: _buildChild(effectiveBg: effectiveBg),
    );
  }

  Widget _buildChild({bool isOutlinedStyle = false, required Color effectiveBg}) {
    if (isLoading) {
      return SizedBox(
        height: 22.h,
        width: 22.h,
        child: const CircularProgressIndicator(
          color: AppColors.white,
          strokeWidth: 2.5,
        ),
      );
    }

    final labelColor = isOutlinedStyle
        ? effectiveBg
        : (textColor ?? AppColors.white);

    final content = Text(
      label,
      style: GoogleFonts.poppins(
        fontSize: 15.sp,
        fontWeight: FontWeight.w600,
        color: labelColor,
      ),
    );

    if (icon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20.sp, color: labelColor),
          SizedBox(width: 8.w),
          content,
        ],
      );
    }

    return content;
  }
}
