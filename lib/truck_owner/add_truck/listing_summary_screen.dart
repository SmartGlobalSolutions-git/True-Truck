import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:truetruck/constants/app_colors.dart';
import 'package:truetruck/services/translation_service.dart';
import 'package:truetruck/services/truck_api.dart';
import 'package:truetruck/truck_owner/add_truck/add_truck_models.dart';
import 'package:truetruck/truck_owner/add_truck/add_truck_widgets.dart';
import 'package:truetruck/truck_owner/add_truck/truck_details_screen.dart';
import 'package:truetruck/widgets/platform_image.dart';

class ListingSummaryScreen extends StatelessWidget {
  const ListingSummaryScreen({super.key, required this.listingData});

  final TruckListingData listingData;

  static const Color _summaryBackground = Color(0xFFF0F4FA);
  static const Color _publishedBg = Color(0xFFE7F6EC);
  static const Color _publishedBorder = Color(0x33156E32);
  static const Color _publishedText = Color(0xFF156E32);
  static const Color _labelColor = Color(0xFF444651);

  String _availabilityLabel() {
    if (listingData.availableNow) return 'Available Now';
    final DateTime? date = listingData.availableFromDate;
    if (date == null) return 'Available from Date';
    return '${date.day}/${date.month}/${date.year}';
  }

  String _loadTypeIcon(String type) {
    switch (type) {
      case 'Bulk':
        return 'assets/add_truck/three_cube.png';
      case 'Refrigerated':
        return 'assets/add_truck/freeze.png';
      case 'Hazardous':
        return 'assets/add_truck/danger.png';
      default:
        return 'assets/add_truck/cube.png';
    }
  }

