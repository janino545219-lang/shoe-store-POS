import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/routes/app_router.dart';
import '../../../../core/widgets/cashier_bottom_nav.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/product_card.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';

class CashierPosScreen extends StatefulWidget {
  const CashierPosScreen({super.key});

  @override
  State<CashierPosScreen> createState() => _CashierPosScreenState();
}

class _CashierPosScreenState extends State<CashierPosScreen> {
  final _searchController = TextEditingController();
  final List<_CartItem> _cart = [];
  String _query = '';
  int _navIndex = 0;

  static const _catalog = [
    _Product(name: 'Americano', price: 95, icon: Icons.local_cafe_outlined),
    _Product(name: 'Latte', price: 120, icon: Icons.coffee_outlined),
    _Product(name: 'Cappuccino', price: 115, icon: Icons.emoji_food_beverage_outlined),
    _Product(name: 'Mocha', price: 125, icon: Icons.coffee),
    _Product(name: 'Caramel Macchiato', price: 145, icon: Icons.local_drink_outlined),
    _Product(name: 'Espresso', price: 80, icon: Icons.coffee_maker_outlined),
  ];

  List<_Product> get _filtered => _query.isEmpty
      ? _catalog
      : _catalog.where((p) => p.name.toLowerCase().contains(_query.toLowerCase())).toList();

  int get _totalQty => _cart.fold(0, (s, i) => s + i.qty);
  double get _totalAmount => _cart.fold(0, (s, i) => s + i.product.price * i.qty);

  void _addToCart(_Product product) {
    setState(() {
      final idx = _cart.indexWhere((i) => i.product.name == product.name);
      if (idx >= 0) {
        _cart[idx] = _CartItem(product: product, qty: _cart[idx].qty + 1);
      } else {
        _cart.add(_CartItem(product: product, qty: 1));
      }
    });
  }

  void _decrement(_Product product) {
    setState(() {
      final idx = _cart.indexWhere((i) => i.product.name == product.name);
      if (idx < 0) return;
      if (_cart[idx].qty == 1) {
        _cart.removeAt(idx);
      } else {
        _cart[idx] = _CartItem(product: product, qty: _cart[idx].qty - 1);
      }
    });
  }

