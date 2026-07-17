import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/di/service_locator.dart';
import '../../../core/routes/app_router.dart';
import '../../../core/widgets/cashier_bottom_nav.dart';
import '../../products/models/product_model.dart';
import '../../products/presentation/bloc/product_bloc.dart';
import '../models/cart_item_model.dart';
import '../models/order_model.dart';
import '../presentation/bloc/cart_bloc.dart';
import '../widgets/cart_item_tile.dart';
import '../widgets/order_summary_card.dart';

class PosScreen extends StatelessWidget {
  const PosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ServiceLocator.createProductBloc()..add(const WatchProducts()),
      child: const _PosView(),
    );
  }
}

class _PosView extends StatefulWidget {
  const _PosView();

  @override
  State<_PosView> createState() => _PosViewState();
}

class _PosViewState extends State<_PosView> {
  String _selectedCategory = 'All';
  String _searchQuery = '';
  final _searchController = TextEditingController();
  int _navIndex = 0;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onNavTap(int index) {
    if (index == _navIndex) return;
    setState(() => _navIndex = index);
    switch (index) {
      case 1: context.go(AppRouter.cashierOrders);
      case 2: context.go(AppRouter.cashierProfile);
      default: break;
    }
  }

  int _quantityOf(CartData cart, String productId) =>
      cart.items.where((i) => i.productId == productId).fold(0, (s, i) => s + i.quantity);

