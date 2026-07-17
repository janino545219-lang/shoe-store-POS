import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/routes/app_router.dart';
import '../models/order_model.dart';
import '../presentation/bloc/cart_bloc.dart';
import '../widgets/order_summary_card.dart';
import '../widgets/receipt_item_row.dart';

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartBloc, CartState>(
      builder: (context, state) {
        final cart = state is CartData ? state : const CartData();
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            iconTheme: const IconThemeData(color: AppColors.textPrimary),
            title: Text('Checkout',
                style: GoogleFonts.poppins(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary)),
          ),
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sectionLabel('Order Items (${cart.itemCount})'),
                      SizedBox(height: 8.h),
                      _buildItemsCard(cart),
                      SizedBox(height: 20.h),
                      _sectionLabel('Apply Discount'),
                      SizedBox(height: 10.h),
                      _buildDiscountSelector(context, cart),
                      SizedBox(height: 20.h),
                      _sectionLabel('Order Summary'),
                      SizedBox(height: 8.h),
                      _buildSummaryCard(cart),
                    ],
                  ),
                ),
              ),
              _buildProceedButton(context, cart),
            ],
          ),
        );
      },
    );
  }

  Widget _sectionLabel(String text) => Text(text,
      style: GoogleFonts.poppins(
          fontSize: 13.sp,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary));

  Widget _buildItemsCard(CartData cart) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        boxShadow: [
          BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(14.w, 12.h, 14.w, 0),
            child: Row(
              children: [
                Text('Item',
                    style: GoogleFonts.poppins(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary)),
                const Spacer(),
                Text('Subtotal',
                    style: GoogleFonts.poppins(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary)),
              ],
            ),
          ),
          Divider(height: 10.h, color: AppColors.lightBrown.withValues(alpha: 0.2)),
          Padding(
            padding: EdgeInsets.fromLTRB(14.w, 0, 14.w, 12.h),
            child: Column(
              children: cart.items.map((item) => ReceiptItemRow(
                    name: item.name,
                    quantity: item.quantity,
                    price: item.price,
                    subtotal: item.subtotal,
                  )).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDiscountSelector(BuildContext context, CartData cart) {
    return Wrap(
      spacing: 10.w,
      runSpacing: 10.h,
      children: DiscountType.values.map((type) {
        final selected = cart.discountType == type;
        return GestureDetector(
          onTap: () => context.read<CartBloc>().add(SetDiscount(type)),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: selected ? AppColors.primary.withValues(alpha: 0.1) : Colors.white,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: selected ? AppColors.primary : AppColors.lightBrown.withValues(alpha: 0.3),
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Column(
              children: [
                Text(type.label,
                    style: GoogleFonts.poppins(
                        fontSize: 12.sp,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                        color: selected ? AppColors.primary : AppColors.textPrimary)),
                if (type.rate > 0)
                  Text('${(type.rate * 100).toStringAsFixed(0)}% off',
                      style: GoogleFonts.poppins(
                          fontSize: 10.sp,
                          color: selected ? AppColors.primary : AppColors.textSecondary)),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSummaryCard(CartData cart) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        boxShadow: [
          BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: OrderSummaryCard(
        subtotal: cart.subtotal,
        discountType: cart.discountType,
        discountAmount: cart.discountAmount,
        tax: cart.tax,
        grandTotal: cart.total,
        showBackground: false,
      ),
    );
  }

  Widget _buildProceedButton(BuildContext context, CartData cart) {
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
      color: Colors.white,
      child: SizedBox(
        width: double.infinity,
        height: 52.h,
        child: ElevatedButton.icon(
          onPressed: () => context.push(AppRouter.payment),
          icon: Icon(Icons.payment_rounded, size: 20.sp),
          label: Text(
            'Proceed to Payment  ·  ₱${cart.total.toStringAsFixed(2)}',
            style: GoogleFonts.poppins(fontSize: 14.sp, fontWeight: FontWeight.w700)
                .copyWith(fontFamilyFallback: const ['Roboto', 'sans-serif']),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
            elevation: 2,
          ),
        ),
      ),
    );
  }
}
