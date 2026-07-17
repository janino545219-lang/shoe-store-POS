import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/routes/app_router.dart';
import '../../../core/widgets/admin_bottom_nav.dart';
import '../../auth/presentation/bloc/auth_bloc.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  // ── Openers ─────────────────────────────────────────────────────────────────

  void _showDiscounts(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _DiscountsSheet(),
    );
  }

  void _showPrinterSettings(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _PrinterSheet(),
    );
  }

  void _showTaxSettings(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _TaxSettingsSheet(),
    );
  }

  void _showRateApp(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _RateAppSheet(),
    );
  }

  void _confirmSignOut(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
        contentPadding: EdgeInsets.fromLTRB(24.w, 28.h, 24.w, 20.h),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60.w,
              height: 60.w,
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.logout_rounded, color: AppColors.error, size: 28.sp),
            ),
            SizedBox(height: 16.h),
            Text(
              'Sign Out',
              style: GoogleFonts.poppins(
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              'Are you sure you want to sign out of SoleMate POS?',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(fontSize: 13.sp, color: AppColors.textSecondary),
            ),
            SizedBox(height: 24.h),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 13.h),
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
                      padding: EdgeInsets.symmetric(vertical: 13.h),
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

  // ── Build ────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceVariant,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceVariant,
        elevation: 0,
        title: Text(
          'Settings',
          style: GoogleFonts.poppins(
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      bottomNavigationBar: AdminBottomNav(
        currentIndex: 4,
        onTap: (i) => AppRouter.navigateTab(context, i),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 12.h),
            _buildProfileCard(),
            SizedBox(height: 24.h),
            _sectionHeader('STORE MANAGEMENT'),
            SizedBox(height: 8.h),
            _buildGroup([
              _tile(context,
                  icon: Icons.category_rounded,
                  iconColor: AppColors.primary,
                  label: 'Categories',
                  subtitle: 'Manage product categories',
                  onTap: () => context.push(AppRouter.categories)),
              _tile(context,
                  icon: Icons.people_alt_rounded,
                  iconColor: AppColors.blueAccent,
                  label: 'Staff Accounts',
                  subtitle: 'Cashier access and roles',
                  onTap: () => context.push(AppRouter.userManagement)),
              _tile(context,
                  icon: Icons.percent_rounded,
                  iconColor: AppColors.success,
                  label: 'Discounts & Promos',
                  subtitle: 'Senior, PWD, Student rates',
                  onTap: () => _showDiscounts(context),
                  showDivider: false),
            ]),
            SizedBox(height: 16.h),
            _sectionHeader('SYSTEM'),
            SizedBox(height: 8.h),
            _buildGroup([
              _tile(context,
                  icon: Icons.print_rounded,
                  iconColor: AppColors.secondary,
                  label: 'Receipt Printer',
                  subtitle: 'Bluetooth & network setup',
                  onTap: () => _showPrinterSettings(context)),
              _tile(context,
                  icon: Icons.receipt_long_rounded,
                  iconColor: AppColors.warning,
                  label: 'Tax Settings',
                  subtitle: 'VAT rate configuration',
                  onTap: () => _showTaxSettings(context),
                  showDivider: false),
            ]),
            SizedBox(height: 16.h),
            _sectionHeader('ABOUT'),
            SizedBox(height: 8.h),
            _buildGroup([
              _tile(context,
                  icon: Icons.info_rounded,
                  iconColor: AppColors.textSecondary,
                  label: 'Version',
                  trailing: Text('1.0.0',
                      style: GoogleFonts.poppins(
                          fontSize: 13.sp,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500)),
                  onTap: () => _showAbout(context)),
              _tile(context,
                  icon: Icons.star_rounded,
                  iconColor: AppColors.accent,
                  label: 'Rate the App',
                  onTap: () => _showRateApp(context),
                  showDivider: false),
            ]),
            SizedBox(height: 32.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: _buildSignOut(context),
            ),
            SizedBox(height: 36.h),
          ],
        ),
      ),
    );
  }

  // ── Shared helpers ───────────────────────────────────────────────────────────

  Widget _buildProfileCard() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Stack(
            children: [
              Container(
                width: 64.w,
                height: 64.w,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primary.withValues(alpha: 0.12),
                      AppColors.secondary.withValues(alpha: 0.12),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.person_rounded, size: 30.sp, color: AppColors.primary),
              ),
              Positioned(
                right: 1,
                bottom: 1,
                child: Container(
                  width: 16.w,
                  height: 16.w,
                  decoration: BoxDecoration(
                    color: AppColors.success,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.white, width: 2),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Admin',
                    style: GoogleFonts.poppins(
                        fontSize: 17.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary)),
                SizedBox(height: 4.h),
                Text('admin@brewco.ph',
                    style: GoogleFonts.poppins(
                        fontSize: 12.sp, color: AppColors.textSecondary)),
                SizedBox(height: 8.h),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 3.h),
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Text('Administrator',
                      style: GoogleFonts.poppins(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary)),
                ),
              ],
            ),
          ),
          Icon(Icons.edit_rounded, size: 18.sp, color: AppColors.textHint),
        ],
      ),
    );
  }

  Widget _sectionHeader(String text) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Text(text,
          style: GoogleFonts.poppins(
              fontSize: 11.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
              letterSpacing: 0.8)),
    );
  }

  Widget _buildGroup(List<Widget> children) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(children: children),
    );
  }

  Widget _tile(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String label,
    String? subtitle,
    Widget? trailing,
    required VoidCallback onTap,
    bool showDivider = true,
  }) {
    return Column(
      children: [
        ListTile(
          onTap: onTap,
          leading: Container(
            width: 38.w,
            height: 38.w,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(11.r),
            ),
            child: Icon(icon, color: iconColor, size: 19.sp),
          ),
          title: Text(label,
              style: GoogleFonts.poppins(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary)),
          subtitle: subtitle != null
              ? Text(subtitle,
                  style: GoogleFonts.poppins(
                      fontSize: 11.sp, color: AppColors.textSecondary))
              : null,
          trailing: trailing ??
              Icon(Icons.chevron_right_rounded,
                  color: AppColors.textHint, size: 20.sp),
          contentPadding:
              EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
          minLeadingWidth: 38.w,
        ),
        if (showDivider)
          Divider(height: 1, indent: 70.w, color: AppColors.border),
      ],
    );
  }

  Widget _buildSignOut(BuildContext context) {
    return GestureDetector(
      onTap: () => _confirmSignOut(context),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 15.h),
        decoration: BoxDecoration(
          color: AppColors.error.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: AppColors.error.withValues(alpha: 0.25)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.logout_rounded, color: AppColors.error, size: 18.sp),
            SizedBox(width: 8.w),
            Text('Sign Out',
                style: GoogleFonts.poppins(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.error)),
          ],
        ),
      ),
    );
  }

  void _showAbout(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
        title: Text('SoleMate POS',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 16.sp)),
        content: Text(
          'Shoe Store POS & Inventory Management System\nVersion 1.0.0',
          style: GoogleFonts.poppins(fontSize: 13.sp, color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK',
                style: GoogleFonts.poppins(
                    color: AppColors.primary, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// STAFF ACCOUNTS SHEET
// ═══════════════════════════════════════════════════════════════════════════════

class _StaffAccountsSheet extends StatefulWidget {
  const _StaffAccountsSheet();

  @override
  State<_StaffAccountsSheet> createState() => _StaffAccountsSheetState();
}

class _StaffAccountsSheetState extends State<_StaffAccountsSheet> {
  final _staff = [
    _Staff(name: 'Admin', role: 'Administrator', email: 'admin@brewco.ph',
        initials: 'A', color: AppColors.primary, isAdmin: true, isActive: true),
    _Staff(name: 'Maria Santos', role: 'Cashier', email: 'maria@brewco.ph',
        initials: 'MS', color: AppColors.secondary, isAdmin: false, isActive: true),
    _Staff(name: 'Juan dela Cruz', role: 'Cashier', email: 'juan@brewco.ph',
        initials: 'JD', color: AppColors.blueAccent, isAdmin: false, isActive: true),
  ];

  @override
  Widget build(BuildContext context) {
    return _Sheet(
      title: 'Staff Accounts',
      icon: Icons.people_alt_rounded,
      iconColor: AppColors.blueAccent,
      child: Column(
        children: [
          ..._staff.map((s) => _staffRow(s)),
          SizedBox(height: 12.h),
          _addButton(context),
        ],
      ),
    );
  }

  Widget _staffRow(_Staff s) {
    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22.r,
            backgroundColor: s.color.withValues(alpha: 0.15),
            child: Text(s.initials,
                style: GoogleFonts.poppins(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: s.color)),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.name,
                    style: GoogleFonts.poppins(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary)),
                SizedBox(height: 2.h),
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                      decoration: BoxDecoration(
                        color: s.isAdmin
                            ? AppColors.primaryContainer
                            : AppColors.secondary.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: Text(s.role,
                          style: GoogleFonts.poppins(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w600,
                              color: s.isAdmin ? AppColors.primary : AppColors.secondary)),
                    ),
                    SizedBox(width: 6.w),
                    Text(s.email,
                        style: GoogleFonts.poppins(
                            fontSize: 10.sp, color: AppColors.textSecondary),
                        overflow: TextOverflow.ellipsis),
                  ],
                ),
              ],
            ),
          ),
          if (!s.isAdmin)
            Switch(
              value: s.isActive,
              onChanged: (v) => setState(() => s.isActive = v),
              activeThumbColor: AppColors.primary,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
        ],
      ),
    );
  }

  Widget _addButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Add staff — coming soon',
                style: GoogleFonts.poppins(fontSize: 13.sp)),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
            duration: const Duration(seconds: 2),
          ));
        },
        icon: Icon(Icons.add_rounded, size: 18.sp),
        label: Text('Add Staff Member',
            style: GoogleFonts.poppins(fontSize: 13.sp, fontWeight: FontWeight.w600)),
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.symmetric(vertical: 13.h),
          side: BorderSide(color: AppColors.primary),
          foregroundColor: AppColors.primary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
        ),
      ),
    );
  }
}

