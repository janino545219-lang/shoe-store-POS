import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AdminBottomNav extends StatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const AdminBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  State<AdminBottomNav> createState() => _AdminBottomNavState();
}

class _AdminBottomNavState extends State<AdminBottomNav>
    with TickerProviderStateMixin {
  static const _navDark = Color(0xFF1A1A2E);

  static const _items = [
    (icon: Icons.home_rounded,           label: 'Dashboard'),
    (icon: Icons.grid_view_rounded,      label: 'Products'),
    (icon: Icons.warehouse_rounded,      label: 'Inventory'),
    (icon: Icons.receipt_long_rounded,   label: 'Sales'),
    (icon: Icons.settings_rounded,       label: 'Settings'),
  ];

  late final List<AnimationController> _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = List.generate(_items.length, (i) {
      final c = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 320),
      );
      if (i == widget.currentIndex) c.value = 1.0;
      return c;
    });
  }

  @override
  void didUpdateWidget(covariant AdminBottomNav old) {
    super.didUpdateWidget(old);
    if (old.currentIndex != widget.currentIndex) {
      _ctrl[old.currentIndex].reverse();
      _ctrl[widget.currentIndex].forward();
    }
  }

  @override
  void dispose() {
    for (final c in _ctrl) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20.w, 6.h, 20.w, 14.h),
        child: Container(
          height: 64.h,
          decoration: BoxDecoration(
            color: _navDark,
            borderRadius: BorderRadius.circular(32.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.38),
                blurRadius: 28,
                spreadRadius: -2,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            children: List.generate(_items.length, (i) {
              return Expanded(
                child: GestureDetector(
                  onTap: () => widget.onTap(i),
                  behavior: HitTestBehavior.opaque,
                  child: _NavItem(
                    icon: _items[i].icon,
                    animation: _ctrl[i],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

// ── Animated nav item — extends AnimatedWidget so it rebuilds every frame ───

class _NavItem extends AnimatedWidget {
  final IconData icon;

  const _NavItem({
    required this.icon,
    required Animation<double> animation,
  }) : super(listenable: animation);

  static const _navDark = Color(0xFF1A1A2E);

  @override
  Widget build(BuildContext context) {
    final t = (listenable as Animation<double>).value;

    // easeOutBack gives a subtle bounce as the circle pops in
    final circleScale = Curves.easeOutBack.transform(t).clamp(0.0, 1.25);
    final iconColor = Color.lerp(Colors.white70, _navDark, t)!;

    return Center(
      child: SizedBox(
        width: 46.w,
        height: 46.w,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // White circle background — scales in/out
            Transform.scale(
              scale: circleScale,
              child: Container(
                width: 46.w,
                height: 46.w,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: t.clamp(0.0, 1.0)),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            // Icon — color animates from white to dark navy
            Icon(icon, color: iconColor, size: 22.sp),
          ],
        ),
      ),
    );
  }
}
