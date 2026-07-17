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
import '../models/inventory_model.dart';
import '../presentation/bloc/inventory_bloc.dart';
import '../widgets/inventory_row_widget.dart';

class InventoryDashboardScreen extends StatefulWidget {
  const InventoryDashboardScreen({super.key});

  @override
  State<InventoryDashboardScreen> createState() => _InventoryDashboardScreenState();
}

class _InventoryDashboardScreenState extends State<InventoryDashboardScreen> {
  final _searchController = TextEditingController();
  StockStatus? _filterStatus;
  late final InventoryBloc _inventoryBloc;

  @override
  void initState() {
    super.initState();
    _inventoryBloc = ServiceLocator.createInventoryBloc()..add(const WatchInventory());
    _searchController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _inventoryBloc.close();
    _searchController.dispose();
    super.dispose();
  }

  List<InventoryItem> _applyFilter(List<InventoryItem> all) {
    final q = _searchController.text.toLowerCase();
    return all.where((item) {
      final matchSearch = item.productName.toLowerCase().contains(q) ||
          item.category.toLowerCase().contains(q);
      final matchStatus = _filterStatus == null || item.status == _filterStatus;
      return matchSearch && matchStatus;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _inventoryBloc,
      child: BlocBuilder<InventoryBloc, InventoryState>(
        builder: (context, state) {
          final allItems = state is InventoryLoaded ? state.items : <InventoryItem>[];
          final filtered = _applyFilter(allItems);
          final lowCount = allItems.where((i) => i.status == StockStatus.lowStock).length;
          final outCount = allItems.where((i) => i.status == StockStatus.outOfStock).length;

          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              title: Text('Inventory',
                  style: GoogleFonts.poppins(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary)),
              iconTheme: const IconThemeData(color: AppColors.textPrimary),
              actions: [
                IconButton(
                  icon: Icon(Icons.swap_vert_rounded,
                      color: AppColors.primary, size: 24.sp),
                  tooltip: 'Stock Movement',
                  onPressed: () => context.push(AppRouter.stockMovement),
                ),
              ],
            ),
            bottomNavigationBar: AdminBottomNav(
              currentIndex: 2,
              onTap: (i) => AppRouter.navigateTab(context, i),
            ),
            body: Column(
              children: [
                _buildSummaryCards(allItems.length, lowCount, outCount),
                Container(
                  color: Colors.white,
                  padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
                  child: CustomSearchBar(
                    hint: 'Search inventory...',
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    onClear: () => setState(() {}),
                  ),
                ),
                Container(
                  color: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                  child: Row(
                    children: [
                      _filterChip('All', null),
                      SizedBox(width: 8.w),
                      _filterChip('In Stock', StockStatus.inStock),
                      SizedBox(width: 8.w),
                      _filterChip('Low', StockStatus.lowStock),
                      SizedBox(width: 8.w),
                      _filterChip('Out', StockStatus.outOfStock),
                    ],
                  ),
                ),
                Expanded(
                  child: state is InventoryLoading || state is InventoryInitial
                      ? const Center(child: CircularProgressIndicator())
                      : state is InventoryError
                          ? Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.cloud_off_rounded,
                                      size: 48.sp, color: AppColors.textSecondary),
                                  SizedBox(height: 12.h),
                                  Text('Failed to load inventory',
                                      style: GoogleFonts.poppins(
                                          fontSize: 14.sp,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textPrimary)),
                                  SizedBox(height: 4.h),
                                  Text(state.message,
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.poppins(
                                          fontSize: 11.sp,
                                          color: AppColors.textSecondary)),
                                  SizedBox(height: 16.h),
                                  TextButton.icon(
                                    onPressed: () => _inventoryBloc.add(const WatchInventory()),
                                    icon: Icon(Icons.refresh_rounded, size: 16.sp),
                                    label: Text('Retry',
                                        style: GoogleFonts.poppins(fontSize: 13.sp)),
                                    style: TextButton.styleFrom(
                                        foregroundColor: AppColors.primary),
                                  ),
                                ],
                              ),
                            )
                          : filtered.isEmpty
                              ? Center(
                                  child: Text('No items found',
                                      style: GoogleFonts.poppins(
                                          fontSize: 14.sp,
                                          color: AppColors.textSecondary)))
                              : ListView.builder(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 16.w, vertical: 8.h),
                                  itemCount: filtered.length,
                                  itemBuilder: (_, i) =>
                                      InventoryRowWidget(item: filtered[i]),
                                ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSummaryCards(int itemCount, int lowCount, int outCount) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
      child: Row(
        children: [
          _summaryCard('Items', '$itemCount', Icons.inventory_2_rounded, AppColors.primary),
          SizedBox(width: 10.w),
          _summaryCard('Low Stock', '$lowCount',
              Icons.warning_amber_rounded, AppColors.warning),
          SizedBox(width: 10.w),
          _summaryCard('Out of Stock', '$outCount',
              Icons.remove_shopping_cart_rounded, AppColors.error),
        ],
      ),
    );
  }

  Widget _summaryCard(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 14.w),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20.sp),
            SizedBox(height: 6.h),
            Text(value,
                style: GoogleFonts.poppins(
                    fontSize: 15.sp, fontWeight: FontWeight.w700, color: color)),
            Text(label,
                style: GoogleFonts.poppins(
                    fontSize: 9.sp, color: color.withValues(alpha: 0.7))),
          ],
        ),
      ),
    );
  }

  Widget _filterChip(String label, StockStatus? status) {
    final isSelected = _filterStatus == status;
    Color color = AppColors.primary;
    if (status == StockStatus.lowStock) color = AppColors.warning;
    if (status == StockStatus.outOfStock) color = AppColors.error;

    return GestureDetector(
      onTap: () => setState(() => _filterStatus = status),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: isSelected ? color : Colors.white,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
              color: isSelected ? color : AppColors.lightBrown.withValues(alpha: 0.4)),
        ),
        child: Text(label,
            style: GoogleFonts.poppins(
                fontSize: 11.sp,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected ? Colors.white : AppColors.textSecondary)),
      ),
    );
  }
}
