import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:truetruck/constants/app_colors.dart';
import 'package:truetruck/services/translation_service.dart';
import 'package:truetruck/services/truck_api.dart';
import 'package:truetruck/truck_owner/add_truck/add_truck_models.dart';
import 'package:truetruck/truck_owner/add_truck/add_truck_widgets.dart';
import 'package:truetruck/truck_owner/add_truck/listing_summary_screen.dart';

class AdditionalInfoScreen extends StatefulWidget {
  const AdditionalInfoScreen({super.key, required this.listingData});

  final TruckListingData listingData;

  @override
  State<AdditionalInfoScreen> createState() => _AdditionalInfoScreenState();
}

class _AdditionalInfoScreenState extends State<AdditionalInfoScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _routeController;
  late final TextEditingController _otherDetailsController;
  bool _isSubmitting = false;

  static const List<String> _tripTypes = [
    'One-Way',
    'Round Trip',
    'One-Way & Round',
  ];

  static const List<_LoadTypeOption> _loadTypes = [
    _LoadTypeOption(label: 'General', iconPath: 'assets/add_truck/cube.png'),
    _LoadTypeOption(
      label: 'Bulk',
      iconPath: 'assets/add_truck/three_cube.png',
    ),
    _LoadTypeOption(
      label: 'Refrigerated',
      iconPath: 'assets/add_truck/freeze.png',
    ),
    _LoadTypeOption(
      label: 'Hazardous',
      iconPath: 'assets/add_truck/danger.png',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _routeController = TextEditingController(
      text: widget.listingData.routePreference,
    );
    _otherDetailsController = TextEditingController(
      text: widget.listingData.otherDetails,
    );
    _otherDetailsController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _routeController.dispose();
    _otherDetailsController.dispose();
    super.dispose();
  }

  Future<void> _selectAvailabilityDate() async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: widget.listingData.availableFromDate ?? now,
      firstDate: now,
      lastDate: DateTime(now.year + 2),
    );
    if (picked != null && mounted) {
      setState(() {
        widget.listingData.availableNow = false;
        widget.listingData.availableFromDate = picked;
      });
    }
  }

  void _toggleLoadType(String label) {
    setState(() {
      final Set<String> selected = widget.listingData.preferredLoadTypes;
      if (selected.contains(label)) {
        if (selected.length > 1) {
          selected.remove(label);
        }
      } else {
        selected.add(label);
      }
    });
  }

  Future<void> _handlePublish() async {
    if (_isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();

    widget.listingData.routePreference = _routeController.text.trim();
    widget.listingData.otherDetails = _otherDetailsController.text.trim();

    final int? truckId = widget.listingData.truckId;
    if (truckId == null || truckId <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Truck ID missing. Please save Step 1 details first.'),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    final TruckStepApiResponse result = await TruckApi.submitStep3(
      truckId: truckId,
      availableNow: widget.listingData.availableNow,
      availableFromDate: widget.listingData.availableFromDate,
      tripType: widget.listingData.tripType ?? '',
      loadType: widget.listingData.preferredLoadTypes.join(', '),
      routePreference: widget.listingData.routePreference,
      otherDetails: widget.listingData.otherDetails,
    );
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (!result.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.message.isNotEmpty
                ? result.message
                : 'Unable to publish truck listing.',
          ),
        ),
      );
      return;
    }

    if (result.truck != null) {
      widget.listingData.applyServerTruck(result.truck!);
    } else {
      widget.listingData.published = 1;
    }

    Navigator.of(context).push(
      PageRouteBuilder<void>(
        pageBuilder: (context, animation, secondaryAnimation) =>
            ListingSummaryScreen(listingData: widget.listingData),
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
    );
  }

  List<String> _tripTypeOptions() {
    final String? current = widget.listingData.tripType;
    if (current == null || current.isEmpty || _tripTypes.contains(current)) {
      return _tripTypes;
    }
    return [current, ..._tripTypes];
  }

  String _formattedDate(DateTime date) {
    const List<String> months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final bool isAvailableNow = widget.listingData.availableNow;
    final DateTime? selectedDate = widget.listingData.availableFromDate;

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
            const AddTruckAppBar(title: 'Add List'),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(18.w, 4.h, 18.w, 24.h),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const AddTruckStepIndicator(currentStep: 3),
                      SizedBox(height: 6.h),
                      Text(
                        ts.tr('Additional Information'),
                        style: GoogleFonts.poppins(
                          fontSize: ts.fontSize(16).sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryColor,
                        ),
                      ),
                      SizedBox(height: 16.h),
                      const AddTruckFieldLabel(
                        label: 'Availability',
                        isRequired: true,
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: _AvailabilityCard(
                              label: 'Available Now',
                              isSelected: isAvailableNow,
                              onTap: () {
                                setState(() {
                                  widget.listingData.availableNow = true;
                                });
                              },
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: _AvailabilityCard(
                              label: !isAvailableNow && selectedDate != null
                                  ? _formattedDate(selectedDate)
                                  : 'Available from Date',
                              isSelected: !isAvailableNow,
                              onTap: _selectAvailabilityDate,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16.h),
                      const AddTruckFieldLabel(
                        label: 'Trip Type',
                        isRequired: true,
                      ),
                      DropdownButtonFormField<String>(
                        initialValue: widget.listingData.tripType,
                        icon: Icon(
                          Icons.keyboard_arrow_down,
                          color: AppColors.primaryColor,
                          size: 22.sp,
                        ),
                        style: GoogleFonts.poppins(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                        decoration: addTruckInputDecoration(
                          hintText: 'Select your trip type',
                        ),
                        items: _tripTypeOptions()
                            .map(
                              (item) => DropdownMenuItem(
                                value: item,
                                child: Text(item),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          setState(() => widget.listingData.tripType = value);
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please select trip type';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 16.h),
                      const AddTruckFieldLabel(
                        label: 'Preferred Load Type',
                        isRequired: true,
                      ),
                      Row(
                        children: _loadTypes.asMap().entries.map((entry) {
                          final int idx = entry.key;
                          final _LoadTypeOption option = entry.value;
                          final bool isSelected = widget
                              .listingData.preferredLoadTypes
                              .contains(option.label);
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: idx < _loadTypes.length - 1 ? 8.w : 0,
                              ),
                              child: _LoadTypeCard(
                                label: option.label,
                                iconPath: option.iconPath,
                                isSelected: isSelected,
                                onTap: () => _toggleLoadType(option.label),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      SizedBox(height: 16.h),
                      const AddTruckFieldLabel(
                        label: 'Route Preference',
                        isRequired: true,
                      ),
                      TextFormField(
                        controller: _routeController,
                        maxLines: 2,
                        style: GoogleFonts.poppins(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                        decoration: addTruckInputDecoration(
                          hintText:
                              'e.g., Chennai - Bangalore ,\nCoimbatore - Kochi',
                          prefixIcon: Icon(
                            Icons.location_on_outlined,
                            size: 20.sp,
                            color: AppColors.primaryColor,
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter route preference';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 16.h),
                      const AddTruckFieldLabel(
                        label: 'Other Details',
                        isOptional: true,
                      ),
                      TextFormField(
                        controller: _otherDetailsController,
                        maxLines: 4,
                        maxLength: 250,
                        buildCounter: (
                          context, {
                          required currentLength,
                          required isFocused,
                          maxLength,
                        }) =>
                            const SizedBox.shrink(),
                        style: GoogleFonts.poppins(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                        decoration: addTruckInputDecoration(
                          hintText:
                              'Add any additional details like special equipment, loading/unloading support ,etc,...',
                        ),
                      ),
                      SizedBox(height: 6.h),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          '${_otherDetailsController.text.length}/250',
                          style: GoogleFonts.poppins(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w400,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                      SizedBox(height: 20.h),
                      AddTruckGradientButton(
                        label: 'Publish Listing',
                        isLoading: _isSubmitting,
                        onPressed: _handlePublish,
                      ),
                    ],
                  ),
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

class _LoadTypeOption {
  const _LoadTypeOption({required this.label, required this.iconPath});

  final String label;
  final String iconPath;
}

class _AvailabilityCard extends StatelessWidget {
  const _AvailabilityCard({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: isSelected ? const Color(0xFFEDF4FF) : Colors.white,
          borderRadius: BorderRadius.circular(10.r),
          child: InkWell(
            borderRadius: BorderRadius.circular(10.r),
            onTap: onTap,
            child: Container(
              height: 46.h,
              padding: EdgeInsets.symmetric(horizontal: 10.w),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(
                  color: isSelected
                      ? AppColors.brandBrightBlue
                      : const Color(0x45000000),
                  width: isSelected ? 1 : 0.5,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 16.sp,
                    color: isSelected
                        ? AppColors.brandBrightBlue
                        : AppColors.textPrimary,
                  ),
                  SizedBox(width: 6.w),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        TranslationService.instance.tr(label),
                        maxLines: 1,
                        style: GoogleFonts.poppins(
                          fontSize:
                              TranslationService.instance.fontSize(12).sp,
                          fontWeight: FontWeight.w500,
                          color: isSelected
                              ? AppColors.brandBrightBlue
                              : AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (isSelected)
          Positioned(
            top: -5.h,
            right: -4.w,
            child: Container(
              width: 16.w,
              height: 16.w,
              decoration: const BoxDecoration(
                color: AppColors.brandBrightBlue,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.check,
                size: 11.sp,
                color: Colors.white,
              ),
            ),
          ),
      ],
    );
  }
}

class _LoadTypeCard extends StatelessWidget {
  const _LoadTypeCard({
    required this.label,
    required this.iconPath,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final String iconPath;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: isSelected ? const Color(0xFFEDF4FF) : Colors.white,
          borderRadius: BorderRadius.circular(10.r),
          child: InkWell(
            borderRadius: BorderRadius.circular(10.r),
            onTap: onTap,
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 12.h),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(
                  color: isSelected
                      ? AppColors.brandBrightBlue
                      : const Color(0x45000000),
                  width: isSelected ? 1 : 0.5,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    iconPath,
                    width: 24.w,
                    height: 24.w,
                    color: isSelected
                        ? AppColors.brandBrightBlue
                        : AppColors.textPrimary,
                    fit: BoxFit.contain,
                  ),
                  SizedBox(height: 8.h),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      TranslationService.instance.tr(label),
                      maxLines: 1,
                      style: GoogleFonts.poppins(
                        fontSize: TranslationService.instance.fontSize(11).sp,
                        fontWeight: FontWeight.w500,
                        color: isSelected
                            ? AppColors.brandBrightBlue
                            : AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (isSelected)
          Positioned(
            top: -5.h,
            right: -4.w,
            child: Container(
              width: 16.w,
              height: 16.w,
              decoration: const BoxDecoration(
                color: AppColors.brandBrightBlue,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.check,
                size: 11.sp,
                color: Colors.white,
              ),
            ),
          ),
      ],
    );
  }
}