  @override
  Widget build(BuildContext context) {
    return BlocListener<CartBloc, CartState>(
      listener: (context, state) {
        if (state is CartCheckoutSuccess) {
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
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: _buildAppBar(context),
        body: Row(
          children: [
            Expanded(flex: 56, child: _buildProductPanel(context)),
            Container(width: 1, color: AppColors.lightBrown.withValues(alpha: 0.18)),
            Expanded(flex: 44, child: _buildCartPanel(context)),
          ],
        ),
        bottomNavigationBar: CashierBottomNav(
          currentIndex: _navIndex,
          onTap: _onNavTap,
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: AppColors.primary,
      title: Row(
        children: [
          Icon(Icons.point_of_sale_rounded, color: Colors.white, size: 20.sp),
          SizedBox(width: 8.w),
          Text('SoleMate POS',
              style: GoogleFonts.poppins(
                  fontSize: 17.sp, fontWeight: FontWeight.w700, color: Colors.white)),
        ],
      ),
      actions: [
        BlocBuilder<CartBloc, CartState>(
          builder: (context, state) {
            final cart = state is CartData ? state : const CartData();
            if (cart.isEmpty) return const SizedBox.shrink();
            return Padding(
              padding: EdgeInsets.only(right: 12.w),
              child: Badge(
                label: Text('${cart.itemCount}',
                    style: GoogleFonts.poppins(
                        fontSize: 10.sp, fontWeight: FontWeight.w700)),
                child: Icon(Icons.shopping_cart_rounded,
                    color: Colors.white, size: 22.sp),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildProductPanel(BuildContext context) {
    return BlocBuilder<ProductBloc, ProductState>(
      builder: (context, productState) {
        final allProducts = productState is ProductLoaded
            ? productState.products.where((p) => p.status == ProductStatus.active && !p.isOutOfStock).toList()
            : <ProductModel>[];
        final categories = ['All', ...allProducts.map((p) => p.category).toSet().toList()..sort()];
        final products = allProducts
            .where((p) => _selectedCategory == 'All' || p.category == _selectedCategory)
            .where((p) => _searchQuery.isEmpty || p.name.toLowerCase().contains(_searchQuery.toLowerCase()))
            .toList();

        return Column(
          children: [
            _buildSearchBar(),
            _buildCategoryFilter(categories),
            Expanded(
              child: productState is ProductLoading
                  ? const Center(child: CircularProgressIndicator())
                  : products.isEmpty
                      ? Center(
                          child: Text('No products',
                              style: GoogleFonts.poppins(
                                  fontSize: 13.sp, color: AppColors.textSecondary)),
                        )
                      : BlocBuilder<CartBloc, CartState>(
                          builder: (context, cartState) {
                            final cart = cartState is CartData ? cartState : const CartData();
                            return GridView.builder(
                              padding: EdgeInsets.all(10.w),
                              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 8.w,
                                mainAxisSpacing: 8.h,
                                childAspectRatio: 0.68,
                              ),
                              itemCount: products.length,
                              itemBuilder: (_, i) {
                                final p = products[i];
                                final qty = _quantityOf(cart, p.id);
                                return _ProductCard(
                                  product: p,
                                  quantity: qty,
                                  onAdd: () => context.read<CartBloc>().add(
                                      AddToCart(CartItem(
                                          id: p.id,
                                          productId: p.id,
                                          name: p.name,
                                          price: p.price,
                                          quantity: 1))),
                                  onIncrement: () => context
                                      .read<CartBloc>()
                                      .add(UpdateCartItemQuantity(p.id, qty + 1)),
                                  onDecrement: () => context
                                      .read<CartBloc>()
                                      .add(UpdateCartItemQuantity(p.id, qty - 1)),
                                );
                              },
                            );
                          },
                        ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSearchBar() {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(10.w, 10.h, 10.w, 0),
      child: Container(
        height: 38.h,
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(color: AppColors.lightBrown.withValues(alpha: 0.3)),
        ),
        child: TextField(
          controller: _searchController,
          onChanged: (v) => setState(() => _searchQuery = v),
          style: GoogleFonts.poppins(fontSize: 12.sp, color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: 'Search products...',
            hintStyle: GoogleFonts.poppins(fontSize: 12.sp, color: AppColors.lightBrown),
            prefixIcon: Icon(Icons.search_rounded, color: AppColors.primary, size: 18.sp),
            suffixIcon: _searchQuery.isNotEmpty
                ? GestureDetector(
                    onTap: () {
                      _searchController.clear();
                      setState(() => _searchQuery = '');
                    },
                    child: Icon(Icons.clear_rounded, color: AppColors.lightBrown, size: 16.sp),
                  )
                : null,
            border: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(vertical: 10.h),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryFilter(List<String> categories) {
    return Container(
      height: 48.h,
      color: Colors.white,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        itemCount: categories.length,
        separatorBuilder: (_, __) => SizedBox(width: 8.w),
        itemBuilder: (_, i) {
          final cat = categories[i];
          final selected = _selectedCategory == cat;
          return GestureDetector(
            onTap: () => setState(() => _selectedCategory = cat),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: EdgeInsets.symmetric(horizontal: 10.w),
              decoration: BoxDecoration(
                color: selected ? AppColors.primary : AppColors.background,
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(
                  color: selected ? AppColors.primary : AppColors.lightBrown.withValues(alpha: 0.3),
                ),
              ),
              child: Center(
                child: Text(cat,
                    style: GoogleFonts.poppins(
                        fontSize: 10.sp,
                        fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                        color: selected ? Colors.white : AppColors.textSecondary)),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCartPanel(BuildContext context) {
    return BlocBuilder<CartBloc, CartState>(
      builder: (context, state) {
        final cart = state is CartData ? state : const CartData();
        return Container(
          color: Colors.white,
          child: Column(
            children: [
              _buildCartHeader(context, cart),
              Expanded(child: _buildCartBody(context, cart)),
              _buildDiscountSelector(context, cart),
              OrderSummaryCard(
                subtotal: cart.subtotal,
                discountType: cart.discountType,
                discountAmount: cart.discountAmount,
                tax: cart.tax,
                grandTotal: cart.total,
              ),
              _buildCheckoutButton(context, cart, state),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCartHeader(BuildContext context, CartData cart) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 9.h),
      decoration: BoxDecoration(
        border: Border(
            bottom: BorderSide(color: AppColors.lightBrown.withValues(alpha: 0.2))),
      ),
      child: Row(
        children: [
          Icon(Icons.shopping_cart_rounded, color: AppColors.primary, size: 16.sp),
          SizedBox(width: 6.w),
          Text(
            'Cart${cart.isEmpty ? '' : ' (${cart.itemCount})'}',
            style: GoogleFonts.poppins(
                fontSize: 13.sp, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
          ),
          const Spacer(),
          if (!cart.isEmpty)
            GestureDetector(
              onTap: () => _showClearConfirm(context),
              child: Text('Clear',
                  style: GoogleFonts.poppins(
                      fontSize: 11.sp, color: AppColors.error, fontWeight: FontWeight.w500)),
            ),
        ],
      ),
    );
  }

  Widget _buildCartBody(BuildContext context, CartData cart) {
    if (cart.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.shopping_cart_outlined, size: 32.sp, color: AppColors.lightBrown),
            SizedBox(height: 6.h),
            Text('Cart is empty',
                style: GoogleFonts.poppins(fontSize: 11.sp, color: AppColors.textSecondary)),
            SizedBox(height: 2.h),
            Text('Tap a product to add',
                style: GoogleFonts.poppins(fontSize: 10.sp, color: AppColors.lightBrown)),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
      itemCount: cart.items.length,
      itemBuilder: (_, i) {
        final item = cart.items[i];
        return CartItemTile(
          item: item,
          compact: true,
          onIncrement: () => context
              .read<CartBloc>()
              .add(UpdateCartItemQuantity(item.productId, item.quantity + 1)),
          onDecrement: () => context
              .read<CartBloc>()
              .add(UpdateCartItemQuantity(item.productId, item.quantity - 1)),
          onRemove: () => context.read<CartBloc>().add(RemoveFromCart(item.productId)),
        );
      },
    );
  }

  Widget _buildDiscountSelector(BuildContext context, CartData cart) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 5.h),
      decoration: BoxDecoration(
        border: Border(
            top: BorderSide(color: AppColors.lightBrown.withValues(alpha: 0.15))),
      ),
      child: Wrap(
        spacing: 4.w,
        runSpacing: 3.h,
        children: DiscountType.values.map((type) {
          final selected = cart.discountType == type;
          return GestureDetector(
            onTap: () => context.read<CartBloc>().add(SetDiscount(type)),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.secondary.withValues(alpha: 0.25)
                    : AppColors.background,
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(
                  color: selected ? AppColors.primary : AppColors.lightBrown.withValues(alpha: 0.3),
                ),
              ),
              child: Text(type.shortLabel,
                  style: GoogleFonts.poppins(
                      fontSize: 9.sp,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                      color: selected ? AppColors.primary : AppColors.textSecondary)),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCheckoutButton(BuildContext context, CartData cart, CartState state) {
    final isLoading = state is CartCheckoutLoading;
    return Padding(
      padding: EdgeInsets.fromLTRB(8.w, 5.h, 8.w, 12.h),
      child: SizedBox(
        width: double.infinity,
        height: 40.h,
        child: ElevatedButton.icon(
          onPressed: cart.isEmpty || isLoading
              ? null
              : () => context.push(AppRouter.checkout),
          icon: isLoading
              ? SizedBox(
                  width: 16.w,
                  height: 16.w,
                  child: const CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 2))
              : Icon(Icons.arrow_forward_rounded, size: 16.sp),
          label: Text('Checkout',
              style: GoogleFonts.poppins(fontSize: 13.sp, fontWeight: FontWeight.w700)),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            disabledBackgroundColor: AppColors.lightBrown.withValues(alpha: 0.3),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
            elevation: 0,
          ),
        ),
      ),
    );
  }

  void _showClearConfirm(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
        title: Text('Clear Cart',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 16.sp)),
        content: Text('Remove all items from cart?',
            style: GoogleFonts.poppins(fontSize: 13.sp, color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
                style: GoogleFonts.poppins(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              context.read<CartBloc>().add(const ClearCart());
              Navigator.pop(context);
            },
            child: Text('Clear',
                style: GoogleFonts.poppins(
                    color: AppColors.error, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

// ── Product Card ─────────────────────────────────────────────────────────────

class _ProductCard extends StatelessWidget {
  final ProductModel product;
  final int quantity;
  final VoidCallback onAdd;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  const _ProductCard({
    required this.product,
    required this.quantity,
    required this.onAdd,
    required this.onIncrement,
    required this.onDecrement,
  });

  static IconData _iconForCategory(String cat) {
    return switch (cat.toLowerCase()) {
      'sneakers' => Icons.directions_run_rounded,
      'running' => Icons.directions_walk_rounded,
      'formal' => Icons.business_center_rounded,
      'basketball' => Icons.sports_basketball_rounded,
      'casual' => Icons.style_rounded,
      'boots' => Icons.hiking_rounded,
      _ => Icons.shopping_bag_rounded,
    };
  }

  static Color _colorForCategory(String cat) {
    return switch (cat.toLowerCase()) {
      'sneakers' => const Color(0xFF6B70B0),
      'running' => const Color(0xFF7DC8A0),
      'formal' => const Color(0xFF84C8AC),
      'basketball' => const Color(0xFFF8C880),
      'casual' => const Color(0xFFF4A8C4),
      'boots' => const Color(0xFFB0A0D0),
      _ => AppColors.primary,
    };
  }

  @override
  Widget build(BuildContext context) {
    final inCart = quantity > 0;
    final iconColor = _colorForCategory(product.category);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: inCart
            ? Border.all(color: AppColors.primary.withValues(alpha: 0.4), width: 1.5)
            : null,
        boxShadow: [
          BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.06),
              blurRadius: 6,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 40.w,
            height: 40.w,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12), shape: BoxShape.circle),
            child: product.imageUrl != null && product.imageUrl!.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: product.imageUrl!,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Center(
                      child: SizedBox(
                        width: 14.w,
                        height: 14.w,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: iconColor),
                      ),
                    ),
                    errorWidget: (_, __, ___) => Icon(
                        _iconForCategory(product.category),
                        color: iconColor,
                        size: 20.sp),
                  )
                : Icon(_iconForCategory(product.category), color: iconColor, size: 20.sp),
          ),
          SizedBox(height: 5.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 6.w),
            child: Text(product.name,
                style: GoogleFonts.poppins(
                    fontSize: 9.5.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis),
          ),
          SizedBox(height: 2.h),
          Text('₱${product.price.toStringAsFixed(0)}',
              style: GoogleFonts.poppins(
                      fontSize: 10.5.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary)
                  .copyWith(fontFamilyFallback: const ['Roboto', 'sans-serif'])),
          if (product.isLowStock)
            Text('Low stock',
                style: GoogleFonts.poppins(
                    fontSize: 8.sp, color: AppColors.error)),
          SizedBox(height: 6.h),
          if (!inCart)
            GestureDetector(
              onTap: onAdd,
              child: Container(
                width: 28.w,
                height: 28.w,
                decoration:
                    BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                child: Icon(Icons.add_rounded, color: Colors.white, size: 15.sp),
              ),
            )
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: onDecrement,
                  child: Container(
                    width: 24.w,
                    height: 24.w,
                    decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6.r)),
                    child: Icon(Icons.remove_rounded,
                        color: AppColors.primary, size: 12.sp),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 7.w),
                  child: Text('$quantity',
                      style: GoogleFonts.poppins(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary)),
                ),
                GestureDetector(
                  onTap: onIncrement,
                  child: Container(
                    width: 24.w,
                    height: 24.w,
                    decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(6.r)),
                    child: Icon(Icons.add_rounded, color: Colors.white, size: 12.sp),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
