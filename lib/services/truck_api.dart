import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:truetruck/services/app_session.dart';

class TruckItem {
  const TruckItem({
    required this.id,
    required this.userId,
    required this.truckName,
    required this.truckType,
    required this.loadCapacity,
    required this.loadUnit,
    required this.bodyType,
    required this.registrationNumber,
    required this.description,
    required this.routes,
    required this.tripType,
    required this.routePreference,
    required this.photos,
    required this.rcDoc,
    required this.permitDoc,
    required this.availability,
    required this.availDate,
    required this.loadType,
    required this.otherDetails,
    required this.published,
  });

  final int id;
  final int userId;
  final String truckName;
  final String truckType;
  final String loadCapacity;
  final String loadUnit;
  final String bodyType;
  final String registrationNumber;
  final String description;
  final String routes;
  final String tripType;
  final String routePreference;
  final String photos;
  final String rcDoc;
  final String permitDoc;
  final String availability;
  final String availDate;
  final String loadType;
  final String otherDetails;
  final int published;

  bool get isPublished => published == 1;

  String get formattedCapacity {
    if (loadCapacity.isEmpty) return '';
    return loadUnit.isNotEmpty ? '$loadCapacity $loadUnit' : loadCapacity;
  }

  static List<String> _readStringList(Map<String, dynamic> json, String key) {
    final dynamic val = json[key];
    if (val == null) return const [];

    if (val is List) {
      return val
          .map((e) => e?.toString().trim() ?? '')
          .where((e) => e.isNotEmpty && e.toLowerCase() != 'null')
          .toList();
    }

    final String text = val.toString().trim();
    if (text.isEmpty || text.toLowerCase() == 'null') return const [];

    if (text.startsWith('[') && text.endsWith(']')) {
      try {
        final dynamic decoded = jsonDecode(text);
        if (decoded is List) {
          return decoded
              .map((e) => e?.toString().trim() ?? '')
              .where((e) => e.isNotEmpty && e.toLowerCase() != 'null')
              .toList();
        }
      } catch (_) {
        // Fallback for non-JSON bracketed lists such as Dart List.toString().
      }
      final String inner = text.substring(1, text.length - 1);
      return inner
          .split(',')
          .map((e) => e.trim().replaceAll(RegExp(r'''^["']|["']$'''), ''))
          .where((e) => e.isNotEmpty && e.toLowerCase() != 'null')
          .toList();
    }

    if (text.contains(',')) {
      return text
          .split(',')
          .map((e) => e.trim().replaceAll(RegExp(r'''^["']|["']$'''), ''))
          .where((e) => e.isNotEmpty && e.toLowerCase() != 'null')
          .toList();
    }

    return [text];
  }

  static String _readString(Map<String, dynamic> json, String key) {
    final dynamic val = json[key];
    if (val == null) return '';
    if (val is List) {
      final List<String> list = _readStringList(json, key);
      return list.isNotEmpty ? list.first : '';
    }
    final String text = val.toString().trim();
    if (text.isEmpty || text.toLowerCase() == 'null') return '';
    return text;
  }

  factory TruckItem.fromJson(Map<String, dynamic> json) {
    final List<String> photoList = _readStringList(json, 'photos');
    return TruckItem(
      id: int.tryParse((json['id'] ?? '').toString()) ?? 0,
      userId: int.tryParse((json['user_id'] ?? '').toString()) ?? 0,
      truckName: _readString(json, 't_name'),
      truckType: _readString(json, 't_type'),
      loadCapacity: _readString(json, 'load_cap'),
      loadUnit: _readString(json, 'cap_unit'),
      bodyType: _readString(json, 'b_type'),
      registrationNumber: _readString(json, 'rg_num'),
      description: _readString(json, 'description'),
      routes: _readString(json, 'routes'),
      tripType: _readString(json, 'trip_type'),
      routePreference: _readString(json, 'route_pref'),
      photos: photoList.isNotEmpty ? photoList.first : '',
      rcDoc: _readString(json, 'rc_doc'),
      permitDoc: _readString(json, 'permit_doc'),
      availability: _readString(json, 'availability'),
      availDate: _readString(json, 'avail_date'),
      loadType: _readString(json, 'load_type'),
      otherDetails: _readString(json, 'other_details'),
      published: int.tryParse((json['published'] ?? '0').toString()) ?? 0,
    );
  }
}

