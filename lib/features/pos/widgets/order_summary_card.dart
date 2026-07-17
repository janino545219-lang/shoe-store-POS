import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../models/order_model.dart';

class OrderSummaryCard extends StatelessWidget {
  final double subtotal;
  final DiscountType discountType;
  final double discountAmount;
  final double tax;
  final double grandTotal;
  final bool showBackground;

  const OrderSummaryCard({
    super.key,
    required this.subtotal,
    required this.discountType,
    required this.discountAmount,
    required this.tax,
    required this.grandTotal,
    this.showBackground = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 9.h),
      decoration: showBackground
          ? BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(
                    color: AppColors.lightBrown.withValues(alpha: 0.2)),
              ),
            )
          : null,
      child: Column(
        children: [
          _row('Subtotal', '₱${subtotal.toStringAsFixed(2)}'),
          if (discountType != DiscountType.none) ...[
            SizedBox(height: 4.h),
            _row(
              'Discount (${(discountType.rate * 100).toStringAsFixed(0)}%)',
              '-₱${discountAmount.toStringAsFixed(2)}',
              valueColor: AppColors.success,
            ),
          ],
          SizedBox(height: 4.h),
          _row('Tax (12%)', '₱${tax.toStringAsFixed(2)}',
              valueColor: AppColors.textSecondary),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 7.h),
            child: Divider(
                color: AppColors.lightBrown.withValues(alpha: 0.25),
                height: 1),
          ),
          _row(
            'Grand Total',
            '₱${grandTotal.toStringAsFixed(2)}',
            labelStyle: GoogleFonts.poppins(
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
            valueStyle: GoogleFonts.poppins(
              fontSize: 14.sp,
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(
    String label,
    String value, {
    Color? valueColor,
    TextStyle? labelStyle,
    TextStyle? valueStyle,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: labelStyle ??
              GoogleFonts.poppins(
                  fontSize: 10.sp, color: AppColors.textSecondary),
        ),
        Text(
          value,
          style: (valueStyle ??
                  GoogleFonts.poppins(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w600,
                    color: valueColor ?? AppColors.textPrimary,
                  ))
              .copyWith(fontFamilyFallback: const ['Roboto', 'sans-serif']),
        ),
      ],
    );
  }
}
