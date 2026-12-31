import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:truetruck/constants/app_colors.dart';
import 'package:truetruck/services/app_session.dart';
import 'package:truetruck/services/profile_api.dart';
import 'package:truetruck/services/translation_service.dart';

class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({
    super.key,
    this.onFindTruckTap,
    this.onViewBookingsTap,
    this.onCategoryTap,
  });

  final VoidCallback? onFindTruckTap;
  final VoidCallback? onViewBookingsTap;
  final ValueChanged<String>? onCategoryTap;

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  static const List<_VehicleCategory> _categories = [
    _VehicleCategory(
      label: 'Mini Truck',
      capacity: 'Up to 2.5 Ton',
      imagePath: 'assets/home_images/lorry.png',
    ),
    _VehicleCategory(
      label: 'Container',
      capacity: '7 - 18 Ton',
      imagePath: 'assets/home_images/container.png',
    ),
    _VehicleCategory(
      label: 'Open Body',
      capacity: '5 - 15 Ton',
      imagePath: 'assets/home_images/lorry.png',
    ),
    _VehicleCategory(
      label: 'Trailer',
      capacity: '20+ Ton',
      imagePath: 'assets/home_images/container.png',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadCustomerProfile();
  }

  Future<void> _loadCustomerProfile() async {
    if (AppSession.instance.userId == null) return;
    final ProfileApiResponse result = await ProfileApi.fetchProfile();
    if (!mounted || !result.success) return;
    setState(() {});
  }

  void _showCustomerDetailsSheet() {
    final AppSession session = AppSession.instance;
    final String fullName = session.readDetail('full_name');
    final String companyName = session.readDetail('company_name');
    final String mobile = session.readDetail('mobile').isNotEmpty
        ? session.readDetail('mobile')
        : session.mobile;
    final String email = session.readDetail('email');
    final String district = session.readDetail('district');

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.all(20.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fullName.isNotEmpty
                      ? fullName
                      : (companyName.isNotEmpty ? companyName : 'True Truck'),
                  style: GoogleFonts.poppins(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryColor,
                  ),
                ),
                if (companyName.isNotEmpty && fullName.isNotEmpty) ...[
                  SizedBox(height: 4.h),
                  Text(
                    companyName,
                    style: GoogleFonts.poppins(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
                if (mobile.isNotEmpty) ...[
                  SizedBox(height: 8.h),
                  Text(
                    'Mobile: $mobile',
                    style: GoogleFonts.poppins(
                      fontSize: 13.sp,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
                if (email.isNotEmpty) ...[
                  SizedBox(height: 4.h),
                  Text(
                    'Email: $email',
                    style: GoogleFonts.poppins(
                      fontSize: 13.sp,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
                if (district.isNotEmpty) ...[
                  SizedBox(height: 4.h),
                  Text(
                    'Location: $district',
                    style: GoogleFonts.poppins(
                      fontSize: 13.sp,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final String fullName = AppSession.instance.readDetail('full_name');
    final String companyName = AppSession.instance.readDetail('company_name');
    final String headerGreeting =
        fullName.isNotEmpty ? fullName : companyName;

    return ListenableBuilder(
      listenable: TranslationService.instance,
      builder: (context, _) {
        final TranslationService ts = TranslationService.instance;
        return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            _CustomerHomeAppBar(onMenuTap: _showCustomerDetailsSheet),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  16.w,
                  16.h,
                  16.w,
                  96.h + MediaQuery.paddingOf(context).bottom,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (headerGreeting.isNotEmpty) ...[
                      Text(
                        '${ts.tr('Welcome')}, $headerGreeting',
                        style: GoogleFonts.poppins(
                          fontSize: ts.fontSize(15).sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryColor,
                        ),
                      ),
                      SizedBox(height: 10.h),
                    ],
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14.r),
                      child: Image.asset(
                        'assets/home_images/home_banner.png',
                        width: double.infinity,
                        fit: BoxFit.fitWidth,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    _FindTruckSearchBar(onTap: widget.onFindTruckTap),
                    SizedBox(height: 16.h),
                    Row(
                      children: [
                        Expanded(
                          child: _CustomerStatCard(
                            backgroundColor: AppColors.statNewBookingBg,
                            badgeColor: const Color(0xFFD4F4E2),
                            iconPath: 'assets/home_images/truck.png',
                            iconColor: const Color(0xFF15803D),
                            title: ts.tr('Truck List'),
                            subtitle: ts.tr('Browse verified trucks'),
                            onTap: widget.onFindTruckTap,
                          ),
                        ),
                        SizedBox(width: 14.w),
                        Expanded(
                          child: _CustomerStatCard(
                            backgroundColor: AppColors.statRepliedBg,
                            badgeColor: const Color(0xFFE8DDFB),
                            iconPath: 'assets/home_images/calender.png',
                            iconColor: const Color(0xFF6D28D9),
                            title: ts.tr('My Bookings'),
                            subtitle: ts.tr('Track your requests'),
                            onTap: widget.onViewBookingsTap,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    _BookTruckBanner(onTap: widget.onFindTruckTap),
                    SizedBox(height: 18.h),
                    _SectionHeader(
                      title: ts.tr('Browse by Truck Type'),
                      onViewAll: widget.onFindTruckTap,
                    ),
                    SizedBox(height: 10.h),
                    SizedBox(
                      height: 112.h,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _categories.length,
                        separatorBuilder: (_, _) => SizedBox(width: 12.w),
                        itemBuilder: (context, index) {
                          final _VehicleCategory category = _categories[index];
                          return _CategoryCard(
                            category: category,
                            onTap: () {
                              if (widget.onCategoryTap != null) {
                                widget.onCategoryTap!(category.label);
                              } else {
                                widget.onFindTruckTap?.call();
                              }
                            },
                          );
                        },
                      ),
                    ),
                    SizedBox(height: 18.h),
                    _SectionHeader(
                      title: ts.tr('Featured Trucks'),
                      onViewAll: widget.onFindTruckTap,
                    ),
                    SizedBox(height: 10.h),
                    _FeaturedTruckCard(
                      truckName: ts.tr('Container Truck'),
                      route: 'Coimbatore • Chennai',
                      capacity: '${ts.tr('Capacity')} : 18 Ton',
                      imagePath: 'assets/home_images/container.png',
                      onTap: widget.onFindTruckTap,
                    ),
                    SizedBox(height: 18.h),
                    _SectionHeader(
                      title: ts.tr('Recent Bookings'),
                      onViewAll: widget.onViewBookingsTap,
                    ),
                    SizedBox(height: 10.h),
                    _CustomerRecentBookingCard(
                      onTap: widget.onViewBookingsTap,
                    ),
                    SizedBox(height: 18.h),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14.r),
                      child: Image.asset(
                        'assets/home_images/refer_banner.png',
                        width: double.infinity,
                        fit: BoxFit.fitWidth,
                      ),
                    ),
                  ],
                ),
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

class _CustomerHomeAppBar extends StatelessWidget {
  const _CustomerHomeAppBar({this.onMenuTap});

  final VoidCallback? onMenuTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.appBarBackground,
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadowColor,
            offset: Offset(0, 4),
            blurRadius: 4,
            spreadRadius: 0,
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
          child: Row(
            children: [
              GestureDetector(
                onTap: onMenuTap,
                child: Icon(
                  Icons.menu,
                  size: 26.sp,
                  color: AppColors.primaryColor,
                ),
              ),
              SizedBox(width: 10.w),
              Image.asset(
                'assets/home_images/tt.png',
                height: 28.h,
                fit: BoxFit.contain,
              ),
              SizedBox(width: 6.w),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: 'True ',
                      style: GoogleFonts.poppins(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.brandDarkBlue,
                      ),
                    ),
                    TextSpan(
                      text: 'Truck',
                      style: GoogleFonts.poppins(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.brandBrightBlue,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Container(
                width: 38.w,
                height: 38.w,
                decoration: const BoxDecoration(
                  color: AppColors.primaryColor,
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
        ),
      ),
    );
  }
}

class _FindTruckSearchBar extends StatelessWidget {
  const _FindTruckSearchBar({this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF5F7FB),
      borderRadius: BorderRadius.circular(12.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(12.r),
        onTap: onTap,
        child: Container(
          height: 48.h,
          padding: EdgeInsets.symmetric(horizontal: 14.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: AppColors.legalCardBorder, width: 1),
          ),
          child: Row(
            children: [
              Icon(
                Icons.search,
                size: 20.sp,
                color: AppColors.primaryColor,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  TranslationService.instance.tr(
                    'Search trucks by route, load or type...',
                  ),
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: TranslationService.instance.fontSize(13).sp,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
              Icon(
                Icons.tune,
                size: 18.sp,
                color: AppColors.primaryColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CustomerStatCard extends StatelessWidget {
  const _CustomerStatCard({
    required this.backgroundColor,
    required this.badgeColor,
    required this.iconPath,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  final Color backgroundColor;
  final Color badgeColor;
  final String iconPath;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: const [
            BoxShadow(
              color: AppColors.cardShadowColor,
              offset: Offset(0, 4),
              blurRadius: 4,
              spreadRadius: 0,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: badgeColor,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Image.asset(
                iconPath,
                width: 22.w,
                height: 22.w,
                color: iconColor,
                fit: BoxFit.contain,
              ),
            ),
            SizedBox(height: 10.h),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                title,
                maxLines: 1,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            SizedBox(height: 2.h),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                subtitle,
                maxLines: 1,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookTruckBanner extends StatelessWidget {
  const _BookTruckBanner({this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primaryColor,
      borderRadius: BorderRadius.circular(12.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(12.r),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
          child: Row(
            children: [
              Container(
                width: 38.w,
                height: 38.w,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Image.asset(
                  'assets/home_images/truck.png',
                  width: 20.w,
                  height: 20.w,
                  color: AppColors.primaryColor,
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
                      TranslationService.instance.tr('Book a Truck'),
                      style: GoogleFonts.poppins(
                        fontSize: TranslationService.instance.fontSize(15).sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      TranslationService.instance.tr(
                        'Find available trucks for your cargo',
                      ),
                      style: GoogleFonts.poppins(
                        fontSize: TranslationService.instance.fontSize(11.5).sp,
                        fontWeight: FontWeight.w400,
                        color: Colors.white.withValues(alpha: 0.92),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward,
                size: 22.sp,
                color: Colors.white,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    this.onViewAll,
  });

  final String title;
  final VoidCallback? onViewAll;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        GestureDetector(
          onTap: onViewAll,
          child: Text(
            TranslationService.instance.tr('View All'),
            style: GoogleFonts.poppins(
              fontSize: TranslationService.instance.fontSize(13).sp,
              fontWeight: FontWeight.w500,
              color: AppColors.brandBrightBlue,
              decoration: TextDecoration.underline,
              decorationColor: AppColors.brandBrightBlue,
            ),
          ),
        ),
      ],
    );
  }
}

class _VehicleCategory {
  const _VehicleCategory({
    required this.label,
    required this.capacity,
    required this.imagePath,
  });

  final String label;
  final String capacity;
  final String imagePath;
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.category,
    required this.onTap,
  });

  final _VehicleCategory category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.legalIntroBg,
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(14.r),
        onTap: onTap,
        child: Container(
          width: 112.w,
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: AppColors.legalCardBorder, width: 1),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                category.imagePath,
                width: 48.w,
                height: 36.h,
                fit: BoxFit.contain,
              ),
              SizedBox(height: 8.h),
              Text(
                category.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryColor,
                ),
              ),
              Text(
                category.capacity,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 10.5.sp,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeaturedTruckCard extends StatelessWidget {
  const _FeaturedTruckCard({
    required this.truckName,
    required this.route,
    required this.capacity,
    required this.imagePath,
    this.onTap,
  });

  final String truckName;
  final String route;
  final String capacity;
  final String imagePath;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.statTruckBg,
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(14.r),
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14.r),
            boxShadow: const [
              BoxShadow(
                color: AppColors.cardShadowColor,
                offset: Offset(0, 2),
                blurRadius: 4,
                spreadRadius: 0,
              ),
            ],
            color: AppColors.statTruckBg,
          ),
          child: Row(
            children: [
              Container(
                width: 82.w,
                height: 66.h,
                padding: EdgeInsets.all(4.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Image.asset(
                  imagePath,
                  fit: BoxFit.contain,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            truckName,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 14.5.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10.w,
                            vertical: 2.h,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFD9F3E4),
                            borderRadius: BorderRadius.circular(14.r),
                          ),
                          child: Text(
                            TranslationService.instance.tr('Available'),
                            style: GoogleFonts.poppins(
                              fontSize:
                                  TranslationService.instance.fontSize(10.5).sp,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF1E9E5A),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 4.h),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 14.sp,
                          color: AppColors.primaryColor,
                        ),
                        SizedBox(width: 5.w),
                        Expanded(
                          child: Text(
                            route,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 11.5.sp,
                              fontWeight: FontWeight.w400,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 4.h),
                    Row(
                      children: [
                        Image.asset(
                          'assets/home_images/bag.png',
                          width: 13.w,
                          height: 13.w,
                          color: AppColors.primaryColor,
                          fit: BoxFit.contain,
                        ),
                        SizedBox(width: 6.w),
                        Expanded(
                          child: Text(
                            capacity,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 11.5.sp,
                              fontWeight: FontWeight.w400,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        Text(
                          '${TranslationService.instance.tr('Book')} →',
                          style: GoogleFonts.poppins(
                            fontSize:
                                TranslationService.instance.fontSize(13).sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CustomerRecentBookingCard extends StatelessWidget {
  const _CustomerRecentBookingCard({this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(14.r),
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14.r),
            boxShadow: const [
              BoxShadow(
                color: AppColors.cardShadowColor,
                offset: Offset(0, 2),
                blurRadius: 4,
                spreadRadius: 0,
              ),
            ],
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10.r),
                child: Image.asset(
                  'assets/home_images/lorry.png',
                  width: 84.w,
                  height: 64.h,
                  fit: BoxFit.contain,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Coimbatore → Chennai',
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10.w,
                            vertical: 2.h,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEDF2F9),
                            borderRadius: BorderRadius.circular(14.r),
                            border: Border.all(
                              color: AppColors.primaryColor,
                              width: 0.8,
                            ),
                          ),
                          child: Text(
                            TranslationService.instance.tr('Requested'),
                            style: GoogleFonts.poppins(
                              fontSize:
                                  TranslationService.instance.fontSize(10.5).sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primaryColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 4.h),
                    Row(
                      children: [
                        Image.asset(
                          'assets/home_images/truck_border.png',
                          width: 14.w,
                          height: 14.w,
                          color: AppColors.primaryColor,
                          fit: BoxFit.contain,
                        ),
                        SizedBox(width: 6.w),
                        Expanded(
                          child: Text(
                            '10 Ton Truck • Machinery',
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 11.5.sp,
                              fontWeight: FontWeight.w400,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 4.h),
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 13.sp,
                          color: AppColors.primaryColor,
                        ),
                        SizedBox(width: 6.w),
                        Expanded(
                          child: Text(
                            'Today, 10:30 AM',
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w400,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        Text(
                          '${TranslationService.instance.tr('View Booking')} →',
                          style: GoogleFonts.poppins(
                            fontSize:
                                TranslationService.instance.fontSize(12).sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.viewBookingCyan,
                            decoration: TextDecoration.underline,
                            decorationColor: AppColors.viewBookingCyan,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