class _Staff {
  final String name, role, email, initials;
  final Color color;
  final bool isAdmin;
  bool isActive;
  _Staff({required this.name, required this.role, required this.email,
      required this.initials, required this.color,
      required this.isAdmin, required this.isActive});
}

// ═══════════════════════════════════════════════════════════════════════════════
// DISCOUNTS & PROMOS SHEET
// ═══════════════════════════════════════════════════════════════════════════════

class _DiscountsSheet extends StatefulWidget {
  const _DiscountsSheet();

  @override
  State<_DiscountsSheet> createState() => _DiscountsSheetState();
}

class _DiscountsSheetState extends State<_DiscountsSheet> {
  final _discounts = [
    _Discount(label: 'Senior Citizen', desc: '20% off total bill', rate: '20%',
        icon: Icons.elderly_rounded, color: AppColors.blueAccent, enabled: true),
    _Discount(label: 'PWD', desc: '20% off total bill', rate: '20%',
        icon: Icons.accessible_rounded, color: AppColors.success, enabled: true),
    _Discount(label: 'Student', desc: '10% off total bill', rate: '10%',
        icon: Icons.school_rounded, color: AppColors.primary, enabled: true),
    _Discount(label: 'Employee', desc: '15% off total bill', rate: '15%',
        icon: Icons.badge_rounded, color: AppColors.secondary, enabled: false),
  ];

