import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/di/service_locator.dart';
import '../../../core/routes/app_router.dart';
import '../../../core/widgets/admin_bottom_nav.dart';
import '../../../core/widgets/custom_search_bar.dart';
import '../models/sale_model.dart';
import '../presentation/bloc/sales_bloc.dart';
import '../widgets/sales_card.dart';

class SalesListScreen extends StatefulWidget {
  const SalesListScreen({super.key});

  @override
  State<SalesListScreen> createState() => _SalesListScreenState();
}

class _SalesListScreenState extends State<SalesListScreen> {
  final _searchController = TextEditingController();
  late final SalesBloc _salesBloc;

  @override
  void initState() {
    super.initState();
    _salesBloc = ServiceLocator.createSalesBloc()..add(const WatchSales());
    _searchController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _salesBloc.close();
    _searchController.dispose();
    super.dispose();
  }

  List<SaleModel> _applyFilter(List<SaleModel> all) {
    final q = _searchController.text.toLowerCase();
    if (q.isEmpty) return all;
    return all.where((s) =>
        s.invoiceNumber.toLowerCase().contains(q) ||
        s.cashier.toLowerCase().contains(q)).toList();
  }

  bool _isToday(DateTime dt) {
    final now = DateTime.now();
    return dt.year == now.year && dt.month == now.month && dt.day == now.day;
  }

  String _formatDate(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _salesBloc,
      child: BlocBuilder<SalesBloc, SalesState>(
        builder: (context, state) {
          final allSales = state is SalesLoaded ? state.sales : <SaleModel>[];
          final filtered = _applyFilter(allSales);
          final today = allSales.where((s) => _isToday(s.date)).toList();
          final todayRevenue = today.fold(0.0, (s, sale) => s + sale.grandTotal);
          final isLoading = state is SalesLoading;

          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              title: Text(
                'Sales History',
                style: GoogleFonts.poppins(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              iconTheme: const IconThemeData(color: AppColors.textPrimary),
            ),
            bottomNavigationBar: AdminBottomNav(
              currentIndex: 3,
              onTap: (i) => AppRouter.navigateTab(context, i),
            ),
            body: Column(
              children: [
                Container(
                  color: Colors.white,
                  padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 16.h),
                  child: Row(
                    children: [
                      Expanded(
                        child: _statCard(
                          label: "Today's Sales",
                          value: '${today.length} transactions',
                          icon: Icons.today_rounded,
                          color: AppColors.primary,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: _statCard(
                          label: "Today's Revenue",
                          value: '₱${todayRevenue.toStringAsFixed(2)}',
                          icon: Icons.payments_rounded,
                          color: AppColors.success,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  color: Colors.white,
                  padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 12.h),
                  child: CustomSearchBar(
                    hint: 'Search invoice or cashier...',
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    onClear: () => setState(() {}),
                  ),
                ),
                Expanded(
                  child: isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : filtered.isEmpty
                          ? Center(
                              child: Text(
                                'No transactions found',
                                style: GoogleFonts.poppins(
                                    fontSize: 14.sp,
                                    color: AppColors.textSecondary),
                              ),
                            )
                          : _buildGroupedList(context, filtered),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildGroupedList(BuildContext context, List<SaleModel> sales) {
    final Map<String, List<SaleModel>> grouped = {};
    for (final sale in sales) {
      final key = _formatDate(sale.date);
      grouped.putIfAbsent(key, () => []).add(sale);
    }

    final entries = grouped.entries.toList();
    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      itemCount: entries.length,
      itemBuilder: (context, i) {
        final entry = entries[i];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(bottom: 8.h, top: i == 0 ? 0 : 12.h),
              child: Text(
                entry.key,
                style: GoogleFonts.poppins(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            ...entry.value.map((sale) => SalesCard(
                  sale: sale,
                  onTap: () => context.push('${AppRouter.sales}/${sale.id}'),
                )),
          ],
        );
      },
    );
  }

  Widget _statCard({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20.sp),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    fontSize: 12.sp,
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
}
