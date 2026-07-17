import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/di/service_locator.dart';
import '../../../core/routes/app_router.dart';
import '../../../core/widgets/admin_bottom_nav.dart';
import '../../../core/widgets/category_chip.dart';
import '../../../core/widgets/custom_search_bar.dart';
import '../../categories/data/category_dummy_data.dart';
import '../models/product_model.dart';
import '../presentation/bloc/product_bloc.dart';
import '../widgets/product_list_card.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final _searchController = TextEditingController();
  String _selectedCategory = 'All';
  late final ProductBloc _productBloc;

  @override
  void initState() {
    super.initState();
    _productBloc = ServiceLocator.createProductBloc()..add(const WatchProducts());
    _searchController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _productBloc.close();
    _searchController.dispose();
    super.dispose();
  }

  List<ProductModel> _applyFilter(List<ProductModel> all) {
    final query = _searchController.text.toLowerCase();
    return all.where((p) {
      final matchSearch = p.name.toLowerCase().contains(query) ||
          p.category.toLowerCase().contains(query);
      final matchCat = _selectedCategory == 'All' || p.category == _selectedCategory;
      return matchSearch && matchCat;
    }).toList();
  }

  void _selectCategory(String cat) => setState(() => _selectedCategory = cat);

  @override
  @override
  Widget build(BuildContext context) {
    final categories = ['All', ...CategoryDummyData.categories.map((c) => c.name)];

    return BlocProvider.value(
      value: _productBloc,
      child: BlocBuilder<ProductBloc, ProductState>(
        builder: (context, state) {
          final allProducts = state is ProductLoaded ? state.products : <ProductModel>[];
          final filtered = _applyFilter(allProducts);
          final isLoading = state is ProductLoading;

          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              title: Text('Products',
                  style: GoogleFonts.poppins(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary)),
              iconTheme: const IconThemeData(color: AppColors.textPrimary),
              actions: [
                IconButton(
                  icon: Icon(Icons.add_rounded, color: AppColors.primary, size: 26.sp),
                  onPressed: () => context.push(AppRouter.addProduct),
                ),
              ],
            ),
            bottomNavigationBar: AdminBottomNav(
              currentIndex: 1,
              onTap: (i) => AppRouter.navigateTab(context, i),
            ),
            body: Column(
              children: [
                Container(
                  color: Colors.white,
                  padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 14.h),
                  child: CustomSearchBar(
                    hint: 'Search products...',
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    onClear: () => setState(() {}),
                  ),
                ),
                Container(
                  color: Colors.white,
                  height: 50.h,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 7.h),
                    itemCount: categories.length,
                    separatorBuilder: (_, __) => SizedBox(width: 8.w),
                    itemBuilder: (ctx, i) {
                      final cat = categories[i];
                      final catModel = i == 0
                          ? null
                          : CategoryDummyData.categories
                              .where((c) => c.name == cat)
                              .firstOrNull;
                      return CategoryChip(
                        label: cat,
                        isSelected: _selectedCategory == cat,
                        onTap: () => _selectCategory(cat),
                        color: catModel?.color,
                        icon: catModel?.icon,
                      );
                    },
                  ),
                ),
                SizedBox(height: 2.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                  child: Row(
                    children: [
                      Text('${filtered.length} products',
                          style: GoogleFonts.poppins(
                              fontSize: 12.sp, color: AppColors.textSecondary)),
                      const Spacer(),
                      Text(
                          '${allProducts.where((p) => p.isLowStock).length} low stock',
                          style: GoogleFonts.poppins(
                              fontSize: 12.sp,
                              color: AppColors.warning,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                Expanded(
                  child: isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : filtered.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.search_off_rounded,
                                      size: 48.sp, color: AppColors.lightBrown),
                                  SizedBox(height: 8.h),
                                  Text('No products found',
                                      style: GoogleFonts.poppins(
                                          fontSize: 14.sp,
                                          color: AppColors.textSecondary)),
                                ],
                              ),
                            )
                          : ListView.builder(
                              padding:
                                  EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                              itemCount: filtered.length,
                              itemBuilder: (ctx, i) {
                                final product = filtered[i];
                                return ProductListCard(
                                  product: product,
                                  onTap: () => ctx
                                      .push('${AppRouter.products}/${product.id}'),
                                  onEdit: () => ctx.push(
                                      '${AppRouter.products}/${product.id}/edit'),
                                  onDelete: () => _confirmDelete(ctx, product),
                                );
                              },
                            ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _confirmDelete(BuildContext context, ProductModel product) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
        title: Text('Delete Product',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 16.sp)),
        content: Text('Are you sure you want to delete "${product.name}"?',
            style: GoogleFonts.poppins(fontSize: 13.sp, color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
                style: GoogleFonts.poppins(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _productBloc.add(DeleteProduct(product.id));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('"${product.name}" deleted',
                      style: GoogleFonts.poppins(fontSize: 13.sp)),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r)),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            child: Text('Delete',
                style: GoogleFonts.poppins(
                    color: AppColors.error, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
