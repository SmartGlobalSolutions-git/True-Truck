import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:truetruck/constants/app_colors.dart';
import 'package:truetruck/services/translation_service.dart';
import 'package:truetruck/services/truck_api.dart';
import 'package:truetruck/truck_owner/add_truck/add_truck_models.dart';
import 'package:truetruck/truck_owner/add_truck/listing_summary_screen.dart';

enum MyTruckFilter { all, published, draft }

class MyTrucksScreen extends StatefulWidget {
  const MyTrucksScreen({
    super.key,
    this.onAddTruckTap,
    this.refreshTrigger,
  });

  final VoidCallback? onAddTruckTap;
  final ValueListenable<int>? refreshTrigger;

  @override
  State<MyTrucksScreen> createState() => _MyTrucksScreenState();
}

class _MyTrucksScreenState extends State<MyTrucksScreen> {
  final TextEditingController _searchController = TextEditingController();
  MyTruckFilter _selectedFilter = MyTruckFilter.all;
  String _searchQuery = '';
  bool _isLoading = true;
  String? _errorMessage;
  List<TruckItem> _trucks = const [];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      final String query = _searchController.text.trim();
      if (query != _searchQuery) {
        setState(() => _searchQuery = query);
      }
    });
    widget.refreshTrigger?.addListener(_onRefreshTriggered);
    _loadTrucks();
  }

  @override
  void didUpdateWidget(covariant MyTrucksScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshTrigger != widget.refreshTrigger) {
      oldWidget.refreshTrigger?.removeListener(_onRefreshTriggered);
      widget.refreshTrigger?.addListener(_onRefreshTriggered);
    }
  }

  void _onRefreshTriggered() {
    _loadTrucks();
  }

  @override
  void dispose() {
    widget.refreshTrigger?.removeListener(_onRefreshTriggered);
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadTrucks() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final TruckListApiResponse result = await TruckApi.fetchMyTrucks();
    if (!mounted) return;

    if (result.success) {
      setState(() {
        _trucks = result.trucks;
        _isLoading = false;
      });
    } else {
      setState(() {
        _errorMessage = result.message.isNotEmpty
            ? result.message
            : 'Unable to load your trucks.';
        _isLoading = false;
      });
    }
  }

  List<TruckItem> get _filteredTrucks {
    return _trucks.where((item) {
      final bool matchesFilter = switch (_selectedFilter) {
        MyTruckFilter.all => true,
        MyTruckFilter.published => item.isPublished,
        MyTruckFilter.draft => !item.isPublished,
      };
      if (!matchesFilter) return false;
      if (_searchQuery.isEmpty) return true;

      final String q = _searchQuery.toLowerCase();
      return item.truckName.toLowerCase().contains(q) ||
          item.truckType.toLowerCase().contains(q) ||
          item.bodyType.toLowerCase().contains(q) ||
          item.registrationNumber.toLowerCase().contains(q) ||
          item.routes.toLowerCase().contains(q) ||
          item.routePreference.toLowerCase().contains(q);
    }).toList();
  }

  int get _publishedCount => _trucks.where((t) => t.isPublished).length;
  int get _draftCount => _trucks.where((t) => !t.isPublished).length;

  void _openTruckDetails(TruckItem item) {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        pageBuilder: (context, animation, secondaryAnimation) =>
            ListingSummaryScreen(
          listingData: TruckListingData.fromTruckItem(item),
        ),
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<TruckItem> items = _filteredTrucks;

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
                                  ts.tr('My Trucks'),
                                  style: GoogleFonts.poppins(
                                    fontSize: ts.fontSize(24).sp,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Material(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(22.r),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(22.r),
                              onTap: widget.onAddTruckTap,
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 14.w,
                                  vertical: 8.h,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.add,
                                      size: 18.sp,
                                      color: AppColors.primaryColor,
                                    ),
                                    SizedBox(width: 4.w),
                                    Text(
                                      ts.tr('Add Truck'),
                                      style: GoogleFonts.poppins(
                                        fontSize: ts.fontSize(12.5).sp,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.primaryColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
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
                                    'Search truck name, type or number',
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
                              child: _TruckFilterTab(
                                label: '${ts.tr('All')} (${_trucks.length})',
                                isSelected:
                                    _selectedFilter == MyTruckFilter.all,
                                onTap: () => setState(
                                  () => _selectedFilter = MyTruckFilter.all,
                                ),
                              ),
                            ),
                            Expanded(
                              child: _TruckFilterTab(
                                label:
                                    '${ts.tr('Active')} ($_publishedCount)',
                                isSelected:
                                    _selectedFilter == MyTruckFilter.published,
                                onTap: () => setState(
                                  () => _selectedFilter =
                                      MyTruckFilter.published,
                                ),
                              ),
                            ),
                            Expanded(
                              child: _TruckFilterTab(
                                label: '${ts.tr('Draft')} ($_draftCount)',
                                isSelected:
                                    _selectedFilter == MyTruckFilter.draft,
                                onTap: () => setState(
                                  () => _selectedFilter = MyTruckFilter.draft,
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
            Expanded(child: _buildListContent(items)),
          ],
        ),
      ),
        );
      },
    );
  }

  Widget _buildListContent(List<TruckItem> items) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primaryColor),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline,
                size: 40.sp,
                color: AppColors.primaryColor,
              ),
              SizedBox(height: 10.h),
              Text(
                TranslationService.instance.tr(_errorMessage!),
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: TranslationService.instance.fontSize(13.5).sp,
                  color: AppColors.textSecondary,
                ),
              ),
              SizedBox(height: 14.h),
              ElevatedButton(
                onPressed: _loadTrucks,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22.r),
                  ),
                ),
                child: Text(
                  TranslationService.instance.tr('Retry'),
                  style: GoogleFonts.poppins(
                    fontSize: TranslationService.instance.fontSize(13.5).sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (items.isEmpty) {
      return RefreshIndicator(
        color: AppColors.primaryColor,
        onRefresh: _loadTrucks,
        child: ListView(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 64.h),
          children: [
            Icon(
              Icons.local_shipping_outlined,
              size: 48.sp,
              color: AppColors.primaryColor.withValues(alpha: 0.55),
            ),
            SizedBox(height: 12.h),
            Text(
              TranslationService.instance.tr(
                _trucks.isEmpty
                    ? 'No trucks added yet'
                    : 'No trucks match your filter',
              ),
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: TranslationService.instance.fontSize(15).sp,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryColor,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              TranslationService.instance.tr(
                _trucks.isEmpty
                    ? 'Add your first truck listing to start receiving enquiries.'
                    : 'Try adjusting your search or filter.',
              ),
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: TranslationService.instance.fontSize(12.5).sp,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.primaryColor,
      onRefresh: _loadTrucks,
      child: ListView.separated(
        padding: EdgeInsets.fromLTRB(
          16.w,
          16.h,
          16.w,
          96.h + MediaQuery.paddingOf(context).bottom,
        ),
        itemCount: items.length,
        separatorBuilder: (_, _) => SizedBox(height: 14.h),
        itemBuilder: (context, index) {
          final TruckItem truck = items[index];
          return _MyTruckCard(
            truck: truck,
            onTap: () => _openTruckDetails(truck),
          );
        },
      ),
    );
  }
}

class _TruckFilterTab extends StatelessWidget {
  const _TruckFilterTab({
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
              fontSize: 12.5.sp,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              color: isSelected ? AppColors.primaryColor : Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

class _MyTruckCard extends StatelessWidget {
  const _MyTruckCard({
    required this.truck,
    required this.onTap,
  });

  final TruckItem truck;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final String photoUrl = TruckApi.resolveUploadUrl(truck.photos);
    final String title = truck.truckName.isNotEmpty
        ? truck.truckName
        : (truck.truckType.isNotEmpty ? truck.truckType : 'Truck #${truck.id}');

    final List<String> specParts = [
      if (truck.truckType.isNotEmpty) truck.truckType,
      if (truck.formattedCapacity.isNotEmpty) truck.formattedCapacity,
      if (truck.bodyType.isNotEmpty) truck.bodyType,
    ];

    final String locationText = truck.routes.isNotEmpty
        ? truck.routes
        : truck.routePreference;

    final String availabilityText = truck.availability.toLowerCase() == 'now'
        ? 'Available Now'
        : (truck.availDate.isNotEmpty ? truck.availDate : truck.availability);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(16.r),
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: AppColors.legalCardBorder, width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 84.w,
                    height: 76.h,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEDF2F9),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12.r),
                      child: photoUrl.isNotEmpty
                          ? Image.network(
                              photoUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Padding(
                                padding: EdgeInsets.all(8.w),
                                child: Image.asset(
                                  'assets/home_images/container.png',
                                  fit: BoxFit.contain,
                                ),
                              ),
                            )
                          : Padding(
                              padding: EdgeInsets.all(8.w),
                              child: Image.asset(
                                'assets/home_images/container.png',
                                fit: BoxFit.contain,
                              ),
                            ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  fontSize: 15.5.sp,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primaryColor,
                                ),
                              ),
                            ),
                            SizedBox(width: 6.w),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 10.w,
                                vertical: 3.h,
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
                                  fontSize: TranslationService.instance
                                      .fontSize(10.5)
                                      .sp,
                                  fontWeight: FontWeight.w600,
                                  color: truck.isPublished
                                      ? const Color(0xFF1E9E5A)
                                      : const Color(0xFFB45309),
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (specParts.isNotEmpty) ...[
                          SizedBox(height: 4.h),
                          Text(
                            specParts.join(' • '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w400,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                        if (truck.registrationNumber.isNotEmpty) ...[
                          SizedBox(height: 8.h),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 10.w,
                              vertical: 3.h,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFD),
                              borderRadius: BorderRadius.circular(8.r),
                              border: Border.all(
                                color: const Color(0xFFD0D5DD),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              truck.registrationNumber,
                              style: GoogleFonts.poppins(
                                fontSize: 11.5.sp,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              if (locationText.isNotEmpty ||
                  availabilityText.isNotEmpty ||
                  truck.tripType.isNotEmpty ||
                  truck.loadType.isNotEmpty) ...[
                SizedBox(height: 12.h),
                const Divider(height: 1, color: AppColors.legalCardBorder),
                SizedBox(height: 10.h),
              ],
              if (locationText.isNotEmpty) ...[
                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 15.sp,
                      color: AppColors.primaryColor,
                    ),
                    SizedBox(width: 6.w),
                    Expanded(
                      child: Text(
                        locationText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 12.sp,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
              ],
              Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 6.w,
                      runSpacing: 6.h,
                      children: [
                        if (availabilityText.isNotEmpty)
                          _MetaChip(
                            label: availabilityText,
                            highlight: truck.availability.toLowerCase() == 'now',
                          ),
                        if (truck.tripType.isNotEmpty)
                          _MetaChip(label: truck.tripType),
                        if (truck.loadType.isNotEmpty)
                          _MetaChip(label: truck.loadType),
                      ],
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    '${TranslationService.instance.tr('View')} →',
                    style: GoogleFonts.poppins(
                      fontSize: TranslationService.instance.fontSize(12.5).sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({
    required this.label,
    this.highlight = false,
  });

  final String label;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: highlight ? const Color(0xFFEDF2F9) : const Color(0xFFF5F7FB),
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 11.sp,
          fontWeight: FontWeight.w500,
          color: highlight ? AppColors.primaryColor : AppColors.textSecondary,
        ),
      ),
    );
  }
}
