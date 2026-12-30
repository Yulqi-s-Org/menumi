import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_localizations.dart';

/// Mengelola preferensi bahasa aplikasi (`id` / `en`) beserta penyimpanannya
/// di [SharedPreferences], dengan fallback ke Bahasa Indonesia (`id`).
class LocaleProvider extends ChangeNotifier {
  LocaleProvider({
    Locale initialLocale = AppLocalizations.fallbackLocale,
    Future<String?> Function()? loadSavedCode,
    Future<void> Function(String code)? saveCode,
  })  : _locale = _normalizeLocale(initialLocale),
        _loadSavedCode = loadSavedCode,
        _saveCode = saveCode {
    AppLocalizations.setCurrentLocale(_locale);
  }

  static const storageKey = 'menumi_language_code';

  final Future<String?> Function()? _loadSavedCode;
  final Future<void> Function(String code)? _saveCode;

  Locale _locale;
  bool _hasLoaded = false;

  Locale get locale => _locale;
  String get languageCode => _locale.languageCode;
  bool get hasLoaded => _hasLoaded;
  bool get isIndonesian => _locale.languageCode == 'id';
  bool get isEnglish => _locale.languageCode == 'en';

  static Locale _normalizeLocale(Locale locale) {
    return locale.languageCode.toLowerCase() == 'en'
        ? const Locale('en')
        : AppLocalizations.fallbackLocale;
  }

  static Locale _normalizeCode(String? code) {
    if (code != null && code.trim().toLowerCase() == 'en') {
      return const Locale('en');
    }
    return AppLocalizations.fallbackLocale;
  }

  /// Memuat bahasa tersimpan saat aplikasi dibuka.
  Future<void> loadSavedLocale() async {
    try {
      String? saved;
      if (_loadSavedCode != null) {
        saved = await _loadSavedCode();
      } else {
        final prefs = await SharedPreferences.getInstance();
        saved = prefs.getString(storageKey);
      }

      final resolved = _normalizeCode(saved);
      _hasLoaded = true;
      if (resolved != _locale) {
        _locale = resolved;
        AppLocalizations.setCurrentLocale(_locale);
      }
      notifyListeners();
    } catch (_) {
      // Tetap gunakan bahasa fallback bila storage belum siap (mis. unit test).
      _hasLoaded = true;
      AppLocalizations.setCurrentLocale(_locale);
    }
  }

  /// Mengganti bahasa aktif secara langsung dan menyimpan preferensi.
  Future<void> setLocale(Locale locale) async {
    final normalized = _normalizeLocale(locale);
    if (normalized == _locale) return;

    _locale = normalized;
    AppLocalizations.setCurrentLocale(_locale);
    notifyListeners();

    await _persistCode(normalized.languageCode);
  }

  Future<void> setLanguageCode(String code) => setLocale(_normalizeCode(code));

  Future<void> _persistCode(String code) async {
    try {
      if (_saveCode != null) {
        await _saveCode(code);
      } else {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(storageKey, code);
      }
    } catch (_) {
      // Abaikan kegagalan persistence pada environment tanpa platform channel.
    }
  }
}
