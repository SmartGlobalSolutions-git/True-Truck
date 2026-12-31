import 'dart:convert';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sms_autofill/sms_autofill.dart';

enum UserRole {
  customer(1),
  truckOwner(2);

  const UserRole(this.roleId);
  final int roleId;

  static UserRole? fromRoleId(int? id) {
    if (id == 1) return UserRole.customer;
    if (id == 2) return UserRole.truckOwner;
    return null;
  }
}

class AppRequestContext {
  const AppRequestContext({
    required this.url,
    required this.cid,
    required this.lt,
    required this.ln,
    required this.deviceId,
    required this.token,
    required this.appSignature,
  });

  final String url;
  final String cid;
  final String lt;
  final String ln;
  final String deviceId;
  final String token;
  final String appSignature;
}

class AppSession {
  AppSession._();

  static final AppSession instance = AppSession._();

  static const String defaultUrl = 'https://truetruck.in/ai/api/m_api/';
  static const String defaultCid = '33334444';
  static const String fallbackLatLng = '11';
  static const String fallbackDeviceId = '123';

  static const String _keyUrl = 'app_api_url';
  static const String _keyCid = 'app_cid';
  static const String _keyLt = 'app_lt';
  static const String _keyLn = 'app_ln';
  static const String _keyDeviceId = 'app_device_id';
  static const String _keyToken = 'app_token';
  static const String _keyUserId = 'app_user_id';
  static const String _keyMobile = 'app_mobile';
  static const String _keyCompName = 'app_comp_name';
  static const String _keyReferralCode = 'app_referral_code';
  static const String _keyIsNewUser = 'app_is_new_user';
  static const String _keyOnboarding = 'app_onboarding';
  static const String _keyDetailsJson = 'app_user_details';
  static const String _keyAppSignature = 'app_signature';
  static const String _keyUserRole = 'app_user_role';
  static const String _keyRoleId = 'app_role_id';

  @visibleForTesting
  static bool skipPlatformPluginsForTest = false;

  static bool get shouldUsePlatformPlugins => !skipPlatformPluginsForTest;

  @visibleForTesting
  static http.Client? httpClientOverride;

  static http.Client createHttpClient() => httpClientOverride ?? http.Client();

  String _url = defaultUrl;
  String _cid = defaultCid;
  String _lt = fallbackLatLng;
  String _ln = fallbackLatLng;
  String _deviceId = fallbackDeviceId;
  String _token = '';
  int? _userId;
  String _mobile = '';
  String _compName = '';
  String _referralCode = '';
  bool _isNewUser = false;
  bool _onboarding = false;
  Map<String, dynamic> _details = {};
  String _appSignature = '';
  String _userRole = '';
  int? _roleId;
  bool _initialized = false;

  String get url => _url;
  String get cid => _cid;
  String get lt => _lt;
  String get ln => _ln;
  String get deviceId => _deviceId;
  String get token => _token;
  String get appSignature => _appSignature;
  int? get userId => _userId;
  String get mobile => _mobile;
  String get compName => _compName;
  String get referralCode => _referralCode;
  bool get isNewUser => _isNewUser;
  bool get onboarding => _onboarding;
  Map<String, dynamic> get details => Map.unmodifiable(_details);

  UserRole? get userRole {
    final UserRole? fromId = UserRole.fromRoleId(_roleId);
    if (fromId != null) return fromId;
    if (_userRole == UserRole.customer.name) return UserRole.customer;
    if (_userRole == UserRole.truckOwner.name) return UserRole.truckOwner;
    return null;
  }

  int? get roleId => _roleId ?? userRole?.roleId;

  bool get isLoggedIn =>
      (_token.isNotEmpty || (_userId != null && _userId! > 0)) &&
      _mobile.isNotEmpty &&
      userRole != null;

  /// Initializes and caches `url`, `cid`, `device_id`, `lt`, `ln`, and any
  /// persisted `token` / user session fields in [SharedPreferences].
  Future<void> init({bool refreshLocation = true}) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    await prefs.setString(_keyUrl, defaultUrl);
    await prefs.setString(_keyCid, defaultCid);

