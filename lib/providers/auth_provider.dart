import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../l10n/app_localizations.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._service) {
    _subscription = _service.onAuthStateChange.listen((_) {
      notifyListeners();
    });
  }

  final AuthService _service;
  late final StreamSubscription<AuthState> _subscription;

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  User? get user => _service.currentUser;
  bool get isLoggedIn => user != null;

  String get displayName {
    final name = user?.userMetadata?['name'] as String?;
    if (name != null && name.trim().isNotEmpty) return name.trim();
    final email = user?.email ?? '';
    return email.contains('@')
        ? email.split('@').first
        : AppLocalizations.current.defaultUserName;
  }

  String get email => user?.email ?? '-';

  String? get avatarUrl {
    final url = user?.userMetadata?['avatar_url'] as String?;
    return (url != null && url.trim().isNotEmpty) ? url.trim() : null;
  }

  Future<bool> login({required String email, required String password}) {
    return _run(() => _service.signIn(email: email, password: password));
  }

  /// Mengembalikan `RegisterResult` supaya layar tahu apakah user
  /// langsung masuk atau perlu verifikasi email.
  Future<RegisterResult> register({
    required String name,
    required String email,
    required String password,
  }) async {
    var loggedIn = false;
    final ok = await _run(() async {
      loggedIn = await _service.signUp(
        name: name,
        email: email,
        password: password,
      );
    });
    if (!ok) return RegisterResult.failed;
    return loggedIn ? RegisterResult.loggedIn : RegisterResult.needsVerification;
  }

  Future<bool> logout() => _run(_service.signOut);

  Future<bool> updateDisplayName(String name) {
    return _run(() => _service.updateDisplayName(name));
  }

  Future<bool> updatePassword(String newPassword) {
    return _run(() => _service.updatePassword(newPassword));
  }

  Future<bool> updateAvatar({
    required Uint8List bytes,
    required String extension,
  }) {
    return _run(() => _service.uploadAvatar(bytes: bytes, extension: extension));
  }

  Future<bool> resetPassword(String email) {
    return _run(() => _service.resetPassword(email));
  }

  Future<bool> deleteAccount() => _run(_service.deleteAccount);

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> _run(Future<void> Function() action) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on AuthException catch (e) {
      _errorMessage = _translateAuthError(e);
      return false;
    } on PostgrestException catch (e) {
      _errorMessage = AppLocalizations.current.serverError(e.message);
      return false;
    } catch (_) {
      _errorMessage = AppLocalizations.current.networkError;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  String _translateAuthError(AuthException e) {
    final l10n = AppLocalizations.current;
    final message = e.message.toLowerCase();
    if (message.contains('invalid login credentials')) {
      return l10n.authInvalidCredentials;
    }
    if (message.contains('email not confirmed')) {
      return l10n.authEmailNotConfirmed;
    }
    if (message.contains('already registered') ||
        message.contains('already been registered')) {
      return l10n.authEmailAlreadyRegistered;
    }
    if (message.contains('password should be at least')) {
      return l10n.authPasswordTooShort;
    }
    if (message.contains('rate limit') || e.statusCode == '429') {
      return l10n.authRateLimited;
    }
    if (message.contains('invalid') && message.contains('email')) {
      return l10n.validatorEmailInvalid;
    }
    return e.message;
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

enum RegisterResult { loggedIn, needsVerification, failed }
