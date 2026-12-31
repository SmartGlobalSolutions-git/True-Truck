import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:truetruck/constants/app_colors.dart';
import 'package:truetruck/customer/home_sections/home_screen.dart';
import 'package:truetruck/customer/home_sections/profile_screen.dart';
import 'package:truetruck/services/translation_service.dart';

class CustomerBottomNav extends StatefulWidget {
  const CustomerBottomNav({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<CustomerBottomNav> createState() => _CustomerBottomNavState();
}

class _CustomerBottomNavState extends State<CustomerBottomNav> {
  late int _currentIndex;

  static const List<_CustomerNavTabItem> _tabs = [
    _CustomerNavTabItem(
      label: 'Home',
      icon: 'assets/bottomnav/home.png',
      activeIcon: 'assets/bottomnav/home_active.png',
    ),
    _CustomerNavTabItem(
      label: 'Truck List',
      icon: 'assets/bottomnav/trucks.png',
      activeIcon: 'assets/bottomnav/trucks_active.png',
    ),
    _CustomerNavTabItem(
      label: 'My Bookings',
      icon: 'assets/bottomnav/booking.png',
      activeIcon: 'assets/bottomnav/booking_active.png',
    ),
    _CustomerNavTabItem(
      label: 'Profile',
      icon: 'assets/bottomnav/profile.png',
      activeIcon: 'assets/bottomnav/profile_active.png',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _selectTab(int index) {
    if (_currentIndex != index) {
      setState(() => _currentIndex = index);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: Colors.transparent,
      body: IndexedStack(
        index: _currentIndex,
        children: [
          CustomerHomeScreen(
            onFindTruckTap: () => _selectTab(1),
            onViewBookingsTap: () => _selectTab(2),
            onCategoryTap: (_) => _selectTab(1),
          ),
          const _CustomerTabPlaceholder(title: 'Truck List'),
          const _CustomerTabPlaceholder(title: 'My Bookings'),
          CustomerAccountProfileScreen(
            onBack: () => _selectTab(0),
          ),
        ],
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: TranslationService.instance,
        builder: (context, _) {
          return SafeArea(
            top: false,
            child: Container(
              margin: EdgeInsets.fromLTRB(20.w, 0, 20.w, 10.h),
              padding: EdgeInsets.fromLTRB(8.w, 5.h, 8.w, 4.h),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30.r),
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.cardShadowColor,
                    offset: Offset(0, 2),
                    blurRadius: 6,
                    spreadRadius: 0,
                  ),
                ],
              ),
              child: Row(
                children: List.generate(_tabs.length, (index) {
                  final _CustomerNavTabItem tab = _tabs[index];
                  final bool isActive = index == _currentIndex;
                  return Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20.r),
                      onTap: () => _selectTab(index),
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 4.h),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Image.asset(
                              isActive ? tab.activeIcon : tab.icon,
                              width: 22.w,
                              height: 22.w,
                              fit: BoxFit.contain,
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              TranslationService.instance.tr(tab.label),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                fontSize: TranslationService.instance
                                    .fontSize(12)
                                    .sp,
                                fontWeight:
                                    isActive ? FontWeight.w600 : FontWeight.w500,
                                color: isActive
                                    ? AppColors.primaryColor
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CustomerNavTabItem {
  const _CustomerNavTabItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String label;
  final String icon;
  final String activeIcon;
}

class _CustomerTabPlaceholder extends StatelessWidget {
  const _CustomerTabPlaceholder({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: TranslationService.instance,
      builder: (context, _) {
        final TranslationService ts = TranslationService.instance;
        return ColoredBox(
          color: Colors.white,
          child: Center(
            child: Text(
              ts.tr(title),
              style: GoogleFonts.poppins(
                fontSize: ts.fontSize(20).sp,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryColor,
              ),
            ),
          ),
        );
      },
    );
  }
}
