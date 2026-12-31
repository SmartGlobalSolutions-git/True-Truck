import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:truetruck/services/app_session.dart';

class LoginApiResponse {
  const LoginApiResponse({
    required this.error,
    required this.errorMsg,
    this.userId,
    this.roleId,
    this.cid,
    this.compName = '',
    this.otp = '',
    this.mobile = '',
    this.deviceId = '',
    this.fToken = '',
    this.appSignature = '',
    this.isNewUser = false,
    this.referralCode = '',
  });

  final bool error;
  final String errorMsg;
  final int? userId;
  final int? roleId;
  final String? cid;
  final String compName;
  final String otp;
  final String mobile;
  final String deviceId;
  final String fToken;
  final String appSignature;
  final bool isNewUser;
  final String referralCode;

  factory LoginApiResponse.fromJson(Map<String, dynamic> json) {
    final dynamic rawError = json['error'];
    final bool hasError = rawError is bool
        ? rawError
        : rawError?.toString() == 'true' || rawError?.toString() == '1';

    return LoginApiResponse(
      error: hasError,
      errorMsg: (json['error_msg'] ?? json['message'] ?? '').toString(),
      userId: int.tryParse((json['user_id'] ?? '').toString()),
      roleId: int.tryParse((json['role_id'] ?? '').toString()),
      cid: json['cid']?.toString(),
      compName: (json['comp_name'] ?? '').toString(),
      otp: (json['otp'] ?? '').toString(),
      mobile: (json['mobile'] ?? '').toString(),
      deviceId: (json['device_id'] ?? '').toString(),
      fToken: (json['f_token'] ?? json['token'] ?? '').toString(),
      appSignature: (json['app_signature'] ?? '').toString(),
      isNewUser: json['is_new_user'] == true,
      referralCode: (json['referral_code'] ?? '').toString(),
    );
  }
}

class OtpVerifyResponse {
  const OtpVerifyResponse({
    required this.error,
    required this.message,
    this.mobile = '',
    this.cid,
    this.userId,
    this.roleId,
    this.token = '',
    this.onboarding = false,
    this.details,
  });

  final bool error;
  final String message;
  final String mobile;
  final String? cid;
  final int? userId;
  final int? roleId;
  final String token;
  final bool onboarding;
  final Map<String, dynamic>? details;

  factory OtpVerifyResponse.fromJson(Map<String, dynamic> json) {
    final dynamic rawError = json['error'];
    final bool hasError = rawError is bool
        ? rawError
        : rawError?.toString() == 'true' || rawError?.toString() == '1';

    final dynamic rawDetails = json['details'];
    final Map<String, dynamic>? detailsMap =
        rawDetails is Map<String, dynamic> ? rawDetails : null;
    return OtpVerifyResponse(
      error: hasError,
      message: (json['message'] ?? json['error_msg'] ?? '').toString(),
      mobile: (json['mobile'] ?? '').toString(),
      cid: json['cid']?.toString(),
      userId: int.tryParse((json['user_id'] ?? '').toString()),
      roleId: int.tryParse(
        (json['role_id'] ?? detailsMap?['role_id'] ?? '').toString(),
      ),
      token: (json['token'] ?? '').toString(),
      onboarding: json['onboarding'] == true,
      details: detailsMap,
    );
  }
}

class LogoutApiResponse {
  const LogoutApiResponse({
    required this.error,
    required this.errorMsg,
  });

  final bool error;
  final String errorMsg;

  factory LogoutApiResponse.fromJson(Map<String, dynamic> json) {
    final dynamic rawError = json['error'];
    final String errorText = (rawError ?? '').toString().trim().toLowerCase();
    final bool hasError = rawError is bool
        ? rawError
        : (errorText == 'true' || errorText == '1');

    return LogoutApiResponse(
      error: hasError,
      errorMsg: (json['error_msg'] ?? json['message'] ?? '').toString().trim(),
    );
  }
}

class LoginApi {
  LoginApi._();

  static http.Client get _client => AppSession.createHttpClient();

