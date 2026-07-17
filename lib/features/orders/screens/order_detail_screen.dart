import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../pos/models/order_model.dart';
import '../../pos/providers/order_service.dart';
import '../../pos/widgets/receipt_item_row.dart';

class OrderDetailScreen extends StatelessWidget {
  final String orderId;

  const OrderDetailScreen({super.key, required this.orderId});

  String _formatDateTime(DateTime dt) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final m = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}  ·  $h:$m $period';
  }

  @override
  Widget build(BuildContext context) {
    final order = OrderService().findById(orderId);

    if (order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Order Detail')),
        body: const Center(child: Text('Order not found.')),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: Text(
          order.invoiceNumber,
          style: GoogleFonts.poppins(
            fontSize: 15.sp,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatusHeader(order),
            SizedBox(height: 16.h),
            _buildInfoCard(order),
            SizedBox(height: 16.h),
            _sectionLabel('Items Ordered'),
            SizedBox(height: 8.h),
            _buildItemsCard(order),
            SizedBox(height: 16.h),
            _sectionLabel('Payment Summary'),
            SizedBox(height: 8.h),
            _buildPaymentCard(order),
            SizedBox(height: 24.h),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusHeader(OrderModel order) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.07),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 52.w,
            height: 52.w,
            decoration: BoxDecoration(
              color: order.status.color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              order.status == OrderStatus.completed
                  ? Icons.check_circle_rounded
                  : order.status == OrderStatus.cancelled
                      ? Icons.cancel_rounded
                      : Icons.replay_rounded,
              color: order.status.color,
              size: 28.sp,
            ),
          ),
          SizedBox(height: 10.h),
          Text(
            '₱${order.total.toStringAsFixed(2)}',
            style: GoogleFonts.poppins(
              fontSize: 28.sp,
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
            ).copyWith(fontFamilyFallback: const ['Roboto', 'sans-serif']),
          ),
          SizedBox(height: 4.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: order.status.color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Text(
              order.status.label,
              style: GoogleFonts.poppins(
                fontSize: 12.sp,
                fontWeight: FontWeight.w700,
                color: order.status.color,
              ),
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            _formatDateTime(order.date),
            style: GoogleFonts.poppins(
              fontSize: 11.sp,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(OrderModel order) {
    return _card([
      _row('Invoice', order.invoiceNumber, bold: true),
      _divider(),
      _row('Cashier', order.cashierName),
      _divider(),
      _row('Payment', order.paymentMethod.label,
          valueColor: order.paymentMethod.color),
      _divider(),
      _row('Items', '${order.itemCount} items'),
    ]);
  }

  Widget _buildItemsCard(OrderModel order) {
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
      child: Padding(
        padding: EdgeInsets.all(14.w),
        child: Column(
          children: order.items
              .map((item) => ReceiptItemRow(
                    name: item.name,
                    quantity: item.quantity,
                    price: item.price,
                    subtotal: item.subtotal,
                  ))
              .toList(),
        ),
      ),
    );
  }

  Widget _buildPaymentCard(OrderModel order) {
    return _card([
      _row('Subtotal', '₱${order.subtotal.toStringAsFixed(2)}'),
      if (order.discountType != DiscountType.none) ...[
        _divider(),
        _row(
          '${order.discountType.label} (${(order.discountType.rate * 100).toStringAsFixed(0)}%)',
          '-₱${order.discountAmount.toStringAsFixed(2)}',
          valueColor: AppColors.success,
        ),
      ],
      _divider(),
      _row('Tax (12%)', '₱${order.tax.toStringAsFixed(2)}'),
      _divider(),
      _row('Grand Total', '₱${order.total.toStringAsFixed(2)}',
          bold: true, valueColor: AppColors.primary),
      _divider(),
      _row('Amount Paid', '₱${order.amountPaid.toStringAsFixed(2)}'),
      if (order.paymentMethod == PaymentMethod.cash) ...[
        _divider(),
        _row('Change', '₱${order.changeAmount.toStringAsFixed(2)}',
            valueColor: AppColors.success),
      ],
    ]);
  }

  Widget _sectionLabel(String text) => Text(
        text,
        style: GoogleFonts.poppins(
          fontSize: 13.sp,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
        ),
      );

  Widget _card(List<Widget> children) => Container(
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

  Widget _row(
    String label,
    String value, {
    bool bold = false,
    Color? valueColor,
  }) =>
      Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 13.h),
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
                fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
                color: valueColor ?? AppColors.textPrimary,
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