class TruckStepApiResponse {
  const TruckStepApiResponse({
    required this.success,
    required this.message,
    this.step = 0,
    this.truck,
  });

  final bool success;
  final String message;
  final int step;
  final TruckItem? truck;

  factory TruckStepApiResponse.fromJson(Map<String, dynamic> json) {
    final dynamic rawStatus = json['status'];
    final String statusText = (rawStatus ?? '').toString().toLowerCase();
    final bool isSuccess =
        rawStatus == true || statusText == 'success' || statusText == 'true';

    final dynamic rawLastId = json['last_id'];
    return TruckStepApiResponse(
      success: isSuccess,
      message: (json['message'] ?? json['error_msg'] ?? '').toString().trim(),
      step: int.tryParse((json['step'] ?? '0').toString()) ?? 0,
      truck: rawLastId is Map<String, dynamic>
          ? TruckItem.fromJson(rawLastId)
          : null,
    );
  }
}

class TruckListApiResponse {
  const TruckListApiResponse({
    required this.success,
    required this.message,
    this.count = 0,
    this.trucks = const [],
  });

  final bool success;
  final String message;
  final int count;
  final List<TruckItem> trucks;

  factory TruckListApiResponse.fromJson(Map<String, dynamic> json) {
    final dynamic rawStatus = json['status'];
    final String statusText = (rawStatus ?? '').toString().toLowerCase();
    final bool isSuccess =
        rawStatus == true || statusText == 'success' || statusText == 'true';

    final dynamic rawData = json['data'];
    final List<TruckItem> items = rawData is List
        ? rawData
            .whereType<Map<String, dynamic>>()
            .map(TruckItem.fromJson)
            .toList()
        : const [];

    return TruckListApiResponse(
      success: isSuccess,
      message: (json['message'] ?? json['error_msg'] ?? '').toString().trim(),
      count: int.tryParse((json['count'] ?? '').toString()) ?? items.length,
      trucks: items,
    );
  }
}

class TruckApi {
  TruckApi._();

  static http.Client get _client => AppSession.createHttpClient();

  /// Resolves relative upload paths (e.g. `uploads/truck/...`) against the
  /// configured API base URL.
  static String resolveUploadUrl(String path) {
    String trimmed = path.trim();
    if (trimmed.isEmpty) return '';

    if (trimmed.startsWith('[') && trimmed.endsWith(']')) {
      trimmed = trimmed.substring(1, trimmed.length - 1).trim();
      if (trimmed.contains(',')) {
        trimmed = trimmed.split(',').first.trim();
      }
      trimmed = trimmed.replaceAll(RegExp(r'''^["']|["']$'''), '').trim();
      if (trimmed.isEmpty) return '';
    }

    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }

    try {
      return Uri.parse(AppSession.instance.url).resolve(trimmed).toString();
    } catch (_) {
      return '';
    }
  }

  /// Step 1 of Add Truck (`type: 10009`, `step: 1`).
  static Future<TruckStepApiResponse> submitStep1({
    int? truckId,
    required String truckName,
    required String truckType,
    required String loadCapacity,
    required String loadUnit,
    required String bodyType,
    required String rcNumber,
    required String serviceLocations,
    required String description,
  }) async {
    final AppRequestContext ctx = await AppSession.instance.getRequestContext();
    final int? userId = AppSession.instance.userId;
    if (userId == null) {
      return const TruckStepApiResponse(
        success: false,
        message: 'User ID not available. Please login again.',
      );
    }

    final Map<String, String> requestBody = {
      'cid': ctx.cid,
      'type': '10009',
      'ln': ctx.ln,
      'lt': ctx.lt,
      'device_id': ctx.deviceId,
      'step': '1',
      'user_id': userId.toString(),
      if (truckId != null && truckId > 0) 'id': truckId.toString(),
      'truck_name': truckName.trim(),
      'truck_type': truckType.trim(),
      'load_capacity': loadCapacity.trim(),
      'load_unit': loadUnit.trim(),
      'body_type': bodyType.trim(),
      'rc_number': rcNumber.trim().toUpperCase(),
      'service_locations': serviceLocations.trim(),
      'description': description.trim(),
    };

    debugPrint('=== ADD TRUCK STEP 1 API (type: 10009) REQUEST ===');
    debugPrint('URL: ${ctx.url}');
    debugPrint('Body: $requestBody');

    try {
      final http.Response response = await _client
          .post(Uri.parse(ctx.url), body: requestBody)
          .timeout(const Duration(seconds: 20));

      debugPrint(
        '=== ADD TRUCK STEP 1 API RESPONSE [${response.statusCode}] ===',
      );
      debugPrint(response.body);

      final dynamic decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        return const TruckStepApiResponse(
          success: false,
          message: 'Invalid response from server.',
        );
      }

      return TruckStepApiResponse.fromJson(decoded);
    } catch (e) {
      debugPrint('=== ADD TRUCK STEP 1 API ERROR === $e');
      return const TruckStepApiResponse(
        success: false,
        message: 'Unable to save truck details. Please check your connection.',
      );
    }
  }

  /// Step 2 of Add Truck (`type: 10009`, `step: 2`) for uploading vehicle
  /// photos, RC document, and Permit document.
  static Future<TruckStepApiResponse> submitStep2({
    required int truckId,
    List<String> photoPaths = const [],
    String? rcDocPath,
    Uint8List? rcDocBytes,
    String? rcDocName,
    String? permitDocPath,
    Uint8List? permitDocBytes,
    String? permitDocName,
  }) async {
    final AppRequestContext ctx = await AppSession.instance.getRequestContext();
    final int? userId = AppSession.instance.userId;
    if (userId == null) {
      return const TruckStepApiResponse(
        success: false,
        message: 'User ID not available. Please login again.',
      );
    }

    final http.MultipartRequest request = http.MultipartRequest(
      'POST',
      Uri.parse(ctx.url),
    );
    request.fields.addAll({
      'cid': ctx.cid,
      'type': '10009',
      'ln': ctx.ln,
      'lt': ctx.lt,
      'device_id': ctx.deviceId,
      'step': '2',
      'user_id': userId.toString(),
      'id': truckId.toString(),
    });

    try {
      if (rcDocPath != null && rcDocPath.isNotEmpty) {
        request.files.add(
          await http.MultipartFile.fromPath('rc_doc', rcDocPath),
        );
      } else if (rcDocBytes != null) {
        request.files.add(
          http.MultipartFile.fromBytes(
            'rc_doc',
            rcDocBytes,
            filename: rcDocName ?? 'rc_doc.png',
          ),
        );
      }

      if (permitDocPath != null && permitDocPath.isNotEmpty) {
        request.files.add(
          await http.MultipartFile.fromPath('permit_doc', permitDocPath),
        );
      } else if (permitDocBytes != null) {
        request.files.add(
          http.MultipartFile.fromBytes(
            'permit_doc',
            permitDocBytes,
            filename: permitDocName ?? 'permit_doc.png',
          ),
        );
      }

      if (photoPaths.isNotEmpty) {
        for (final String photoPath in photoPaths) {
          if (photoPath.isNotEmpty) {
            request.files.add(
              await http.MultipartFile.fromPath('photos', photoPath),
            );
            break;
          }
        }
      }

      debugPrint('=== ADD TRUCK STEP 2 API (type: 10009) REQUEST ===');
      debugPrint('URL: ${ctx.url}');
      debugPrint('Fields: ${request.fields}');
      debugPrint(
        'Files: ${request.files.map((f) => '${f.field}:${f.filename}').toList()}',
      );

      final http.StreamedResponse streamed = await _client
          .send(request)
          .timeout(const Duration(seconds: 30));
      final http.Response response = await http.Response.fromStream(streamed);

      debugPrint(
        '=== ADD TRUCK STEP 2 API RESPONSE [${response.statusCode}] ===',
      );
      debugPrint(response.body);

      final dynamic decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        return const TruckStepApiResponse(
          success: false,
          message: 'Invalid response from server.',
        );
      }

      return TruckStepApiResponse.fromJson(decoded);
    } catch (e) {
      debugPrint('=== ADD TRUCK STEP 2 API ERROR === $e');
      return const TruckStepApiResponse(
        success: false,
        message: 'Unable to upload photos and documents. Please try again.',
      );
    }
  }

  /// Step 3 of Add Truck (`type: 10009`, `step: 3`) to publish the listing.
  static Future<TruckStepApiResponse> submitStep3({
    required int truckId,
    required bool availableNow,
    DateTime? availableFromDate,
    required String tripType,
    required String loadType,
    required String routePreference,
    required String otherDetails,
  }) async {
    final AppRequestContext ctx = await AppSession.instance.getRequestContext();
    final int? userId = AppSession.instance.userId;
    if (userId == null) {
      return const TruckStepApiResponse(
        success: false,
        message: 'User ID not available. Please login again.',
      );
    }

    String? formattedDate;
    if (!availableNow && availableFromDate != null) {
      final String month = availableFromDate.month.toString().padLeft(2, '0');
      final String day = availableFromDate.day.toString().padLeft(2, '0');
      formattedDate = '${availableFromDate.year}-$month-$day';
    }

    final Map<String, String> requestBody = {
      'cid': ctx.cid,
      'type': '10009',
      'ln': ctx.ln,
      'lt': ctx.lt,
      'device_id': ctx.deviceId,
      'step': '3',
      'user_id': userId.toString(),
      'id': truckId.toString(),
      'availability': availableNow ? 'now' : 'date',
      'avail_date': ?formattedDate,
      'trip_type': tripType.trim(),
      'load_type': loadType.trim(),
      'route_preference': routePreference.trim(),
      'other_details': otherDetails.trim(),
    };

    debugPrint('=== ADD TRUCK STEP 3 API (type: 10009) REQUEST ===');
    debugPrint('URL: ${ctx.url}');
    debugPrint('Body: $requestBody');

    try {
      final http.Response response = await _client
          .post(Uri.parse(ctx.url), body: requestBody)
          .timeout(const Duration(seconds: 20));

      debugPrint(
        '=== ADD TRUCK STEP 3 API RESPONSE [${response.statusCode}] ===',
      );
      debugPrint(response.body);

      final dynamic decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        return const TruckStepApiResponse(
          success: false,
          message: 'Invalid response from server.',
        );
      }

      return TruckStepApiResponse.fromJson(decoded);
    } catch (e) {
      debugPrint('=== ADD TRUCK STEP 3 API ERROR === $e');
      return const TruckStepApiResponse(
        success: false,
        message: 'Unable to publish truck listing. Please check your connection.',
      );
    }
  }

  /// Fetches the owner's truck listings (`type: 10011`).
  static Future<TruckListApiResponse> fetchMyTrucks() async {
    final AppRequestContext ctx = await AppSession.instance.getRequestContext();
    final int? userId = AppSession.instance.userId;
    if (userId == null) {
      return const TruckListApiResponse(
        success: false,
        message: 'User ID not available.',
      );
    }

    final Map<String, String> requestBody = {
      'cid': ctx.cid,
      'type': '10011',
      'ln': ctx.ln,
      'lt': ctx.lt,
      'device_id': ctx.deviceId,
      'user_id': userId.toString(),
    };

    debugPrint('=== MY TRUCKS API (type: 10011) REQUEST ===');
    debugPrint('URL: ${ctx.url}');
    debugPrint('Body: $requestBody');

    try {
      final http.Response response = await _client
          .post(Uri.parse(ctx.url), body: requestBody)
          .timeout(const Duration(seconds: 20));

      debugPrint(
        '=== MY TRUCKS API (type: 10011) RESPONSE [${response.statusCode}] ===',
      );
      debugPrint(response.body);

      final dynamic decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        return const TruckListApiResponse(
          success: false,
          message: 'Invalid response from server.',
        );
      }

      return TruckListApiResponse.fromJson(decoded);
    } catch (e) {
      debugPrint('=== MY TRUCKS API ERROR === $e');
      return const TruckListApiResponse(
        success: false,
        message: 'Unable to load trucks. Please check your connection.',
      );
    }
  }
}