  /// Calls login API (`type: 10001`) to request an OTP for [mobile], optionally
  /// passing [sType] (`'2'` for SMS, `'1'` for WhatsApp) and [roleId] (`1` for
  /// Customer, `2` for Truck Owner). Set [updateRoleOnly] to `true` when
  /// calling after OTP verification to update `role_id` without overwriting
  /// the verified session token.
  static Future<LoginApiResponse> sendOtp({
    required String mobile,
    String sType = '2',
    String? referralCode,
    int? roleId,
    bool updateRoleOnly = false,
  }) async {
    final AppRequestContext ctx = await AppSession.instance.getRequestContext(
      refreshLocation: true,
    );

    final Map<String, String> requestBody = {
      'cid': ctx.cid,
      'type': '10001',
      'ln': ctx.ln,
      'lt': ctx.lt,
      'device_id': ctx.deviceId,
      'mobile': mobile,
      's_type': sType,
      'app_signature': ctx.appSignature,
      if (roleId != null) 'role_id': roleId.toString(),
      if (referralCode != null && referralCode.isNotEmpty)
        'refer_code': referralCode,
    };

    debugPrint('=== LOGIN API (type: 10001) REQUEST ===');
    debugPrint('URL: ${ctx.url}');
    debugPrint('Body: $requestBody');

    try {
      final http.Response response = await _client
          .post(Uri.parse(ctx.url), body: requestBody)
          .timeout(const Duration(seconds: 20));

      debugPrint(
        '=== LOGIN API (type: 10001) RESPONSE [${response.statusCode}] ===',
      );
      debugPrint(response.body);

      final dynamic decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        return const LoginApiResponse(
          error: true,
          errorMsg: 'Invalid response from server.',
        );
      }

      final LoginApiResponse result = LoginApiResponse.fromJson(decoded);
      if (!result.error) {
        final String effectiveToken =
            updateRoleOnly && AppSession.instance.token.isNotEmpty
            ? AppSession.instance.token
            : result.fToken;
        await AppSession.instance.saveLoginData(
          token: effectiveToken,
          userId: result.userId ?? AppSession.instance.userId,
          mobile: result.mobile.isNotEmpty ? result.mobile : mobile,
          compName: result.compName,
          referralCode: result.referralCode,
          isNewUser: result.isNewUser,
          roleId: result.roleId ?? roleId,
        );
      }
      return result;
    } catch (e) {
      debugPrint('=== LOGIN API (type: 10001) ERROR === $e');
      return const LoginApiResponse(
        error: true,
        errorMsg: 'Unable to send OTP. Please check your internet connection.',
      );
    }
  }

  /// Calls OTP verification API (`type: 10002`) with [mobile], [otp], and
  /// [token] (falling back to the token stored in [AppSession]).
  static Future<OtpVerifyResponse> verifyOtp({
    required String mobile,
    required String otp,
    String? token,
  }) async {
    final AppRequestContext ctx = await AppSession.instance.getRequestContext();
    final String effectiveToken =
        (token != null && token.isNotEmpty) ? token : ctx.token;

    final Map<String, String> requestBody = {
      'cid': ctx.cid,
      'type': '10002',
      'ln': ctx.ln,
      'lt': ctx.lt,
      'device_id': ctx.deviceId,
      'mobile': mobile,
      'otp': otp,
      'token': effectiveToken,
    };

    debugPrint('=== OTP VERIFY API (type: 10002) REQUEST ===');
    debugPrint('URL: ${ctx.url}');
    debugPrint('Body: $requestBody');

    try {
      final http.Response response = await _client
          .post(Uri.parse(ctx.url), body: requestBody)
          .timeout(const Duration(seconds: 20));

      debugPrint(
        '=== OTP VERIFY API (type: 10002) RESPONSE [${response.statusCode}] ===',
      );
      debugPrint(response.body);

      final dynamic decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        return const OtpVerifyResponse(
          error: true,
          message: 'Invalid response from server.',
        );
      }

      final OtpVerifyResponse result = OtpVerifyResponse.fromJson(decoded);
      if (!result.error) {
        await AppSession.instance.saveOtpVerifyData(
          token: result.token.isNotEmpty ? result.token : effectiveToken,
          userId: result.userId,
          mobile: result.mobile.isNotEmpty ? result.mobile : mobile,
          onboarding: result.onboarding,
          details: result.details,
          roleId: result.roleId,
        );
      }
      return result;
    } catch (e) {
      debugPrint('=== OTP VERIFY API (type: 10002) ERROR === $e');
      return const OtpVerifyResponse(
        error: true,
        message: 'Unable to verify OTP. Please check your internet connection.',
      );
    }
  }

  /// Calls Logout API (`type: 10003`) using `cid`, `ln`, `lt`, `device_id`,
  /// and `token` from [AppSession], clearing the local session on success.
  static Future<LogoutApiResponse> logout() async {
    final AppRequestContext ctx = await AppSession.instance.getRequestContext();

    if (ctx.token.isEmpty) {
      await AppSession.instance.clearSession();
      return const LogoutApiResponse(
        error: false,
        errorMsg: 'Logged out successfully',
      );
    }

    final Map<String, String> requestBody = {
      'cid': ctx.cid,
      'type': '10003',
      'ln': ctx.ln,
      'lt': ctx.lt,
      'device_id': ctx.deviceId,
      'token': ctx.token,
    };

    debugPrint('=== LOGOUT API (type: 10003) REQUEST ===');
    debugPrint('URL: ${ctx.url}');
    debugPrint('Body: $requestBody');

    try {
      final http.Response response = await _client
          .post(Uri.parse(ctx.url), body: requestBody)
          .timeout(const Duration(seconds: 20));

      debugPrint(
        '=== LOGOUT API (type: 10003) RESPONSE [${response.statusCode}] ===',
      );
      debugPrint(response.body);

      final dynamic decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        return const LogoutApiResponse(
          error: true,
          errorMsg: 'Invalid response from server.',
        );
      }

      final LogoutApiResponse result = LogoutApiResponse.fromJson(decoded);
      if (!result.error) {
        await AppSession.instance.clearSession();
      }
      return result;
    } catch (e) {
      debugPrint('=== LOGOUT API (type: 10003) ERROR === $e');
      return const LogoutApiResponse(
        error: true,
        errorMsg: 'Unable to logout. Please check your internet connection.',
      );
    }
  }
}