    _url = prefs.getString(_keyUrl) ?? defaultUrl;
    _cid = prefs.getString(_keyCid) ?? defaultCid;
    _token = prefs.getString(_keyToken) ?? '';
    _userId = prefs.getInt(_keyUserId);
    _mobile = prefs.getString(_keyMobile) ?? '';
    _compName = prefs.getString(_keyCompName) ?? '';
    _referralCode = prefs.getString(_keyReferralCode) ?? '';
    _isNewUser = prefs.getBool(_keyIsNewUser) ?? false;
    _onboarding = prefs.getBool(_keyOnboarding) ?? false;
    _userRole = prefs.getString(_keyUserRole) ?? '';
    _roleId = prefs.getInt(_keyRoleId);

    final String? detailsRaw = prefs.getString(_keyDetailsJson);
    if (detailsRaw != null && detailsRaw.isNotEmpty) {
      try {
        final dynamic decoded = jsonDecode(detailsRaw);
        if (decoded is Map<String, dynamic>) {
          _details = decoded;
        }
      } catch (_) {
        _details = {};
      }
    }

    await _resolveAndSaveDeviceId(prefs);
    await _resolveAndSaveAppSignature(prefs);
    if (refreshLocation) {
      await _resolveAndSaveLocation(prefs);
    } else {
      _lt = prefs.getString(_keyLt) ?? fallbackLatLng;
      _ln = prefs.getString(_keyLn) ?? fallbackLatLng;
    }

