import '../../core/constants.dart';
import '../../l10n/app_localizations.dart';

/// Validator form yang dipakai di halaman Login dan Register.
class AuthValidators {
  AuthValidators._();

  static final _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? name(String? value) {
    final l10n = AppLocalizations.current;
    if (value == null || value.trim().isEmpty) return l10n.validatorNameRequired;
    if (value.trim().length < 2) return l10n.validatorNameTooShort;
    return null;
  }

  static String? email(String? value) {
    final l10n = AppLocalizations.current;
    if (value == null || value.trim().isEmpty) {
      return l10n.validatorEmailRequired;
    }
    if (!_emailRegex.hasMatch(value.trim())) return l10n.validatorEmailInvalid;
    return null;
  }

  static String? password(String? value) {
    final l10n = AppLocalizations.current;
    if (value == null || value.isEmpty) return l10n.validatorPasswordRequired;
    if (value.length < AppConstants.minPasswordLength) {
      return l10n.validatorPasswordMinLength(AppConstants.minPasswordLength);
    }
    return null;
  }
}
