import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/di/service_locator.dart';
import '../models/sale_model.dart';

class SalesDetailScreen extends StatefulWidget {
  final String saleId;

  const SalesDetailScreen({super.key, required this.saleId});

  @override
  State<SalesDetailScreen> createState() => _SalesDetailScreenState();
}

class _SalesDetailScreenState extends State<SalesDetailScreen> {
  late Future<SaleModel?> _saleFuture;

  @override
  void initState() {
    super.initState();
    _saleFuture = ServiceLocator.saleRepo.getSaleById(widget.saleId);
  }

  String _formatDateTime(DateTime dt) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final m = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}  ·  $h:$m $period';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: Text(
          'Sale Detail',
          style: GoogleFonts.poppins(
            fontSize: 16.sp,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: FutureBuilder<SaleModel?>(
        future: _saleFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final sale = snapshot.data;
          if (sale == null) {
            return Center(
              child: Text(
                'Transaction not found.',
                style: GoogleFonts.poppins(
                    fontSize: 14.sp, color: AppColors.textSecondary),
              ),
            );
          }
          return SingleChildScrollView(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _headerCard(sale),
                SizedBox(height: 16.h),
                _infoCard(sale),
                SizedBox(height: 16.h),
                _sectionLabel('Items Ordered'),
                SizedBox(height: 10.h),
                ...sale.items.map((item) => _itemRow(item)),
                if (sale.items.isEmpty)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 8.h),
                    child: Text('No items',
                        style: GoogleFonts.poppins(
                            fontSize: 13.sp,
                            color: AppColors.textSecondary)),
                  ),
                SizedBox(height: 16.h),
                _totalsCard(sale),
                SizedBox(height: 24.h),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _headerCard(SaleModel sale) {
    return Container(
      width: double.infinity,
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
      child: Column(
        children: [
          Icon(Icons.receipt_long_rounded, size: 40.sp, color: AppColors.primary),
          SizedBox(height: 8.h),
          Text(
            '₱${sale.grandTotal.toStringAsFixed(2)}',
            style: GoogleFonts.poppins(
              fontSize: 28.sp,
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
            ).copyWith(fontFamilyFallback: const ['Roboto', 'sans-serif']),
          ),
          SizedBox(height: 4.h),
          Text(
            sale.invoiceNumber,
            style: GoogleFonts.poppins(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            _formatDateTime(sale.date),
            style: GoogleFonts.poppins(
              fontSize: 12.sp,
              color: AppColors.textSecondary,
            ),
          ),
          SizedBox(height: 12.h),
          Divider(color: AppColors.lightBrown.withValues(alpha: 0.2)),
          SizedBox(height: 8.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _metaChip(Icons.person_outline_rounded, sale.cashier),
              _metaChip(Icons.shopping_bag_outlined, '${sale.itemCount} items'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metaChip(IconData icon, String label) => Row(
        children: [
          Icon(icon, size: 14.sp, color: AppColors.textSecondary),
          SizedBox(width: 4.w),
          Text(
            label,
            style: GoogleFonts.poppins(
                fontSize: 12.sp, color: AppColors.textSecondary),
          ),
        ],
      );

  Widget _infoCard(SaleModel sale) {
    return Container(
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
      child: Column(
        children: [
          _infoRow(Icons.receipt_outlined, 'Invoice', sale.invoiceNumber),
          _divider(),
          _infoRow(Icons.person_rounded, 'Cashier', sale.cashier),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 13.h),
      child: Row(
        children: [
          Icon(icon, size: 16.sp, color: AppColors.primary),
          SizedBox(width: 10.w),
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
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() => Divider(
        height: 1,
        indent: 16.w,
        endIndent: 16.w,
        color: AppColors.lightBrown.withValues(alpha: 0.2),
      );

  Widget _sectionLabel(String text) => Text(
        text,
        style: GoogleFonts.poppins(
          fontSize: 13.sp,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
        ),
      );

  Widget _itemRow(SaleItem item) {
    return Container(
      margin: EdgeInsets.only(bottom: 8.h),
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: AppColors.secondary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(6.r),
            ),
            child: Text(
              'x${item.quantity}',
              style: GoogleFonts.poppins(
                fontSize: 12.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              item.productName,
              style: GoogleFonts.poppins(
                  fontSize: 13.sp, color: AppColors.textPrimary),
            ),
          ),
          Text(
            '₱${item.price.toStringAsFixed(0)} ea',
            style: GoogleFonts.poppins(
              fontSize: 12.sp,
              color: AppColors.textSecondary,
            ).copyWith(fontFamilyFallback: const ['Roboto', 'sans-serif']),
          ),
          SizedBox(width: 8.w),
          Text(
            '₱${item.total.toStringAsFixed(2)}',
            style: GoogleFonts.poppins(
              fontSize: 13.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ).copyWith(fontFamilyFallback: const ['Roboto', 'sans-serif']),
          ),
        ],
      ),
    );
  }

  Widget _totalsCard(SaleModel sale) {
    return Container(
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
      child: Column(
        children: [
          _totalRow('Subtotal', '₱${sale.subtotal.toStringAsFixed(2)}'),
          _totalRow('Tax (12%)', '₱${sale.tax.toStringAsFixed(2)}'),
          if (sale.discount > 0)
            _totalRow('Discount', '-₱${sale.discount.toStringAsFixed(2)}',
                color: AppColors.success),
          Divider(
              color: AppColors.lightBrown.withValues(alpha: 0.3), height: 20.h),
          _totalRow(
            'Grand Total',
            '₱${sale.grandTotal.toStringAsFixed(2)}',
            isTotal: true,
          ),
        ],
      ),
    );
  }

  Widget _totalRow(String label, String value,
      {bool isTotal = false, Color? color}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 5.h),
      child: Row(
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: isTotal ? 14.sp : 13.sp,
              fontWeight: isTotal ? FontWeight.w700 : FontWeight.w400,
              color: isTotal ? AppColors.textPrimary : AppColors.textSecondary,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: isTotal ? 16.sp : 13.sp,
              fontWeight: isTotal ? FontWeight.w800 : FontWeight.w600,
              color: color ?? (isTotal ? AppColors.primary : AppColors.textPrimary),
            ).copyWith(fontFamilyFallback: const ['Roboto', 'sans-serif']),
          ),
        ],
      ),
    );
  }
}
