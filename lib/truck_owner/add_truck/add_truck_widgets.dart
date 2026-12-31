import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:truetruck/constants/app_colors.dart';
import 'package:truetruck/services/translation_service.dart';

class AddTruckAppBar extends StatelessWidget {
  const AddTruckAppBar({
    super.key,
    required this.title,
    this.onBack,
    this.trailing,
    this.showBottomBorder = false,
  });

  final String title;
  final VoidCallback? onBack;
  final Widget? trailing;
  final bool showBottomBorder;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: showBottomBorder
            ? const Border(
                bottom: BorderSide(
                  color: Color(0x66C5C6D3),
                  width: 1,
                ),
              )
            : null,
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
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
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  TranslationService.instance.tr(title),
                  style: GoogleFonts.poppins(
                    fontSize: TranslationService.instance.fontSize(20).sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryColor,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}

class AddTruckStepIndicator extends StatelessWidget {
  const AddTruckStepIndicator({
    super.key,
    required this.currentStep,
  });

  /// 1, 2, or 3.
  final int currentStep;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 14.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _StepCircle(step: 1, isActive: currentStep >= 1),
          _StepConnector(),
          _StepCircle(step: 2, isActive: currentStep >= 2),
          _StepConnector(),
          _StepCircle(step: 3, isActive: currentStep >= 3),
        ],
      ),
    );
  }
}

class _StepCircle extends StatelessWidget {
  const _StepCircle({required this.step, required this.isActive});

  final int step;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28.w,
      height: 28.w,
      decoration: BoxDecoration(
        color: isActive ? AppColors.primaryColor : const Color(0xFFF0F0F0),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        '$step',
        style: GoogleFonts.poppins(
          fontSize: 13.sp,
          fontWeight: FontWeight.w600,
          color: isActive ? Colors.white : AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _StepConnector extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36.w,
      height: 1.2,
      margin: EdgeInsets.symmetric(horizontal: 6.w),
      color: const Color(0xFFDCDCE2),
    );
  }
}

class AddTruckFieldLabel extends StatelessWidget {
  const AddTruckFieldLabel({
    super.key,
    required this.label,
    this.isRequired = false,
    this.isOptional = false,
  });

  final String label;
  final bool isRequired;
  final bool isOptional;

  @override
  Widget build(BuildContext context) {
    final TranslationService ts = TranslationService.instance;
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Text.rich(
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
                  fontSize: ts.fontSize(13).sp,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textPrimary,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

InputDecoration addTruckInputDecoration({
  required String hintText,
  Widget? prefixIcon,
  Widget? suffixIcon,
  EdgeInsetsGeometry? contentPadding,
}) {
  return InputDecoration(
    hintText: TranslationService.instance.tr(hintText),
    hintStyle: GoogleFonts.poppins(
      fontSize: TranslationService.instance.fontSize(12).sp,
      fontWeight: FontWeight.w400,
      color: const Color(0x66000000),
    ),
    filled: true,
    fillColor: Colors.white,
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    contentPadding: contentPadding ??
        EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10.r),
      borderSide: const BorderSide(
        color: Color(0x45000000),
        width: 0.5,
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
  );
}

class AddTruckGradientButton extends StatelessWidget {
  const AddTruckGradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool isLoading;

  static const LinearGradient _buttonGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    stops: [0.0, 0.9817],
    colors: [
      Color(0xFF002B70),
      Color(0xFF006EE7),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 50.h,
      decoration: BoxDecoration(
        gradient: _buttonGradient,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12.r),
        child: InkWell(
          borderRadius: BorderRadius.circular(12.r),
          onTap: isLoading ? null : onPressed,
          child: Center(
            child: isLoading
                ? SizedBox(
                    width: 22.w,
                    height: 22.w,
                    child: const CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    TranslationService.instance.tr(label),
                    style: GoogleFonts.poppins(
                      fontSize: TranslationService.instance.fontSize(15.5).sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
