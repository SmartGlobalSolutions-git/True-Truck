import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:truetruck/services/app_session.dart';

class LegalIntro {
  const LegalIntro({
    required this.icon,
    required this.title,
    required this.description,
  });

  final String icon;
  final String title;
  final String description;

  factory LegalIntro.fromJson(Map<String, dynamic> json) {
    return LegalIntro(
      icon: (json['icon'] ?? '').toString().trim(),
      title: (json['title'] ?? '').toString().trim(),
      description: (json['description'] ?? '').toString().trim(),
    );
  }
}

class LegalSection {
  const LegalSection({
    required this.id,
    required this.icon,
    required this.title,
    required this.description,
  });

  final int id;
  final String icon;
  final String title;
  final String description;

  factory LegalSection.fromJson(Map<String, dynamic> json) {
    return LegalSection(
      id: int.tryParse((json['id'] ?? '').toString()) ?? 0,
      icon: (json['icon'] ?? '').toString().trim(),
      title: (json['title'] ?? '').toString().trim(),
      description: (json['description'] ?? '').toString().trim(),
    );
  }
}

class LegalDocumentData {
  const LegalDocumentData({
    required this.pageTitle,
    required this.intro,
    required this.sections,
  });

  final String pageTitle;
  final LegalIntro? intro;
  final List<LegalSection> sections;

  factory LegalDocumentData.fromJson(Map<String, dynamic> json) {
    final dynamic rawIntro = json['intro'];
    final dynamic rawSections = json['sections'];

    return LegalDocumentData(
      pageTitle: (json['page_title'] ?? '').toString().trim(),
      intro: rawIntro is Map<String, dynamic>
          ? LegalIntro.fromJson(rawIntro)
          : null,
      sections: rawSections is List
          ? rawSections
                .whereType<Map<String, dynamic>>()
                .map(LegalSection.fromJson)
                .toList()
          : const [],
    );
  }
}

class LegalApiResponse {
  const LegalApiResponse({
    required this.status,
    required this.message,
    this.data,
  });

  final bool status;
  final String message;
  final LegalDocumentData? data;

  factory LegalApiResponse.fromJson(Map<String, dynamic> json) {
    final dynamic rawStatus = json['status'];
    final bool isSuccess =
        rawStatus == true ||
        rawStatus?.toString().toLowerCase() == 'true' ||
        rawStatus?.toString().toLowerCase() == 'success';

    final dynamic rawData = json['data'];
    return LegalApiResponse(
      status: isSuccess,
      message: (json['message'] ?? json['error_msg'] ?? '').toString().trim(),
      data: rawData is Map<String, dynamic>
          ? LegalDocumentData.fromJson(rawData)
          : null,
    );
  }
}

class LegalApi {
  LegalApi._();

  static http.Client get _client => AppSession.createHttpClient();

  /// Fetches Privacy Policy (`type: 10007`).
  static Future<LegalApiResponse> fetchPrivacyPolicy() {
    return _fetchDocument(type: '10007', label: 'PRIVACY POLICY');
  }

  /// Fetches Terms & Conditions (`type: 10008`).
  static Future<LegalApiResponse> fetchTermsConditions() {
    return _fetchDocument(type: '10008', label: 'TERMS & CONDITIONS');
  }

  static Future<LegalApiResponse> _fetchDocument({
    required String type,
    required String label,
  }) async {
    final AppRequestContext ctx = await AppSession.instance.getRequestContext();

    final Map<String, String> requestBody = {
      'cid': ctx.cid,
      'type': type,
      'ln': ctx.ln,
      'lt': ctx.lt,
      'device_id': ctx.deviceId,
    };

    debugPrint('=== $label API (type: $type) REQUEST ===');
    debugPrint('URL: ${ctx.url}');
    debugPrint('Body: $requestBody');

    try {
      final http.Response response = await _client
          .post(Uri.parse(ctx.url), body: requestBody)
          .timeout(const Duration(seconds: 20));

      debugPrint(
        '=== $label API (type: $type) RESPONSE [${response.statusCode}] ===',
      );
      debugPrint(response.body);

      final dynamic decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        return const LegalApiResponse(
          status: false,
          message: 'Invalid response from server.',
        );
      }

      return LegalApiResponse.fromJson(decoded);
    } catch (e) {
      debugPrint('=== $label API (type: $type) ERROR === $e');
      return const LegalApiResponse(
        status: false,
        message: 'Unable to load content. Please check your connection.',
      );
    }
  }
}
