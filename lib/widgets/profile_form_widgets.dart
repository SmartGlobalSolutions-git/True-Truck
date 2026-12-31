import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:truetruck/constants/app_colors.dart';
import 'package:truetruck/services/translation_service.dart';
import 'package:truetruck/widgets/platform_image.dart';

class ProfileStepHeader extends StatelessWidget {
  const ProfileStepHeader({
    super.key,
    required this.activeStep,
    this.onBack,
  });

  /// 1 for Personal Information, 2 for Business Details.
  final int activeStep;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
          child: Row(
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(20.r),
                onTap: onBack ?? () => Navigator.of(context).maybePop(),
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
                child: Text(
                  TranslationService.instance.tr('Complete Your Profile'),
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: TranslationService.instance.fontSize(20).sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryColor,
                  ),
                ),
              ),
              SizedBox(width: 32.w),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  height: 3.h,
                  decoration: BoxDecoration(
                    color: activeStep == 1
                        ? AppColors.primaryColor
                        : AppColors.inactiveIndicatorColor,
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Container(
                  height: 3.h,
                  decoration: BoxDecoration(
                    color: activeStep == 2
                        ? AppColors.primaryColor
                        : AppColors.inactiveIndicatorColor,
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class ProfileLabeledField extends StatelessWidget {
  const ProfileLabeledField({
    super.key,
    required this.label,
    required this.hintText,
    required this.iconPath,
    required this.controller,
    this.isRequired = false,
    this.isOptional = false,
    this.keyboardType,
    this.inputFormatters,
    this.textCapitalization = TextCapitalization.none,
    this.validator,
  });

  final String label;
  final String hintText;
  final String iconPath;
  final TextEditingController controller;
  final bool isRequired;
  final bool isOptional;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final TextCapitalization textCapitalization;
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context) {
    final TranslationService ts = TranslationService.instance;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            text: ts.tr(label),
            style: GoogleFonts.poppins(
              fontSize: ts.fontSize(14).sp,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
            children: [
              if (isRequired)
                TextSpan(
                  text: ' *',
                  style: GoogleFonts.poppins(
                    fontSize: ts.fontSize(14).sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFFE53935),
                  ),
                ),
              if (isOptional)
                TextSpan(
                  text: ' (${ts.tr('Optional')})',
                  style: GoogleFonts.poppins(
                    fontSize: ts.fontSize(13.5).sp,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textMuted,
                  ),
                ),
            ],
          ),
        ),
        SizedBox(height: 8.h),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          textCapitalization: textCapitalization,
          validator: validator,
          style: GoogleFonts.poppins(
            fontSize: ts.fontSize(14).sp,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
          decoration: InputDecoration(
            hintText: ts.tr(hintText),
            hintStyle: GoogleFonts.poppins(
              fontSize: ts.fontSize(13.5).sp,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF9E9E9E),
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 14.w,
              vertical: 14.h,
            ),
            prefixIcon: Padding(
              padding: EdgeInsets.symmetric(horizontal: 14.w),
              child: Image.asset(
                iconPath,
                width: 20.w,
                height: 20.w,
                color: AppColors.primaryColor,
                fit: BoxFit.contain,
              ),
            ),
            prefixIconConstraints: BoxConstraints(
              minWidth: 46.w,
              minHeight: 20.w,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.r),
              borderSide: const BorderSide(
                color: Color(0xFFD0D5DD),
                width: 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.r),
              borderSide: const BorderSide(
                color: AppColors.primaryColor,
                width: 1,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.r),
              borderSide: BorderSide(
                color: Colors.red.shade600,
                width: 1,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.r),
              borderSide: BorderSide(
                color: Colors.red.shade600,
                width: 1,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class ProfilePrimaryButton extends StatelessWidget {
  const ProfilePrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50.h,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryColor,
          disabledBackgroundColor: AppColors.primaryColor,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28.r),
          ),
        ),
        child: isLoading
            ? SizedBox(
                width: 22.w,
                height: 22.w,
                child: const CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
            : Text(
                TranslationService.instance.tr(label),
                style: GoogleFonts.poppins(
                  fontSize: TranslationService.instance.fontSize(16).sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }
}

// class ProfileTermsFooter extends StatelessWidget {
//   const ProfileTermsFooter({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: EdgeInsets.symmetric(horizontal: 12.w),
//       child: Text.rich(
//         TextSpan(
//           text: 'By continuing, you agree to our ',
//           style: GoogleFonts.poppins(
//             fontSize: 11.5.sp,
//             fontWeight: FontWeight.w400,
//             color: AppColors.textMuted,
//             height: 1.5,
//           ),
//           children: [
//             TextSpan(
//               text: 'Terms of Service & Privacy Policy',
//               style: GoogleFonts.poppins(
//                 fontSize: 11.5.sp,
//                 fontWeight: FontWeight.w500,
//                 color: AppColors.termsLinkColor,
//               ),
//             ),
//           ],
//         ),
//         textAlign: TextAlign.center,
//       ),
//     );
//   }
// }

Future<String?> pickProfileImageFromSheet(BuildContext context) async {
  final ImageSource? source = await showModalBottomSheet<ImageSource>(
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
                TranslationService.instance.tr('Profile Photo'),
                style: GoogleFonts.poppins(
                  fontSize: TranslationService.instance.fontSize(16).sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryColor,
                ),
              ),
              SizedBox(height: 8.h),
              _ImageSourceTile(
                icon: Icons.photo_camera_outlined,
                label: TranslationService.instance.tr('Camera'),
                onTap: () =>
                    Navigator.of(sheetContext).pop(ImageSource.camera),
              ),
              _ImageSourceTile(
                icon: Icons.photo_library_outlined,
                label: TranslationService.instance.tr('Gallery'),
                onTap: () =>
                    Navigator.of(sheetContext).pop(ImageSource.gallery),
              ),
            ],
          ),
        ),
      );
    },
  );

  if (source == null) return null;

  try {
    final XFile? picked = await ImagePicker().pickImage(
      source: source,
      imageQuality: 85,
    );
    return picked?.path;
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            source == ImageSource.camera
                ? 'Unable to open camera on this device.'
                : 'Unable to open gallery on this device.',
          ),
        ),
      );
    }
    return null;
  }
}

