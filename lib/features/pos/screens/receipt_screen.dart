import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/routes/app_router.dart';
import '../models/order_model.dart';
import '../widgets/receipt_item_row.dart';

class ReceiptScreen extends StatelessWidget {
  final OrderModel order;

  const ReceiptScreen({super.key, required this.order});

  String _formatDateTime(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final m = dt.minute.toString().padLeft(2, '0');
    final s = dt.second.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}  $h:$m:$s $period';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text(
          'Receipt',
          style: GoogleFonts.poppins(
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: () => context.go(AppRouter.cashierOrders),
            icon: Icon(Icons.history_rounded,
                size: 16.sp, color: AppColors.primary),
            label: Text(
              'History',
              style: GoogleFonts.poppins(
                  fontSize: 12.sp,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(16.w),
              child: _buildReceiptCard(context),
            ),
          ),
          _buildActions(context),
        ],
      ),
    );
  }

  Widget _buildReceiptCard(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildReceiptHeader(),
          _buildDashedDivider(),
          _buildOrderInfo(),
          _buildDashedDivider(),
          _buildItemsList(),
          _buildDashedDivider(),
          _buildTotalsSection(),
          _buildDashedDivider(),
          _buildPaymentSection(),
          _buildDashedDivider(),
          _buildThankYou(),
        ],
      ),
    );
  }

  Widget _buildReceiptHeader() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 16.w),
      child: Column(
        children: [
          Container(
            width: 56.w,
            height: 56.w,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.shopping_bag_rounded,
                color: AppColors.primary, size: 28.sp),
          ),
          SizedBox(height: 8.h),
          Text(
            'SoleMate Shoes',
            style: GoogleFonts.poppins(
              fontSize: 18.sp,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              letterSpacing: 0.5,
            ),
          ),
          Text(
            'Official Receipt',
            style: GoogleFonts.poppins(
              fontSize: 11.sp,
              color: AppColors.textSecondary,
              letterSpacing: 1,
            ),
          ),
          SizedBox(height: 8.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 5.h),
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(
                  color: AppColors.success.withValues(alpha: 0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_circle_rounded,
                    color: AppColors.success, size: 14.sp),
                SizedBox(width: 4.w),
                Text(
                  'Payment Successful',
                  style: GoogleFonts.poppins(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.success,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderInfo() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
      child: Column(
        children: [
          _infoRow('Order #', order.invoiceNumber, bold: true),
          SizedBox(height: 6.h),
          _infoRow('Date', _formatDateTime(order.date)),
          SizedBox(height: 6.h),
          _infoRow('Cashier', order.cashierName),
        ],
      ),
    );
  }

  Widget _buildItemsList() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'ITEMS',
                style: GoogleFonts.poppins(
                  fontSize: 9.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                  letterSpacing: 1.5,
                ),
              ),
              const Spacer(),
              Text(
                'AMOUNT',
                style: GoogleFonts.poppins(
                  fontSize: 9.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          ...order.items.map((item) => ReceiptItemRow(
                name: item.name,
                quantity: item.quantity,
                price: item.price,
                subtotal: item.subtotal,
              )),
        ],
      ),
    );
  }

  Widget _buildTotalsSection() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
      child: Column(
        children: [
          _infoRow('Subtotal', '₱${order.subtotal.toStringAsFixed(2)}'),
          if (order.discountType != DiscountType.none) ...[
            SizedBox(height: 5.h),
            _infoRow(
              '${order.discountType.label} (${(order.discountType.rate * 100).toStringAsFixed(0)}%)',
              '-₱${order.discountAmount.toStringAsFixed(2)}',
              valueColor: AppColors.success,
            ),
          ],
          SizedBox(height: 5.h),
          _infoRow('Tax (12%)', '₱${order.tax.toStringAsFixed(2)}'),
          SizedBox(height: 10.h),
          Container(
            padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 14.w),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'GRAND TOTAL',
                  style: GoogleFonts.poppins(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    letterSpacing: 0.3,
                  ),
                ),
                Text(
                  '₱${order.total.toStringAsFixed(2)}',
                  style: GoogleFonts.poppins(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ).copyWith(fontFamilyFallback: const ['Roboto', 'sans-serif']),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentSection() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
      child: Column(
        children: [
          _infoRow(
            'Payment Method',
            order.paymentMethod.label,
            valueIcon: order.paymentMethod.icon,
            valueColor: order.paymentMethod.color,
          ),
          SizedBox(height: 6.h),
          _infoRow('Amount Paid',
              '₱${order.amountPaid.toStringAsFixed(2)}'),
          if (order.paymentMethod == PaymentMethod.cash) ...[
            SizedBox(height: 6.h),
            _infoRow(
              'Change',
              '₱${order.changeAmount.toStringAsFixed(2)}',
              valueColor: AppColors.success,
              bold: true,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildThankYou() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 20.h),
      child: Column(
        children: [
          Icon(Icons.favorite_rounded,
              color: AppColors.secondary, size: 22.sp),
          SizedBox(height: 6.h),
          Text(
            'Thank you for your order!',
            style: GoogleFonts.poppins(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            'Thanks for shopping at SoleMate 👟',
            style: GoogleFonts.poppins(
              fontSize: 11.sp,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDashedDivider() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: LayoutBuilder(
        builder: (context, constraints) {
          const dashW = 6.0;
          const dashSpace = 4.0;
          final count =
              (constraints.maxWidth / (dashW + dashSpace)).floor();
          return Row(
            children: List.generate(
              count,
              (_) => Container(
                width: dashW,
                height: 1,
                margin: const EdgeInsets.only(right: dashSpace),
                color: AppColors.lightBrown.withValues(alpha: 0.3),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _infoRow(
    String label,
    String value, {
    bool bold = false,
    Color? valueColor,
    IconData? valueIcon,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12.sp,
            color: AppColors.textSecondary,
          ),
        ),
        const Spacer(),
        if (valueIcon != null) ...[
          Icon(valueIcon,
              size: 13.sp, color: valueColor ?? AppColors.textPrimary),
          SizedBox(width: 4.w),
        ],
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 12.sp,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
            color: valueColor ?? AppColors.textPrimary,
          ).copyWith(fontFamilyFallback: const ['Roboto', 'sans-serif']),
        ),
      ],
    );
  }

  Widget _buildActions(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
      color: Colors.white,
      child: SizedBox(
        width: double.infinity,
        height: 52.h,
        child: ElevatedButton.icon(
          onPressed: () => context.go(AppRouter.cashierPos),
          icon: Icon(Icons.point_of_sale_rounded, size: 20.sp),
          label: Text(
            'New Order',
            style: GoogleFonts.poppins(
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14.r)),
            elevation: 2,
          ),
        ),
      ),
    );
  }
}
