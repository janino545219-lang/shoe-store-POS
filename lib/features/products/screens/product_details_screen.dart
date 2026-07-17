import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/di/service_locator.dart';
import '../../../core/routes/app_router.dart';
import '../../../core/widgets/status_badge.dart';
import '../../categories/data/category_dummy_data.dart';
import '../models/product_model.dart';

class ProductDetailsScreen extends StatefulWidget {
  final String productId;

  const ProductDetailsScreen({super.key, required this.productId});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  late Future<ProductModel?> _future;

  @override
  void initState() {
    super.initState();
    _future = ServiceLocator.productRepo.getProductById(widget.productId);
  }

  BadgeType _stockBadge(ProductModel p) {
    if (p.isOutOfStock) return BadgeType.error;
    if (p.isLowStock) return BadgeType.warning;
    return BadgeType.success;
  }

  String _stockLabel(ProductModel p) {
    if (p.isOutOfStock) return 'Out of Stock';
    if (p.isLowStock) return 'Low Stock';
    return 'In Stock';
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ProductModel?>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final product = snapshot.data;
        if (product == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Product')),
            body: const Center(child: Text('Product not found.')),
          );
        }

        final catColor = CategoryDummyData.colorFor(product.category);
        final catIcon = CategoryDummyData.iconFor(product.category);
        final hasImage = product.imageUrl != null && product.imageUrl!.isNotEmpty;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            iconTheme: const IconThemeData(color: AppColors.textPrimary),
            title: Text(
              'Product Details',
              style: GoogleFonts.poppins(
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            actions: [
              IconButton(
                icon: Icon(Icons.edit_rounded, color: AppColors.primary, size: 22.sp),
                onPressed: () =>
                    context.push('${AppRouter.products}/${widget.productId}/edit'),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(hasImage ? 0 : 24.w),
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: catColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Column(
                    children: [
                      if (hasImage)
                        AspectRatio(
                          aspectRatio: 1.4,
                          child: CachedNetworkImage(
                            imageUrl: product.imageUrl!,
                            fit: BoxFit.cover,
                            placeholder: (_, __) => Center(
                              child: CircularProgressIndicator(color: catColor),
                            ),
                            errorWidget: (_, __, ___) =>
                                Icon(catIcon, size: 56.sp, color: catColor),
                          ),
                        )
                      else
                        Icon(catIcon, size: 56.sp, color: catColor),
                      Padding(
                        padding: EdgeInsets.all(hasImage ? 20.w : 0).copyWith(top: hasImage ? 16.h : 0),
                        child: Column(
                          children: [
                            Text(
                              product.name,
                              style: GoogleFonts.poppins(
                                fontSize: 20.sp,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 6.h),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 10.w, vertical: 4.h),
                                  decoration: BoxDecoration(
                                    color: catColor.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(20.r),
                                  ),
                                  child: Text(
                                    product.category,
                                    style: GoogleFonts.poppins(
                                      fontSize: 12.sp,
                                      color: catColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                SizedBox(width: 8.w),
                                StatusBadge(
                                  label: _stockLabel(product),
                                  type: _stockBadge(product),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16.h),
                _infoCard([
                  _infoRow('Selling Price', '₱${product.price.toStringAsFixed(2)}',
                      isHighlight: true),
                  _divider(),
                  _infoRow('Cost Price', '₱${product.cost.toStringAsFixed(2)}'),
                  _divider(),
                  _infoRow('Profit Margin',
                      '${product.profitMargin.toStringAsFixed(1)}%'),
                  _divider(),
                  _infoRow('Stock', '${product.stock} units'),
                ]),
                SizedBox(height: 16.h),
                _sectionLabel('Description'),
                SizedBox(height: 8.h),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(14.w),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12.r),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.06),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    product.description,
                    style: GoogleFonts.poppins(
                      fontSize: 13.sp,
                      color: AppColors.textSecondary,
                      height: 1.6,
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
                _infoCard([
                  _infoRow('Status',
                      product.status == ProductStatus.active ? 'Active' : 'Inactive'),
                  _divider(),
                  _infoRow('Product ID', product.id),
                  _divider(),
                  _infoRow(
                    'Added On',
                    '${product.createdAt.day}/${product.createdAt.month}/${product.createdAt.year}',
                  ),
                ]),
                SizedBox(height: 24.h),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _sectionLabel(String text) => Text(
        text,
        style: GoogleFonts.poppins(
          fontSize: 13.sp,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
        ),
      );

  Widget _infoCard(List<Widget> children) => Container(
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
        child: Column(children: children),
      );

  Widget _infoRow(String label, String value, {bool isHighlight = false}) =>
      Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        child: Row(
          children: [
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 13.sp,
                color: AppColors.textSecondary,
              ),
            ),
            const Spacer(),
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 13.sp,
                fontWeight: isHighlight ? FontWeight.w700 : FontWeight.w600,
                color: isHighlight ? AppColors.primary : AppColors.textPrimary,
              ).copyWith(fontFamilyFallback: const ['Roboto', 'sans-serif']),
            ),
          ],
        ),
      );

  Widget _divider() => Divider(
        height: 1,
        indent: 16.w,
        endIndent: 16.w,
        color: AppColors.lightBrown.withValues(alpha: 0.2),
      );
}
