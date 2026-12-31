import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:truetruck/constants/app_colors.dart';
import 'package:truetruck/services/translation_service.dart';

enum BookingFilter { all, isNew, responded }

class OwnerBookingsScreen extends StatefulWidget {
  const OwnerBookingsScreen({super.key, this.onBookingTap});

  final ValueChanged<OwnerBookingItem>? onBookingTap;

  @override
  State<OwnerBookingsScreen> createState() => _OwnerBookingsScreenState();
}

class _OwnerBookingsScreenState extends State<OwnerBookingsScreen> {
  final TextEditingController _searchController = TextEditingController();
  BookingFilter _selectedFilter = BookingFilter.all;
  String _searchQuery = '';

  static const List<OwnerBookingItem> _bookings = [
    OwnerBookingItem(
      truckName: 'Container Truck',
      location: 'Coimbatore',
      registrationNumber: 'TN 38 AB 1234',
      imagePath: 'assets/home_images/container.png',
      isNew: true,
    ),
    OwnerBookingItem(
      truckName: 'Dump Truck',
      location: 'Coimbatore',
      registrationNumber: 'TN 38 CD 5678',
      imagePath: 'assets/home_images/lorry.png',
      isNew: true,
    ),
    OwnerBookingItem(
      truckName: 'Open Body Truck',
      location: 'Coimbatore',
      registrationNumber: 'TN 38 EF 9012',
      imagePath: 'assets/home_images/container.png',
      isNew: false,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      final String query = _searchController.text.trim();
      if (query != _searchQuery) {
        setState(() => _searchQuery = query);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<OwnerBookingItem> get _filteredBookings {
    return _bookings.where((item) {
      final bool matchesFilter = switch (_selectedFilter) {
        BookingFilter.all => true,
        BookingFilter.isNew => item.isNew,
        BookingFilter.responded => !item.isNew,
      };
      if (!matchesFilter) return false;
      if (_searchQuery.isEmpty) return true;

      final String q = _searchQuery.toLowerCase();
      return item.truckName.toLowerCase().contains(q) ||
          item.location.toLowerCase().contains(q) ||
          item.registrationNumber.toLowerCase().contains(q);
    }).toList();
  }

  int get _newCount => _bookings.where((b) => b.isNew).length;
  int get _respondedCount => _bookings.where((b) => !b.isNew).length;

  @override
  Widget build(BuildContext context) {
    final List<OwnerBookingItem> items = _filteredBookings;

    return ListenableBuilder(
      listenable: TranslationService.instance,
      builder: (context, _) {
        final TranslationService ts = TranslationService.instance;
        return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F7FB),
        body: Column(
          children: [
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.primaryColor,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(24.r),
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 18.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Image.asset(
                                      'assets/home_images/truck_border.png',
                                      width: 14.w,
                                      height: 14.w,
                                      color: Colors.white,
                                      fit: BoxFit.contain,
                                    ),
                                    SizedBox(width: 6.w),
                                    Text(
                                      'True Truck',
                                      style: GoogleFonts.poppins(
                                        fontSize: 12.sp,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.white
                                            .withValues(alpha: 0.92),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 2.h),
                                Text(
                                  ts.tr('Bookings'),
                                  style: GoogleFonts.poppins(
                                    fontSize: ts.fontSize(24).sp,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 42.w,
                            height: 42.w,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Image.asset(
                              'assets/home_images/notification.png',
                              width: 20.w,
                              height: 20.w,
                              color: Colors.white,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16.h),
                      Container(
                        height: 46.h,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                        padding: EdgeInsets.symmetric(horizontal: 14.w),
                        child: Row(
                          children: [
                            Icon(
                              Icons.search,
                              size: 20.sp,
                              color: AppColors.textMuted,
                            ),
                            SizedBox(width: 10.w),
                            Expanded(
                              child: TextField(
                                controller: _searchController,
                                style: GoogleFonts.poppins(
                                  fontSize: 13.5.sp,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textPrimary,
                                ),
                                decoration: InputDecoration(
                                  hintText: ts.tr(
                                    'Search vehicle, location or number',
                                  ),
                                  hintStyle: GoogleFonts.poppins(
                                    fontSize: ts.fontSize(13).sp,
                                    fontWeight: FontWeight.w400,
                                    color: AppColors.textMuted,
                                  ),
                                  border: InputBorder.none,
                                  isCollapsed: true,
                                ),
                              ),
                            ),
                            if (_searchQuery.isNotEmpty)
                              GestureDetector(
                                onTap: _searchController.clear,
                                child: Icon(
                                  Icons.close,
                                  size: 18.sp,
                                  color: AppColors.textMuted,
                                ),
                              ),
                          ],
                        ),
                      ),
                      SizedBox(height: 14.h),
                      Container(
                        padding: EdgeInsets.all(4.w),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _FilterTabButton(
                                label: '${ts.tr('All')} (${_bookings.length})',
                                isSelected:
                                    _selectedFilter == BookingFilter.all,
                                onTap: () => setState(
                                  () => _selectedFilter = BookingFilter.all,
                                ),
                              ),
                            ),
                            Expanded(
                              child: _FilterTabButton(
                                label: '${ts.tr('New')} ($_newCount)',
                                isSelected:
                                    _selectedFilter == BookingFilter.isNew,
                                onTap: () => setState(
                                  () => _selectedFilter = BookingFilter.isNew,
                                ),
                              ),
                            ),
                            Expanded(
                              child: _FilterTabButton(
                                label:
                                    '${ts.tr('Responded')} ($_respondedCount)',
                                isSelected:
                                    _selectedFilter == BookingFilter.responded,
                                onTap: () => setState(
                                  () => _selectedFilter =
                                      BookingFilter.responded,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: items.isEmpty
                  ? Center(
                      child: Text(
                        ts.tr('No bookings found'),
                        style: GoogleFonts.poppins(
                          fontSize: ts.fontSize(14).sp,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textMuted,
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: EdgeInsets.fromLTRB(
                        16.w,
                        16.h,
                        16.w,
                        20.h + MediaQuery.paddingOf(context).bottom,
                      ),
                      itemCount: items.length,
                      separatorBuilder: (_, _) => SizedBox(height: 14.h),
                      itemBuilder: (context, index) {
                        final OwnerBookingItem item = items[index];
                        return _BookingCard(
                          item: item,
                          onTap: () => widget.onBookingTap?.call(item),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
        );
      },
    );
  }
}

class OwnerBookingItem {
  const OwnerBookingItem({
    required this.truckName,
    required this.location,
    required this.registrationNumber,
    required this.imagePath,
    required this.isNew,
  });

  final String truckName;
  final String location;
  final String registrationNumber;
  final String imagePath;
  final bool isNew;
}

class _FilterTabButton extends StatelessWidget {
  const _FilterTabButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(vertical: 9.h, horizontal: 6.w),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(11.r),
        ),
        alignment: Alignment.center,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            maxLines: 1,
            style: GoogleFonts.poppins(
              fontSize: TranslationService.instance.fontSize(12.5).sp,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              color: isSelected ? AppColors.primaryColor : Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({
    required this.item,
    required this.onTap,
  });

  final OwnerBookingItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16.r),
      elevation: 0,
      child: InkWell(
        borderRadius: BorderRadius.circular(16.r),
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
            color: Colors.white,
          ),
          child: Row(
            children: [
              Container(
                width: 90.w,
                height: 86.h,
                padding: EdgeInsets.all(6.w),
                decoration: BoxDecoration(
                  color: const Color(0xFFE7ECF2),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Image.asset(
                  item.imagePath,
                  fit: BoxFit.contain,
                ),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.truckName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryColor,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 15.sp,
                          color: AppColors.textMuted,
                        ),
                        SizedBox(width: 4.w),
                        Expanded(
                          child: Text(
                            item.location,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w400,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8.h),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 3.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(
                          color: const Color(0xFFD0D5DD),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        item.registrationNumber,
                        style: GoogleFonts.poppins(
                          fontSize: 11.5.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 10.w),
              Container(
                width: 40.w,
                height: 40.w,
                decoration: const BoxDecoration(
                  color: AppColors.primaryColor,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.arrow_forward,
                  size: 20.sp,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
