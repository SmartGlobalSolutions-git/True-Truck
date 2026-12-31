import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:truetruck/common_screens/login_screen.dart';
import 'package:truetruck/common_screens/privacy_policy.dart';
import 'package:truetruck/common_screens/terms_conditions.dart';
import 'package:truetruck/constants/app_colors.dart';
import 'package:truetruck/services/app_session.dart';
import 'package:truetruck/services/login_api.dart';
import 'package:truetruck/services/profile_api.dart';
import 'package:truetruck/services/translation_service.dart';
import 'package:truetruck/truck_owner/profile/personal_info_screen.dart';
import 'package:truetruck/widgets/platform_image.dart';
import 'package:truetruck/widgets/profile_form_widgets.dart';

class OwnerProfileScreen extends StatefulWidget {
  const OwnerProfileScreen({
    super.key,
    this.userName,
    this.phoneNumber,
    this.email,
    this.onBack,
    this.onUpdateProfile,
    this.onLogout,
  });

  final String? userName;
  final String? phoneNumber;
  final String? email;
  final VoidCallback? onBack;
  final VoidCallback? onUpdateProfile;
  final VoidCallback? onLogout;

  @override
  State<OwnerProfileScreen> createState() => _OwnerProfileScreenState();
}

class _OwnerProfileScreenState extends State<OwnerProfileScreen> {
  String? _profileImagePath;

  static const Color _screenBackground = Color(0xFFF8FAFD);

  bool _isLoggingOut = false;

  String _tr(String text) => TranslationService.instance.tr(text);
  double _fs(double base) => TranslationService.instance.fontSize(base).sp;

  @override
  void initState() {
    super.initState();
    TranslationService.instance.addListener(_onTranslationChanged);
    _loadLatestProfile();
  }

  @override
  void dispose() {
    TranslationService.instance.removeListener(_onTranslationChanged);
    super.dispose();
  }

  void _onTranslationChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _loadLatestProfile() async {
    if (AppSession.instance.userId == null) return;
    final ProfileApiResponse result = await ProfileApi.fetchProfile();
    if (!mounted || !result.success) return;
    setState(() {});
  }

  String get _displayName {
    if (widget.userName != null && widget.userName!.trim().isNotEmpty) {
      return widget.userName!.trim();
    }
    final AppSession session = AppSession.instance;
    final String fullName = session.readDetail('full_name');
    if (fullName.isNotEmpty) return fullName;
    final String companyName = session.readDetail('company_name');
    if (companyName.isNotEmpty) return companyName;
    return session.compName;
  }

  String get _displayPhone {
    if (widget.phoneNumber != null && widget.phoneNumber!.trim().isNotEmpty) {
      return widget.phoneNumber!.trim();
    }
    final AppSession session = AppSession.instance;
    final String detailMobile = session.readDetail('mobile');
    if (detailMobile.isNotEmpty) return detailMobile;
    return session.mobile;
  }

  String get _displayEmail {
    if (widget.email != null && widget.email!.trim().isNotEmpty) {
      return widget.email!.trim();
    }
    final AppSession session = AppSession.instance;
    final String email = session.readDetail('email');
    if (email.isNotEmpty) return email;
    return session.readDetail('business_email');
  }

  String get _displayImageUrl => AppSession.instance.profileImageUrl;

