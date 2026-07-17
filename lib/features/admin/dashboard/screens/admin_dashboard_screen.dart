import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/routes/app_router.dart';
import '../../../../core/widgets/admin_bottom_nav.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../dashboard/domain/entities/dashboard_stats.dart';
import '../../../dashboard/presentation/bloc/dashboard_bloc.dart';
import '../../../sales/models/sale_model.dart';
import '../../../sales/presentation/bloc/sales_bloc.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ServiceLocator.createDashboardBloc()..add(const WatchDashboard())),
        BlocProvider(create: (_) => ServiceLocator.createSalesBloc()..add(const WatchSales())),
      ],
      child: const _AdminDashboardView(),
    );
  }
}

class _AdminDashboardView extends StatelessWidget {
  const _AdminDashboardView();

  static const Color _bg       = Color(0xFFF4F4FC);
  static const Color _cardDark = Color(0xFF1E1E3C);
  static const Color _link     = Color(0xFF6B70B0);
  static const Color _ink      = Color(0xFF2D2D4E);
  static const Color _muted    = Color(0xFF6B6B90);

  String _formatDate(DateTime dt) {
    const days   = ['Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday'];
    const months = ['January','February','March','April','May','June',
                    'July','August','September','October','November','December'];
    return '${days[dt.weekday - 1]}, ${months[dt.month - 1]} ${dt.day}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: _buildAppBar(context),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeroCard(context),
            SizedBox(height: 16.h),
            _buildStatsRow(context),
            SizedBox(height: 24.h),
            _sectionHeader('Recent Orders', onTap: () => AppRouter.navigateTab(context, 3)),
            SizedBox(height: 12.h),
            _buildOrdersCard(context),
            SizedBox(height: 24.h),
            _sectionHeader('Top Products', onTap: () => AppRouter.navigateTab(context, 1)),
            SizedBox(height: 12.h),
            _buildTopProductsCard(),
          ],
        ),
      ),
      bottomNavigationBar: AdminBottomNav(
        currentIndex: 0,
        onTap: (i) => AppRouter.navigateTab(context, i),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    final user = context.select((AuthBloc b) =>
        b.state is AuthAuthenticated ? (b.state as AuthAuthenticated).user : null);
    final initial = (user?.name.isNotEmpty == true) ? user!.name[0].toUpperCase() : 'A';
    final displayName = user?.name ?? 'Admin';

    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: _bg,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      titleSpacing: 16.w,
      title: Row(
        children: [
          Container(
            width: 38.w,
            height: 38.w,
            decoration: BoxDecoration(
              color: _cardDark,
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(Icons.shopping_bag_rounded, color: Colors.white, size: 20.sp),
          ),
          SizedBox(width: 10.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_formatDate(DateTime.now()),
                  style: GoogleFonts.poppins(fontSize: 10.sp, color: _muted)),
              Text('Welcome, $displayName',
                  style: GoogleFonts.poppins(
                      fontSize: 15.sp, fontWeight: FontWeight.w700, color: _ink)),
            ],
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: Icon(Icons.notifications_outlined, color: _ink, size: 22.sp),
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('No new notifications',
                    style: GoogleFonts.poppins(fontSize: 13.sp)),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                duration: const Duration(seconds: 2),
              ),
            );
          },
        ),
        Padding(
          padding: EdgeInsets.only(right: 14.w),
          child: GestureDetector(
            onTap: () => _showProfileModal(context, user?.name ?? 'Admin', user?.email ?? ''),
            child: CircleAvatar(
              radius: 17.r,
              backgroundColor: _link,
              child: Text(initial,
                  style: GoogleFonts.poppins(
                      fontSize: 14.sp, fontWeight: FontWeight.w800, color: Colors.white)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeroCard(BuildContext context) {
    return BlocBuilder<DashboardBloc, DashboardState>(
      builder: (context, state) {
        final stats = state is DashboardLoaded ? state.stats : const DashboardStats.empty();
        final revenue = '₱${stats.todayRevenue.toStringAsFixed(2).replaceAllMapped(
              RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}';
        return Container(
          width: double.infinity,
          padding: EdgeInsets.all(20.w),
          decoration: BoxDecoration(
            color: _cardDark,
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.trending_up_rounded, color: Colors.white60, size: 15.sp),
                  SizedBox(width: 5.w),
                  Text("Today's Sales",
                      style: GoogleFonts.poppins(
                          fontSize: 12.sp, color: Colors.white70, fontWeight: FontWeight.w500)),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => AppRouter.navigateTab(context, 3),
                    child: Row(
                      children: [
                        Text('Details',
                            style: GoogleFonts.poppins(
                                fontSize: 12.sp, color: _link, fontWeight: FontWeight.w600)),
                        SizedBox(width: 1.w),
                        Icon(Icons.chevron_right_rounded, color: _link, size: 16.sp),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10.h),
              state is DashboardLoading
                  ? SizedBox(
                      height: 46.h,
                      child: const Center(
                          child: CircularProgressIndicator(color: Colors.white54, strokeWidth: 2)),
                    )
                  : Text(revenue,
                      style: GoogleFonts.poppins(
                          fontSize: 38.sp,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: -1).copyWith(
                          fontFamilyFallback: const ['Roboto', 'sans-serif'])),
              SizedBox(height: 10.h),
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                    decoration: BoxDecoration(
                      color: AppColors.success,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.receipt_outlined, color: Colors.white, size: 10.sp),
                        SizedBox(width: 3.w),
                        Text('${stats.todayOrders} orders',
                            style: GoogleFonts.poppins(
                                fontSize: 10.sp,
                                fontWeight: FontWeight.w700,
                                color: Colors.white)),
                      ],
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Text('This month: ₱${stats.monthRevenue.toStringAsFixed(0)}',
                      style: GoogleFonts.poppins(fontSize: 11.sp, color: Colors.white54)
                          .copyWith(fontFamilyFallback: const ['Roboto', 'sans-serif'])),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatsRow(BuildContext context) {
    return BlocBuilder<DashboardBloc, DashboardState>(
      builder: (context, state) {
        final stats = state is DashboardLoaded ? state.stats : const DashboardStats.empty();
        return Row(
          children: [
            Expanded(
              child: _statCard(
                icon: Icons.receipt_long_outlined,
                iconColor: AppColors.blueAccent,
                value: '${stats.monthOrders}',
                label: 'Month Orders',
                sub: '${stats.todayOrders} today',
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: _statCard(
                icon: Icons.shopping_bag_outlined,
                iconColor: AppColors.secondary,
                value: '${stats.totalProducts}',
                label: 'Products',
                sub: '${stats.outOfStockCount} out of stock',
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: _statCard(
                icon: Icons.warning_amber_outlined,
                iconColor: AppColors.error,
                value: '${stats.lowStockCount}',
                label: 'Low Stock',
                sub: 'Needs attention',
                subColor: stats.lowStockCount > 0 ? AppColors.error : null,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _statCard({
    required IconData icon,
    required Color iconColor,
    required String value,
    required String label,
    required String sub,
    Color? subColor,
  }) {
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 10.w, 16.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 22.sp),
          SizedBox(height: 8.h),
          Text(value,
              style: GoogleFonts.poppins(
                  fontSize: 22.sp, fontWeight: FontWeight.w800, color: _ink, height: 1.1)),
          Text(label,
              style: GoogleFonts.poppins(fontSize: 10.sp, fontWeight: FontWeight.w500, color: _muted)),
          SizedBox(height: 2.h),
          Text(sub,
              style: GoogleFonts.poppins(fontSize: 9.sp, color: subColor ?? _muted),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title, {required VoidCallback onTap}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title,
            style: GoogleFonts.poppins(
                fontSize: 15.sp, fontWeight: FontWeight.w700, color: _ink)),
        GestureDetector(
          onTap: onTap,
          child: Row(
            children: [
              Text('See all',
                  style: GoogleFonts.poppins(
                      fontSize: 12.sp, color: _link, fontWeight: FontWeight.w600)),
              Icon(Icons.chevron_right_rounded, color: _link, size: 16.sp),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOrdersCard(BuildContext context) {
    return BlocBuilder<SalesBloc, SalesState>(
      builder: (context, state) {
        final sales = state is SalesLoaded ? state.sales.take(3).toList() : <SaleModel>[];
        if (state is SalesLoading) {
          return Container(
            height: 80.h,
            decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(16.r)),
            child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
          );
        }
        if (sales.isEmpty) {
          return Container(
            padding: EdgeInsets.all(24.w),
            decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(16.r)),
            child: Center(
              child: Text('No orders yet',
                  style: GoogleFonts.poppins(fontSize: 13.sp, color: _muted)),
            ),
          );
        }
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.r),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 3)),
            ],
          ),
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: sales.length,
            separatorBuilder: (_, __) =>
                Divider(height: 1, indent: 62.w, color: AppColors.divider),
            itemBuilder: (_, i) {
              final s = sales[i];
              final timeStr =
                  '${s.date.hour.toString().padLeft(2, '0')}:${s.date.minute.toString().padLeft(2, '0')} '
                  '${s.date.hour >= 12 ? 'PM' : 'AM'}';
              final total =
                  '₱${s.grandTotal.toStringAsFixed(2).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}';
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
                child: Row(
                  children: [
                    Container(
                      width: 40.w,
                      height: 40.w,
                      decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(10.r)),
                      child: Icon(Icons.receipt_outlined, color: _muted, size: 18.sp),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.invoiceNumber,
                              style: GoogleFonts.poppins(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w700,
                                  color: _ink)),
                          Text('${s.itemCount} item(s) · $timeStr',
                              style: GoogleFonts.poppins(fontSize: 11.sp, color: _muted)),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(total,
                            style: GoogleFonts.poppins(
                                fontSize: 13.sp, fontWeight: FontWeight.w700, color: _ink)
                                .copyWith(fontFamilyFallback: const ['Roboto', 'sans-serif'])),
                        SizedBox(height: 3.h),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                          decoration: BoxDecoration(
                            color: AppColors.success.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          child: Text('Completed',
                              style: GoogleFonts.poppins(
                                  fontSize: 10.sp,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.success)),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildTopProductsCard() {
    return Container(
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 3)),
        ],
      ),
      child: Center(
        child: Text('No data yet',
            style: GoogleFonts.poppins(fontSize: 13.sp, color: _muted)),
      ),
    );
  }

  void _showProfileModal(BuildContext context, String name, String email) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _ProfileSheet(
        name: name,
        email: email,
        onSignOut: () => _confirmSignOut(context),
      ),
    );
  }

  void _confirmSignOut(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
        contentPadding: EdgeInsets.fromLTRB(24.w, 24.h, 24.w, 16.h),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56.w,
              height: 56.w,
              decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.1), shape: BoxShape.circle),
              child: Icon(Icons.logout_rounded, color: AppColors.error, size: 26.sp),
            ),
            SizedBox(height: 16.h),
            Text('Sign Out',
                style: GoogleFonts.poppins(
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary)),
            SizedBox(height: 6.h),
            Text('Are you sure you want to sign out?',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                    fontSize: 13.sp, color: AppColors.textSecondary)),
            SizedBox(height: 24.h),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      side: BorderSide(color: AppColors.border),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r)),
                    ),
                    child: Text('Cancel',
                        style: GoogleFonts.poppins(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary)),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      context.read<AuthBloc>().add(const LogoutRequested());
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.error,
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r)),
                    ),
                    child: Text('Sign Out',
                        style: GoogleFonts.poppins(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileSheet extends StatelessWidget {
  final String name;
  final String email;
  final VoidCallback onSignOut;
  const _ProfileSheet({required this.name, required this.email, required this.onSignOut});

  static const _ink  = Color(0xFF2D2D4E);
  static const _link = Color(0xFF6B70B0);

  @override
  Widget build(BuildContext context) {
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'A';
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
      ),
      padding: EdgeInsets.fromLTRB(24.w, 12.h, 24.w, 32.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40.w,
            height: 4.h,
            decoration: BoxDecoration(
                color: AppColors.border, borderRadius: BorderRadius.circular(4.r)),
          ),
          SizedBox(height: 24.h),
          CircleAvatar(
            radius: 36.r,
            backgroundColor: _link,
            child: Text(initial,
                style: GoogleFonts.poppins(
                    fontSize: 28.sp, fontWeight: FontWeight.w800, color: Colors.white)),
          ),
          SizedBox(height: 14.h),
          Text(name,
              style: GoogleFonts.poppins(
                  fontSize: 18.sp, fontWeight: FontWeight.w700, color: _ink)),
          SizedBox(height: 2.h),
          Text(email,
              style: GoogleFonts.poppins(
                  fontSize: 13.sp, color: AppColors.textSecondary)),
          SizedBox(height: 10.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 5.h),
            decoration: BoxDecoration(
                color: AppColors.primaryContainer,
                borderRadius: BorderRadius.circular(20.r)),
            child: Text('Administrator',
                style: GoogleFonts.poppins(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary)),
          ),
          SizedBox(height: 28.h),
          Divider(color: AppColors.border),
          SizedBox(height: 16.h),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                onSignOut();
              },
              icon: Icon(Icons.logout_rounded, size: 18.sp, color: AppColors.error),
              label: Text('Sign Out',
                  style: GoogleFonts.poppins(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.error)),
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 14.h),
                side: BorderSide(color: AppColors.error.withValues(alpha: 0.4)),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14.r)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
