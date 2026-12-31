import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:truetruck/constants/app_colors.dart';
import 'package:truetruck/services/app_session.dart';
import 'package:truetruck/services/profile_api.dart';
import 'package:truetruck/services/translation_service.dart';
import 'package:truetruck/services/truck_api.dart';
import 'package:truetruck/truck_owner/add_truck/add_truck_models.dart';
import 'package:truetruck/truck_owner/add_truck/listing_summary_screen.dart';

class OwnerHomeScreen extends StatefulWidget {
  const OwnerHomeScreen({
    super.key,
    this.onViewAllBookings,
    this.onViewAllTrucks,
    this.onAddTruckTap,
    this.refreshTrigger,
  });

  final VoidCallback? onViewAllBookings;
  final VoidCallback? onViewAllTrucks;
  final VoidCallback? onAddTruckTap;
  final ValueListenable<int>? refreshTrigger;

  @override
  State<OwnerHomeScreen> createState() => _OwnerHomeScreenState();
}

class _OwnerHomeScreenState extends State<OwnerHomeScreen> {
  List<TruckItem> _trucks = const [];
  bool _isLoadingTrucks = true;

  @override
  void initState() {
    super.initState();
    widget.refreshTrigger?.addListener(_loadOwnerTrucks);
    _loadOwnerProfile();
    _loadOwnerTrucks();
  }

