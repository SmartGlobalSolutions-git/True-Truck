import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:truetruck/constants/app_colors.dart';
import 'package:truetruck/services/translation_service.dart';
import 'package:truetruck/truck_owner/add_truck/truck_details_screen.dart';
import 'package:truetruck/truck_owner/home_sections/bookings_screen.dart';
import 'package:truetruck/truck_owner/home_sections/home_screen.dart';
import 'package:truetruck/truck_owner/home_sections/my_trucks_screen.dart';
import 'package:truetruck/truck_owner/home_sections/profile_screen.dart';

class OwnerBottomNav extends StatefulWidget {
  const OwnerBottomNav({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<OwnerBottomNav> createState() => _OwnerBottomNavState();
}

class _OwnerBottomNavState extends State<OwnerBottomNav> {
  late int _currentIndex;
  final ValueNotifier<int> _trucksRefreshNotifier = ValueNotifier<int>(0);

  static const List<_NavTabItem> _tabs = [
    _NavTabItem(
      label: 'Home',
      icon: 'assets/bottomnav/home.png',
      activeIcon: 'assets/bottomnav/home_active.png',
    ),
    _NavTabItem(
      label: 'Bookings',
      icon: 'assets/bottomnav/booking.png',
      activeIcon: 'assets/bottomnav/booking_active.png',
    ),
    _NavTabItem(
      label: 'My Trucks',
      icon: 'assets/bottomnav/trucks.png',
      activeIcon: 'assets/bottomnav/trucks_active.png',
    ),
    _NavTabItem(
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

  @override
  void dispose() {
    _trucksRefreshNotifier.dispose();
    super.dispose();
  }

  Future<void> _openAddTruck() async {
    await Navigator.of(context).push(
      PageRouteBuilder<void>(
        settings: const RouteSettings(name: 'truck_details'),
        pageBuilder: (context, animation, secondaryAnimation) =>
            const TruckDetailsScreen(),
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
    );
    _trucksRefreshNotifier.value++;
  }

  void _selectTab(int index) {
    if (_currentIndex != index) {
      setState(() => _currentIndex = index);
      if (index == 2) {
        _trucksRefreshNotifier.value++;
      }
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
          OwnerHomeScreen(
            onViewAllBookings: () => _selectTab(1),
            onViewAllTrucks: () => _selectTab(2),
            onAddTruckTap: _openAddTruck,
            refreshTrigger: _trucksRefreshNotifier,
          ),
          const OwnerBookingsScreen(),
          MyTrucksScreen(
            onAddTruckTap: _openAddTruck,
            refreshTrigger: _trucksRefreshNotifier,
          ),
          OwnerProfileScreen(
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
                  final _NavTabItem tab = _tabs[index];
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

class _NavTabItem {
  const _NavTabItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String label;
  final String icon;
  final String activeIcon;
}
