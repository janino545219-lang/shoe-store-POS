import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/status_badge.dart';
import '../../categories/data/category_dummy_data.dart';
import '../models/inventory_model.dart';

class InventoryRowWidget extends StatelessWidget {
  final InventoryItem item;

  const InventoryRowWidget({super.key, required this.item});

  BadgeType _badgeType() {
    return switch (item.status) {
      StockStatus.inStock => BadgeType.success,
      StockStatus.lowStock => BadgeType.warning,
      StockStatus.outOfStock => BadgeType.error,
    };
  }

  String _badgeLabel() {
    return switch (item.status) {
      StockStatus.inStock => 'In Stock',
      StockStatus.lowStock => 'Low Stock',
      StockStatus.outOfStock => 'Out of Stock',
    };
  }

  Color _progressColor() {
    return switch (item.status) {
      StockStatus.inStock => AppColors.success,
      StockStatus.lowStock => AppColors.warning,
      StockStatus.outOfStock => AppColors.error,
    };
  }

  @override
  Widget build(BuildContext context) {
    final catColor = CategoryDummyData.colorFor(item.category);
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44.w,
            height: 44.w,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: catColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: item.imageUrl != null && item.imageUrl!.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: item.imageUrl!,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Center(
                      child: SizedBox(
                        width: 14.w,
                        height: 14.w,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: catColor),
                      ),
                    ),
                    errorWidget: (_, __, ___) => Icon(
                      CategoryDummyData.iconFor(item.category),
                      color: catColor,
                      size: 22.sp,
                    ),
                  )
                : Icon(
                    CategoryDummyData.iconFor(item.category),
                    color: catColor,
                    size: 22.sp,
                  ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.productName,
                        style: GoogleFonts.poppins(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    StatusBadge(label: _badgeLabel(), type: _badgeType()),
                  ],
                ),
                SizedBox(height: 8.h),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4.r),
                  child: LinearProgressIndicator(
                    value: item.stockPercentage,
                    minHeight: 4.h,
                    backgroundColor: AppColors.lightBrown.withValues(alpha: 0.2),
                    valueColor: AlwaysStoppedAnimation<Color>(_progressColor()),
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  '${item.currentStock} units  ·  Min: ${item.minimumStock}',
                  style: GoogleFonts.poppins(
                    fontSize: 11.sp,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
