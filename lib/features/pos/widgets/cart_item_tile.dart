import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../models/cart_item_model.dart';
import 'quantity_selector.dart';

class CartItemTile extends StatelessWidget {
  final CartItem item;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onRemove;
  final bool compact;

  const CartItemTile({
    super.key,
    required this.item,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return compact ? _buildCompact() : _buildFull();
  }

  // ── Compact (POS cart panel) ─────────────────────────────────────────────────
  // 2-row layout so name + price never cram into a tiny column.
  Widget _buildCompact() {
    return Container(
      margin: EdgeInsets.only(bottom: 6.h),
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(9.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: name + delete
          Row(
            children: [
              Expanded(
                child: Text(
                  item.name,
                  style: GoogleFonts.poppins(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              GestureDetector(
                onTap: onRemove,
                child: Icon(
                  Icons.delete_outline_rounded,
                  size: 15.sp,
                  color: AppColors.error,
                ),
              ),
            ],
          ),
          SizedBox(height: 5.h),
          // Row 2: qty stepper + subtotal
          Row(
            children: [
              QuantitySelector(
                quantity: item.quantity,
                onIncrement: onIncrement,
                onDecrement: onDecrement,
                compact: true,
              ),
              const Spacer(),
              Text(
                '₱${item.subtotal.toStringAsFixed(2)}',
                style: GoogleFonts.poppins(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ).copyWith(fontFamilyFallback: const ['Roboto', 'sans-serif']),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Full (checkout / order detail) ───────────────────────────────────────────
  Widget _buildFull() {
    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: GoogleFonts.poppins(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 4.h),
                Text(
                  '₱${item.price.toStringAsFixed(0)} × ${item.quantity} = ₱${item.subtotal.toStringAsFixed(2)}',
                  style: GoogleFonts.poppins(
                    fontSize: 11.sp,
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ).copyWith(fontFamilyFallback: const ['Roboto', 'sans-serif']),
                ),
              ],
            ),
          ),
          SizedBox(width: 6.w),
          QuantitySelector(
            quantity: item.quantity,
            onIncrement: onIncrement,
            onDecrement: onDecrement,
            compact: false,
          ),
          SizedBox(width: 4.w),
          GestureDetector(
            onTap: onRemove,
            child: Icon(
              Icons.delete_outline_rounded,
              size: 18.sp,
              color: AppColors.error,
            ),
          ),
        ],
      ),
    );
  }
}
