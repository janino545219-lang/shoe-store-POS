import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';

class ReceiptItemRow extends StatelessWidget {
  final String name;
  final int quantity;
  final double price;
  final double subtotal;

  const ReceiptItemRow({
    super.key,
    required this.name,
    required this.quantity,
    required this.price,
    required this.subtotal,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: GoogleFonts.poppins(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  '${quantity}x  @₱${price.toStringAsFixed(0)}',
                  style: GoogleFonts.poppins(
                    fontSize: 10.sp,
                    color: AppColors.textSecondary,
                  ).copyWith(fontFamilyFallback: const ['Roboto', 'sans-serif']),
                ),
              ],
            ),
          ),
          Text(
            '₱${subtotal.toStringAsFixed(2)}',
            style: GoogleFonts.poppins(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ).copyWith(fontFamilyFallback: const ['Roboto', 'sans-serif']),
          ),
        ],
      ),
    );
  }
}
