import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:truetruck/common_screens/login_screen.dart';
import 'package:truetruck/constants/app_colors.dart';
import 'package:truetruck/customer/customer_profile_screen.dart';
import 'package:truetruck/services/app_session.dart';
import 'package:truetruck/services/login_api.dart';
import 'package:truetruck/services/profile_api.dart';
import 'package:truetruck/services/translation_service.dart';
import 'package:truetruck/truck_owner/profile/personal_info_screen.dart';
import 'package:truetruck/widgets/bottomnav_customer.dart';
import 'package:truetruck/widgets/bottomnav_owner.dart';

export 'package:truetruck/services/app_session.dart' show UserRole;

class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({
    super.key,
    this.onRoleSelected,
    this.mobileNumber,
    this.sType = '2',
    this.referralCode,
  });

  final ValueChanged<UserRole>? onRoleSelected;
  final String? mobileNumber;
  final String sType;
  final String? referralCode;

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen> {
  bool _isSubmitting = false;

  Future<void> _selectRole(UserRole role) async {
    if (widget.onRoleSelected != null) {
      widget.onRoleSelected!(role);
      return;
    }

    final String? mobile = widget.mobileNumber;
    if (mobile == null || mobile.isEmpty) {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder<void>(
          pageBuilder: (context, animation, secondaryAnimation) =>
              LoginScreen(role: role),
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
        ),
      );
      return;
    }

    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);

    final LoginApiResponse result = await LoginApi.sendOtp(
      mobile: mobile,
      sType: widget.sType,
      referralCode: widget.referralCode,
      roleId: role.roleId,
      updateRoleOnly: true,
    );
    if (!mounted) return;

    if (result.error) {
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.errorMsg.isNotEmpty
                ? result.errorMsg
                : 'Failed to update role. Please try again.',
          ),
        ),
      );
      return;
    }

    final UserRole activeRole = UserRole.fromRoleId(result.roleId) ?? role;
    await AppSession.instance.saveUserRole(activeRole);
    if (AppSession.instance.userId != null) {
      await ProfileApi.fetchProfile();
    }
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    final bool profileComplete = AppSession.instance
        .hasCompletedMandatoryProfile(activeRole);

    if (profileComplete) {
      final Widget homeScreen = activeRole == UserRole.truckOwner
          ? const OwnerBottomNav()
          : const CustomerBottomNav();
      Navigator.of(context).pushAndRemoveUntil(
        PageRouteBuilder<void>(
          pageBuilder: (context, animation, secondaryAnimation) => homeScreen,
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
        ),
        (route) => false,
      );
      return;
    }

    final Widget profileScreen = activeRole == UserRole.truckOwner
        ? PersonalInfoScreen(initialPhoneNumber: mobile)
        : CustomerProfileScreen(initialPhoneNumber: mobile);
    Navigator.of(context).pushAndRemoveUntil(
      PageRouteBuilder<void>(
        pageBuilder: (context, animation, secondaryAnimation) => profileScreen,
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
              child: Stack(
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Column(
                      children: [
                        SizedBox(height: 36.h),
                        Image.asset(
                          'assets/login_images/logo.png',
                          width: 96.w,
                          fit: BoxFit.contain,
                        ),
                        SizedBox(height: 44.h),
                        Text(
                          ts.tr('Choose Your Role'),
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: ts.fontSize(22).sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 10.h),
                        Text(
                          ts.tr('Select how you want to use the app'),
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: ts.fontSize(15).sp,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textMuted,
                          ),
                        ),
                        SizedBox(height: 36.h),
                        _RoleCard(
                          iconPath: 'assets/login_images/person.png',
                          title: ts.tr('I’m a Customer'),
                          subtitle: ts.tr('Book a truck for your goods'),
                          onTap: () => _selectRole(UserRole.customer),
                        ),
                        SizedBox(height: 20.h),
                        _RoleCard(
                          iconPath: 'assets/login_images/truck.png',
                          title: ts.tr('I’m a Truck Owner'),
                          subtitle: ts.tr('Book a truck for your goods'),
                          onTap: () => _selectRole(UserRole.truckOwner),
                        ),
                        SizedBox(height: 20.h),
                      ],
                    ),
                  ),
                  if (_isSubmitting)
                    Container(
                      color: Colors.black.withValues(alpha: 0.15),
                      alignment: Alignment.center,
                      child: const CircularProgressIndicator(
                        color: AppColors.primaryColor,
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

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.iconPath,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String iconPath;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(20.r),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 22.w, vertical: 18.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(
              color: AppColors.roleBorderColor,
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 56.w,
                height: 56.w,
                decoration: const BoxDecoration(
                  color: AppColors.roleBorderColor,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Image.asset(
                  iconPath,
                  width: 28.w,
                  height: 28.w,
                  color: Colors.white,
                  fit: BoxFit.contain,
                ),
              ),
              SizedBox(width: 24.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.poppins(
                        fontSize: TranslationService.instance.fontSize(17).sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      subtitle,
                      style: GoogleFonts.poppins(
                        fontSize: TranslationService.instance.fontSize(13).sp,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textSecondary,
                      ),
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