  @override
  void didUpdateWidget(covariant OwnerHomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshTrigger != widget.refreshTrigger) {
      oldWidget.refreshTrigger?.removeListener(_loadOwnerTrucks);
      widget.refreshTrigger?.addListener(_loadOwnerTrucks);
    }
  }

  @override
  void dispose() {
    widget.refreshTrigger?.removeListener(_loadOwnerTrucks);
    super.dispose();
  }

  Future<void> _loadOwnerProfile() async {
    if (AppSession.instance.userId == null) return;
    final ProfileApiResponse result = await ProfileApi.fetchProfile();
    if (!mounted || !result.success) return;
    setState(() {});
  }

  Future<void> _loadOwnerTrucks() async {
    if (AppSession.instance.userId == null) {
      if (mounted) setState(() => _isLoadingTrucks = false);
      return;
    }
    final TruckListApiResponse result = await TruckApi.fetchMyTrucks();
    if (!mounted) return;
    setState(() {
      if (result.success) {
        _trucks = result.trucks;
      }
      _isLoadingTrucks = false;
    });
  }

  void _showOwnerDetailsSheet() {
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
    final String ownerName = AppSession.instance.readDetail('full_name');
    final String companyName = AppSession.instance.readDetail('company_name');
    final String headerGreeting =
        companyName.isNotEmpty ? companyName : ownerName;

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
            _OwnerHomeAppBar(onMenuTap: _showOwnerDetailsSheet),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  16.w,
                  16.h,
                  16.w,
                  20.h + MediaQuery.paddingOf(context).bottom,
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
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            backgroundColor: AppColors.statNewBookingBg,
                            badgeColor: const Color(0xFFD4F4E2),
                            iconPath: 'assets/home_images/truck.png',
                            iconColor: const Color(0xFF15803D),
                            count: _trucks.length.toString(),
                            label: ts.tr('Total Trucks'),
                            onTap: widget.onViewAllTrucks,
                          ),
                        ),
                        SizedBox(width: 14.w),
                        Expanded(
                          child: _StatCard(
                            backgroundColor: AppColors.statRepliedBg,
                            badgeColor: const Color(0xFFE8DDFB),
                            iconPath: 'assets/home_images/calender.png',
                            iconColor: const Color(0xFF6D28D9),
                            count: '12',
                            label: ts.tr('Total Bookings'),
                            onTap: widget.onViewAllBookings,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    _AddTruckBanner(onTap: widget.onAddTruckTap),
                    SizedBox(height: 18.h),
                    _SectionHeader(
                      title: ts.tr('Recent Bookings'),
                      onViewAll: widget.onViewAllBookings,
                    ),
                    SizedBox(height: 10.h),
                    const _RecentBookingCard(),
                    SizedBox(height: 18.h),
                    _SectionHeader(
                      title: ts.tr('Your Trucks'),
                      onViewAll: widget.onViewAllTrucks,
                    ),
                    SizedBox(height: 10.h),
                    if (_isLoadingTrucks)
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 18.h),
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primaryColor,
                          ),
                        ),
                      )
                    else if (_trucks.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(16.w),
                        decoration: BoxDecoration(
                          color: AppColors.statTruckBg,
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                ts.tr(
                                  'No trucks listed yet. Add your truck to start getting enquiries.',
                                ),
                                style: GoogleFonts.poppins(
                                  fontSize: ts.fontSize(12.5).sp,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ..._trucks.take(2).map(
                            (truck) => Padding(
                              padding: EdgeInsets.only(bottom: 10.h),
                              child: _YourTruckCard(
                                truck: truck,
                                onViewTap: () {
                                  Navigator.of(context).push(
                                    PageRouteBuilder<void>(
                                      pageBuilder: (
                                        context,
                                        animation,
                                        secondaryAnimation,
                                      ) =>
                                          ListingSummaryScreen(
                                            listingData:
                                                TruckListingData.fromTruckItem(
                                              truck,
                                            ),
                                          ),
                                      transitionDuration: Duration.zero,
                                      reverseTransitionDuration: Duration.zero,
                                    ),
                                  );
                                },
                              ),
                            ),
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

class _OwnerHomeAppBar extends StatelessWidget {
  const _OwnerHomeAppBar({this.onMenuTap});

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

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.backgroundColor,
    required this.badgeColor,
    required this.iconPath,
    required this.iconColor,
    required this.count,
    required this.label,
    this.onTap,
  });

  final Color backgroundColor;
  final Color badgeColor;
  final String iconPath;
  final Color iconColor;
  final String count;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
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
            Text(
              count,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 20.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
                height: 1.1,
              ),
            ),
            SizedBox(height: 4.h),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.center,
              child: Text(
                label,
                maxLines: 1,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddTruckBanner extends StatelessWidget {
  const _AddTruckBanner({this.onTap});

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
                child: Icon(
                  Icons.add,
                  size: 24.sp,
                  color: AppColors.primaryColor,
                ),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      TranslationService.instance.tr('Add Your Truck'),
                      style: GoogleFonts.poppins(
                        fontSize: TranslationService.instance.fontSize(15).sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      TranslationService.instance.tr(
                        'List your truck and get enquiries',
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

class _RecentBookingCard extends StatelessWidget {
  const _RecentBookingCard();

  @override
  Widget build(BuildContext context) {
    return Container(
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
                        'Coimbatore',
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
                        color: AppColors.badgeNewBg,
                        borderRadius: BorderRadius.circular(14.r),
                        border: Border.all(
                          color: AppColors.badgeNewAccent,
                          width: 0.8,
                        ),
                      ),
                      child: Text(
                        TranslationService.instance.tr('New'),
                        style: GoogleFonts.poppins(
                          fontSize:
                              TranslationService.instance.fontSize(10.5).sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.badgeNewAccent,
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
                        '10 Ton Truck . Machinery',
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
                        fontSize: TranslationService.instance.fontSize(12).sp,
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
    );
  }
}

class _YourTruckCard extends StatelessWidget {
  const _YourTruckCard({
    required this.truck,
    required this.onViewTap,
  });

  final TruckItem truck;
  final VoidCallback onViewTap;

  @override
  Widget build(BuildContext context) {
    final String photoUrl = TruckApi.resolveUploadUrl(truck.photos);
    final String title = truck.truckName.isNotEmpty
        ? truck.truckName
        : (truck.truckType.isNotEmpty ? truck.truckType : 'Truck #${truck.id}');
    final String capacity = truck.formattedCapacity.isNotEmpty
        ? '${TranslationService.instance.tr('Capacity')} : ${truck.formattedCapacity}'
        : '${TranslationService.instance.tr('Capacity')} : N/A';

    return Material(
      color: AppColors.statTruckBg,
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(14.r),
        onTap: onViewTap,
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
                padding: photoUrl.isNotEmpty ? EdgeInsets.zero : EdgeInsets.all(4.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10.r),
                  child: photoUrl.isNotEmpty
                      ? Image.network(
                          photoUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Image.asset(
                            'assets/home_images/container.png',
                            fit: BoxFit.contain,
                          ),
                        )
                      : Image.asset(
                          'assets/home_images/container.png',
                          fit: BoxFit.contain,
                        ),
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
                            title,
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
                            color: truck.isPublished
                                ? const Color(0xFFD9F3E4)
                                : const Color(0xFFFFF4E5),
                            borderRadius: BorderRadius.circular(14.r),
                          ),
                          child: Text(
                            TranslationService.instance.tr(
                              truck.isPublished ? 'Active' : 'Draft',
                            ),
                            style: GoogleFonts.poppins(
                              fontSize:
                                  TranslationService.instance.fontSize(10.5).sp,
                              fontWeight: FontWeight.w600,
                              color: truck.isPublished
                                  ? const Color(0xFF1E9E5A)
                                  : const Color(0xFFB45309),
                            ),
                          ),
                        ),
                        SizedBox(width: 4.w),
                        Icon(
                          Icons.more_vert,
                          size: 18.sp,
                          color: AppColors.textPrimary,
                        ),
                      ],
                    ),
                    if (truck.registrationNumber.isNotEmpty) ...[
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
                          Text(
                            truck.registrationNumber,
                            style: GoogleFonts.poppins(
                              fontSize: 11.5.sp,
                              fontWeight: FontWeight.w400,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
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
                          TranslationService.instance.tr('View'),
                          style: GoogleFonts.poppins(
                            fontSize:
                                TranslationService.instance.fontSize(14).sp,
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
