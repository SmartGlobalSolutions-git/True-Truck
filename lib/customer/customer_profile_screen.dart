import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:truetruck/constants/app_colors.dart';
import 'package:truetruck/services/app_session.dart';
import 'package:truetruck/services/profile_api.dart';
import 'package:truetruck/services/translation_service.dart';
import 'package:truetruck/widgets/bottomnav_customer.dart';
import 'package:truetruck/widgets/profile_form_widgets.dart';

class CustomerProfileScreen extends StatefulWidget {
  const CustomerProfileScreen({
    super.key,
    this.initialPhoneNumber,
    this.isEditMode = false,
    this.onSkip,
    this.onSaveAndContinue,
  });

  final String? initialPhoneNumber;
  final bool isEditMode;
  final VoidCallback? onSkip;
  final VoidCallback? onSaveAndContinue;

  @override
  State<CustomerProfileScreen> createState() => _CustomerProfileScreenState();
}

class _CustomerProfileScreenState extends State<CustomerProfileScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  late final TextEditingController _phoneController;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _companyNameController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _pinCodeController = TextEditingController();
  final TextEditingController _districtController = TextEditingController();
  String? _avatarPath;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _phoneController = TextEditingController();
    _populateFromSession();
    _loadLatestProfile();
  }

  void _populateFromSession() {
    final AppSession session = AppSession.instance;
    final String phone = (widget.initialPhoneNumber?.isNotEmpty ?? false)
        ? widget.initialPhoneNumber!
        : (session.readDetail('mobile').isNotEmpty
            ? session.readDetail('mobile')
            : session.mobile);

    if (_phoneController.text.isEmpty && phone.isNotEmpty) {
      _phoneController.text = phone;
    }
    if (_nameController.text.isEmpty) {
      _nameController.text = session.readDetail('full_name');
    }
    if (_emailController.text.isEmpty) {
      _emailController.text = session.readDetail('email');
    }
    if (_companyNameController.text.isEmpty) {
      _companyNameController.text = session.readDetail('company_name');
    }
    if (_addressController.text.isEmpty) {
      _addressController.text = session.readDetail('address');
    }
    if (_pinCodeController.text.isEmpty) {
      _pinCodeController.text =
          session.readDetail('pin_code', treatZeroAsEmpty: true);
    }
    if (_districtController.text.isEmpty) {
      _districtController.text = session.readDetail('district');
    }
  }

  Future<void> _loadLatestProfile() async {
    if (AppSession.instance.userId == null) return;
    final ProfileApiResponse result = await ProfileApi.fetchProfile();
    if (!mounted || !result.success) return;
    setState(_populateFromSession);
  }

  Future<void> _pickAvatar() async {
    final String? pickedPath = await pickProfileImageFromSheet(context);
    if (pickedPath != null && mounted) {
      setState(() => _avatarPath = pickedPath);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _companyNameController.dispose();
    _addressController.dispose();
    _pinCodeController.dispose();
    _districtController.dispose();
    super.dispose();
  }

  void _goToCustomerHome() {
    if (widget.isEditMode) {
      Navigator.of(context).pop(true);
      return;
    }
    Navigator.of(context).pushAndRemoveUntil(
      PageRouteBuilder<void>(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const CustomerBottomNav(),
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
      (route) => false,
    );
  }

  void _handleSkip() {
    if (widget.onSkip != null) {
      widget.onSkip!();
      return;
    }
    _goToCustomerHome();
  }

  Future<void> _handleSaveAndContinue() async {
    if (_isSaving) return;
    FocusScope.of(context).unfocus();
    if (widget.onSaveAndContinue != null) {
      widget.onSaveAndContinue!();
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final AppSession session = AppSession.instance;
    setState(() => _isSaving = true);
    final ProfileApiResponse result = await ProfileApi.insertProfile(
      fullName: _nameController.text.trim(),
      email: _emailController.text.trim(),
      mobile: _phoneController.text.trim(),
      address: _addressController.text.trim(),
      district: _districtController.text.trim(),
      pinCode: _pinCodeController.text.trim(),
      age: session.readDetail('age', treatZeroAsEmpty: true),
      companyName: _companyNameController.text.trim(),
      businessEmail: session.readDetail('business_email'),
      businessAddress: session.readDetail('business_add'),
      businessDistrict: session.readDetail('business_dis'),
      businessPin: session.readDetail('business_pin', treatZeroAsEmpty: true),
      businessType: session.readDetail('business_type'),
      gstNo: session.readDetail('gst_no', treatZeroAsEmpty: true),
      profileImagePath: _avatarPath,
    );
    if (!mounted) return;
    setState(() => _isSaving = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result.message.isNotEmpty
              ? result.message
              : (result.success
                  ? 'Profile saved successfully.'
                  : 'Unable to save profile.'),
        ),
      ),
    );

    if (!result.success) return;
    await ProfileApi.fetchProfile();
    if (!mounted) return;
    _goToCustomerHome();
  }

  @override
  Widget build(BuildContext context) {
    final String remoteImageUrl = AppSession.instance.profileImageUrl;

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
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 6.h),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InkWell(
                      borderRadius: BorderRadius.circular(20.r),
                      onTap: () => Navigator.of(context).maybePop(),
                      child: Padding(
                        padding: EdgeInsets.all(4.w),
                        child: Icon(
                          Icons.arrow_back,
                          size: 24.sp,
                          color: AppColors.primaryColor,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            ts.tr('Complete Your Profile'),
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              fontSize: ts.fontSize(20).sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primaryColor,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            ts.tr('Help us know you better'),
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              fontSize: ts.fontSize(12.5).sp,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!widget.isEditMode)
                      Material(
                        color: AppColors.primaryColor,
                        borderRadius: BorderRadius.circular(20.r),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20.r),
                          onTap: _handleSkip,
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 5.h,
                            ),
                            child: Text(
                              ts.tr('Skip'),
                              style: GoogleFonts.poppins(
                                fontSize: ts.fontSize(12).sp,
                                fontWeight: FontWeight.w500,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(18.w, 14.h, 18.w, 24.h),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        ProfileAvatarPicker(
                          imagePath: _avatarPath,
                          imageUrl: remoteImageUrl,
                          onTap: _pickAvatar,
                        ),
                        SizedBox(height: 18.h),
                        ProfileLabeledField(
                          label: 'Full Name',
                          isRequired: true,
                          hintText: 'Enter your full name',
                          iconPath: 'assets/login_images/person.png',
                          controller: _nameController,
                          textCapitalization: TextCapitalization.words,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter your full name';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 14.h),
                        ProfileLabeledField(
                          label: 'Phone Number',
                          isRequired: true,
                          hintText: 'Enter your 10 digit mobile number',
                          iconPath: 'assets/login_images/phone.png',
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(10),
                          ],
                          validator: (value) {
                            if (value == null || value.trim().length != 10) {
                              return 'Please enter a valid 10 digit mobile number';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 14.h),
                        ProfileLabeledField(
                          label: 'Email ID',
                          isRequired: true,
                          hintText: 'Enter your Email ID',
                          iconPath: 'assets/login_images/mail.png',
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter your Email ID';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 14.h),
                        ProfileLabeledField(
                          label: 'Company Name',
                          isOptional: true,
                          hintText: 'Enter your Company name',
                          iconPath: 'assets/login_images/business.png',
                          controller: _companyNameController,
                          textCapitalization: TextCapitalization.words,
                        ),
                        SizedBox(height: 14.h),
                        ProfileLabeledField(
                          label: 'Address',
                          isRequired: true,
                          hintText: 'Enter your address',
                          iconPath: 'assets/login_images/location.png',
                          controller: _addressController,
                          textCapitalization: TextCapitalization.sentences,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter your address';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 14.h),
                        ProfileLabeledField(
                          label: 'Pin Code',
                          isRequired: true,
                          hintText: 'Enter your pincode',
                          iconPath: 'assets/login_images/location.png',
                          controller: _pinCodeController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(6),
                          ],
                          validator: (value) {
                            final String pin = value?.trim() ?? '';
                            if (pin.length != 6 || pin == '000000') {
                              return 'Please enter a valid 6 digit pin code';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 14.h),
                        ProfileLabeledField(
                          label: 'District',
                          isRequired: true,
                          hintText: 'Enter your District name',
                          iconPath: 'assets/login_images/location.png',
                          controller: _districtController,
                          textCapitalization: TextCapitalization.words,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter your district name';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 24.h),
                        ProfilePrimaryButton(
                          label: 'Save & Continue',
                          isLoading: _isSaving,
                          onPressed: _handleSaveAndContinue,
                        ),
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
