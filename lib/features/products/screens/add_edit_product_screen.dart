import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/di/service_locator.dart';
import '../../../core/widgets/custom_button.dart';
import '../../categories/data/category_dummy_data.dart';
import '../models/product_model.dart';
import '../presentation/bloc/product_bloc.dart';

class AddEditProductScreen extends StatelessWidget {
  final String? productId;
  const AddEditProductScreen({super.key, this.productId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ServiceLocator.createProductBloc(),
      child: _AddEditProductView(productId: productId),
    );
  }
}

class _AddEditProductView extends StatefulWidget {
  final String? productId;
  const _AddEditProductView({this.productId});

  @override
  State<_AddEditProductView> createState() => _AddEditProductViewState();
}

class _AddEditProductViewState extends State<_AddEditProductView> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _costCtrl = TextEditingController();
  final _stockCtrl = TextEditingController();
  final _imageUrlCtrl = TextEditingController();

  String _selectedCategory = 'Sneakers';
  ProductStatus _status = ProductStatus.active;
  bool _loadingProduct = false;
  String? _previewUrl;

  bool get isEdit => widget.productId != null;

  @override
  void initState() {
    super.initState();
    _imageUrlCtrl.addListener(() {
      final url = _imageUrlCtrl.text.trim();
      setState(() => _previewUrl = url.isNotEmpty ? url : null);
    });
    if (isEdit) _loadProduct();
  }

  Future<void> _loadProduct() async {
    setState(() => _loadingProduct = true);
    try {
      final p = await ServiceLocator.productRepo.getProductById(widget.productId!);
      if (p != null && mounted) {
        setState(() {
          _nameCtrl.text = p.name;
          _descCtrl.text = p.description;
          _priceCtrl.text = p.price.toStringAsFixed(0);
          _costCtrl.text = p.cost.toStringAsFixed(0);
          _stockCtrl.text = p.stock.toString();
          _selectedCategory = p.category;
          _status = p.status;
          if (p.imageUrl != null) {
            _imageUrlCtrl.text = p.imageUrl!;
            _previewUrl = p.imageUrl;
          }
        });
      }
    } catch (_) {}
    if (mounted) setState(() => _loadingProduct = false);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    _costCtrl.dispose();
    _stockCtrl.dispose();
    _imageUrlCtrl.dispose();
    super.dispose();
  }

  void _onSave(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;
    final imageUrl = _imageUrlCtrl.text.trim();
    final product = ProductModel(
      id: widget.productId ?? '',
      name: _nameCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      price: double.parse(_priceCtrl.text),
      cost: double.parse(_costCtrl.text),
      stock: int.parse(_stockCtrl.text),
      category: _selectedCategory,
      imageUrl: imageUrl.isNotEmpty ? imageUrl : null,
      status: _status,
      createdAt: DateTime.now(),
    );
    if (isEdit) {
      context.read<ProductBloc>().add(UpdateProduct(product));
    } else {
      context.read<ProductBloc>().add(AddProduct(product));
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = CategoryDummyData.categories.map((c) => c.name).toList();

    return BlocListener<ProductBloc, ProductState>(
      listener: (context, state) {
        if (state is ProductOperationSuccess) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(state.message,
                style: GoogleFonts.poppins(fontSize: 13.sp)),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.r)),
          ));
        } else if (state is ProductError) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(state.message,
                style: GoogleFonts.poppins(fontSize: 13.sp)),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.r)),
          ));
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          iconTheme: const IconThemeData(color: AppColors.textPrimary),
          title: Text(
            isEdit ? 'Edit Product' : 'Add Product',
            style: GoogleFonts.poppins(
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary),
          ),
        ),
        body: _loadingProduct
            ? const Center(child: CircularProgressIndicator())
            : BlocBuilder<ProductBloc, ProductState>(
                builder: (context, state) {
                  final isLoading = state is ProductOperationLoading;
                  return Form(
                    key: _formKey,
                    child: SingleChildScrollView(
                      padding: EdgeInsets.all(16.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _sectionLabel('Product Photo'),
                          SizedBox(height: 10.h),
                          _buildImageSection(),
                          SizedBox(height: 20.h),
                          _sectionLabel('Basic Info'),
                          SizedBox(height: 10.h),
                          _field(
                            controller: _nameCtrl,
                            label: 'Product Name',
                            hint: 'e.g. Caramel Macchiato',
                            validator: (v) => v == null || v.isEmpty
                                ? 'Name is required'
                                : null,
                          ),
                          SizedBox(height: 12.h),
                          _field(
                            controller: _descCtrl,
                            label: 'Description',
                            hint: 'Brief product description...',
                            maxLines: 3,
                            validator: (v) => v == null || v.isEmpty
                                ? 'Description is required'
                                : null,
                          ),
                          SizedBox(height: 20.h),
                          _sectionLabel('Pricing & Stock'),
                          SizedBox(height: 10.h),
                          Row(
                            children: [
                              Expanded(
                                child: _field(
                                  controller: _priceCtrl,
                                  label: 'Selling Price (₱)',
                                  hint: '0',
                                  inputType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly
                                  ],
                                  validator: (v) => v == null || v.isEmpty
                                      ? 'Required'
                                      : null,
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: _field(
                                  controller: _costCtrl,
                                  label: 'Cost Price (₱)',
                                  hint: '0',
                                  inputType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly
                                  ],
                                  validator: (v) => v == null || v.isEmpty
                                      ? 'Required'
                                      : null,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12.h),
                          _field(
                            controller: _stockCtrl,
                            label: 'Stock Quantity',
                            hint: '0',
                            inputType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly
                            ],
                            validator: (v) =>
                                v == null || v.isEmpty ? 'Required' : null,
                          ),
                          SizedBox(height: 20.h),
                          _sectionLabel('Category'),
                          SizedBox(height: 10.h),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 14.w),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12.r),
                              border: Border.all(
                                  color: AppColors.lightBrown
                                      .withValues(alpha: 0.4)),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _selectedCategory,
                                isExpanded: true,
                                style: GoogleFonts.poppins(
                                    fontSize: 14.sp,
                                    color: AppColors.textPrimary),
                                items: categories
                                    .map((c) => DropdownMenuItem(
                                        value: c, child: Text(c)))
                                    .toList(),
                                onChanged: (v) => setState(
                                    () => _selectedCategory = v ?? _selectedCategory),
                              ),
                            ),
                          ),
                          SizedBox(height: 20.h),
                          _sectionLabel('Status'),
                          SizedBox(height: 10.h),
                          Row(
                            children: [
                              _statusToggle('Active', ProductStatus.active),
                              SizedBox(width: 12.w),
                              _statusToggle('Inactive', ProductStatus.inactive),
                            ],
                          ),
                          SizedBox(height: 32.h),
                          CustomButton(
                            label: isEdit ? 'Save Changes' : 'Add Product',
                            onPressed: () => _onSave(context),
                            isLoading: isLoading,
                          ),
                          SizedBox(height: 24.h),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }

  Widget _buildImageSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: _imageUrlCtrl,
          keyboardType: TextInputType.url,
          style: GoogleFonts.poppins(fontSize: 13.sp, color: AppColors.textPrimary),
          decoration: InputDecoration(
            labelText: 'Image URL',
            hintText: 'https://example.com/image.jpg',
            labelStyle: GoogleFonts.poppins(
                fontSize: 13.sp, color: AppColors.textSecondary),
            hintStyle: GoogleFonts.poppins(
                fontSize: 12.sp, color: AppColors.lightBrown),
            prefixIcon:
                Icon(Icons.link_rounded, color: AppColors.primary, size: 20.sp),
            suffixIcon: _imageUrlCtrl.text.isNotEmpty
                ? IconButton(
                    icon: Icon(Icons.clear_rounded,
                        color: AppColors.textSecondary, size: 18.sp),
                    onPressed: () {
                      _imageUrlCtrl.clear();
                      setState(() => _previewUrl = null);
                    },
                  )
                : null,
            filled: true,
            fillColor: Colors.white,
            contentPadding:
                EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(
                  color: AppColors.lightBrown.withValues(alpha: 0.4)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(
                  color: AppColors.lightBrown.withValues(alpha: 0.4)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide:
                  const BorderSide(color: AppColors.primary, width: 1.5),
            ),
          ),
        ),
        if (_previewUrl != null) ...[
          SizedBox(height: 12.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(12.r),
            child: CachedNetworkImage(
              imageUrl: _previewUrl!,
              height: 160.h,
              width: double.infinity,
              fit: BoxFit.cover,
              placeholder: (_, __) => Container(
                height: 160.h,
                color: AppColors.surfaceVariant,
                child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
              ),
              errorWidget: (_, __, ___) => Container(
                height: 160.h,
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.broken_image_outlined,
                        color: AppColors.lightBrown, size: 32.sp),
                    SizedBox(height: 6.h),
                    Text('Invalid image URL',
                        style: GoogleFonts.poppins(
                            fontSize: 12.sp, color: AppColors.textSecondary)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _sectionLabel(String text) => Text(
        text,
        style: GoogleFonts.poppins(
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary),
      );

  Widget _field({
    required TextEditingController controller,
    required String label,
    required String hint,
    int maxLines = 1,
    TextInputType? inputType,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: inputType,
      inputFormatters: inputFormatters,
      validator: validator,
      style: GoogleFonts.poppins(fontSize: 14.sp, color: AppColors.textPrimary),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: GoogleFonts.poppins(
            fontSize: 13.sp, color: AppColors.textSecondary)
            .copyWith(fontFamilyFallback: const ['Roboto', 'sans-serif']),
        hintStyle:
            GoogleFonts.poppins(fontSize: 13.sp, color: AppColors.lightBrown),
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide:
              BorderSide(color: AppColors.lightBrown.withValues(alpha: 0.4)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide:
              BorderSide(color: AppColors.lightBrown.withValues(alpha: 0.4)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
      ),
    );
  }

  Widget _statusToggle(String label, ProductStatus status) {
    final selected = _status == status;
    final color =
        status == ProductStatus.active ? AppColors.success : AppColors.error;
    return GestureDetector(
      onTap: () => setState(() => _status = status),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.1) : Colors.white,
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(
            color: selected ? color : AppColors.lightBrown.withValues(alpha: 0.4),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 13.sp,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected ? color : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