  @override
  Widget build(BuildContext context) {
    final String truckName = listingData.truckName.isNotEmpty
        ? listingData.truckName
        : 'Tata LPT 1918';
    final String truckType = listingData.truckType ?? 'Container Truck';
    final String capacity = listingData.loadCapacity.isNotEmpty
        ? '${listingData.loadCapacity} ${listingData.loadUnit}'
        : '18 Ton';
    final String rcNumber = listingData.registrationNumber.isNotEmpty
        ? listingData.registrationNumber
        : 'TN 38 AB 1234';
    final String bodyType = listingData.bodyType ?? 'Closed Container';
    final String serviceLocation =
        listingData.serviceLocation ?? 'Coimbatore, TN';
    final String description = listingData.description.isNotEmpty
        ? listingData.description
        : 'GPS-enabled 20 ft closed container with hydraulic tail lift and experienced highway driver.';
    final String tripType = listingData.tripType ?? 'One-Way & Round';
    final String routePreference = listingData.routePreference.isNotEmpty
        ? listingData.routePreference
        : 'Chennai - Bangalore, Coimbatore - Kochi';
    final String otherDetails = listingData.otherDetails.isNotEmpty
        ? listingData.otherDetails
        : 'Tarpaulin cover, 24/7 GPS tracking, and loading/unloading support available.';
    final int photoCount = listingData.photoPaths.isNotEmpty
        ? listingData.photoPaths.length
        : ((listingData.remotePhotoUrl?.isNotEmpty ?? false) ? 1 : 0);
    final String listingCode = listingData.truckId != null
        ? '#TT-${listingData.truckId}'
        : '#TT-NEW';
    final bool isPublished = listingData.published == 1;
    final String remotePhotoUrl =
        TruckApi.resolveUploadUrl(listingData.remotePhotoUrl ?? '');

    return ListenableBuilder(
      listenable: TranslationService.instance,
      builder: (context, _) {
        final TranslationService ts = TranslationService.instance;
        return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: _summaryBackground,
        body: Column(
          children: [
            AddTruckAppBar(
              title: 'Listing Summary',
              showBottomBorder: true,
              trailing: Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: _publishedBg,
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7.w,
                      height: 7.w,
                      decoration: const BoxDecoration(
                        color: _publishedText,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 5.w),
                    Text(
                      ts.tr(isPublished ? 'Published' : 'Draft'),
                      style: GoogleFonts.poppins(
                        fontSize: ts.fontSize(11.5).sp,
                        fontWeight: FontWeight.w600,
                        color: _publishedText,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 20.h),
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 14.h,
                      ),
                      decoration: BoxDecoration(
                        color: _publishedBg,
                        borderRadius: BorderRadius.circular(14.r),
                        border: Border.all(color: _publishedBorder, width: 1),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.check_circle,
                            size: 24.sp,
                            color: _publishedText,
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  ts.tr('New Truck Listing Published'),
                                  style: GoogleFonts.poppins(
                                    fontSize: ts.fontSize(14).sp,
                                    fontWeight: FontWeight.w600,
                                    color: _publishedText,
                                  ),
                                ),
                                SizedBox(height: 3.h),
                                Text(
                                  isPublished
                                      ? '${ts.tr('Your truck is now visible to shippers')} • ${ts.tr('Listing')} $listingCode'
                                      : '${ts.tr('Listing saved as draft')} • ${ts.tr('Listing')} $listingCode',
                                  style: GoogleFonts.poppins(
                                    fontSize: ts.fontSize(11.5).sp,
                                    fontWeight: FontWeight.w400,
                                    color: _publishedText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 14.h),
                    _SummaryCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                ts.tr('Truck Details'),
                                style: GoogleFonts.poppins(
                                  fontSize: ts.fontSize(14).sp,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primaryColor,
                                ),
                              ),
                              Row(
                                children: [
                                  Icon(
                                    Icons.verified,
                                    size: 15.sp,
                                    color: _publishedText,
                                  ),
                                  SizedBox(width: 4.w),
                                  Text(
                                    '$photoCount ${ts.tr(photoCount == 1 ? 'Photo' : 'Photos')}',
                                    style: GoogleFonts.poppins(
                                      fontSize: ts.fontSize(11.5).sp,
                                      fontWeight: FontWeight.w600,
                                      color: _publishedText,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          SizedBox(height: 12.h),
                          Row(
                            children: [
                              Container(
                                width: 82.w,
                                height: 68.h,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF3F6FA),
                                  borderRadius: BorderRadius.circular(10.r),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(10.r),
                                  child: listingData.photoPaths.isNotEmpty
                                      ? PlatformImage(
                                          path: listingData.photoPaths.first,
                                          fit: BoxFit.cover,
                                        )
                                      : remotePhotoUrl.isNotEmpty
                                          ? Image.network(
                                              remotePhotoUrl,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, _, _) =>
                                                  Image.asset(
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
                              SizedBox(width: 14.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      truckName,
                                      style: GoogleFonts.poppins(
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.primaryColor,
                                      ),
                                    ),
                                    SizedBox(height: 2.h),
                                    Text(
                                      '$truckType • $capacity',
                                      style: GoogleFonts.poppins(
                                        fontSize: 12.sp,
                                        fontWeight: FontWeight.w400,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    SizedBox(height: 3.h),
                                    Text(
                                      rcNumber,
                                      style: GoogleFonts.poppins(
                                        fontSize: 11.5.sp,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.primaryColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12.h),
                          const Divider(height: 1, color: Color(0xFFE8EAF2)),
                          SizedBox(height: 12.h),
                          Row(
                            children: [
                              Expanded(
                                child: _SummaryKeyValue(
                                  label: 'Body Type',
                                  value: bodyType,
                                ),
                              ),
                              Expanded(
                                child: _SummaryKeyValue(
                                  label: 'Service Location',
                                  value: serviceLocation,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12.h),
                          const Divider(height: 1, color: Color(0xFFE8EAF2)),
                          SizedBox(height: 12.h),
                          Text(
                            ts.tr('About / Description'),
                            style: GoogleFonts.poppins(
                              fontSize: ts.fontSize(12).sp,
                              fontWeight: FontWeight.w600,
                              color: _labelColor,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            description,
                            style: GoogleFonts.poppins(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w400,
                              color: AppColors.primaryColor,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 14.h),
                    _SummaryCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ts.tr('Availability & Route Preferences'),
                            style: GoogleFonts.poppins(
                              fontSize: ts.fontSize(14).sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primaryColor,
                            ),
                          ),
                          SizedBox(height: 12.h),
                          Row(
                            children: [
                              Expanded(
                                child: _SummaryKeyValue(
                                  label: 'Availability',
                                  value: ts.tr(_availabilityLabel()),
                                  valueColor: AppColors.brandBrightBlue,
                                ),
                              ),
                              Expanded(
                                child: _SummaryKeyValue(
                                  label: 'Trip Type',
                                  value: tripType,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12.h),
                          Text(
                            ts.tr('Preferred Load Type'),
                            style: GoogleFonts.poppins(
                              fontSize: ts.fontSize(12).sp,
                              fontWeight: FontWeight.w600,
                              color: _labelColor,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Wrap(
                            spacing: 8.w,
                            runSpacing: 8.h,
                            children:
                                listingData.preferredLoadTypes.map((loadType) {
                              return Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 10.w,
                                  vertical: 6.h,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF3F6FA),
                                  borderRadius: BorderRadius.circular(8.r),
                                  border: Border.all(
                                    color: loadType == 'General'
                                        ? AppColors.brandBrightBlue
                                        : const Color(0xFFD5D9E4),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Image.asset(
                                      _loadTypeIcon(loadType),
                                      width: 14.w,
                                      height: 14.w,
                                      color: AppColors.primaryColor,
                                      fit: BoxFit.contain,
                                    ),
                                    SizedBox(width: 6.w),
                                    Text(
                                      loadType,
                                      style: GoogleFonts.poppins(
                                        fontSize: 11.5.sp,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.primaryColor,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                          SizedBox(height: 12.h),
                          const Divider(height: 1, color: Color(0xFFE8EAF2)),
                          SizedBox(height: 12.h),
                          Text(
                            ts.tr('Route Preference'),
                            style: GoogleFonts.poppins(
                              fontSize: ts.fontSize(12).sp,
                              fontWeight: FontWeight.w600,
                              color: _labelColor,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.alt_route,
                                size: 15.sp,
                                color: AppColors.brandBrightBlue,
                              ),
                              SizedBox(width: 6.w),
                              Expanded(
                                child: Text(
                                  routePreference,
                                  style: GoogleFonts.poppins(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w400,
                                    color: AppColors.primaryColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12.h),
                          const Divider(height: 1, color: Color(0xFFE8EAF2)),
                          SizedBox(height: 12.h),
                          Text(
                            ts.tr('Other Details'),
                            style: GoogleFonts.poppins(
                              fontSize: ts.fontSize(12).sp,
                              fontWeight: FontWeight.w600,
                              color: _labelColor,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            otherDetails,
                            style: GoogleFonts.poppins(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w400,
                              color: AppColors.primaryColor,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 14.h),
                    _SummaryCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ts.tr('Uploaded Documents'),
                            style: GoogleFonts.poppins(
                              fontSize: ts.fontSize(14).sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primaryColor,
                            ),
                          ),
                          SizedBox(height: 12.h),
                          _DocumentStatusRow(
                            title: 'Vehicle RC (Registration Certificate)',
                            isUploaded: listingData.rcDocPath != null ||
                                listingData.rcDocBytes != null ||
                                (listingData.remoteRcDocUrl?.isNotEmpty ??
                                    false),
                          ),
                          SizedBox(height: 10.h),
                          const Divider(height: 1, color: Color(0xFFE8EAF2)),
                          SizedBox(height: 10.h),
                          _DocumentStatusRow(
                            title: 'Permit (All India / Tamil Nadu)',
                            isUploaded: listingData.permitDocPath != null ||
                                listingData.permitDocBytes != null ||
                                (listingData.remotePermitDocUrl?.isNotEmpty ??
                                    false),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              color: Colors.white,
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 46.h,
                        child: OutlinedButton(
                          onPressed: () {
                            bool hasTruckDetailsRoute = false;
                            Navigator.of(context).popUntil((route) {
                              if (route.settings.name == 'truck_details') {
                                hasTruckDetailsRoute = true;
                                return true;
                              }
                              return route.isFirst;
                            });
                            if (!hasTruckDetailsRoute && context.mounted) {
                              Navigator.of(context).push(
                                PageRouteBuilder<void>(
                                  settings: const RouteSettings(
                                    name: 'truck_details',
                                  ),
                                  pageBuilder: (
                                    context,
                                    animation,
                                    secondaryAnimation,
                                  ) =>
                                      TruckDetailsScreen(
                                        listingData: listingData,
                                      ),
                                  transitionDuration: Duration.zero,
                                  reverseTransitionDuration: Duration.zero,
                                ),
                              );
                            }
                          },
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                              color: AppColors.primaryColor,
                              width: 1,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                          ),
                          child: Text(
                            ts.tr('Edit Listing'),
                            style: GoogleFonts.poppins(
                              fontSize: ts.fontSize(14).sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primaryColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 14.w),
                    Expanded(
                      child: SizedBox(
                        height: 46.h,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.of(context).popUntil(
                              (route) => route.isFirst,
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryColor,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                          ),
                          child: Text(
                            ts.tr('Done'),
                            style: GoogleFonts.poppins(
                              fontSize: ts.fontSize(14).sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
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

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: const Color(0x59C5C6D3),
          width: 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            offset: Offset(0, 1),
            blurRadius: 2,
            spreadRadius: 0,
          ),
        ],
      ),
      child: child,
    );
  }
}

class _SummaryKeyValue extends StatelessWidget {
  const _SummaryKeyValue({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          TranslationService.instance.tr(label),
          style: GoogleFonts.poppins(
            fontSize: TranslationService.instance.fontSize(12).sp,
            fontWeight: FontWeight.w600,
            color: ListingSummaryScreen._labelColor,
          ),
        ),
        SizedBox(height: 3.h),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 12.5.sp,
            fontWeight: FontWeight.w600,
            color: valueColor ?? AppColors.primaryColor,
          ),
        ),
      ],
    );
  }
}

class _DocumentStatusRow extends StatelessWidget {
  const _DocumentStatusRow({
    required this.title,
    required this.isUploaded,
  });

  final String title;
  final bool isUploaded;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            TranslationService.instance.tr(title),
            style: GoogleFonts.poppins(
              fontSize: TranslationService.instance.fontSize(12).sp,
              fontWeight: FontWeight.w400,
              color: ListingSummaryScreen._labelColor,
            ),
          ),
        ),
        SizedBox(width: 8.w),
        Icon(
          isUploaded ? Icons.verified : Icons.schedule,
          size: 15.sp,
          color: isUploaded
              ? ListingSummaryScreen._publishedText
              : AppColors.textMuted,
        ),
        SizedBox(width: 4.w),
        Text(
          TranslationService.instance.tr(
            isUploaded ? 'Uploaded' : 'Not Uploaded',
          ),
          style: GoogleFonts.poppins(
            fontSize: TranslationService.instance.fontSize(11.5).sp,
            fontWeight: FontWeight.w600,
            color: isUploaded
                ? ListingSummaryScreen._publishedText
                : AppColors.textMuted,
          ),
        ),
      ],
    );
  }
}
