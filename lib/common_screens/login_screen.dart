import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:truetruck/common_screens/otp_screen.dart';
import 'package:truetruck/common_screens/privacy_policy.dart';
import 'package:truetruck/common_screens/role_selection.dart';
import 'package:truetruck/common_screens/terms_conditions.dart';
import 'package:truetruck/constants/app_colors.dart';
import 'package:truetruck/customer/customer_profile_screen.dart';
import 'package:truetruck/services/app_session.dart';
import 'package:truetruck/services/login_api.dart';
import 'package:truetruck/services/profile_api.dart';
import 'package:truetruck/services/translation_service.dart';
import 'package:truetruck/truck_owner/profile/personal_info_screen.dart';
import 'package:truetruck/widgets/bottomnav_customer.dart';
import 'package:truetruck/widgets/bottomnav_owner.dart';

enum OtpChannel { whatsapp, sms }

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    this.role,
    this.onSendOtp,
  });

  final UserRole? role;
  final void Function(
    String mobileNumber,
    OtpChannel channel,
    String? referralCode,
  )? onSendOtp;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _referralController = TextEditingController();
  late final TapGestureRecognizer _termsRecognizer;
  late final TapGestureRecognizer _privacyRecognizer;

  OtpChannel _selectedChannel = OtpChannel.sms;
  bool _hasReferralCode = false;
  bool _isMobileValid = false;
  bool _isSendingOtp = false;

  static const Color _disabledButtonColor = Color(0xFF84B9FF);
  static const Color _inputBorderColor = Color(0xFF9E9E9E);

  String get _loginTitle {
    if (widget.role == UserRole.customer) return 'Customer Login';
    if (widget.role == UserRole.truckOwner) return 'Truck Owner Login';
    return 'Login';
  }

  String get _sType => _selectedChannel == OtpChannel.whatsapp ? '1' : '2';

  @override
  void initState() {
    super.initState();
    _mobileController.addListener(_onMobileChanged);
    _termsRecognizer = TapGestureRecognizer()..onTap = _openTermsScreen;
    _privacyRecognizer = TapGestureRecognizer()..onTap = _openPrivacyScreen;
  }

  void _openTermsScreen() {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const TermsConditionsScreen(),
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
    );
  }

  void _openPrivacyScreen() {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const PrivacyPolicyScreen(),
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
    );
  }

  void _onMobileChanged() {
    final bool valid = _mobileController.text.trim().length == 10;
    if (valid != _isMobileValid) {
      setState(() => _isMobileValid = valid);
    }
  }

  @override
  void dispose() {
    _mobileController.removeListener(_onMobileChanged);
    _mobileController.dispose();
    _referralController.dispose();
    _termsRecognizer.dispose();
    _privacyRecognizer.dispose();
    super.dispose();
  }

  Future<void> _handleSendOtp() async {
    if (!_isMobileValid || _isSendingOtp) return;
    FocusScope.of(context).unfocus();
    final String mobileNumber = _mobileController.text.trim();
    final String? referral =
        _hasReferralCode && _referralController.text.trim().isNotEmpty
            ? _referralController.text.trim()
            : null;
    if (widget.onSendOtp != null) {
      widget.onSendOtp!(mobileNumber, _selectedChannel, referral);
      return;
    }

    setState(() => _isSendingOtp = true);
    final LoginApiResponse result = await LoginApi.sendOtp(
      mobile: mobileNumber,
      sType: _sType,
      referralCode: referral,
      roleId: widget.role?.roleId,
    );
    if (!mounted) return;
    setState(() => _isSendingOtp = false);

    if (result.error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.errorMsg.isNotEmpty
                ? result.errorMsg
                : 'Failed to send OTP. Please try again.',
          ),
        ),
      );
      return;
    }

    final UserRole? loginRole =
        widget.role ?? UserRole.fromRoleId(result.roleId);

    showOtpBottomSheet(
      context: context,
      mobileNumber: mobileNumber,
      token: result.fToken,
      onResendOtp: () => LoginApi.sendOtp(
        mobile: mobileNumber,
        sType: _sType,
        referralCode: referral,
        roleId: loginRole?.roleId,
      ),
      onVerifySuccess: (verifyResult) async {
        final UserRole? resolvedRole =
            loginRole ?? UserRole.fromRoleId(verifyResult.roleId);

        if (result.isNewUser || resolvedRole == null) {
          if (!mounted) return;
          Navigator.of(context).pop();
          Navigator.of(context).pushReplacement(
            PageRouteBuilder<void>(
              pageBuilder: (context, animation, secondaryAnimation) =>
                  RoleSelectionScreen(
                    mobileNumber: mobileNumber,
                    sType: _sType,
                    referralCode: referral,
                  ),
              transitionDuration: Duration.zero,
              reverseTransitionDuration: Duration.zero,
            ),
          );
          return;
        }

        await AppSession.instance.saveUserRole(resolvedRole);
        if (AppSession.instance.userId != null) {
          await ProfileApi.fetchProfile();
        }
        if (!mounted) return;

        Navigator.of(context).pop();
        final bool profileComplete = AppSession.instance
            .hasCompletedMandatoryProfile(resolvedRole);

        if (profileComplete) {
          final Widget homeScreen = resolvedRole == UserRole.truckOwner
              ? const OwnerBottomNav()
              : const CustomerBottomNav();
          Navigator.of(context).pushAndRemoveUntil(
            PageRouteBuilder<void>(
              pageBuilder: (context, animation, secondaryAnimation) =>
                  homeScreen,
              transitionDuration: Duration.zero,
              reverseTransitionDuration: Duration.zero,
            ),
            (route) => false,
          );
          return;
        }

        final Widget profileScreen = resolvedRole == UserRole.truckOwner
            ? PersonalInfoScreen(initialPhoneNumber: mobileNumber)
            : CustomerProfileScreen(initialPhoneNumber: mobileNumber);
        Navigator.of(context).pushReplacement(
          PageRouteBuilder<void>(
            pageBuilder: (context, animation, secondaryAnimation) =>
                profileScreen,
            transitionDuration: Duration.zero,
            reverseTransitionDuration: Duration.zero,
          ),
        );
      },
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
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Column(
                      children: [
                        SizedBox(height: 64.h),
                        Image.asset(
                          'assets/login_images/logo.png',
                          width: 152.w,
                          fit: BoxFit.contain,
                        ),
                        SizedBox(height: 52.h),
                        Text(
                          ts.tr(_loginTitle),
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: ts.fontSize(22).sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          ts.tr('Enter your mobile number to continue'),
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: ts.fontSize(14.5).sp,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textMuted,
                          ),
                        ),
                        SizedBox(height: 36.h),
                        Container(
                          height: 54.h,
                          padding: EdgeInsets.symmetric(horizontal: 14.w),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(
                              color: _inputBorderColor,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Text(
                                '+91',
                                style: GoogleFonts.poppins(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Container(
                                width: 1,
                                height: 24.h,
                                color: const Color(0xFFBDBDBD),
                              ),
                              SizedBox(width: 14.w),
                              Expanded(
                                child: TextField(
                                  controller: _mobileController,
                                  keyboardType: TextInputType.phone,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(10),
                                  ],
                                  style: GoogleFonts.poppins(
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textPrimary,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: ts.tr('Enter Mobile Number'),
                                    hintStyle: GoogleFonts.poppins(
                                      fontSize: ts.fontSize(14).sp,
                                      fontWeight: FontWeight.w400,
                                      color: AppColors.textMuted,
                                    ),
                                    border: InputBorder.none,
                                    isCollapsed: true,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 24.h),
                        Row(
                          children: [
                            Expanded(
                              child: _ChannelButton(
                                iconPath: 'assets/login_images/sms.png',
                                iconColor: AppColors.primaryColor,
                                label: 'SMS',
                                isSelected: _selectedChannel == OtpChannel.sms,
                                onTap: () {
                                  setState(
                                    () => _selectedChannel = OtpChannel.sms,
                                  );
                                },
                              ),
                            ),
                            SizedBox(width: 18.w),
                            Expanded(
                              child: _ChannelButton(
                                iconPath: 'assets/login_images/whatsapp.png',
                                label: 'Whatsapp',
                                isSelected:
                                    _selectedChannel == OtpChannel.whatsapp,
                                onTap: () {
                                  setState(
                                    () => _selectedChannel = OtpChannel.whatsapp,
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 20.h),
                        InkWell(
                          borderRadius: BorderRadius.circular(8.r),
                          onTap: () {
                            setState(() {
                              _hasReferralCode = !_hasReferralCode;
                              if (!_hasReferralCode) {
                                _referralController.clear();
                              }
                            });
                          },
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 4.h),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 22.w,
                                  height: 22.w,
                                  child: Checkbox(
                                    value: _hasReferralCode,
                                    onChanged: (value) {
                                      setState(() {
                                        _hasReferralCode = value ?? false;
                                        if (!_hasReferralCode) {
                                          _referralController.clear();
                                        }
                                      });
                                    },
                                    activeColor: AppColors.primaryColor,
                                    checkColor: Colors.white,
                                    side: const BorderSide(
                                      color: Color(0xFF8E8E93),
                                      width: 1,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(4.r),
                                    ),
                                    materialTapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: Text(
                                    ts.tr('I have a referral code'),
                                    style: GoogleFonts.poppins(
                                      fontSize: ts.fontSize(15).sp,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        AnimatedSize(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeInOut,
                          child: _hasReferralCode
                              ? Padding(
                                  padding: EdgeInsets.only(top: 14.h),
                                  child: Container(
                                    height: 52.h,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 14.w,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12.r),
                                      border: Border.all(
                                        color: _inputBorderColor,
                                        width: 1,
                                      ),
                                    ),
                                    alignment: Alignment.centerLeft,
                                    child: TextField(
                                      controller: _referralController,
                                      textCapitalization:
                                          TextCapitalization.characters,
                                      style: GoogleFonts.poppins(
                                        fontSize: 15.sp,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.textPrimary,
                                      ),
                                      decoration: InputDecoration(
                                        hintText: ts.tr('Enter Referral Code'),
                                        hintStyle: GoogleFonts.poppins(
                                          fontSize: ts.fontSize(14).sp,
                                          fontWeight: FontWeight.w400,
                                          color: AppColors.textMuted,
                                        ),
                                        border: InputBorder.none,
                                        isCollapsed: true,
                                      ),
                                    ),
                                  ),
                                )
                              : const SizedBox.shrink(),
                        ),
                        SizedBox(height: 40.h),
                        SizedBox(
                          width: double.infinity,
                          height: 50.h,
                          child: ElevatedButton(
                            onPressed: _isMobileValid && !_isSendingOtp
                                ? _handleSendOtp
                                : null,
                            style: ButtonStyle(
                              backgroundColor: WidgetStatePropertyAll<Color>(
                                _isMobileValid
                                    ? AppColors.primaryColor
                                    : _disabledButtonColor,
                              ),
                              foregroundColor:
                                  const WidgetStatePropertyAll<Color>(
                                Colors.white,
                              ),
                              elevation: const WidgetStatePropertyAll<double>(0),
                              shape: WidgetStatePropertyAll<OutlinedBorder>(
                                RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(28.r),
                                ),
                              ),
                            ),
                            child: _isSendingOtp
                                ? SizedBox(
                                    width: 22.w,
                                    height: 22.w,
                                    child: const CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(
                                    ts.tr('Send OTP'),
                                    style: GoogleFonts.poppins(
                                      fontSize: ts.fontSize(16).sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        ),
                        const Spacer(),
                        SizedBox(height: 24.h),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12.w),
                          child: Text.rich(
                            TextSpan(
                              text: '${ts.tr('By continuing, you agree to our')} ',
                              style: GoogleFonts.poppins(
                                fontSize: ts.fontSize(11.5).sp,
                                fontWeight: FontWeight.w400,
                                color: AppColors.textMuted,
                                height: 1.5,
                              ),
                              children: [
                                TextSpan(
                                  text: ts.tr('Terms of Service'),
                                  recognizer: _termsRecognizer,
                                  style: GoogleFonts.poppins(
                                    fontSize: ts.fontSize(11.5).sp,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.termsLinkColor,
                                  ),
                                ),
                                TextSpan(
                                  text: ' & ',
                                  style: GoogleFonts.poppins(
                                    fontSize: ts.fontSize(11.5).sp,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.termsLinkColor,
                                  ),
                                ),
                                TextSpan(
                                  text: ts.tr('Privacy Policy'),
                                  recognizer: _privacyRecognizer,
                                  style: GoogleFonts.poppins(
                                    fontSize: ts.fontSize(11.5).sp,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.termsLinkColor,
                                  ),
                                ),
                              ],
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        SizedBox(height: 20.h),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
        );
      },
    );
  }
}

class _ChannelButton extends StatelessWidget {
  const _ChannelButton({
    required this.iconPath,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.iconColor,
  });

  final String iconPath;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected
          ? AppColors.primaryColor.withValues(alpha: 0.06)
          : Colors.white,
      borderRadius: BorderRadius.circular(12.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(12.r),
        onTap: onTap,
        child: Container(
          height: 48.h,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: AppColors.primaryColor,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                iconPath,
                width: 22.w,
                height: 22.w,
                color: iconColor,
                fit: BoxFit.contain,
              ),
              SizedBox(width: 10.w),
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
