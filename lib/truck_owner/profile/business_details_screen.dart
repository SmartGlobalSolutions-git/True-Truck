import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:truetruck/constants/app_colors.dart';
import 'package:truetruck/services/app_session.dart';
import 'package:truetruck/services/profile_api.dart';
import 'package:truetruck/services/translation_service.dart';
import 'package:truetruck/truck_owner/profile/personal_info_screen.dart';
import 'package:truetruck/widgets/bottomnav_owner.dart';
import 'package:truetruck/widgets/profile_form_widgets.dart';

class BusinessDetailsScreen extends StatefulWidget {
  const BusinessDetailsScreen({
    super.key,
    this.personalInfo,
    this.onSave,
  });

  final OwnerPersonalInfo? personalInfo;
  final VoidCallback? onSave;

  @override
  State<BusinessDetailsScreen> createState() => _BusinessDetailsScreenState();
}

class _BusinessDetailsScreenState extends State<BusinessDetailsScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _businessNameController = TextEditingController();
  final TextEditingController _gstController = TextEditingController();
  final TextEditingController _businessEmailController =
      TextEditingController();
  final TextEditingController _businessTypeController = TextEditingController();
  final TextEditingController _businessAddressController =
      TextEditingController();
  final TextEditingController _districtController = TextEditingController();
  final TextEditingController _pinCodeController = TextEditingController();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _populateFromSession();
    _loadLatestProfile();
  }

  void _populateFromSession() {
    final AppSession session = AppSession.instance;
    if (_businessNameController.text.isEmpty) {
      _businessNameController.text = session.readDetail('company_name');
    }
    if (_gstController.text.isEmpty) {
      _gstController.text =
          session.readDetail('gst_no', treatZeroAsEmpty: true);
    }
    if (_businessEmailController.text.isEmpty) {
      _businessEmailController.text = session.readDetail('business_email');
    }
    if (_businessTypeController.text.isEmpty) {
      _businessTypeController.text = session.readDetail('business_type');
    }
    if (_businessAddressController.text.isEmpty) {
      _businessAddressController.text = session.readDetail('business_add');
    }
    if (_districtController.text.isEmpty) {
      _districtController.text = session.readDetail('business_dis');
    }
    if (_pinCodeController.text.isEmpty) {
      _pinCodeController.text =
          session.readDetail('business_pin', treatZeroAsEmpty: true);
    }
  }

  Future<void> _loadLatestProfile() async {
    if (AppSession.instance.userId == null) return;
    final ProfileApiResponse result = await ProfileApi.fetchProfile();
    if (!mounted || !result.success) return;
    setState(_populateFromSession);
  }

  @override
  void dispose() {
    _businessNameController.dispose();
    _gstController.dispose();
    _businessEmailController.dispose();
    _businessTypeController.dispose();
    _businessAddressController.dispose();
    _districtController.dispose();
    _pinCodeController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (_isSaving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    if (widget.onSave != null) {
      widget.onSave!();
      return;
    }

    final AppSession session = AppSession.instance;
    final OwnerPersonalInfo? info = widget.personalInfo;

    setState(() => _isSaving = true);
    final ProfileApiResponse result = await ProfileApi.insertProfile(
      fullName: info?.fullName.isNotEmpty == true
          ? info!.fullName
          : session.readDetail('full_name'),
      email: info?.email.isNotEmpty == true
          ? info!.email
          : session.readDetail('email'),
      mobile: info?.mobile.isNotEmpty == true
          ? info!.mobile
          : (session.readDetail('mobile').isNotEmpty
              ? session.readDetail('mobile')
              : session.mobile),
      address: info?.address.isNotEmpty == true
          ? info!.address
          : session.readDetail('address'),
      district: info?.district.isNotEmpty == true
          ? info!.district
          : session.readDetail('district'),
      pinCode: info?.pinCode.isNotEmpty == true
          ? info!.pinCode
          : session.readDetail('pin_code', treatZeroAsEmpty: true),
      age: info?.age.isNotEmpty == true
          ? info!.age
          : session.readDetail('age', treatZeroAsEmpty: true),
      companyName: _businessNameController.text.trim(),
      businessEmail: _businessEmailController.text.trim(),
      businessAddress: _businessAddressController.text.trim(),
      businessDistrict: _districtController.text.trim(),
      businessPin: _pinCodeController.text.trim(),
      businessType: _businessTypeController.text.trim(),
      gstNo: _gstController.text.trim(),
      profileImagePath: info?.profileImagePath,
    );

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (!result.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.message.isNotEmpty
                ? result.message
                : 'Unable to save business details.',
          ),
        ),
      );
      return;
    }

    await ProfileApi.fetchProfile();
    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      PageRouteBuilder<void>(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const OwnerBottomNav(),
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
      (route) => false,
    );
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
        body: SafeArea(
          child: Column(
            children: [
              const ProfileStepHeader(activeStep: 2),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(18.w, 18.h, 18.w, 20.h),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        Text(
                          ts.tr('Business Details'),
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: ts.fontSize(16).sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primaryColor,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 14.w),
                          child: Text(
                            ts.tr(
                              'Add your business details to get better opportunities and faster enquiries.',
                            ),
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              fontSize: ts.fontSize(13).sp,
                              fontWeight: FontWeight.w400,
                              color: AppColors.textMuted,
                              height: 1.45,
                            ),
                          ),
                        ),
                        SizedBox(height: 20.h),
                        ProfileLabeledField(
                          label: 'Business /Company Name',
                          isRequired: true,
                          hintText: 'Enter your business / company name',
                          iconPath: 'assets/login_images/business.png',
                          controller: _businessNameController,
                          textCapitalization: TextCapitalization.words,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter your business / company name';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 14.h),
                        ProfileLabeledField(
                          label: 'GST Number',
                          hintText: 'Enter your GST number',
                          iconPath: 'assets/login_images/world.png',
                          controller: _gstController,
                          textCapitalization: TextCapitalization.characters,
                          inputFormatters: [
                            LengthLimitingTextInputFormatter(15),
                          ],
                        ),
                        SizedBox(height: 14.h),
                        ProfileLabeledField(
                          label: 'Business Email ID',
                          hintText: 'Enter your Email ID',
                          iconPath: 'assets/login_images/mail.png',
                          controller: _businessEmailController,
                          keyboardType: TextInputType.emailAddress,
                        ),
                        SizedBox(height: 14.h),
                        ProfileLabeledField(
                          label: 'Business Type',
                          isRequired: true,
                          hintText: 'Enter your Business type',
                          iconPath: 'assets/login_images/business.png',
                          controller: _businessTypeController,
                          textCapitalization: TextCapitalization.words,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter your business type';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 14.h),
                        ProfileLabeledField(
                          label: 'Business Address',
                          hintText: 'Enter your address',
                          iconPath: 'assets/login_images/location.png',
                          controller: _businessAddressController,
                          textCapitalization: TextCapitalization.sentences,
                        ),
                        SizedBox(height: 14.h),
                        ProfileLabeledField(
                          label: 'District',
                          hintText: 'Enter your District name',
                          iconPath: 'assets/login_images/location.png',
                          controller: _districtController,
                          textCapitalization: TextCapitalization.words,
                        ),
                        SizedBox(height: 14.h),
                        ProfileLabeledField(
                          label: 'Pin Code',
                          hintText: 'Enter your pincode',
                          iconPath: 'assets/login_images/location.png',
                          controller: _pinCodeController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(6),
                          ],
                        ),
                        SizedBox(height: 22.h),
                        ProfilePrimaryButton(
                          label: 'Save',
                          isLoading: _isSaving,
                          onPressed: _handleSave,
                        ),
                        SizedBox(height: 14.h),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
        );
      },
    );
  }
}