class _ImageSourceTile extends StatelessWidget {
  const _ImageSourceTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 40.w,
        height: 40.w,
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5FB),
          borderRadius: BorderRadius.circular(10.r),
        ),
        alignment: Alignment.center,
        child: Icon(
          icon,
          color: AppColors.primaryColor,
          size: 20.sp,
        ),
      ),
      title: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 14.sp,
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: onTap,
    );
  }
}

class ProfileAvatarPicker extends StatelessWidget {
  const ProfileAvatarPicker({
    super.key,
    this.imagePath,
    this.imageUrl,
    this.onTap,
  });

  final String? imagePath;
  final String? imageUrl;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    Widget avatarContent;
    if (imagePath != null && imagePath!.isNotEmpty) {
      avatarContent = PlatformImage(
        path: imagePath,
        width: 112.w,
        height: 112.w,
        fit: BoxFit.cover,
      );
    } else if (imageUrl != null && imageUrl!.isNotEmpty) {
      avatarContent = Image.network(
        imageUrl!,
        width: 112.w,
        height: 112.w,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Icon(
          Icons.person,
          size: 72.sp,
          color: AppColors.primaryColor,
        ),
      );
    } else {
      avatarContent = Icon(
        Icons.person,
        size: 72.sp,
        color: AppColors.primaryColor,
      );
    }

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 112.w,
        height: 112.w,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 112.w,
              height: 112.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFD8F3FF),
                    Color(0xFF7DD3FC),
                  ],
                ),
                border: Border.all(
                  color: AppColors.primaryColor,
                  width: 2,
                ),
              ),
              child: ClipOval(child: avatarContent),
            ),
            Positioned(
              right: 2.w,
              bottom: 2.w,
              child: Container(
                width: 30.w,
                height: 30.w,
                decoration: BoxDecoration(
                  color: AppColors.primaryColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.camera_alt_outlined,
                  size: 16.sp,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
