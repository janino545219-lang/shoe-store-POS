import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/status_badge.dart';
import '../../categories/data/category_dummy_data.dart';
import '../models/product_model.dart';

class ProductListCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const ProductListCard({
    super.key,
    required this.product,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  BadgeType _stockBadgeType() {
    if (product.isOutOfStock) return BadgeType.error;
    if (product.isLowStock) return BadgeType.warning;
    return BadgeType.success;
  }

  String _stockLabel() {
    if (product.isOutOfStock) return 'Out of Stock';
    if (product.isLowStock) return 'Low Stock';
    return 'In Stock';
  }

  @override
  Widget build(BuildContext context) {
    final catColor = CategoryDummyData.colorFor(product.category);
    return GestureDetector(
      onTap: onTap,
      child: Container(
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
              width: 48.w,
              height: 48.w,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: catColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: product.imageUrl != null && product.imageUrl!.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: product.imageUrl!,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Center(
                        child: SizedBox(
                          width: 16.w,
                          height: 16.w,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: catColor),
                        ),
                      ),
                      errorWidget: (_, __, ___) => Icon(
                        CategoryDummyData.iconFor(product.category),
                        color: catColor,
                        size: 24.sp,
                      ),
                    )
                  : Icon(
                      CategoryDummyData.iconFor(product.category),
                      color: catColor,
                      size: 24.sp,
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
                          product.name,
                          style: GoogleFonts.poppins(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (product.status == ProductStatus.inactive)
                        StatusBadge(label: 'Inactive', type: BadgeType.neutral),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    product.category,
                    style: GoogleFonts.poppins(
                      fontSize: 11.sp,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  SizedBox(height: 10.h),
                  Row(
                    children: [
                      Text(
                        '₱${product.price.toStringAsFixed(0)}',
                        style: GoogleFonts.poppins(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ).copyWith(fontFamilyFallback: const ['Roboto', 'sans-serif']),
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        'Stock: ${product.stock}',
                        style: GoogleFonts.poppins(
                          fontSize: 11.sp,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const Spacer(),
                      StatusBadge(label: _stockLabel(), type: _stockBadgeType()),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(width: 8.w),
            PopupMenuButton<String>(
              icon: Icon(Icons.more_vert_rounded, color: AppColors.lightBrown, size: 20.sp),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit_rounded, size: 16.sp, color: AppColors.blueAccent),
                      SizedBox(width: 8.w),
                      Text('Edit', style: GoogleFonts.poppins(fontSize: 13.sp)),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete_rounded, size: 16.sp, color: AppColors.error),
                      SizedBox(width: 8.w),
                      Text('Delete', style: GoogleFonts.poppins(fontSize: 13.sp, color: AppColors.error)),
                    ],
                  ),
                ),
              ],
              onSelected: (value) {
                if (value == 'edit') onEdit?.call();
                if (value == 'delete') onDelete?.call();
              },
            ),
          ],
        ),
      ),
    );
  }
}
