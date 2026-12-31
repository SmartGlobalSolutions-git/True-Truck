import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sms_autofill/sms_autofill.dart';
import 'package:truetruck/constants/app_colors.dart';
import 'package:truetruck/services/app_session.dart';
import 'package:truetruck/services/login_api.dart';
import 'package:truetruck/services/translation_service.dart';

Future<void> showOtpBottomSheet({
  required BuildContext context,
  required String mobileNumber,
  String? token,
  Future<void> Function()? onResendOtp,
  ValueChanged<String>? onVerifyOtp,
  FutureOr<void> Function(OtpVerifyResponse)? onVerifySuccess,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
    ),
    builder: (sheetContext) {
      return OtpBottomSheet(
        mobileNumber: mobileNumber,
        token: token,
        onResendOtp: onResendOtp,
        onVerifyOtp: onVerifyOtp,
        onVerifySuccess: onVerifySuccess,
      );
    },
  );
}

class OtpBottomSheet extends StatefulWidget {
  const OtpBottomSheet({
    super.key,
    required this.mobileNumber,
    this.token,
    this.onResendOtp,
    this.onVerifyOtp,
    this.onVerifySuccess,
  });

  final String mobileNumber;
  final String? token;
  final Future<void> Function()? onResendOtp;
  final ValueChanged<String>? onVerifyOtp;
  final FutureOr<void> Function(OtpVerifyResponse)? onVerifySuccess;

  /// Extracts a standalone 6-digit OTP from an incoming SMS message, ignoring
  /// phone numbers, longer IDs, and alphanumeric app signature hashes.
  static String? extractOtpFromSms(String rawMessage) {
    final String trimmed = rawMessage.trim();
    if (trimmed.isEmpty) return null;

    // 1. Prefer a standalone 6-digit code appearing right after an OTP keyword.
    final RegExp keywordOtpRegex = RegExp(
      r'(?:otp|code|pin|passcode|verification)\b[^\d]{0,30}(?<![A-Za-z0-9])(\d{6})(?![A-Za-z0-9])',
      caseSensitive: false,
    );
    final RegExpMatch? keywordMatch = keywordOtpRegex.firstMatch(trimmed);
    if (keywordMatch != null) {
      return keywordMatch.group(1);
    }

    // 2. Otherwise look for a standalone 6-digit token (not part of phone/ID/hash).
    final RegExp standaloneSixDigits = RegExp(
      r'(?<![A-Za-z0-9])\d{6}(?![A-Za-z0-9])',
    );
    final RegExpMatch? standaloneMatch =
        standaloneSixDigits.firstMatch(trimmed);
    if (standaloneMatch != null) {
      return standaloneMatch.group(0);
    }

    return null;
  }

  @override
  State<OtpBottomSheet> createState() => _OtpBottomSheetState();
}