  @override
  Widget build(BuildContext context) {
    return _Sheet(
      title: 'Discounts & Promos',
      icon: Icons.percent_rounded,
      iconColor: AppColors.success,
      child: Column(
        children: _discounts.map((d) => _discountRow(d)).toList(),
      ),
    );
  }

  Widget _discountRow(_Discount d) {
    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: d.enabled
            ? d.color.withValues(alpha: 0.06)
            : AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: d.enabled ? d.color.withValues(alpha: 0.2) : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40.w,
            height: 40.w,
            decoration: BoxDecoration(
              color: d.enabled
                  ? d.color.withValues(alpha: 0.12)
                  : AppColors.border.withValues(alpha: 0.5),
              shape: BoxShape.circle,
            ),
            child: Icon(d.icon,
                color: d.enabled ? d.color : AppColors.textHint, size: 20.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(d.label,
                    style: GoogleFonts.poppins(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: d.enabled
                            ? AppColors.textPrimary
                            : AppColors.textHint)),
                Text(d.desc,
                    style: GoogleFonts.poppins(
                        fontSize: 11.sp, color: AppColors.textSecondary)),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: d.enabled
                  ? d.color.withValues(alpha: 0.12)
                  : AppColors.border,
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Text(d.rate,
                style: GoogleFonts.poppins(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: d.enabled ? d.color : AppColors.textHint)),
          ),
          SizedBox(width: 8.w),
          Switch(
            value: d.enabled,
            onChanged: (v) => setState(() => d.enabled = v),
            activeThumbColor: d.color,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ],
      ),
    );
  }
}

