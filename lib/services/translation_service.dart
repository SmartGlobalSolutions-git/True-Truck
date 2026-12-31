import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:truetruck/services/app_session.dart';

class TranslationResult {
  const TranslationResult({
    required this.success,
    this.errorMessage = '',
  });

  final bool success;
  final String errorMessage;
}

class TranslationService extends ChangeNotifier {
  TranslationService._();

  static final TranslationService instance = TranslationService._();

  static const String english = 'English';
  static const String tamil = 'Tamil';
  static const String hindi = 'Hindi';
  static const List<String> supportedLanguages = [english, tamil, hindi];

  static const String _keySelectedLanguage = 'app_selected_language';
  static const String _keyCachePrefix = 'mlkit_translation_cache_';

  /// Core UI strings pre-translated whenever the user switches language.
  static const List<String> _coreStrings = [
    'Profile',
    'Language',
    'Select Language',
    'English',
    'Tamil',
    'Hindi',
    'Help & Support',
    'Need assistance with bookings or listings? Contact support@truetruck.in.',
    'Terms & Conditions',
    'Privacy Policy',
    'About',
    'About TrueTruck',
    'TrueTruck connects verified truck owners and shippers for reliable freight transport.',
    'Logout',
    'Are you sure you want to logout from TrueTruck?',
    'Cancel',
    'Close',
    'Retry',
    'Something went wrong.',
    'Home',
    'Bookings',
    'My Trucks',
    'Truck List',
    'My Bookings',
    'Downloading language model...',
    'Translating...',
    'Welcome',
    'Total Trucks',
    'Total Bookings',
    'Add Your Truck',
    'List your truck and get enquiries',
    'Recent Bookings',
    'View All',
    'Your Trucks',
    'Active',
    'Draft',
    'View',
    'View Booking',
    'All',
    'New',
    'Responded',
    'Book a Truck',
    'Find available trucks for your cargo',
    'Browse by Truck Type',
    'Featured Trucks',
    'Available',
    'Requested',
    'Add Truck',
    'Complete Your Profile',
    'Help us know you better',
    'Save & Continue',
    'Skip',
    'Next',
    'Save',
    'Choose Your Role',
    'Select how you want to use the app',
    'Login',
    'Customer Login',
    'Truck Owner Login',
    'Send OTP',
  ];

  String _currentLanguage = english;
  final Map<String, Map<String, String>> _cacheByCode = {};
  final Set<String> _queuedStrings = {};
  Timer? _batchTimer;
  bool _isFlushingQueue = false;
  bool _isBusy = false;

  String get currentLanguage => _currentLanguage;
  bool get isBusy => _isBusy;
  bool get isTamil => _currentLanguage == tamil;

  /// Scales [baseFontSize] down slightly when Tamil is active so longer
  /// Tamil strings fit comfortably without clipping or wrapping awkwardly.
  double fontSize(double baseFontSize) {
    return isTamil ? baseFontSize * 0.84 : baseFontSize;
  }

  TranslateLanguage _toMlKitLanguage(String language) {
    switch (language) {
      case hindi:
        return TranslateLanguage.hindi;
      case tamil:
        return TranslateLanguage.tamil;
      default:
        return TranslateLanguage.english;
    }
  }

  /// Loads persisted language selection and any cached ML Kit translations.
  Future<void> init() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String saved = prefs.getString(_keySelectedLanguage) ?? english;
    _currentLanguage =
        supportedLanguages.contains(saved) ? saved : english;

