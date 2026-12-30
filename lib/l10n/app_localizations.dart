import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../core/explore_catalog.dart';
import '../models/meal_plan.dart';
import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

/// Kontrak lokalisasi Menumi untuk Bahasa Indonesia (`id`, default/fallback)
/// dan Bahasa Inggris (`en`).
abstract class AppLocalizations {
  const AppLocalizations();

  static const Locale fallbackLocale = Locale('id');

  static const List<Locale> supportedLocales = [
    Locale('id'),
    Locale('en'),
  ];

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static List<LocalizationsDelegate<dynamic>> get localizationsDelegates => [
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  static AppLocalizations _current = const AppLocalizationsId();

  /// Instance aktif untuk helper non-widget (validator, provider, notifikasi).
  static AppLocalizations get current => _current;

  /// Menyelaraskan instance non-widget dengan locale aktif dari [LocaleProvider].
  static void setCurrentLocale(Locale locale) {
    _current = forLocale(locale);
  }

  /// Mengembalikan implementasi [AppLocalizations] untuk [locale],
  /// dengan fallback aman ke Bahasa Indonesia (`id`).
  static AppLocalizations forLocale(Locale locale) {
    switch (locale.languageCode.toLowerCase()) {
      case 'en':
        return const AppLocalizationsEn();
      case 'id':
      default:
        return const AppLocalizationsId();
    }
  }

  /// Mengambil [AppLocalizations] dari tree `Localizations` secara reaktif,
  /// atau fallback ke [current] agar aman pada widget test standalone.
  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        _current;
  }

  String get languageCode;
  String get dateLocale;
  String get currentLanguageName;

  // Pemilih bahasa
  String get languageMenuLabel;
  String get languageSheetTitle;
  String get languageSheetSubtitle;
  String get languageIndonesianName;
  String get languageIndonesianSubtitle;
  String get languageEnglishName;
  String get languageEnglishSubtitle;
  String languageSwitchedFeedback(String languageName);

  // Navigasi utama
  String get navHome;
  String get navExplore;
  String get navIngredients;
  String get navMealPlan;
  String get navProfile;
  String navIngredientsFirstTimeSemantics(String label);

  // Umum & aksi bersama
  String get defaultUserName;
  String get retry;
  String get reload;
  String get cancel;
  String get save;
  String get add;
  String get close;
  String get reset;
  String get undo;
  String get recipeFallbackTitle;
  String get networkError;
  String get sessionExpiredError;
  String serverError(String message);

  // Autentikasi & validasi
  String get validatorNameRequired;
  String get validatorNameTooShort;
  String get validatorEmailRequired;
  String get validatorEmailInvalid;
  String get validatorPasswordRequired;
  String validatorPasswordMinLength(int minLength);
  String get authInvalidCredentials;
  String get authEmailNotConfirmed;
  String get authEmailAlreadyRegistered;
  String get authPasswordTooShort;
  String get authRateLimited;

  String get loginTagline;
  String get loginWelcomeTitle;
  String get loginWelcomeSubtitle;
  String get emailLabel;
  String get passwordLabel;
  String get showPasswordTooltip;
  String get hidePasswordTooltip;
  String get forgotPasswordButton;
  String get loginButton;
  String get loginFailed;
  String get noAccountPrompt;
  String get registerLink;
  String get resetPasswordTitle;
  String get resetPasswordPrompt;
  String get sendButton;
  String resetPasswordSent(String email);
  String get resetPasswordFailed;

  String get backToLoginTooltip;
  String get registerTitle;
  String get registerSubtitle;
  String get nameLabel;
  String passwordHelperMinLength(int minLength);
  String get confirmPasswordLabel;
  String get confirmPasswordRequired;
  String get passwordMismatch;
  String get registerButton;
  String get alreadyHaveAccountPrompt;
  String get loginLink;
  String get registerNeedsVerification;
  String get registerFailed;

  // Home
  String get greetingMorning;
  String get greetingAfternoon;
  String get greetingEvening;
  String get greetingNight;
  String get notificationsTooltip;
  String get todayScheduleSheetTitle;
  String get todayScheduleEmpty;
  String get todayScheduleReminderNote;
  String get openMealPlanButton;
  String get onboardingTitle;
  String get onboardingBody;
  String get onboardingAction;
  String get dismissGuideTooltip;
  String get homeQuestionTitle;
  String get homeLoadingRecipes;
  String get homeNoRecipesMessage;
  String get previousRecipeTooltip;
  String get nextRecipeTooltip;
  String get heroMainIngredientsLabel;
  String get heroTimeServingsLabel;
  String get heroStatusLabel;
  String heroMatchFromPantry(int percent);
  String get heroPromptAddIngredients;
  String get homeTodayPlanTitle;
  String get homeEmptySlotShortLabel;
  String get homeEmptyTodayTitle;
  String get homeEmptyTodaySubtitle;
  String get setScheduleButton;
  String scheduledMealDefaultDescription(String time, String mealTypeLabel);
  String get seeRecipeButton;
  String get homeRiceCollectionTitle;
  String get homeLowCalCollectionTitle;
  String get seeAllButton;