class _Discount {
  final String label, desc, rate;
  final IconData icon;
  final Color color;
  bool enabled;
  _Discount({required this.label, required this.desc, required this.rate,
      required this.icon, required this.color, required this.enabled});
}

// ═══════════════════════════════════════════════════════════════════════════════
// RECEIPT PRINTER SHEET
// ═══════════════════════════════════════════════════════════════════════════════

class _PrinterSheet extends StatefulWidget {
  const _PrinterSheet();

  @override
  State<_PrinterSheet> createState() => _PrinterSheetState();
}

class _PrinterSheetState extends State<_PrinterSheet> {
  int _selected = 0; // 0 Bluetooth, 1 Network, 2 USB
  bool _connected = false;

  static const _types = ['Bluetooth', 'Network', 'USB'];
  static const _icons = [
    Icons.bluetooth_rounded,
    Icons.wifi_rounded,
    Icons.usb_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    return _Sheet(
      title: 'Receipt Printer',
      icon: Icons.print_rounded,
      iconColor: AppColors.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Connection type selector
          Row(
            children: List.generate(3, (i) {
              final sel = _selected == i;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() {
                    _selected = i;
                    _connected = false;
                  }),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    margin: EdgeInsets.only(right: i < 2 ? 8.w : 0),
                    padding: EdgeInsets.symmetric(vertical: 10.h),
                    decoration: BoxDecoration(
                      color: sel ? AppColors.primary : AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Column(
                      children: [
                        Icon(_icons[i],
                            color: sel ? Colors.white : AppColors.textSecondary,
                            size: 20.sp),
                        SizedBox(height: 4.h),
                        Text(_types[i],
                            style: GoogleFonts.poppins(
                                fontSize: 11.sp,
                                fontWeight: FontWeight.w600,
                                color: sel ? Colors.white : AppColors.textSecondary)),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
          SizedBox(height: 16.h),
          // Status card
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: _connected
                  ? AppColors.success.withValues(alpha: 0.08)
                  : AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(
                color: _connected
                    ? AppColors.success.withValues(alpha: 0.3)
                    : AppColors.border,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 10.w,
                  height: 10.w,
                  decoration: BoxDecoration(
                    color: _connected ? AppColors.success : AppColors.error,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _connected
                            ? 'SoleMate Thermal Printer'
                            : 'No printer connected',
                        style: GoogleFonts.poppins(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary),
                      ),
                      Text(
                        _connected
                            ? '${_types[_selected]} · Ready'
                            : 'Tap Connect to pair a printer',
                        style: GoogleFonts.poppins(
                            fontSize: 11.sp, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16.h),
          // Action buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => setState(() => _connected = !_connected),
                  icon: Icon(
                      _connected
                          ? Icons.link_off_rounded
                          : Icons.link_rounded,
                      size: 18.sp),
                  label: Text(
                    _connected ? 'Disconnect' : 'Connect',
                    style: GoogleFonts.poppins(
                        fontSize: 13.sp, fontWeight: FontWeight.w600),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        _connected ? AppColors.error : AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 13.h),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r)),
                  ),
                ),
              ),
              if (_connected) ...[
                SizedBox(width: 10.w),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text('Printing test page…',
                            style: GoogleFonts.poppins(fontSize: 13.sp)),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r)),
                        duration: const Duration(seconds: 2),
                      ));
                    },
                    icon: Icon(Icons.print_rounded, size: 18.sp),
                    label: Text('Test Print',
                        style: GoogleFonts.poppins(
                            fontSize: 13.sp, fontWeight: FontWeight.w600)),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 13.h),
                      side: BorderSide(color: AppColors.primary),
                      foregroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r)),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// TAX SETTINGS SHEET
