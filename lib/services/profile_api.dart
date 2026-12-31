import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:truetruck/services/app_session.dart';

class ProfileApiResponse {
  const ProfileApiResponse({
    required this.success,
    required this.message,
    this.data,
  });

  final bool success;
  final String message;
  final Map<String, dynamic>? data;

  factory ProfileApiResponse.fromJson(Map<String, dynamic> json) {
    final String status = (json['status'] ?? '').toString().toLowerCase();
    final dynamic rawError = json['error'];
    final bool isSuccess = status == 'success' ||
        rawError == false ||
        rawError?.toString() == 'false';

    final dynamic rawData = json['data'];
    return ProfileApiResponse(
      success: isSuccess,
      message: (json['message'] ?? json['error_msg'] ?? '').toString(),
      data: rawData is Map<String, dynamic> ? rawData : null,
    );
  }
}

class ProfileApi {
  ProfileApi._();

  static http.Client get _client => AppSession.createHttpClient();

  /// Calls Profile Insert API (`type: 10004`) using session `url`, `cid`,
  /// `lt`, `ln`, `device_id`, and `user_id` from [AppSession].
  ///
  /// When [profileImagePath] or [profileImageBytes] is provided, sends a
  /// multipart POST request including `profile_img`.
  static Future<ProfileApiResponse> insertProfile({
    required String fullName,
    required String email,
    required String mobile,
    required String address,
    required String district,
    required String pinCode,
    String age = '',
    String companyName = '',
    String businessEmail = '',
    String businessAddress = '',
    String businessDistrict = '',
    String businessPin = '',
    String businessType = '',
    String gstNo = '',
    String? profileImagePath,
    Uint8List? profileImageBytes,
    String? profileImageName,
  }) async {
    final AppRequestContext ctx = await AppSession.instance.getRequestContext();
    final int? userId = AppSession.instance.userId;
    final int? roleId = AppSession.instance.roleId;

    final List<String> nameParts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    final String firstName = nameParts.isNotEmpty ? nameParts.first : '';
    final String lastName =
        nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';

    final Map<String, String> requestBody = {
      'type': '10004',
      'cid': ctx.cid,
      'ln': ctx.ln,
      'lt': ctx.lt,
      'device_id': ctx.deviceId,
      'user_id': (userId ?? '').toString(),
      if (roleId != null) 'role_id': roleId.toString(),
      'full_name': fullName.trim(),
      'first_name': firstName,
      'last_name': lastName,
      'email': email.trim(),
      'mobile': mobile.trim(),
      'address': address.trim(),
      'district': district.trim(),
      'pin_code': pinCode.trim(),
      'age': age.trim(),
      'company_name': companyName.trim(),
      'business_email': businessEmail.trim(),
      'business_add': businessAddress.trim(),
      'business_dis': businessDistrict.trim(),
      'business_pin': businessPin.trim(),
      'business_type': businessType.trim(),
      'gst_no': gstNo.trim().isEmpty ? '0' : gstNo.trim(),
    };

    final bool hasImage =
        (profileImagePath != null && profileImagePath.isNotEmpty) ||
        profileImageBytes != null;

    debugPrint('=== PROFILE INSERT API (type: 10004) REQUEST ===');
    debugPrint('URL: ${ctx.url}');
    debugPrint('Body: $requestBody');
    if (hasImage) {
      debugPrint('Profile Image: ${profileImagePath ?? profileImageName}');
    }

    try {
      final http.Response response;
      if (hasImage) {
        final http.MultipartRequest request = http.MultipartRequest(
          'POST',
          Uri.parse(ctx.url),
        );
        request.fields.addAll(requestBody);
        if (profileImageBytes != null) {
          request.files.add(
            http.MultipartFile.fromBytes(
              'profile_img',
              profileImageBytes,
              filename: profileImageName ?? 'profile_img.png',
            ),
          );
        } else if (kIsWeb && profileImagePath != null) {
          final Uint8List webBytes = await XFile(profileImagePath).readAsBytes();
          request.files.add(
            http.MultipartFile.fromBytes(
              'profile_img',
              webBytes,
              filename: profileImageName ?? 'profile_img.png',
            ),
          );
        } else if (profileImagePath != null && profileImagePath.isNotEmpty) {
          request.files.add(
            await http.MultipartFile.fromPath('profile_img', profileImagePath),
          );
        }

        final http.StreamedResponse streamed = await _client
            .send(request)
            .timeout(const Duration(seconds: 30));
        response = await http.Response.fromStream(streamed);
      } else {
        response = await _client
            .post(Uri.parse(ctx.url), body: requestBody)
            .timeout(const Duration(seconds: 20));
      }

      debugPrint(
        '=== PROFILE INSERT API (type: 10004) RESPONSE [${response.statusCode}] ===',
      );
      debugPrint(response.body);

      final dynamic decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        return const ProfileApiResponse(
          success: false,
          message: 'Invalid response from server.',
        );
      }

      final ProfileApiResponse result = ProfileApiResponse.fromJson(decoded);
      if (result.success && result.data != null) {
        await AppSession.instance.saveProfileDetails(result.data!);
      }
      return result;
    } catch (e) {
      debugPrint('=== PROFILE INSERT API (type: 10004) ERROR === $e');
      return const ProfileApiResponse(
        success: false,
        message: 'Unable to save profile. Please check your connection.',
      );
    }
  }

  /// Calls Profile Select API (`type: 10005`) to fetch the latest user profile
  /// and saves it to [AppSession] (`SharedPreferences`).
  static Future<ProfileApiResponse> fetchProfile() async {
    final AppRequestContext ctx = await AppSession.instance.getRequestContext();
    final int? userId = AppSession.instance.userId;
    if (userId == null) {
      return const ProfileApiResponse(
        success: false,
        message: 'User ID not available.',
      );
    }

    final Map<String, String> requestBody = {
      'type': '10005',
      'cid': ctx.cid,
      'ln': ctx.ln,
      'lt': ctx.lt,
      'device_id': ctx.deviceId,
      'user_id': userId.toString(),
    };

    debugPrint('=== PROFILE SELECT API (type: 10005) REQUEST ===');
    debugPrint('URL: ${ctx.url}');
    debugPrint('Body: $requestBody');

    try {
      final http.Response response = await _client
          .post(Uri.parse(ctx.url), body: requestBody)
          .timeout(const Duration(seconds: 20));

      debugPrint(
        '=== PROFILE SELECT API (type: 10005) RESPONSE [${response.statusCode}] ===',
      );
      debugPrint(response.body);

      final dynamic decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        return const ProfileApiResponse(
          success: false,
          message: 'Invalid response from server.',
        );
      }

      final ProfileApiResponse result = ProfileApiResponse.fromJson(decoded);
      if (result.success && result.data != null) {
        await AppSession.instance.saveProfileDetails(result.data!);
      }
      return result;
    } catch (e) {
      debugPrint('=== PROFILE SELECT API (type: 10005) ERROR === $e');
      return const ProfileApiResponse(
        success: false,
        message: 'Unable to fetch profile.',
      );
    }
  }
}
