import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:truetruck/constants/app_colors.dart';
import 'package:truetruck/services/app_session.dart';
import 'package:truetruck/services/profile_api.dart';
import 'package:truetruck/services/translation_service.dart';
import 'package:truetruck/truck_owner/profile/business_details_screen.dart';
import 'package:truetruck/widgets/profile_form_widgets.dart';

class OwnerPersonalInfo {
  const OwnerPersonalInfo({
    required this.fullName,
    required this.mobile,
    required this.email,
    required this.address,
    required this.district,
    required this.pinCode,
    this.age = '',
    this.profileImagePath,
  });

  final String fullName;
  final String mobile;
  final String email;
  final String address;
  final String district;
  final String pinCode;
  final String age;
  final String? profileImagePath;
}

class PersonalInfoScreen extends StatefulWidget {
  const PersonalInfoScreen({
    super.key,
    this.initialPhoneNumber,
    this.onNext,
  });

  final String? initialPhoneNumber;
  final VoidCallback? onNext;

  @override
  State<PersonalInfoScreen> createState() => _PersonalInfoScreenState();
}

class _PersonalInfoScreenState extends State<PersonalInfoScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  late final TextEditingController _phoneController;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _districtController = TextEditingController();
  final TextEditingController _pinCodeController = TextEditingController();
  String? _avatarPath;

  Future<void> _pickAvatar() async {
    final String? pickedPath = await pickProfileImageFromSheet(context);
    if (pickedPath != null && mounted) {
      setState(() => _avatarPath = pickedPath);
    }
  }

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
    if (_addressController.text.isEmpty) {
      _addressController.text = session.readDetail('address');
    }
    if (_districtController.text.isEmpty) {
      _districtController.text = session.readDetail('district');
    }
    if (_pinCodeController.text.isEmpty) {
      _pinCodeController.text =
          session.readDetail('pin_code', treatZeroAsEmpty: true);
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
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _districtController.dispose();
    _pinCodeController.dispose();
    super.dispose();
  }

  void _handleNext() {
    if (widget.onNext != null) {
      widget.onNext!();
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();

    final OwnerPersonalInfo personalInfo = OwnerPersonalInfo(
      fullName: _nameController.text.trim(),
      mobile: _phoneController.text.trim(),
      email: _emailController.text.trim(),
      address: _addressController.text.trim(),
      district: _districtController.text.trim(),
      pinCode: _pinCodeController.text.trim(),
      age: AppSession.instance.readDetail('age', treatZeroAsEmpty: true),
      profileImagePath: _avatarPath,
    );

    Navigator.of(context).push(
      PageRouteBuilder<void>(
        pageBuilder: (context, animation, secondaryAnimation) =>
            BusinessDetailsScreen(personalInfo: personalInfo),
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
    );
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
              const ProfileStepHeader(activeStep: 1),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(18.w, 18.h, 18.w, 20.h),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        Text(
                          ts.tr('Personal information'),
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: ts.fontSize(16).sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primaryColor,
                          ),
                        ),
                        SizedBox(height: 16.h),
                        ProfileAvatarPicker(
                          imagePath: _avatarPath,
                          imageUrl: remoteImageUrl,
                          onTap: _pickAvatar,
                        ),
                        SizedBox(height: 20.h),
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
                        SizedBox(height: 22.h),
                        ProfilePrimaryButton(
                          label: 'Next',
                          onPressed: _handleNext,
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