  // Bahan Saya (Ingredients)
  String get myIngredientsTitle;
  String totalIngredientsAvailable(int count);
  String get addIngredientFabHint;
  String get addIngredientTooltip;
  String get emptyPantryTitle;
  String get emptyPantryBody;
  String get addFirstIngredientButton;
  String get whatYouCanMakeTitle;
  String get whatYouCanMakeEmptyHint;
  String get fromPantrySubtitle;
  String get loadingRecipeRecommendations;
  String get searchPantryHint;
  String get clearSearchTooltip;
  String get ingredientsNotFoundTitle;
  String get ingredientsNotFoundSubtitle;
  String get resetFilterButton;
  String get showLessIngredients;
  String showMoreIngredients(int remainingCount);
  String get saveIngredientError;
  String ingredientAddedMessage(String name, String quantityLabel);
  String ingredientUpdatedMessage(String name, String quantityLabel);
  String get deleteIngredientError;
  String ingredientDeletedMessage(String name);
  String editItemTooltip(String name);
  String deleteItemTooltip(String name);
  String get match100Percent;
  String matchPercentWithMissing(int percent, int missingCount);
  String get loadPantryErrorPrefix;

  // Form Tambah / Edit Bahan
  String get editIngredientTitle;
  String get addIngredientTitle;
  String get ingredientFormSubtitle;
  String get ingredientNameLabel;
  String get ingredientNameHint;
  String get ingredientNameRequired;
  String get quantityLabel;
  String get quantityHint;
  String get quantityRequired;
  String get quantityMustBePositive;
  String get unitLabelTitle;
  String get categoryLabelTitle;

  // Explore & Resep
  String get exploreSearchHint;
  String get sortRecipesTooltip;
  String get sortSheetTitle;
  String get sortRecommended;
  String get sortFastest;
  String get sortHighestMatch;
  String get resetAllFilters;
  String showingRecipeCount(int count);
  String get recipesNotFoundTitle;
  String get recipesNotFoundNeedPantryHint;
  String get recipesNotFoundFilterHint;
  String get defaultRecipeDescription;
  String get previewMainIngredientsTitle;
  String get viewDetailsButton;
  String matchBadge(int percent);
  String get loadRecipesErrorPrefix;

  // Detail Resep
  String get recipeDetailTitle;
  String get recipeNotFound;
  String get addToMealPlanButton;
  String get backTooltip;
  String get removeFavoriteTooltip;
  String get saveFavoriteTooltip;
  String get inputYourIngredientsBadge;
  String get ingredientsSectionTitle;
  String get allReadyLabel;
  String ratioReadyLabel(int available, int total);
  String get detailPantryEmptyBanner;
  String missingIngredientsSummary(int count, String items);
  String get cookingStepsTitle;
  String get ingredientStatusAvailable;
  String get ingredientStatusBasic;
  String get ingredientStatusMissing;
  String get saveMealPlanError;
  String mealPlanScheduledMessage(String title, String mealLabel, String time);
  String get viewScheduleAction;

  // Meal Plan & Add Sheet
  String get mealPlanTitle;
  String get previousWeekTooltip;
  String get nextWeekTooltip;
  String get backToTodayButton;
  String get addButton;
  String addMenuForSlot(String slotLabel);
  String addMealPlanSheetTitle(String slotLabel);
  String get deleteMealPlanError;
  String mealPlanRemovedMessage(String title, String mealLabel);
  String get loadMealPlansErrorPrefix;
  String get changeDateButton;
  String get chooseTimeTitle;
  String get chooseRecipeTitle;
  String get searchRecipeSheetHint;
  String get sheetRecipesUnavailable;
  String sheetNoMatchingRecipes(String query);

  // Profil & Akun
  String get cannotOpenPageError;
  String get updateNameFailed;
  String displayNameUpdated(String name);
  String get avatarUpdatedSuccess;
  String get avatarUploadFailed;
  String get passwordUpdatedSuccess;
  String get passwordUpdateFailed;
  String get aboutAppVersion;
  String get aboutAppDescription;
  String get logoutDialogTitle;
  String get logoutDialogBody;
  String get logoutButton;
  String get logoutFailed;
  String get accountDeletedSuccess;
  String get deleteAccountFailed;
  String get statAvailableIngredients;
  String get statScheduledMeals;
  String get editProfileMenu;
  String get changePasswordMenu;
  String get privacyPolicyMenu;
  String get aboutAppMenu;
  String get logoutMenuButton;
  String get deleteAccountMenuButton;
  String get displayNameFieldLabel;
  String get displayNameRequired;
  String get newPasswordLabel;
  String get repeatNewPasswordLabel;
  String get repeatNewPasswordRequired;
  String get passwordMismatchError;
  String get deleteConfirmKeyword;
  String get deleteAccountDialogTitle;
  String get deleteAccountDialogWarning;
  String deleteAccountTypeKeywordPrompt(String keyword);
  String get logoSemanticLabel;

  // Notifikasi
  String get notificationChannelName;
  String get notificationChannelDescription;
  String notificationMealTitle(String mealTypeLabel);
  String get notificationDefaultMenuTitle;
  String notificationMealBody(String time, String menuTitle);

  // Kalender & formatters
  List<String> get shortWeekdays;
  List<String> get fullWeekdays;
  List<String> get monthNames;

  String formatMonthYear(DateTime date) =>
      '${monthNames[date.month - 1]} ${date.year}';

  String formatFullDate(DateTime date);

  String formatCookTimeMinutes(int? minutes);
  String formatCookTimeShort(int? minutes);
  String formatServings(int? servings);
  String formatQuantityNumberUnit(double? quantity, String? unit);

  String mealTypeLabel(MealType type);
  String ingredientCategoryLabel(String rawCategory);
  String unitLabel(String rawUnit);
  String exploreTagLabel(String rawTag);
  String exploreShortcutLabel(ExploreShortcutType type);
  String recipeCategoryLabel(String? rawCategory);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return AppLocalizations.supportedLocales
        .any((supported) => supported.languageCode == locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) {
    final instance = AppLocalizations.forLocale(locale);
    AppLocalizations._current = instance;
    return SynchronousFuture<AppLocalizations>(instance);
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) =>
      false;
}