// ═══════════════════════════════════════════════════════════════════════════════

class _TaxSettingsSheet extends StatefulWidget {
  const _TaxSettingsSheet();

  @override
  State<_TaxSettingsSheet> createState() => _TaxSettingsSheetState();
}

class _TaxSettingsSheetState extends State<_TaxSettingsSheet> {
  bool _vatEnabled = true;
  int _vatRate = 12;
  bool _inclusive = true;

  @override
  Widget build(BuildContext context) {
    return _Sheet(
      title: 'Tax Settings',
      icon: Icons.receipt_long_rounded,
      iconColor: AppColors.warning,
      child: Column(
        children: [
          // VAT toggle
          _settingsRow(
            label: 'Enable VAT',
            subtitle: 'Apply value-added tax on transactions',
            trailing: Switch(
              value: _vatEnabled,
              onChanged: (v) => setState(() => _vatEnabled = v),
              activeThumbColor: AppColors.primary,
            ),
          ),
          SizedBox(height: 12.h),
          // VAT rate
          AnimatedOpacity(
            opacity: _vatEnabled ? 1 : 0.4,
            duration: const Duration(milliseconds: 200),
            child: Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('VAT Rate',
                      style: GoogleFonts.poppins(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary)),
                  SizedBox(height: 12.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _rateBtn(Icons.remove_rounded,
                          () => setState(() {
                                if (_vatRate > 1) _vatRate--;
                              })),
                      SizedBox(width: 20.w),
                      Text('$_vatRate%',
                          style: GoogleFonts.poppins(
                              fontSize: 32.sp,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary)),
                      SizedBox(width: 20.w),
                      _rateBtn(Icons.add_rounded,
                          () => setState(() {
                                if (_vatRate < 30) _vatRate++;
                              })),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 12.h),
          // Tax inclusive/exclusive
          _settingsRow(
            label: 'VAT Inclusive',
            subtitle: _inclusive
                ? 'Price already includes VAT'
                : 'VAT added on top of price',
            trailing: Switch(
              value: _inclusive,
              onChanged: _vatEnabled ? (v) => setState(() => _inclusive = v) : null,
              activeThumbColor: AppColors.primary,
            ),
          ),
          SizedBox(height: 16.h),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text('Tax settings saved',
                      style: GoogleFonts.poppins(fontSize: 13.sp)),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r)),
                  duration: const Duration(seconds: 2),
                ));
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 14.h),
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r)),
              ),
              child: Text('Save Settings',
                  style: GoogleFonts.poppins(
                      fontSize: 14.sp, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _settingsRow(
      {required String label, required String subtitle, required Widget trailing}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: GoogleFonts.poppins(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary)),
                Text(subtitle,
                    style: GoogleFonts.poppins(
                        fontSize: 11.sp, color: AppColors.textSecondary)),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }

  Widget _rateBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: _vatEnabled ? onTap : null,
      child: Container(
        width: 40.w,
        height: 40.w,
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: AppColors.primary, size: 20.sp),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// RATE THE APP SHEET
// ═══════════════════════════════════════════════════════════════════════════════

class _RateAppSheet extends StatefulWidget {
  const _RateAppSheet();

  @override
  State<_RateAppSheet> createState() => _RateAppSheetState();
}

class _RateAppSheetState extends State<_RateAppSheet> {
  int _stars = 0;
  final _controller = TextEditingController();

  static const _labels = ['', 'Poor', 'Fair', 'Good', 'Great', 'Excellent'];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _Sheet(
      title: 'Rate the App',
      icon: Icons.star_rounded,
      iconColor: AppColors.accent,
      child: Column(
        children: [
          Text(
            'How would you rate\nSoleMate POS?',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
                fontSize: 15.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary),
          ),
          SizedBox(height: 20.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (i) {
              final filled = i < _stars;
              return GestureDetector(
                onTap: () => setState(() => _stars = i + 1),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6.w),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      filled ? Icons.star_rounded : Icons.star_outline_rounded,
                      key: ValueKey(filled),
                      color: filled ? const Color(0xFFF8C430) : AppColors.textHint,
                      size: 38.sp,
                    ),
                  ),
                ),
              );
            }),
          ),
          SizedBox(height: 8.h),
          AnimatedOpacity(
            opacity: _stars > 0 ? 1 : 0,
            duration: const Duration(milliseconds: 200),
            child: Text(
              _stars > 0 ? _labels[_stars] : '',
              style: GoogleFonts.poppins(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFFF8C430)),
            ),
          ),
          SizedBox(height: 16.h),
          TextField(
            controller: _controller,
            maxLines: 3,
            style: GoogleFonts.poppins(fontSize: 13.sp, color: AppColors.textPrimary),
            decoration: InputDecoration(
              hintText: 'Leave a comment (optional)',
              hintStyle:
                  GoogleFonts.poppins(fontSize: 13.sp, color: AppColors.textHint),
              filled: true,
              fillColor: AppColors.surfaceVariant,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(color: AppColors.primary, width: 1.5),
              ),
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            ),
          ),
          SizedBox(height: 16.h),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _stars == 0
                  ? null
                  : () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text('Thank you for your feedback! ($_stars★)',
                            style: GoogleFonts.poppins(fontSize: 13.sp)),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r)),
                        duration: const Duration(seconds: 3),
                        backgroundColor: AppColors.success,
                      ));
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                disabledBackgroundColor: AppColors.border,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 14.h),
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r)),
              ),
              child: Text('Submit Rating',
                  style: GoogleFonts.poppins(
                      fontSize: 14.sp, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// SHARED SHEET WRAPPER
// ═══════════════════════════════════════════════════════════════════════════════

class _Sheet extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color iconColor;
  final Widget child;

  const _Sheet({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.92,
      expand: false,
      builder: (_, controller) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
        ),
        child: Column(
          children: [
            // Handle
            Padding(
              padding: EdgeInsets.only(top: 12.h),
              child: Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
            ),
            // Header
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 0),
              child: Row(
                children: [
                  Container(
                    width: 40.w,
                    height: 40.w,
                    decoration: BoxDecoration(
                      color: iconColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Icon(icon, color: iconColor, size: 20.sp),
                  ),
                  SizedBox(width: 12.w),
                  Text(title,
                      style: GoogleFonts.poppins(
                          fontSize: 17.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary)),
                ],
              ),
            ),
            Divider(height: 24.h, indent: 20.w, endIndent: 20.w, color: AppColors.border),
            // Scrollable content
            Expanded(
              child: ListView(
                controller: controller,
                padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 32.h),
                children: [child],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