  void _clearCart() => setState(() => _cart.clear());

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onNavTap(int index) {
    if (index == _navIndex) return;
    setState(() => _navIndex = index);
    switch (index) {
      case 1:
        context.go(AppRouter.cashierOrders);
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
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(child: _buildContent()),
        ],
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
      title: Row(
        children: [
          Icon(Icons.point_of_sale_outlined, color: AppColors.white, size: 20.sp),
          SizedBox(width: 8.w),
          Text(AppStrings.pointOfSale,
              style: GoogleFonts.poppins(fontSize: 17.sp, fontWeight: FontWeight.bold, color: AppColors.white)),
        ],
      ),
      actions: [
        IconButton(
          icon: Icon(Icons.history_outlined, color: AppColors.white, size: 22.sp),
          onPressed: () {},
          tooltip: 'Order History',
        ),
        IconButton(
          icon: Icon(Icons.logout_outlined, color: AppColors.white, size: 22.sp),
          onPressed: () => context.read<AuthBloc>().add(const LogoutRequested()),
          tooltip: 'Logout',
        ),
        SizedBox(width: 4.w),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      color: AppColors.primary,
      padding: EdgeInsets.fromLTRB(14.w, 0, 14.w, 14.h),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: TextField(
          controller: _searchController,
          onChanged: (v) => setState(() => _query = v),
          style: GoogleFonts.poppins(fontSize: 13.sp, color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: AppStrings.searchProducts,
            hintStyle: GoogleFonts.poppins(fontSize: 13.sp, color: AppColors.grey),
            prefixIcon: Icon(Icons.search_rounded, color: AppColors.primary, size: 20.sp),
            suffixIcon: _query.isNotEmpty
                ? IconButton(
                    icon: Icon(Icons.clear_rounded, color: AppColors.grey, size: 18.sp),
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _query = '');
                    },
                  )
                : null,
            border: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(vertical: 13.h),
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    return Row(
      children: [
        Expanded(flex: 6, child: _buildProductGrid()),
        Container(width: 1, color: AppColors.lightGrey),
        Expanded(flex: 4, child: _buildCartPanel()),
      ],
    );
  }

  // ── Product Grid ──────────────────────────────────────────────────────────

  Widget _buildProductGrid() {
    if (_filtered.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off_rounded, size: 44.sp, color: AppColors.lightBrown),
            SizedBox(height: 8.h),
            Text(AppStrings.noProductsFound,
                style: GoogleFonts.poppins(fontSize: 13.sp, color: AppColors.textSecondary)),
          ],
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.all(10.w),
      child: GridView.builder(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 10.w,
          mainAxisSpacing: 10.h,
          childAspectRatio: 0.82,
        ),
        itemCount: _filtered.length,
        itemBuilder: (_, i) {
          final p = _filtered[i];
          return ProductCard(
            name: p.name,
            price: '₱${p.price.toStringAsFixed(0)}',
            icon: p.icon,
            onAddToCart: () => _addToCart(p),
          );
        },
      ),
    );
  }

  // ── Cart Panel ────────────────────────────────────────────────────────────

  Widget _buildCartPanel() {
    return Container(
      color: AppColors.white,
      child: Column(
        children: [
          _buildCartHeader(),
          Expanded(child: _buildCartList()),
          _buildCartFooter(),
        ],
      ),
    );
  }

  Widget _buildCartHeader() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 13.h),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.05),
        border: Border(bottom: BorderSide(color: AppColors.lightGrey)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(Icons.shopping_cart_outlined, color: AppColors.primary, size: 18.sp),
              SizedBox(width: 6.w),
              Text(AppStrings.cart,
                  style: GoogleFonts.poppins(fontSize: 14.sp, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
            ],
          ),
          if (_cart.isNotEmpty)
            GestureDetector(
              onTap: _clearCart,
              child: Text(AppStrings.clear,
                  style: GoogleFonts.poppins(fontSize: 11.sp, color: AppColors.error, fontWeight: FontWeight.w500)),
            ),
        ],
      ),
    );
  }

  Widget _buildCartList() {
    if (_cart.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shopping_cart_outlined, size: 34.sp, color: AppColors.lightBrown),
            SizedBox(height: 8.h),
            Text(AppStrings.cartEmpty,
                style: GoogleFonts.poppins(fontSize: 12.sp, color: AppColors.textSecondary)),
            SizedBox(height: 3.h),
            Text(AppStrings.addProducts,
                style: GoogleFonts.poppins(fontSize: 10.sp, color: AppColors.grey)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.symmetric(vertical: 6.h),
      itemCount: _cart.length,
      itemBuilder: (_, i) => _buildCartTile(_cart[i]),
    );
  }

  Widget _buildCartTile(_CartItem item) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 9.h),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item.product.name,
              style: GoogleFonts.poppins(fontSize: 11.sp, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: 5.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '₱${(item.product.price * item.qty).toStringAsFixed(0)}',
                  style: GoogleFonts.poppins(fontSize: 12.sp, fontWeight: FontWeight.w700, color: AppColors.primary)
                      .copyWith(fontFamilyFallback: const ['Roboto', 'sans-serif']),
                ),
                Row(
                  children: [
                    _QtyBtn(icon: Icons.remove, onTap: () => _decrement(item.product)),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 9.w),
                      child: Text('${item.qty}',
                          style: GoogleFonts.poppins(fontSize: 13.sp, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                    ),
                    _QtyBtn(icon: Icons.add, onTap: () => _addToCart(item.product), isAdd: true),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCartFooter() {
    return Container(
      padding: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 14.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.lightGrey)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 6, offset: const Offset(0, -2))],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Items: $_totalQty',
                  style: GoogleFonts.poppins(fontSize: 12.sp, color: AppColors.textSecondary)),
              Text(AppStrings.total,
                  style: GoogleFonts.poppins(fontSize: 12.sp, color: AppColors.textSecondary)),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                '₱${_totalAmount.toStringAsFixed(2)}',
                style: GoogleFonts.poppins(fontSize: 18.sp, fontWeight: FontWeight.bold, color: AppColors.primary)
                    .copyWith(fontFamilyFallback: const ['Roboto', 'sans-serif']),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          CustomButton(
            label: AppStrings.checkout,
            onPressed: _cart.isEmpty ? null : () {},
            height: 44.h,
            icon: Icons.payment_outlined,
            backgroundColor: _cart.isEmpty ? AppColors.lightBrown : AppColors.primary,
          ),
        ],
      ),
    );
  }
}

// ── Supporting widgets ────────────────────────────────────────────────────────

class _QtyBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool isAdd;

  const _QtyBtn({required this.icon, required this.onTap, this.isAdd = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 24.w,
        height: 24.w,
        decoration: BoxDecoration(
          color: isAdd ? AppColors.primary : AppColors.lightGrey,
          borderRadius: BorderRadius.circular(6.r),
        ),
        child: Icon(icon, size: 14.sp, color: isAdd ? AppColors.white : AppColors.textPrimary),
      ),
    );
  }
}

// ── Data classes ──────────────────────────────────────────────────────────────

class _Product {
  final String name;
  final double price;
  final IconData icon;
  const _Product({required this.name, required this.price, required this.icon});
}

class _CartItem {
  final _Product product;
  final int qty;
  const _CartItem({required this.product, required this.qty});
}
