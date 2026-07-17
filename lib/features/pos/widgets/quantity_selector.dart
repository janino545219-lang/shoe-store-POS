import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';

class QuantitySelector extends StatelessWidget {
  final int quantity;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final bool compact;

  const QuantitySelector({
    super.key,
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final btnSize = compact ? 22.w : 28.w;
    final iconSize = compact ? 12.sp : 14.sp;
    final fontSize = compact ? 12.sp : 14.sp;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _QtyButton(
          icon: Icons.remove_rounded,
          onTap: onDecrement,
          size: btnSize,
          iconSize: iconSize,
          isAdd: false,
        ),
        SizedBox(width: compact ? 6.w : 10.w),
        Text(
          '$quantity',
          style: GoogleFonts.poppins(
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(width: compact ? 6.w : 10.w),
        _QtyButton(
          icon: Icons.add_rounded,
          onTap: onIncrement,
          size: btnSize,
          iconSize: iconSize,
          isAdd: true,
        ),
      ],
    );
  }
}

class _QtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final double size;
  final double iconSize;
  final bool isAdd;

  const _QtyButton({
    required this.icon,
    required this.onTap,
    required this.size,
    required this.iconSize,
    required this.isAdd,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: isAdd
              ? AppColors.primary
              : AppColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(6.r),
        ),
        child: Icon(
          icon,
          size: iconSize,
          color: isAdd ? Colors.white : AppColors.primary,
        ),
      ),
    );
  }
}
