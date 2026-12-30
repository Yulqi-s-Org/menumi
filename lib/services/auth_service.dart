import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../l10n/app_localizations.dart';

/// Semua akses Supabase Auth ada di sini, supaya UI dan provider
/// tidak memanggil Supabase secara langsung.
class AuthService {
  AuthService(this._client);

  final SupabaseClient _client;

  GoTrueClient get _auth => _client.auth;

  User? get currentUser => _auth.currentUser;

  Stream<AuthState> get onAuthStateChange => _auth.onAuthStateChange;

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    await _auth.signInWithPassword(email: email.trim(), password: password);
  }

  /// Mengembalikan `true` bila user langsung login,
  /// `false` bila Supabase meminta verifikasi email terlebih dahulu.
  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await _auth.signUp(
      email: email.trim(),
      password: password,
      data: {'name': name.trim()},
    );
    return response.session != null;
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<void> updateDisplayName(String name) async {
    await _auth.updateUser(
      UserAttributes(data: {'name': name.trim()}),
    );
  }

  Future<void> updatePassword(String newPassword) async {
    await _auth.updateUser(UserAttributes(password: newPassword));
  }

  Future<String> uploadAvatar({
    required Uint8List bytes,
    required String extension,
  }) async {
    final userId = _auth.currentUser?.id;
    if (userId == null) {
      throw AuthException(AppLocalizations.current.sessionExpiredError);
    }
    final cleanExt = extension.replaceAll('.', '').toLowerCase();
    final safeExt = (cleanExt == 'png' || cleanExt == 'webp') ? cleanExt : 'jpg';
    final contentType = safeExt == 'png'
        ? 'image/png'
        : (safeExt == 'webp' ? 'image/webp' : 'image/jpeg');
    final storagePath = '$userId/avatar.$safeExt';

    await _client.storage.from('avatars').uploadBinary(
          storagePath,
          bytes,
          fileOptions: FileOptions(
            upsert: true,
            contentType: contentType,
          ),
        );

    final baseUrl = _client.storage.from('avatars').getPublicUrl(storagePath);
    final bustedUrl = '$baseUrl?v=${DateTime.now().millisecondsSinceEpoch}';
    await _auth.updateUser(UserAttributes(data: {'avatar_url': bustedUrl}));
    return bustedUrl;
  }

  Future<void> resetPassword(String email) async {
    await _auth.resetPasswordForEmail(email.trim());
  }

  /// Menghapus akun beserta seluruh data user (fungsi SQL `delete_user`),
  /// lalu menghapus sesi di perangkat.
  Future<void> deleteAccount() async {
    await _client.rpc('delete_user');
    try {
      await _auth.signOut();
    } catch (_) {
      // User sudah terhapus di server, jadi signOut ke server bisa gagal.
      // Sesi lokal tetap dibersihkan oleh supabase_flutter.
    }
  }
}
