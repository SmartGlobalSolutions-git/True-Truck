import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:truetruck/constants/app_colors.dart';
import 'package:truetruck/services/translation_service.dart';
import 'package:truetruck/services/truck_api.dart';
import 'package:truetruck/truck_owner/add_truck/add_truck_models.dart';
import 'package:truetruck/truck_owner/add_truck/add_truck_widgets.dart';
import 'package:truetruck/truck_owner/add_truck/vehicle_photos_screen.dart';

class TruckDetailsScreen extends StatefulWidget {
  const TruckDetailsScreen({super.key, this.listingData});

  final TruckListingData? listingData;

  @override
  State<TruckDetailsScreen> createState() => _TruckDetailsScreenState();
}

class _TruckDetailsScreenState extends State<TruckDetailsScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TruckListingData _data;
  late final TextEditingController _nameController;
  late final TextEditingController _loadController;
  late final TextEditingController _rcController;
  late final TextEditingController _descriptionController;
  bool _isSubmitting = false;

  static const List<String> _truckTypes = [
    'Mini Truck',
    'Tempo',
    '6 Wheeler',
    '10 Wheeler',
    'Container Truck',
    'Open Body Truck',
    'Trailer',
  ];

  static const List<String> _loadUnits = ['Ton', 'Kg'];

  static const List<String> _bodyTypes = [
    'Closed Container',
    'Open Body',
    'Half Body',
    'Flatbed',
    'Tipper',
  ];

  static const List<String> _serviceLocations = [
    'Coimbatore, TN',
    'Chennai - Bangalore',
    'Tamil Nadu Statewide',
    'South India',
    'All India',
  ];

  @override
  void initState() {
    super.initState();
    _data = widget.listingData ?? TruckListingData();
    _nameController = TextEditingController(text: _data.truckName);
    _loadController = TextEditingController(text: _data.loadCapacity);
    _rcController = TextEditingController(text: _data.registrationNumber);
    _descriptionController = TextEditingController(text: _data.description);
    _descriptionController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _loadController.dispose();
    _rcController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _handleSaveAndNext() async {
    if (_isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();

    _data.truckName = _nameController.text.trim();
    _data.loadCapacity = _loadController.text.trim();
    _data.registrationNumber = _rcController.text.trim().toUpperCase();
    _data.description = _descriptionController.text.trim();

    setState(() => _isSubmitting = true);
    final TruckStepApiResponse result = await TruckApi.submitStep1(
      truckId: _data.truckId,
      truckName: _data.truckName,
      truckType: _data.truckType ?? '',
      loadCapacity: _data.loadCapacity,
      loadUnit: _data.loadUnit,
      bodyType: _data.bodyType ?? '',
      rcNumber: _data.registrationNumber,
      serviceLocations: _data.serviceLocation ?? '',
      description: _data.description,
    );
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (!result.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.message.isNotEmpty
                ? result.message
                : 'Unable to save truck details.',
          ),
        ),
      );
      return;
    }

    if (result.truck != null) {
      _data.applyServerTruck(result.truck!);
    }

    Navigator.of(context).push(
      PageRouteBuilder<void>(
        pageBuilder: (context, animation, secondaryAnimation) =>
            VehiclePhotosScreen(listingData: _data),
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
    );
  }

  List<String> _optionsWithCurrent(List<String> base, String? current) {
    if (current == null || current.isEmpty || base.contains(current)) {
      return base;
    }
    return [current, ...base];
  }

  @override
  Widget build(BuildContext context) {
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
                      const AddTruckStepIndicator(currentStep: 1),
                      SizedBox(height: 6.h),
                      Text(
                        ts.tr('Truck Details'),
                        style: GoogleFonts.poppins(
                          fontSize: ts.fontSize(16).sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryColor,
                        ),
                      ),
                      SizedBox(height: 16.h),
                      const AddTruckFieldLabel(
                        label: 'Truck Name / Model',
                        isRequired: true,
                      ),
                      TextFormField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        style: _fieldTextStyle(),
                        decoration: addTruckInputDecoration(
                          hintText: 'Enter your truck name',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter truck name or model';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 14.h),
                      const AddTruckFieldLabel(
                        label: 'Truck Type',
                        isRequired: true,
                      ),
                      DropdownButtonFormField<String>(
                        initialValue: _data.truckType,
                        icon: Icon(
                          Icons.keyboard_arrow_down,
                          color: AppColors.primaryColor,
                          size: 22.sp,
                        ),
                        style: _fieldTextStyle(),
                        decoration: addTruckInputDecoration(
                          hintText: 'Select your truck type',
                        ),
                        items: _optionsWithCurrent(_truckTypes, _data.truckType)
                            .map(
                              (item) => DropdownMenuItem(
                                value: item,
                                child: Text(item),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          setState(() => _data.truckType = value);
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please select truck type';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 14.h),
                      const AddTruckFieldLabel(
                        label: 'Load Capacity',
                        isRequired: true,
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _loadController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              style: _fieldTextStyle(),
                              decoration: addTruckInputDecoration(
                                hintText: 'Enter the load',
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Enter load';
                                }
                                return null;
                              },
                            ),
                          ),
                          SizedBox(width: 12.w),
                          SizedBox(
                            width: 102.w,
                            child: DropdownButtonFormField<String>(
                              initialValue: _data.loadUnit,
                              icon: Icon(
                                Icons.keyboard_arrow_down,
                                color: AppColors.primaryColor,
                                size: 22.sp,
                              ),
                              style: _fieldTextStyle(),
                              decoration: addTruckInputDecoration(
                                hintText: 'Ton',
                              ),
                              items: _optionsWithCurrent(_loadUnits, _data.loadUnit)
                                  .map(
                                    (unit) => DropdownMenuItem(
                                      value: unit,
                                      child: Text(unit),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() => _data.loadUnit = value);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 14.h),
                      const AddTruckFieldLabel(
                        label: 'Body Type',
                        isRequired: true,
                      ),
                      DropdownButtonFormField<String>(
                        initialValue: _data.bodyType,
                        icon: Icon(
                          Icons.keyboard_arrow_down,
                          color: AppColors.primaryColor,
                          size: 22.sp,
                        ),
                        style: _fieldTextStyle(),
                        decoration: addTruckInputDecoration(
                          hintText: 'Select your Body type',
                        ),
                        items: _optionsWithCurrent(_bodyTypes, _data.bodyType)
                            .map(
                              (item) => DropdownMenuItem(
                                value: item,
                                child: Text(item),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          setState(() => _data.bodyType = value);
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please select body type';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 14.h),
                      const AddTruckFieldLabel(
                        label: 'Registration Number (RC)',
                        isRequired: true,
                      ),
                      TextFormField(
                        controller: _rcController,
                        textCapitalization: TextCapitalization.characters,
                        style: _fieldTextStyle(),
                        decoration: addTruckInputDecoration(
                          hintText: 'Enter your registration number',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter registration number';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 14.h),
                      const AddTruckFieldLabel(
                        label: 'Service Locations',
                        isRequired: true,
                      ),
                      DropdownButtonFormField<String>(
                        initialValue: _data.serviceLocation,
                        isExpanded: true,
                        icon: Icon(
                          Icons.keyboard_arrow_down,
                          color: AppColors.primaryColor,
                          size: 22.sp,
                        ),
                        style: _fieldTextStyle(),
                        decoration: addTruckInputDecoration(
                          hintText: 'Select the routes or areas you operate in',
                        ),
                        items: _optionsWithCurrent(
                          _serviceLocations,
                          _data.serviceLocation,
                        )
                            .map(
                              (item) => DropdownMenuItem(
                                value: item,
                                child: Text(
                                  item,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          setState(() => _data.serviceLocation = value);
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please select service location';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 14.h),
                      const AddTruckFieldLabel(
                        label: 'About US / Description',
                      ),
                      TextFormField(
                        controller: _descriptionController,
                        maxLines: 4,
                        maxLength: 250,
                        buildCounter: (
                          context, {
                          required currentLength,
                          required isFocused,
                          maxLength,
                        }) =>
                            const SizedBox.shrink(),
                        style: _fieldTextStyle(),
                        decoration: addTruckInputDecoration(
                          hintText: 'Any special for your truck ?',
                        ),
                      ),
                      SizedBox(height: 6.h),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          '${_descriptionController.text.length}/250',
                          style: GoogleFonts.poppins(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w400,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                      SizedBox(height: 18.h),
                      AddTruckGradientButton(
                        label: 'Save & Next',
                        isLoading: _isSubmitting,
                        onPressed: _handleSaveAndNext,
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

  TextStyle _fieldTextStyle() {
    return GoogleFonts.poppins(
      fontSize: 13.sp,
      fontWeight: FontWeight.w500,
      color: AppColors.textPrimary,
    );
  }
}
