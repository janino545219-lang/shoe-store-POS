import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/routes/app_router.dart';
import '../../../core/widgets/cashier_bottom_nav.dart';
import '../../pos/providers/order_service.dart';
import '../widgets/order_card.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  final _service = OrderService();
  int _navIndex = 1;

  void _onNavTap(int index) {
    if (index == _navIndex) return;
    setState(() => _navIndex = index);
    switch (index) {
      case 0:
        context.go(AppRouter.cashierPos);
      case 2:
        context.go(AppRouter.cashierProfile);
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: ListenableBuilder(
        listenable: _service,
        builder: (context, _) {
          final today = _service.getToday();
          final recent = _service.getRecent();
          final all = _service.orders;

          return Column(
            children: [
              _buildSummaryBar(),
              Expanded(
                child: all.isEmpty
                    ? _buildEmptyState()
                    : ListView(
                        padding: EdgeInsets.symmetric(
                            horizontal: 16.w, vertical: 8.h),
                        children: [
                          if (today.isNotEmpty) ...[
                            _sectionHeader('Today',
                                badge: '${today.length}'),
                            SizedBox(height: 8.h),
                            ...today.map((order) => OrderCard(
                                  order: order,
                                  onTap: () => context.push(
                                      '${AppRouter.orderHistory}/${order.id}'),
                                )),
                            SizedBox(height: 16.h),
                          ],
                          if (recent.isNotEmpty) ...[
                            _sectionHeader('Previous Orders',
                                badge: '${recent.length}'),
                            SizedBox(height: 8.h),
                            ...recent.map((order) => OrderCard(
                                  order: order,
                                  onTap: () => context.push(
                                      '${AppRouter.orderHistory}/${order.id}'),
                                )),
                          ],
                          SizedBox(height: 16.h),
                        ],
                      ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: CashierBottomNav(
        currentIndex: _navIndex,
        onTap: _onNavTap,
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: Colors.white,
      elevation: 0,
      title: Text(
        'Order History',
        style: GoogleFonts.poppins(
          fontSize: 18.sp,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  Widget _buildSummaryBar() {
    return ListenableBuilder(
      listenable: _service,
      builder: (_, __) => Container(
        color: Colors.white,
        padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 14.h),
        child: Row(
          children: [
            Expanded(
              child: _summaryCard(
                icon: Icons.today_rounded,
                label: "Today's Orders",
                value: '${_service.todayOrderCount}',
                color: AppColors.primary,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: _summaryCard(
                icon: Icons.payments_rounded,
                label: "Today's Revenue",
                value: '₱${_service.todayRevenue.toStringAsFixed(2)}',
                color: AppColors.success,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20.sp),
          SizedBox(width: 8.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ).copyWith(fontFamilyFallback: const ['Roboto', 'sans-serif']),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 9.sp,
                    color: color.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title, {String? badge}) {
    return Row(
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 13.sp,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        if (badge != null) ...[
          SizedBox(width: 8.w),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Text(
              badge,
              style: GoogleFonts.poppins(
                fontSize: 10.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.receipt_long_outlined,
              size: 56.sp, color: AppColors.lightBrown),
          SizedBox(height: 12.h),
          Text(
            'No orders yet',
            style: GoogleFonts.poppins(
              fontSize: 15.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            'Completed orders will appear here',
            style: GoogleFonts.poppins(
              fontSize: 12.sp,
              color: AppColors.lightBrown,
            ),
          ),
          SizedBox(height: 20.h),
          TextButton.icon(
            onPressed: () => context.go(AppRouter.cashierPos),
            icon: Icon(Icons.point_of_sale_rounded,
                size: 16.sp, color: AppColors.primary),
            label: Text(
              'Go to POS',
              style: GoogleFonts.poppins(
                  fontSize: 13.sp,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