class _OtpBottomSheetState extends State<OtpBottomSheet> {
  static const int _otpLength = 6;
  static const int _initialSeconds = 30;

  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;
  StreamSubscription<String>? _smsCodeSubscription;
  Timer? _resendTimer;
  int _secondsRemaining = _initialSeconds;
  String? _errorText;
  bool _isVerifying = false;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(_otpLength, (_) => TextEditingController());
    _focusNodes = List.generate(
      _otpLength,
      (index) => FocusNode(
        onKeyEvent: (node, event) => _handleKeyEvent(index, event),
      ),
    );
    _startResendTimer();
    _initSmsAutofill();
  }

  Future<void> _initSmsAutofill() async {
    if (!AppSession.shouldUsePlatformPlugins) return;
    _smsCodeSubscription?.cancel();
    _smsCodeSubscription = SmsAutoFill().code.listen((String code) {
      if (!mounted) return;
      _applyAutofilledCode(code);
    });
    try {
      // Pass a non-matching regex so SmsAutoFill delivers the full SMS text
      // instead of grabbing the first 6 digits of a phone number or ID.
      await SmsAutoFill().listenForCode(smsCodeRegexPattern: '(?!)');
    } catch (_) {
      // Ignore on unsupported platforms (Web / desktop).
    }
  }

  void _applyAutofilledCode(String rawCode) {
    debugPrint('=== SMS AUTOFILL RAW MESSAGE === $rawCode');
    final String? otp = OtpBottomSheet.extractOtpFromSms(rawCode);
    if (otp == null || otp.length != _otpLength) return;

    setState(() {
      _errorText = null;
      for (int i = 0; i < _otpLength; i++) {
        _controllers[i].text = otp[i];
      }
    });
    _focusNodes[_otpLength - 1].requestFocus();
    _handleVerify();
  }

  @override
  void dispose() {
    _smsCodeSubscription?.cancel();
    if (AppSession.shouldUsePlatformPlugins) {
      try {
        SmsAutoFill().unregisterListener();
      } catch (_) {}
    }
    _resendTimer?.cancel();
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final focusNode in _focusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    setState(() => _secondsRemaining = _initialSeconds);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsRemaining <= 1) {
        timer.cancel();
        setState(() => _secondsRemaining = 0);
      } else {
        setState(() => _secondsRemaining--);
      }
    });
  }

  KeyEventResult _handleKeyEvent(int index, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace &&
        _controllers[index].text.isEmpty &&
        index > 0) {
      _controllers[index - 1].clear();
      _focusNodes[index - 1].requestFocus();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _onDigitChanged(int index, String value) {
    if (_errorText != null) {
      setState(() => _errorText = null);
    }

    // Handle pasting/autofilling multiple digits into any box, or replacing
    // a single existing digit.
    if (value.length > 1) {
      final String digits = value.replaceAll(RegExp(r'\D'), '');
      if (digits.length >= _otpLength) {
        for (int i = 0; i < _otpLength; i++) {
          _controllers[i].text = digits[i];
        }
        _focusNodes[_otpLength - 1].requestFocus();
      } else {
        final String latestDigit = digits.isNotEmpty
            ? digits.substring(digits.length - 1)
            : '';
        _controllers[index].value = TextEditingValue(
          text: latestDigit,
          selection: TextSelection.collapsed(offset: latestDigit.length),
        );
        if (latestDigit.isNotEmpty && index < _otpLength - 1) {
          _focusNodes[index + 1].requestFocus();
        }
      }
      return;
    }

    if (value.isNotEmpty && index < _otpLength - 1) {
      _focusNodes[index + 1].requestFocus();
    }
  }

  String get _enteredOtp => _controllers.map((c) => c.text).join();

  Future<void> _handleResend() async {
    if (_secondsRemaining > 0) return;
    for (final controller in _controllers) {
      controller.clear();
    }
    _focusNodes.first.requestFocus();
    _startResendTimer();
    _initSmsAutofill();
    if (widget.onResendOtp != null) {
      await widget.onResendOtp!();
    } else {
      await LoginApi.sendOtp(mobile: widget.mobileNumber);
    }
  }

  Future<void> _handleVerify() async {
    if (_isVerifying) return;
    final String otp = _enteredOtp;
    if (otp.length < _otpLength) {
      setState(() => _errorText = 'Please enter the 6-digit OTP');
      return;
    }
    FocusScope.of(context).unfocus();

    if (widget.onVerifyOtp != null) {
      widget.onVerifyOtp!(otp);
      return;
    }

    setState(() {
      _isVerifying = true;
      _errorText = null;
    });

    final OtpVerifyResponse result = await LoginApi.verifyOtp(
      mobile: widget.mobileNumber,
      otp: otp,
      token: widget.token,
    );

    if (result.error) {
      if (!mounted) return;
      setState(() {
        _isVerifying = false;
        _errorText = result.message.isNotEmpty
            ? result.message
            : 'Invalid OTP. Please try again.';
      });
      return;
    }

    await widget.onVerifySuccess?.call(result);
    if (!mounted) return;
    setState(() => _isVerifying = false);
  }

  String get _formattedTimer {
    final String seconds = _secondsRemaining.toString().padLeft(2, '0');
    return '00:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final double bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return ListenableBuilder(
      listenable: TranslationService.instance,
      builder: (context, _) {
        final TranslationService ts = TranslationService.instance;
        return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 28.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: InkWell(
                  borderRadius: BorderRadius.circular(20.r),
                  onTap: () => Navigator.of(context).pop(),
                  child: Padding(
                    padding: EdgeInsets.all(4.w),
                    child: Icon(
                      Icons.arrow_back,
                      size: 24.sp,
                      color: AppColors.primaryColor,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                ts.tr('Enter the OTP'),
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: ts.fontSize(22).sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 10.h),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    '${ts.tr('We have sent a 6-digit code to')} ',
                    style: GoogleFonts.poppins(
                      fontSize: ts.fontSize(13.5).sp,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textMuted,
                    ),
                  ),
                  Text(
                    '+91 ${widget.mobileNumber}',
                    style: GoogleFonts.poppins(
                      fontSize: 13.5.sp,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF0190F5),
                    ),
                  ),
                  SizedBox(width: 6.w),
                  InkWell(
                    borderRadius: BorderRadius.circular(6.r),
                    onTap: () => Navigator.of(context).pop(),
                    child: Padding(
                      padding: EdgeInsets.all(2.w),
                      child: Icon(
                        Icons.edit_square,
                        size: 20.sp,
                        color: AppColors.primaryColor,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 30.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(_otpLength, (index) {
                  return SizedBox(
                    width: 48.w,
                    height: 52.h,
                    child: TextField(
                      controller: _controllers[index],
                      focusNode: _focusNodes[index],
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      autofillHints: index == 0
                          ? const [AutofillHints.oneTimeCode]
                          : null,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      style: GoogleFonts.poppins(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                      decoration: InputDecoration(
                        contentPadding: EdgeInsets.zero,
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.r),
                          borderSide: const BorderSide(
                            color: Color(0xFF9E9E9E),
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
                      ),
                      onChanged: (value) => _onDigitChanged(index, value),
                    ),
                  );
                }),
              ),
              if (_errorText != null) ...[
                SizedBox(height: 10.h),
                Text(
                  ts.tr(_errorText!),
                  style: GoogleFonts.poppins(
                    fontSize: ts.fontSize(12).sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.red.shade600,
                  ),
                ),
              ],
              SizedBox(height: 30.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _secondsRemaining > 0
                        ? '${ts.tr('Resend OTP in')}  '
                        : '${ts.tr('Didn’t receive the code?')} ',
                    style: GoogleFonts.poppins(
                      fontSize: ts.fontSize(14).sp,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textMuted,
                    ),
                  ),
                  GestureDetector(
                    onTap: _secondsRemaining == 0 ? _handleResend : null,
                    child: Text(
                      _secondsRemaining > 0
                          ? _formattedTimer
                          : ts.tr('Resend OTP'),
                      style: GoogleFonts.poppins(
                        fontSize: ts.fontSize(14).sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.termsLinkColor,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 28.h),
              SizedBox(
                width: double.infinity,
                height: 52.h,
                child: ElevatedButton(
                  onPressed: _isVerifying ? null : _handleVerify,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryColor,
                    disabledBackgroundColor: AppColors.primaryColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28.r),
                    ),
                  ),
                  child: _isVerifying
                      ? SizedBox(
                          width: 22.w,
                          height: 22.w,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          ts.tr('Verify and Continue'),
                          style: GoogleFonts.poppins(
                            fontSize: ts.fontSize(16).sp,
                            fontWeight: FontWeight.w600,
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
