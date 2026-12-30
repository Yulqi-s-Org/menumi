import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../core/provider_helpers.dart';
import '../l10n/app_localizations.dart';
import '../providers/locale_provider.dart';

/// Menampilkan bottom sheet pemilih bahasa (Indonesia / English)
/// dengan desain serasi palet Maroon - Krem - Blush Menumi.
Future<void> showLanguagePickerSheet(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final localeProvider = maybeRead<LocaleProvider>(context);
  final currentCode =
      localeProvider?.languageCode ?? l10n.languageCode;

  final selectedCode = await showModalBottomSheet<String>(
    context: context,
    backgroundColor: AppColors.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppSizes.radiusXL),
      ),
    ),
    builder: (sheetContext) {
      final sheetL10n = AppLocalizations.of(sheetContext);
      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 48,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                sheetL10n.languageSheetTitle,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                sheetL10n.languageSheetSubtitle,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 16),
              _LanguageOptionCard(
                key: const Key('language_option_id'),
                codeBadge: 'ID',
                title: sheetL10n.languageIndonesianName,
                subtitle: sheetL10n.languageIndonesianSubtitle,
                selected: currentCode == 'id',
                onTap: () => Navigator.of(sheetContext).pop('id'),
              ),
              const SizedBox(height: 10),
              _LanguageOptionCard(
                key: const Key('language_option_en'),
                codeBadge: 'EN',
                title: sheetL10n.languageEnglishName,
                subtitle: sheetL10n.languageEnglishSubtitle,
                selected: currentCode == 'en',
                onTap: () => Navigator.of(sheetContext).pop('en'),
              ),
            ],
          ),
        ),
      );
    },
  );

  if (selectedCode == null || !context.mounted) return;
  if (localeProvider != null) {
    await localeProvider.setLanguageCode(selectedCode);
  } else {
    AppLocalizations.setCurrentLocale(Locale(selectedCode));
  }

  if (!context.mounted) return;
  final updatedL10n = AppLocalizations.forLocale(Locale(selectedCode));
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          updatedL10n.languageSwitchedFeedback(updatedL10n.currentLanguageName),
        ),
      ),
    );
}

/// Tombol pil bahasa ringkas untuk header halaman Login agar user bisa
/// mengganti bahasa sebelum masuk ke aplikasi.
class LoginLanguagePill extends StatelessWidget {
  const LoginLanguagePill({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeProvider = maybeWatch<LocaleProvider>(context);
    final code = (localeProvider?.languageCode ?? l10n.languageCode)
        .toUpperCase();

    return Tooltip(
      message: l10n.languageMenuLabel,
      child: Material(
        color: AppColors.primaryDark,
        borderRadius: BorderRadius.circular(99),
        child: InkWell(
          key: const Key('login_language_switcher'),
          onTap: () => showLanguagePickerSheet(context),
          borderRadius: BorderRadius.circular(99),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(99),
              border: Border.all(
                color: AppColors.blush.withValues(alpha: 0.55),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.language_rounded,
                  size: 15,
                  color: AppColors.blush,
                ),
                const SizedBox(width: 5),
                Text(
                  code,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LanguageOptionCard extends StatelessWidget {
  const _LanguageOptionCard({
    super.key,
    required this.codeBadge,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String codeBadge;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.blush : AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
              width: selected ? 1.8 : 1.1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: selected ? AppColors.primary : AppColors.blush,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    codeBadge,
                    style: TextStyle(
                      color: selected ? Colors.white : AppColors.primary,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: selected ? AppColors.primary : AppColors.border,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
