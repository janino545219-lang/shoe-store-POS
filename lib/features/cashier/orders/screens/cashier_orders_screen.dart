import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/cashier_bottom_nav.dart';
import '../../../sales/data/sales_dummy_data.dart';
import '../../../sales/widgets/sales_card.dart';

class CashierOrdersScreen extends StatefulWidget {
  const CashierOrdersScreen({super.key});

  @override
  State<CashierOrdersScreen> createState() => _CashierOrdersScreenState();
}

class _CashierOrdersScreenState extends State<CashierOrdersScreen> {
  int _navIndex = 1;

  void _onNavTap(int index) {
    if (index == _navIndex) return;
    setState(() => _navIndex = index);
    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, '/cashier-pos');
      case 2:
        Navigator.pushReplacementNamed(context, '/cashier-profile');
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final todaySales = SalesDummyData.getByDate(DateTime(2026, 6, 20));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text(
          'My Orders',
          style: GoogleFonts.poppins(
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: todaySales.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.receipt_long_outlined,
                      size: 56.sp, color: AppColors.lightBrown),
                  SizedBox(height: 12.h),
                  Text(
                    'No orders today',
                    style: GoogleFonts.poppins(
                      fontSize: 15.sp,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: EdgeInsets.all(16.w),
              itemCount: todaySales.length,
              itemBuilder: (_, i) => SalesCard(sale: todaySales[i]),
            ),
      bottomNavigationBar: CashierBottomNav(
        currentIndex: _navIndex,
        onTap: _onNavTap,
      ),
    );
  }
}