  Future<void> _showImageSourceSheet() async {
    final String? pickedPath = await pickProfileImageFromSheet(context);
    if (pickedPath == null || !mounted) return;

    setState(() => _profileImagePath = pickedPath);

    final AppSession session = AppSession.instance;
    if (session.userId == null) return;

    final ProfileApiResponse result = await ProfileApi.insertProfile(
      fullName: session.readDetail('full_name'),
      email: session.readDetail('email'),
      mobile: _displayPhone,
      address: session.readDetail('address'),
      district: session.readDetail('district'),
      pinCode: session.readDetail('pin_code', treatZeroAsEmpty: true),
      age: session.readDetail('age', treatZeroAsEmpty: true),
      companyName: session.readDetail('company_name'),
      businessEmail: session.readDetail('business_email'),
      businessAddress: session.readDetail('business_add'),
      businessDistrict: session.readDetail('business_dis'),
      businessPin: session.readDetail('business_pin', treatZeroAsEmpty: true),
      businessType: session.readDetail('business_type'),
      gstNo: session.readDetail('gst_no', treatZeroAsEmpty: true),
      profileImagePath: pickedPath,
    );
    if (!mounted) return;

    if (result.success) {
      await ProfileApi.fetchProfile();
      if (mounted) {
        setState(() {});
      }
    }

    if (mounted && result.message.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.message)),
      );
    }
  }

  Future<void> _handleUpdateProfile() async {
    if (widget.onUpdateProfile != null) {
      widget.onUpdateProfile!();
      return;
    }

    await Navigator.of(context).push(
      PageRouteBuilder<void>(
        pageBuilder: (context, animation, secondaryAnimation) =>
            PersonalInfoScreen(initialPhoneNumber: _displayPhone),
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
    );
    await _loadLatestProfile();
  }

  Future<void> _selectLanguage(String lang) async {
    if (lang == TranslationService.instance.currentLanguage) return;

    if (lang != TranslationService.english) {
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => PopScope(
          canPop: false,
          child: AlertDialog(
            backgroundColor: Colors.white,
            content: Row(
              children: [
                const CircularProgressIndicator(
                  color: AppColors.primaryColor,
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: Text(
                    'Translating to $lang...',
                    style: GoogleFonts.poppins(
                      fontSize: 13.5.sp,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final TranslationResult result =
        await TranslationService.instance.setLanguage(lang);

    if (lang != TranslationService.english && mounted) {
      Navigator.of(context, rootNavigator: true).pop();
    }
    if (!mounted) return;

    if (!result.success && result.errorMessage.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.errorMessage)),
      );
    }
  }

  void _showLanguagePicker() {
    final String currentLanguage = TranslationService.instance.currentLanguage;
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
            padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 20.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _tr('Select Language'),
                  style: GoogleFonts.poppins(
                    fontSize: _fs(16),
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryColor,
                  ),
                ),
                SizedBox(height: 12.h),
                ...TranslationService.supportedLanguages.map((lang) {
                  final bool isSelected = currentLanguage == lang;
                  return Padding(
                    padding: EdgeInsets.only(bottom: 10.h),
                    child: Material(
                      color: isSelected
                          ? AppColors.legalIntroBg
                          : Colors.white,
                      borderRadius: BorderRadius.circular(12.r),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12.r),
                        onTap: () {
                          Navigator.of(sheetContext).pop();
                          _selectLanguage(lang);
                        },
                        child: Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(
                            horizontal: 14.w,
                            vertical: 13.h,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primaryColor
                                  : AppColors.legalCardBorder,
                              width: isSelected ? 1.4 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _tr(lang),
                                  style: GoogleFonts.poppins(
                                    fontSize: _fs(14),
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                    color: isSelected
                                        ? AppColors.primaryColor
                                        : AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              Icon(
                                isSelected
                                    ? Icons.check_circle
                                    : Icons.radio_button_unchecked,
                                color: isSelected
                                    ? AppColors.primaryColor
                                    : AppColors.textMuted,
                                size: 20.sp,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showInfoDialog(String title, String body) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text(
          _tr(title),
          style: GoogleFonts.poppins(
            fontSize: _fs(16),
            fontWeight: FontWeight.w600,
            color: AppColors.primaryColor,
          ),
        ),
        content: Text(
          _tr(body),
          style: GoogleFonts.poppins(
            fontSize: _fs(13),
            color: AppColors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(
              _tr('Close'),
              style: GoogleFonts.poppins(
                fontSize: _fs(14),
                fontWeight: FontWeight.w600,
                color: AppColors.primaryColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _handleLogout() {
    if (widget.onLogout != null) {
      widget.onLogout!();
      return;
    }

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text(
          _tr('Logout'),
          style: GoogleFonts.poppins(
            fontSize: _fs(16),
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        content: Text(
          _tr('Are you sure you want to logout from TrueTruck?'),
          style: GoogleFonts.poppins(
            fontSize: _fs(13),
            color: AppColors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(
              _tr('Cancel'),
              style: GoogleFonts.poppins(
                fontSize: _fs(14),
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          TextButton(
            onPressed: _isLoggingOut
                ? null
                : () async {
                    Navigator.of(dialogContext).pop();
                    if (_isLoggingOut) return;
                    setState(() => _isLoggingOut = true);

                    final LogoutApiResponse result = await LoginApi.logout();
                    if (!mounted) return;
                    setState(() => _isLoggingOut = false);

                    if (result.error) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            result.errorMsg.isNotEmpty
                                ? result.errorMsg
                                : 'Unable to logout. Please try again.',
                          ),
                        ),
                      );
                      return;
                    }

                    if (result.errorMsg.isNotEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(result.errorMsg)),
                      );
                    }

                    Navigator.of(context).pushAndRemoveUntil(
                      PageRouteBuilder<void>(
                        pageBuilder: (context, animation, secondaryAnimation) =>
                            const LoginScreen(),
                        transitionDuration: Duration.zero,
                        reverseTransitionDuration: Duration.zero,
                      ),
                      (route) => false,
                    );
                  },
            child: Text(
              _tr('Logout'),
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: AppColors.logoutRed,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: _screenBackground,
        body: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              16.w,
              10.h,
              16.w,
              20.h + MediaQuery.paddingOf(context).bottom,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    InkWell(
                      borderRadius: BorderRadius.circular(20.r),
                      onTap:
                          widget.onBack ??
                          () => Navigator.of(context).maybePop(),
                      child: Padding(
                        padding: EdgeInsets.all(6.w),
                        child: Icon(
                          Icons.arrow_back_ios_new,
                          size: 20.sp,
                          color: AppColors.primaryColor,
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        _tr('Profile'),
                        style: GoogleFonts.poppins(
                          fontSize: _fs(20),
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 18.h),
                _ProfileBannerCard(
                  imagePath: _profileImagePath,
                  imageUrl: _displayImageUrl,
                  userName: _displayName,
                  phoneNumber: _displayPhone,
                  email: _displayEmail,
                  onAvatarTap: _showImageSourceSheet,
                  onUpdateProfile: _handleUpdateProfile,
                ),
                SizedBox(height: 18.h),
                _ProfileMenuItem(
                  icon: Icons.language,
                  title: _tr('Language'),
                  trailingText: _tr(TranslationService.instance.currentLanguage),
                  onTap: _showLanguagePicker,
                ),
                SizedBox(height: 10.h),
                _ProfileMenuItem(
                  icon: Icons.headset_mic_outlined,
                  title: _tr('Help & Support'),
                  onTap: () => _showInfoDialog(
                    'Help & Support',
                    'Need assistance with bookings or listings? Contact support@truetruck.in.',
                  ),
                ),
                SizedBox(height: 10.h),
                _ProfileMenuItem(
                  icon: Icons.description_outlined,
                  title: _tr('Terms & Conditions'),
                  onTap: () {
                    Navigator.of(context).push(
                      PageRouteBuilder<void>(
                        pageBuilder: (context, animation, secondaryAnimation) =>
                            const TermsConditionsScreen(),
                        transitionDuration: Duration.zero,
                        reverseTransitionDuration: Duration.zero,
                      ),
                    );
                  },
                ),
                SizedBox(height: 10.h),
                _ProfileMenuItem(
                  icon: Icons.verified_user_outlined,
                  title: _tr('Privacy Policy'),
                  onTap: () {
                    Navigator.of(context).push(
                      PageRouteBuilder<void>(
                        pageBuilder: (context, animation, secondaryAnimation) =>
                            const PrivacyPolicyScreen(),
                        transitionDuration: Duration.zero,
                        reverseTransitionDuration: Duration.zero,
                      ),
                    );
                  },
                ),
                SizedBox(height: 10.h),
                _ProfileMenuItem(
                  icon: Icons.info_outline,
                  title: _tr('About'),
                  onTap: () => _showInfoDialog(
                    'About TrueTruck',
                    'TrueTruck connects verified truck owners and shippers for reliable freight transport.',
                  ),
                ),
                SizedBox(height: 10.h),
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14.r),
                    border: Border.all(
                      color: AppColors.logoutRed,
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(14.r),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14.r),
                      onTap: _handleLogout,
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14.w,
                          vertical: 14.h,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.logout,
                              size: 20.sp,
                              color: AppColors.logoutRed,
                            ),
                            SizedBox(width: 8.w),
                            Text(
                              _tr('Logout'),
                              style: GoogleFonts.poppins(
                                fontSize: _fs(15),
                                fontWeight: FontWeight.w600,
                                color: AppColors.logoutRed,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileBannerCard extends StatelessWidget {
  const _ProfileBannerCard({
    required this.imagePath,
    required this.imageUrl,
    required this.userName,
    required this.phoneNumber,
    required this.email,
    required this.onAvatarTap,
    required this.onUpdateProfile,
  });

  final String? imagePath;
  final String imageUrl;
  final String userName;
  final String phoneNumber;
  final String email;
  final VoidCallback onAvatarTap;
  final VoidCallback onUpdateProfile;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18.r),
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF15294B), Color(0xFF1D4A96)],
          ),
        ),
        child: CustomPaint(
          painter: _CardRingsPainter(),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onUpdateProfile,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 18.h),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: onAvatarTap,
                      child: SizedBox(
                        width: 70.w,
                        height: 70.w,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              width: 70.w,
                              height: 70.w,
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: ClipOval(
                                child: imagePath != null
                                    ? PlatformImage(
                                        path: imagePath,
                                        width: 70.w,
                                        height: 70.w,
                                        fit: BoxFit.cover,
                                      )
                                    : imageUrl.isNotEmpty
                                        ? Image.network(
                                            imageUrl,
                                            width: 70.w,
                                            height: 70.w,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, _, _) => Icon(
                                              Icons.person,
                                              size: 40.sp,
                                              color: AppColors.primaryColor,
                                            ),
                                          )
                                        : Icon(
                                            Icons.person,
                                            size: 40.sp,
                                            color: AppColors.primaryColor,
                                          ),
                              ),
                            ),
                            Positioned(
                              right: -2.w,
                              bottom: -2.w,
                              child: Container(
                                width: 26.w,
                                height: 26.w,
                                decoration: BoxDecoration(
                                  color: AppColors.primaryColor,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 1,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Icon(
                                  Icons.camera_alt_outlined,
                                  size: 14.sp,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(width: 16.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (userName.isNotEmpty)
                            Text(
                              userName,
                              style: GoogleFonts.poppins(
                                fontSize: 17.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          if (phoneNumber.isNotEmpty) ...[
                            SizedBox(height: 2.h),
                            Text(
                              phoneNumber,
                              style: GoogleFonts.poppins(
                                fontSize: 12.5.sp,
                                fontWeight: FontWeight.w400,
                                color: Colors.white,
                              ),
                            ),
                          ],
                          if (email.isNotEmpty) ...[
                            SizedBox(height: 2.h),
                            Text(
                              email,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                fontSize: 12.5.sp,
                                fontWeight: FontWeight.w400,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Icon(
                      Icons.chevron_right,
                      size: 28.sp,
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CardRingsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width * 0.9, size.height * 0.16);
    final Paint paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14;

    canvas.drawCircle(center, 44, paint);
    canvas.drawCircle(center, 74, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ProfileMenuItem extends StatelessWidget {
  const _ProfileMenuItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.trailingText,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final String? trailingText;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14.r),
        child: InkWell(
          borderRadius: BorderRadius.circular(14.r),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            child: Row(
              children: [
                Container(
                  width: 34.w,
                  height: 34.w,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5FB),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  alignment: Alignment.center,
                  child: Icon(icon, size: 18.sp, color: AppColors.primaryColor),
                ),
                SizedBox(width: 14.w),
                Expanded(
                  child: Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: TranslationService.instance.fontSize(14).sp,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                if (trailingText != null) ...[
                  SizedBox(width: 8.w),
                  Text(
                    trailingText!,
                    style: GoogleFonts.poppins(
                      fontSize: TranslationService.instance.fontSize(13).sp,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  SizedBox(width: 6.w),
                ],
                Icon(
                  Icons.chevron_right,
                  size: 20.sp,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
