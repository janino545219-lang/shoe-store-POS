import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/routes/app_router.dart';
import '../../auth/presentation/bloc/auth_bloc.dart';
import '../models/order_model.dart';
import '../presentation/bloc/cart_bloc.dart';
import '../providers/order_service.dart';
import '../widgets/payment_method_card.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  PaymentMethod _selectedMethod = PaymentMethod.cash;
  final _amountController = TextEditingController();

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  double _grandTotal(CartData cart) => cart.total;
  double get _amountReceived => double.tryParse(_amountController.text) ?? 0.0;
  double _change(CartData cart) => _amountReceived - _grandTotal(cart);
  bool _isCashValid(CartData cart) =>
      _selectedMethod != PaymentMethod.cash || _amountReceived >= _grandTotal(cart);

  void _confirmPayment(BuildContext context, CartData cart) {
    if (!_isCashValid(cart)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Insufficient amount. Need ₱${_grandTotal(cart).toStringAsFixed(2)}',
            style: GoogleFonts.poppins(fontSize: 13.sp)
                .copyWith(fontFamilyFallback: const ['Roboto', 'sans-serif']),
          ),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
        ),
      );
      return;
    }

    final amountPaid = _selectedMethod == PaymentMethod.cash
        ? _amountReceived
        : _grandTotal(cart);

    final authState = context.read<AuthBloc>().state;
    final cashierId = authState is AuthAuthenticated ? authState.user.uid : '';
    final cashierName = authState is AuthAuthenticated ? authState.user.name : 'Cashier';

    context.read<CartBloc>()
      ..add(SetPaymentMethod(_selectedMethod))
      ..add(SetAmountPaid(amountPaid))
      ..add(CheckoutCart(cashierId: cashierId, cashierName: cashierName));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CartBloc, CartState>(
      listener: (context, state) {
        if (state is CartCheckoutSuccess) {
          OrderService().addOrder(state.order);
          context.read<CartBloc>().add(const ClearCart());
          context.go(AppRouter.receipt, extra: state.order);
        } else if (state is CartCheckoutError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message,
                  style: GoogleFonts.poppins(fontSize: 13.sp)),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      builder: (context, state) {
        final cart = state is CartData ? state : const CartData();
        final isLoading = state is CartCheckoutLoading;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            iconTheme: const IconThemeData(color: AppColors.textPrimary),
            title: Text('Payment',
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
                      _buildTotalCard(cart),
                      SizedBox(height: 24.h),
                      _sectionLabel('Select Payment Method'),
                      SizedBox(height: 12.h),
                      _buildPaymentMethods(),
                      if (_selectedMethod == PaymentMethod.cash) ...[
                        SizedBox(height: 24.h),
                        _sectionLabel('Amount Received'),
                        SizedBox(height: 12.h),
                        _buildCashInput(),
                        SizedBox(height: 16.h),
                        _buildChangeDisplay(cart),
                      ],
                      SizedBox(height: 24.h),
                    ],
                  ),
                ),
              ),
              _buildConfirmButton(context, cart, isLoading),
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

  Widget _buildTotalCard(CartData cart) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 24.h, horizontal: 20.w),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4A4A90), AppColors.primary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.35),
              blurRadius: 16,
              offset: const Offset(0, 6)),
        ],
      ),
      child: Column(
        children: [
          Text('Amount Due',
              style: GoogleFonts.poppins(
                  fontSize: 13.sp, color: Colors.white.withValues(alpha: 0.8))),
          SizedBox(height: 6.h),
          Text('₱${_grandTotal(cart).toStringAsFixed(2)}',
              style: GoogleFonts.poppins(
                  fontSize: 36.sp,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: -0.5)
                  .copyWith(fontFamilyFallback: const ['Roboto', 'sans-serif'])),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _totalChip(Icons.receipt_outlined, '${cart.itemCount} items'),
              if (cart.discountType != DiscountType.none) ...[
                SizedBox(width: 12.w),
                _totalChip(Icons.discount_outlined,
                    '${(cart.discountType.rate * 100).toStringAsFixed(0)}% off'),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _totalChip(IconData icon, String label) => Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
        decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(20.r)),
        child: Row(
          children: [
            Icon(icon, size: 12.sp, color: Colors.white),
            SizedBox(width: 4.w),
            Text(label, style: GoogleFonts.poppins(fontSize: 11.sp, color: Colors.white)),
          ],
        ),
      );

  Widget _buildPaymentMethods() {
    return Column(
      children: PaymentMethod.values
          .map((method) => Padding(
                padding: EdgeInsets.only(bottom: 10.h),
                child: PaymentMethodCard(
                  method: method,
                  isSelected: _selectedMethod == method,
                  onTap: () => setState(() {
                    _selectedMethod = method;
                    _amountController.clear();
                  }),
                ),
              ))
          .toList(),
    );
  }

  Widget _buildCashInput() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3), width: 1.5),
        boxShadow: [
          BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: TextField(
        controller: _amountController,
        onChanged: (_) => setState(() {}),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
        ],
        style: GoogleFonts.poppins(
            fontSize: 22.sp,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary),
        textAlign: TextAlign.center,
        decoration: InputDecoration(
          hintText: '₱ 0.00',
          hintStyle: GoogleFonts.poppins(fontSize: 22.sp, color: AppColors.lightBrown),
          prefixIcon: Padding(
            padding: EdgeInsets.only(left: 16.w, right: 8.w),
            child: Icon(Icons.payments_rounded, color: AppColors.primary, size: 24.sp),
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        ),
      ),
    );
  }

  Widget _buildChangeDisplay(CartData cart) {
    if (_amountController.text.isEmpty) return const SizedBox.shrink();
    final isValid = _amountReceived >= _grandTotal(cart);
    final changeColor = isValid ? AppColors.success : AppColors.error;
    final changeLabel = isValid ? 'Change' : 'Short by';
    final changeValue = isValid ? _change(cart) : (_grandTotal(cart) - _amountReceived);

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: changeColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: changeColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(isValid ? Icons.check_circle_rounded : Icons.error_rounded,
                  color: changeColor, size: 20.sp),
              SizedBox(width: 8.w),
              Text(changeLabel,
                  style: GoogleFonts.poppins(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: changeColor)),
            ],
          ),
          Text('₱${changeValue.toStringAsFixed(2)}',
              style: GoogleFonts.poppins(
                  fontSize: 18.sp, fontWeight: FontWeight.w800, color: changeColor)
                  .copyWith(fontFamilyFallback: const ['Roboto', 'sans-serif'])),
        ],
      ),
    );
  }

  Widget _buildConfirmButton(BuildContext context, CartData cart, bool isLoading) {
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
      color: Colors.white,
      child: SizedBox(
        width: double.infinity,
        height: 52.h,
        child: ElevatedButton(
          onPressed: isLoading ? null : () => _confirmPayment(context, cart),
          style: ElevatedButton.styleFrom(
            backgroundColor: _selectedMethod.color,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
            elevation: 2,
          ),
          child: isLoading
              ? SizedBox(
                  width: 22.w,
                  height: 22.w,
                  child: const CircularProgressIndicator(
                      strokeWidth: 2.5, color: Colors.white))
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(_selectedMethod.icon, size: 20.sp),
                    SizedBox(width: 8.w),
                    Text('Confirm ${_selectedMethod.label} Payment',
                        style: GoogleFonts.poppins(
                            fontSize: 14.sp, fontWeight: FontWeight.w700)),
                  ],
                ),
        ),
      ),
    );
  }
}