    for (final String lang in [hindi, tamil]) {
      final String code = _toMlKitLanguage(lang).bcpCode;
      final String? raw = prefs.getString('$_keyCachePrefix$code');
      if (raw != null && raw.isNotEmpty) {
        try {
          final dynamic decoded = jsonDecode(raw);
          if (decoded is Map<String, dynamic>) {
            _cacheByCode[code] = decoded.map(
              (k, v) => MapEntry(k, v.toString()),
            );
          }
        } catch (_) {}
      }
    }
  }

  /// Returns the cached translation for [englishText] in the active language,
  /// or enqueues an on-device ML Kit translation and returns [englishText]
  /// until complete.
  String tr(String englishText) {
    if (englishText.isEmpty || _currentLanguage == english) {
      return englishText;
    }

    final TranslateLanguage target = _toMlKitLanguage(_currentLanguage);
    final String code = target.bcpCode;
    final String? cached = _cacheByCode[code]?[englishText];
    if (cached != null && cached.isNotEmpty) {
      return cached;
    }

    _enqueueDynamicTranslation(englishText, target);
    return englishText;
  }

  /// Ensures all [texts] are translated and cached for the active language
  /// using a single ML Kit translator instance.
  Future<void> translateBatch(Iterable<String> texts) async {
    if (_currentLanguage == english) return;

    final bool supportsMlKit =
        !kIsWeb &&
        AppSession.shouldUsePlatformPlugins &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);
    if (!supportsMlKit) return;

    final TranslateLanguage target = _toMlKitLanguage(_currentLanguage);
    final String code = target.bcpCode;
    final Map<String, String> cache =
        _cacheByCode.putIfAbsent(code, () => <String, String>{});

    final List<String> missing = texts
        .map((e) => e.trim())
        .where(
          (e) =>
              e.isNotEmpty &&
              (!cache.containsKey(e) || (cache[e]?.isEmpty ?? true)),
        )
        .toSet()
        .toList();

    if (missing.isEmpty) return;

    final OnDeviceTranslatorModelManager modelManager =
        OnDeviceTranslatorModelManager();
    OnDeviceTranslator? translator;

    try {
      final bool enReady = await modelManager.isModelDownloaded(
        TranslateLanguage.english.bcpCode,
      );
      if (!enReady) {
        final bool ok = await modelManager.downloadModel(
          TranslateLanguage.english.bcpCode,
          isWifiRequired: false,
        );
        if (!ok) return;
      }

      final bool targetReady = await modelManager.isModelDownloaded(code);
      if (!targetReady) {
        final bool ok = await modelManager.downloadModel(
          code,
          isWifiRequired: false,
        );
        if (!ok) return;
      }

      translator = OnDeviceTranslator(
        sourceLanguage: TranslateLanguage.english,
        targetLanguage: target,
      );

      bool updated = false;
      for (final String text in missing) {
        final String translated = await translator.translateText(text);
        if (translated.trim().isNotEmpty) {
          cache[text] = translated.trim();
          updated = true;
        }
      }

      if (updated) {
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString('$_keyCachePrefix$code', jsonEncode(cache));
        notifyListeners();
      }
    } catch (e) {
      debugPrint('=== ML KIT BATCH TRANSLATE ERROR === $e');
    } finally {
      try {
        await translator?.close();
      } catch (_) {}
    }
  }

  /// Switches the active language, ensuring the ML Kit on-device model is
  /// downloaded and pre-translating core UI strings.
  Future<TranslationResult> setLanguage(
    String language, {
    List<String> extraStrings = const [],
  }) async {
    if (!supportedLanguages.contains(language)) {
      return const TranslationResult(
        success: false,
        errorMessage: 'Unsupported language selected.',
      );
    }

    if (language == english) {
      _currentLanguage = english;
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keySelectedLanguage, english);
      notifyListeners();
      return const TranslationResult(success: true);
    }

    final bool supportsMlKit =
        !kIsWeb &&
        AppSession.shouldUsePlatformPlugins &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);

    if (!supportsMlKit) {
      return TranslationResult(
        success: false,
        errorMessage:
            'On-device ML Kit translation to $language is supported on Android and iOS devices.',
      );
    }

    _isBusy = true;
    notifyListeners();

    final TranslateLanguage target = _toMlKitLanguage(language);
    final String targetCode = target.bcpCode;
    final OnDeviceTranslatorModelManager modelManager =
        OnDeviceTranslatorModelManager();
    OnDeviceTranslator? translator;

    try {
      final bool enDownloaded = await modelManager.isModelDownloaded(
        TranslateLanguage.english.bcpCode,
      );
      if (!enDownloaded) {
        final bool ok = await modelManager.downloadModel(
          TranslateLanguage.english.bcpCode,
          isWifiRequired: false,
        );
        if (!ok) {
          return const TranslationResult(
            success: false,
            errorMessage:
                'Unable to download English base model. Check internet connection.',
          );
        }
      }

      final bool targetDownloaded =
          await modelManager.isModelDownloaded(targetCode);
      if (!targetDownloaded) {
        final bool ok = await modelManager.downloadModel(
          targetCode,
          isWifiRequired: false,
        );
        if (!ok) {
          return TranslationResult(
            success: false,
            errorMessage:
                'Unable to download $language model. Check internet connection.',
          );
        }
      }

      translator = OnDeviceTranslator(
        sourceLanguage: TranslateLanguage.english,
        targetLanguage: target,
      );

      final Map<String, String> cache =
          _cacheByCode.putIfAbsent(targetCode, () => <String, String>{});

      final Set<String> allStrings = {
        ..._coreStrings,
        ...extraStrings,
        ...cache.keys,
      };

      for (final String text in allStrings) {
        if (text.trim().isEmpty) continue;
        if (cache.containsKey(text) && (cache[text]?.isNotEmpty ?? false)) {
          continue;
        }
        final String translated = await translator.translateText(text);
        if (translated.trim().isNotEmpty) {
          cache[text] = translated.trim();
        }
      }

      _currentLanguage = language;
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keySelectedLanguage, language);
      await prefs.setString('$_keyCachePrefix$targetCode', jsonEncode(cache));

      return const TranslationResult(success: true);
    } catch (e) {
      debugPrint('=== ML KIT TRANSLATION ERROR === $e');
      return TranslationResult(
        success: false,
        errorMessage:
            'Unable to switch language to $language. Please check internet for model download.',
      );
    } finally {
      try {
        await translator?.close();
      } catch (_) {}
      _isBusy = false;
      notifyListeners();
    }
  }

  /// Translates [englishText] directly using ML Kit (useful for dynamic text
  /// such as SnackBars or newly loaded items).
  Future<String> translateNow(String englishText) async {
    if (englishText.trim().isEmpty || _currentLanguage == english) {
      return englishText;
    }

    final TranslateLanguage target = _toMlKitLanguage(_currentLanguage);
    final String code = target.bcpCode;
    final String? cached = _cacheByCode[code]?[englishText];
    if (cached != null && cached.isNotEmpty) {
      return cached;
    }

    final bool supportsMlKit =
        !kIsWeb &&
        AppSession.shouldUsePlatformPlugins &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);
    if (!supportsMlKit) return englishText;

    OnDeviceTranslator? translator;
    try {
      translator = OnDeviceTranslator(
        sourceLanguage: TranslateLanguage.english,
        targetLanguage: target,
      );
      final String translated = await translator.translateText(englishText);
      if (translated.trim().isNotEmpty) {
        final Map<String, String> cache =
            _cacheByCode.putIfAbsent(code, () => <String, String>{});
        cache[englishText] = translated.trim();
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString('$_keyCachePrefix$code', jsonEncode(cache));
        return translated.trim();
      }
    } catch (e) {
      debugPrint('=== ML KIT DYNAMIC TRANSLATE ERROR === $e');
    } finally {
      try {
        await translator?.close();
      } catch (_) {}
    }
    return englishText;
  }

  Future<void> _enqueueDynamicTranslation(
    String text,
    TranslateLanguage target,
  ) async {
    final String trimmed = text.trim();
    if (trimmed.isEmpty) return;
    _queuedStrings.add(trimmed);

    _batchTimer?.cancel();
    _batchTimer = Timer(const Duration(milliseconds: 35), () {
      _flushQueue();
    });
  }

  Future<void> _flushQueue() async {
    if (_isFlushingQueue || _queuedStrings.isEmpty) return;
    if (_currentLanguage == english) {
      _queuedStrings.clear();
      return;
    }

    _isFlushingQueue = true;
    try {
      while (_queuedStrings.isNotEmpty && _currentLanguage != english) {
        final List<String> batch = _queuedStrings.toList();
        _queuedStrings.clear();
        await translateBatch(batch);
      }
    } finally {
      _isFlushingQueue = false;
    }
  }
}