    _initialized = true;
  }

  /// Returns `url`, `cid`, `lt`, `ln`, `device_id`, and `token` backed by
  /// [SharedPreferences] for API calls across all screens.
  Future<AppRequestContext> getRequestContext({
    bool refreshLocation = false,
  }) async {
    if (!_initialized) {
      await init(refreshLocation: refreshLocation);
    } else if (refreshLocation) {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await _resolveAndSaveLocation(prefs);
    }

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    _url = prefs.getString(_keyUrl) ?? defaultUrl;
    _cid = prefs.getString(_keyCid) ?? defaultCid;
    _lt = prefs.getString(_keyLt) ?? fallbackLatLng;
    _ln = prefs.getString(_keyLn) ?? fallbackLatLng;
    _deviceId = prefs.getString(_keyDeviceId) ?? fallbackDeviceId;
    _token = prefs.getString(_keyToken) ?? _token;
    _appSignature = prefs.getString(_keyAppSignature) ?? _appSignature;
    if (_appSignature.isEmpty) {
      await _resolveAndSaveAppSignature(prefs);
    }

    return AppRequestContext(
      url: _url,
      cid: _cid,
      lt: _lt,
      ln: _ln,
      deviceId: _deviceId,
      token: _token,
      appSignature: _appSignature,
    );
  }

  Future<void> _resolveAndSaveAppSignature(SharedPreferences prefs) async {
    final String? cached = prefs.getString(_keyAppSignature);
    if (cached != null && cached.isNotEmpty) {
      _appSignature = cached;
      return;
    }

    String signature = '';
    if (!skipPlatformPluginsForTest) {
      try {
        signature = await SmsAutoFill().getAppSignature;
      } catch (_) {
        signature = '';
      }
    }

    _appSignature = signature;
    await prefs.setString(_keyAppSignature, signature);
    if (signature.isNotEmpty) {
      debugPrint('=== SMS AUTOFILL APP SIGNATURE === $signature');
    }
  }

  Future<void> _resolveAndSaveDeviceId(SharedPreferences prefs) async {
    final String? cached = prefs.getString(_keyDeviceId);
    if (cached != null && cached.isNotEmpty && cached != fallbackDeviceId) {
      _deviceId = cached;
      return;
    }

    String resolved = fallbackDeviceId;
    if (!skipPlatformPluginsForTest) {
      try {
        final DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
        if (kIsWeb) {
          final WebBrowserInfo web = await deviceInfo.webBrowserInfo;
          resolved =
              'web_${web.browserName.name}_${DateTime.now().millisecondsSinceEpoch}';
        } else {
          switch (defaultTargetPlatform) {
            case TargetPlatform.android:
              final AndroidDeviceInfo android = await deviceInfo.androidInfo;
              if (android.id.isNotEmpty) {
                resolved = android.id;
              }
            case TargetPlatform.iOS:
              final IosDeviceInfo ios = await deviceInfo.iosInfo;
              if ((ios.identifierForVendor ?? '').isNotEmpty) {
                resolved = ios.identifierForVendor!;
              }
            case TargetPlatform.windows:
              final WindowsDeviceInfo windows = await deviceInfo.windowsInfo;
              if (windows.deviceId.isNotEmpty) {
                resolved = windows.deviceId;
              }
            case TargetPlatform.macOS:
              final MacOsDeviceInfo macOs = await deviceInfo.macOsInfo;
              if ((macOs.systemGUID ?? '').isNotEmpty) {
                resolved = macOs.systemGUID!;
              }
            case TargetPlatform.linux:
              final LinuxDeviceInfo linux = await deviceInfo.linuxInfo;
              if ((linux.machineId ?? '').isNotEmpty) {
                resolved = linux.machineId!;
              }
            case TargetPlatform.fuchsia:
              break;
          }
        }
      } catch (_) {
        resolved = fallbackDeviceId;
      }
    }

    _deviceId = resolved;
    await prefs.setString(_keyDeviceId, resolved);
  }

  Future<void> _resolveAndSaveLocation(SharedPreferences prefs) async {
    String lt = fallbackLatLng;
    String ln = fallbackLatLng;

    if (!skipPlatformPluginsForTest) {
      try {
        final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
        if (serviceEnabled) {
          LocationPermission permission = await Geolocator.checkPermission();
          if (permission == LocationPermission.denied) {
            permission = await Geolocator.requestPermission();
          }
          if (permission == LocationPermission.whileInUse ||
              permission == LocationPermission.always) {
            Position? position;
            try {
              position = await Geolocator.getCurrentPosition(
                locationSettings: const LocationSettings(
                  accuracy: LocationAccuracy.medium,
                ),
              ).timeout(const Duration(seconds: 6));
            } catch (_) {
              if (!kIsWeb) {
                position = await Geolocator.getLastKnownPosition();
              }
            }
            if (position != null) {
              lt = position.latitude.toString();
              ln = position.longitude.toString();
            }
          }
        }
      } catch (_) {
        lt = fallbackLatLng;
        ln = fallbackLatLng;
      }
    }

    _lt = lt;
    _ln = ln;
    await prefs.setString(_keyLt, lt);
    await prefs.setString(_keyLn, ln);
  }

  Future<void> saveLoginData({
    required String token,
    required int? userId,
    required String mobile,
    String compName = '',
    String referralCode = '',
    bool isNewUser = false,
    int? roleId,
  }) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    _token = token;
    _userId = userId;
    _mobile = mobile;
    _compName = compName;
    _referralCode = referralCode;
    _isNewUser = isNewUser;

    await prefs.setString(_keyToken, token);
    if (userId != null) {
      await prefs.setInt(_keyUserId, userId);
    }
    await prefs.setString(_keyMobile, mobile);
    await prefs.setString(_keyCompName, compName);
    await prefs.setString(_keyReferralCode, referralCode);
    await prefs.setBool(_keyIsNewUser, isNewUser);

    if (roleId != null && roleId > 0) {
      _roleId = roleId;
      await prefs.setInt(_keyRoleId, roleId);
      final UserRole? mapped = UserRole.fromRoleId(roleId);
      if (mapped != null) {
        _userRole = mapped.name;
        await prefs.setString(_keyUserRole, mapped.name);
      }
    }
  }

  Future<void> saveOtpVerifyData({
    required String token,
    required int? userId,
    required String mobile,
    required bool onboarding,
    required Map<String, dynamic>? details,
    int? roleId,
  }) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    _token = token;
    _userId = userId;
    _mobile = mobile;
    _onboarding = onboarding;
    _details = details ?? {};

    await prefs.setString(_keyToken, token);
    if (userId != null) {
      await prefs.setInt(_keyUserId, userId);
    }
    await prefs.setString(_keyMobile, mobile);
    await prefs.setBool(_keyOnboarding, onboarding);
    await prefs.setString(_keyDetailsJson, jsonEncode(_details));

    final int? effectiveRoleId =
        roleId ?? int.tryParse((_details['role_id'] ?? '').toString());
    if (effectiveRoleId != null && effectiveRoleId > 0) {
      _roleId = effectiveRoleId;
      await prefs.setInt(_keyRoleId, effectiveRoleId);
      final UserRole? mapped = UserRole.fromRoleId(effectiveRoleId);
      if (mapped != null) {
        _userRole = mapped.name;
        await prefs.setString(_keyUserRole, mapped.name);
      }
    }
  }

  /// Persists profile `data` returned by Profile Insert (`10004`) or Profile
  /// Select (`10005`) into [SharedPreferences].
  Future<void> saveProfileDetails(Map<String, dynamic> data) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final Map<String, dynamic> merged = {..._details, ...data};

    final String incomingImageUrl =
        (data['image_url'] ?? '').toString().trim();
    if (incomingImageUrl.isEmpty) {
      final String rawImg =
          (data['image'] ?? data['img'] ?? '').toString().trim();
      if (rawImg.isNotEmpty && rawImg.toLowerCase() != 'null') {
        merged['image_url'] = resolveUrl(rawImg);
      }
    }

    _details = merged;

    final int? parsedUserId = int.tryParse(
      (merged['user_id'] ?? merged['uid'] ?? '').toString(),
    );
    if (parsedUserId != null && parsedUserId > 0) {
      _userId = parsedUserId;
      await prefs.setInt(_keyUserId, parsedUserId);
    }

    final String apiMobile = readDetail('mobile');
    if (apiMobile.isNotEmpty) {
      _mobile = apiMobile;
      await prefs.setString(_keyMobile, apiMobile);
    }

    final String apiCompany = readDetail('company_name');
    if (apiCompany.isNotEmpty) {
      _compName = apiCompany;
      await prefs.setString(_keyCompName, apiCompany);
    }

    final int? parsedRoleId = int.tryParse(
      (merged['role_id'] ?? '').toString(),
    );
    if (parsedRoleId != null && parsedRoleId > 0) {
      _roleId = parsedRoleId;
      await prefs.setInt(_keyRoleId, parsedRoleId);
      final UserRole? mapped = UserRole.fromRoleId(parsedRoleId);
      if (mapped != null) {
        _userRole = mapped.name;
        await prefs.setString(_keyUserRole, mapped.name);
      }
    }

    await prefs.setString(_keyDetailsJson, jsonEncode(_details));
  }

  Future<void> saveUserRole(UserRole role) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    _userRole = role.name;
    _roleId = role.roleId;
    await prefs.setString(_keyUserRole, role.name);
    await prefs.setInt(_keyRoleId, role.roleId);
  }

  /// Returns `true` when all mandatory profile fields for [role] are populated.
  bool hasCompletedMandatoryProfile(UserRole role) {
    final String effectiveMobile =
        readDetail('mobile').isNotEmpty ? readDetail('mobile') : _mobile;
    final bool hasPersonalInfo =
        readDetail('full_name').isNotEmpty &&
        effectiveMobile.isNotEmpty &&
        readDetail('email').isNotEmpty &&
        readDetail('address').isNotEmpty &&
        readDetail('district').isNotEmpty &&
        readDetail('pin_code', treatZeroAsEmpty: true).isNotEmpty;

    if (!hasPersonalInfo) return false;
    if (role == UserRole.customer) return true;

    return readDetail('company_name').isNotEmpty &&
        readDetail('business_type', treatZeroAsEmpty: true).isNotEmpty;
  }

  /// Resolves a relative server path against [_url].
  String resolveUrl(String path) {
    final String trimmed = path.trim();
    if (trimmed.isEmpty || trimmed.toLowerCase() == 'null') return '';
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    try {
      return Uri.parse(_url).resolve(trimmed).toString();
    } catch (_) {
      return '';
    }
  }

  /// Returns the resolved profile image URL from `image_url`, `image`, or `img`.
  String get profileImageUrl {
    final String direct = readDetail('image_url');
    if (direct.isNotEmpty) return resolveUrl(direct);
    final String image = readDetail('image');
    if (image.isNotEmpty) return resolveUrl(image);
    return resolveUrl(readDetail('img'));
  }

  /// Reads a string field from cached profile [details], returning `''` if the
  /// field is missing, `'null'`, or empty.
  String readDetail(String key, {bool treatZeroAsEmpty = false}) {
    final dynamic value = _details[key];
    if (value == null) return '';
    final String text = value.toString().trim();
    if (text.isEmpty || text.toLowerCase() == 'null') return '';
    if (treatZeroAsEmpty && text == '0') return '';
    return text;
  }

  Future<void> clearSession() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    _token = '';
    _userId = null;
    _mobile = '';
    _compName = '';
    _referralCode = '';
    _isNewUser = false;
    _onboarding = false;
    _details = {};
    _userRole = '';
    _roleId = null;

    await prefs.remove(_keyToken);
    await prefs.remove(_keyUserId);
    await prefs.remove(_keyMobile);
    await prefs.remove(_keyCompName);
    await prefs.remove(_keyReferralCode);
    await prefs.remove(_keyIsNewUser);
    await prefs.remove(_keyOnboarding);
    await prefs.remove(_keyDetailsJson);
    await prefs.remove(_keyUserRole);
    await prefs.remove(_keyRoleId);
  }
}
