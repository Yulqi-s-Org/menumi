import '../core/explore_catalog.dart';
import '../models/meal_plan.dart';
import 'app_localizations.dart';

/// English translations (`en`).
class AppLocalizationsEn extends AppLocalizations {
  const AppLocalizationsEn();

  @override
  String get languageCode => 'en';

  @override
  String get dateLocale => 'en_US';

  @override
  String get currentLanguageName => 'English';

  @override
  String get languageMenuLabel => 'Language';

  @override
  String get languageSheetTitle => 'Choose Language';

  @override
  String get languageSheetSubtitle =>
      'Language changes apply immediately across the entire app.';

  @override
  String get languageIndonesianName => 'Bahasa Indonesia';

  @override
  String get languageIndonesianSubtitle => 'Default app language';

  @override
  String get languageEnglishName => 'English';

  @override
  String get languageEnglishSubtitle => 'English interface';

  @override
  String languageSwitchedFeedback(String languageName) =>
      'Language switched to $languageName.';

  @override
  String get navHome => 'Home';

  @override
  String get navExplore => 'Explore';

  @override
  String get navIngredients => 'Ingredients';

  @override
  String get navMealPlan => 'Meal Plan';

  @override
  String get navProfile => 'Profile';

  @override
  String navIngredientsFirstTimeSemantics(String label) =>
      '$label, add your first ingredient';

  @override
  String get defaultUserName => 'User';

  @override
  String get retry => 'Try Again';

  @override
  String get reload => 'Reload';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get add => 'Add';

  @override
  String get close => 'Close';

  @override
  String get reset => 'Reset';

  @override
  String get undo => 'Undo';

  @override
  String get recipeFallbackTitle => 'Recipe';

  @override
  String get networkError =>
      'Unable to connect. Please check your internet connection.';

  @override
  String get sessionExpiredError =>
      'User session not found. Please log in again.';

  @override
  String serverError(String message) => 'Server error occurred: $message';

  @override
  String get validatorNameRequired => 'Name is required';

  @override
  String get validatorNameTooShort => 'Name is too short';

  @override
  String get validatorEmailRequired => 'Email is required';

  @override
  String get validatorEmailInvalid => 'Invalid email format';

  @override
  String get validatorPasswordRequired => 'Password is required';

  @override
  String validatorPasswordMinLength(int minLength) =>
      'Password must be at least $minLength characters';

  @override
  String get authInvalidCredentials => 'Incorrect email or password.';

  @override
  String get authEmailNotConfirmed =>
      'Email not verified yet. Please check your inbox.';

  @override
  String get authEmailAlreadyRegistered =>
      'This email is already registered. Please log in.';

  @override
  String get authPasswordTooShort => 'Password is too short.';

  @override
  String get authRateLimited => 'Too many attempts. Please try again shortly.';

  @override
  String get loginTagline => 'Cook with the ingredients you already have.';

  @override
  String get loginWelcomeTitle => 'Welcome Back';

  @override
  String get loginWelcomeSubtitle => 'Log in to continue your meal plans.';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get showPasswordTooltip => 'Show password';

  @override
  String get hidePasswordTooltip => 'Hide password';

  @override
  String get forgotPasswordButton => 'Forgot password?';

  @override
  String get loginButton => 'Log In';

  @override
  String get loginFailed => 'Login failed.';

  @override
  String get noAccountPrompt => 'Do not have an account?';

  @override
  String get registerLink => 'Sign Up';

  @override
  String get resetPasswordTitle => 'Reset password';

  @override
  String get resetPasswordPrompt =>
      'Enter your account email to receive a password reset link.';

  @override
  String get sendButton => 'Send';

  @override
  String resetPasswordSent(String email) =>
      'Password reset link has been sent to $email.';

  @override
  String get resetPasswordFailed => 'Failed to send password reset email.';

  @override
  String get backToLoginTooltip => 'Back to login';

  @override
  String get registerTitle => 'Create Account';

  @override
  String get registerSubtitle =>
      'Sign up to save your ingredients and meal plans.';

  @override
  String get nameLabel => 'Name';

  @override
  String passwordHelperMinLength(int minLength) =>
      'At least $minLength characters';

  @override
  String get confirmPasswordLabel => 'Repeat Password';

  @override
  String get confirmPasswordRequired => 'Please repeat your password';

  @override
  String get passwordMismatch => 'Passwords do not match';

  @override
  String get registerButton => 'Sign Up';

  @override
  String get alreadyHaveAccountPrompt => 'Already have an account?';

  @override
  String get loginLink => 'Log In';

  @override
  String get registerNeedsVerification =>
      'Account created. Check your email for verification, then log in.';

  @override
  String get registerFailed => 'Registration failed.';

  @override
  String get greetingMorning => 'Good Morning';

  @override
  String get greetingAfternoon => 'Good Afternoon';

  @override
  String get greetingEvening => 'Good Evening';

  @override
  String get greetingNight => 'Good Night';

  @override
  String get notificationsTooltip => 'Notifications';

  @override
  String get todayScheduleSheetTitle => 'Today Meal Schedule';

  @override
  String get todayScheduleEmpty =>
      'No meals scheduled for today yet. Plan your daily menu to stay organized.';

  @override
  String get todayScheduleReminderNote =>
      'Local reminders automatically trigger 30 minutes before your scheduled meal time.';

  @override
  String get openMealPlanButton => 'Open Meal Plan';

  @override
  String get onboardingTitle => 'Personalize Your Menu Picks';

  @override
  String get onboardingBody =>
      'Home recommendations will match better when you add ingredients available in your kitchen. Tap below or the Ingredients (+) icon in the bottom bar.';

  @override
  String get onboardingAction => 'Add Ingredients Now';

  @override
  String get dismissGuideTooltip => 'Dismiss guide';

  @override
  String get homeQuestionTitle => 'What to Eat Today?';

  @override
  String get homeLoadingRecipes => 'Loading recipe recommendations...';

  @override
  String get homeNoRecipesMessage =>
      'No recipes available right now. Pull down to reload.';

  @override
  String get previousRecipeTooltip => 'Previous recipe';

  @override
  String get nextRecipeTooltip => 'Next recipe';

  @override
  String get heroMainIngredientsLabel => 'Main Ingredients: ';

  @override
  String get heroTimeServingsLabel => 'Time & Servings: ';

  @override
  String get heroStatusLabel => 'Status: ';

  @override
  String heroMatchFromPantry(int percent) =>
      '$percent% match with your pantry';

  @override
  String get heroPromptAddIngredients =>
      'Add your ingredients to see recipe match';

  @override
  String get homeTodayPlanTitle => 'Check Your Meal Plan Today!';

  @override
  String get homeEmptySlotShortLabel => 'Empty';

  @override
  String get homeEmptyTodayTitle => 'No meal plan for today yet';

  @override
  String get homeEmptyTodaySubtitle =>
      'Plan your breakfast, lunch, or dinner on the Meal Plan page.';

  @override
  String get setScheduleButton => 'Set Schedule';

  @override
  String scheduledMealDefaultDescription(String time, String mealTypeLabel) =>
      'Scheduled at $time ($mealTypeLabel).';

  @override
  String get seeRecipeButton => 'View Recipe';

  @override
  String get homeRiceCollectionTitle => 'Only Have Rice? Try These!';

  @override
  String get homeLowCalCollectionTitle => 'Low-Calorie Meal Picks!';

  @override
  String get seeAllButton => 'See All';

  @override
  String get myIngredientsTitle => 'My Ingredients';

  @override
  String totalIngredientsAvailable(int count) =>
      'Total $count ingredients available';

  @override
  String get addIngredientFabHint => 'Add ingredient here →';

  @override
  String get addIngredientTooltip => 'Add ingredient';

  @override
  String get emptyPantryTitle => 'Your kitchen is empty';

  @override
  String get emptyPantryBody =>
      'Add ingredients you have right now so Menumi can recommend the best matching recipes for you.';

  @override
  String get addFirstIngredientButton => 'Add First Ingredient';

  @override
  String get whatYouCanMakeTitle => 'What You Can Make';

  @override
  String get whatYouCanMakeEmptyHint =>
      'Recipe recommendations based on your pantry stock will appear here after you add at least 1 ingredient.';

  @override
  String get fromPantrySubtitle => 'From your pantry';

  @override
  String get loadingRecipeRecommendations =>
      'Loading recipe recommendations from database...';

  @override
  String get searchPantryHint => 'Search pantry ingredients...';

  @override
  String get clearSearchTooltip => 'Clear search';

  @override
  String get ingredientsNotFoundTitle => 'No ingredients found';

  @override
  String get ingredientsNotFoundSubtitle =>
      'Try changing your search/category or add a new ingredient.';

  @override
  String get resetFilterButton => 'Reset Filter';

  @override
  String get showLessIngredients => 'Show less';

  @override
  String showMoreIngredients(int remainingCount) =>
      'Show more ($remainingCount more items)';

  @override
  String get saveIngredientError => 'Failed to save ingredient. Try again.';

  @override
  String ingredientAddedMessage(String name, String quantityLabel) =>
      '$name ($quantityLabel) added.';

  @override
  String ingredientUpdatedMessage(String name, String quantityLabel) =>
      '$name ($quantityLabel) updated.';

  @override
  String get deleteIngredientError => 'Failed to delete ingredient. Try again.';

  @override
  String ingredientDeletedMessage(String name) =>
      '$name removed from ingredients.';

  @override
  String editItemTooltip(String name) => 'Edit $name';

  @override
  String deleteItemTooltip(String name) => 'Delete $name';

  @override
  String get match100Percent => '100% match';

  @override
  String matchPercentWithMissing(int percent, int missingCount) =>
      '$percent% match • $missingCount missing';

  @override
  String get loadPantryErrorPrefix => 'Failed to load ingredients';

  @override
  String get editIngredientTitle => 'Edit Ingredient';

  @override
  String get addIngredientTitle => 'Add Ingredient';

  @override
  String get ingredientFormSubtitle =>
      'Record ingredients available in your kitchen.';

  @override
  String get ingredientNameLabel => 'Ingredient Name';

  @override
  String get ingredientNameHint => 'Example: Chicken Egg';

  @override
  String get ingredientNameRequired => 'Ingredient name is required';

  @override
  String get quantityLabel => 'Quantity';

  @override
  String get quantityHint => 'e.g. 5';

  @override
  String get quantityRequired => 'Required';

  @override
  String get quantityMustBePositive => 'Number > 0';

  @override
  String get unitLabelTitle => 'Unit';

  @override
  String get categoryLabelTitle => 'Category';

  @override
  String get exploreSearchHint => 'Search recipes, e.g. Nasi Goreng, Tempe...';

  @override
  String get sortRecipesTooltip => 'Sort recipes';

  @override
  String get sortSheetTitle => 'Sort Recipes';

  @override
  String get sortRecommended => 'Curated Picks';

  @override
  String get sortFastest => 'Fastest Cook Time';

  @override
  String get sortHighestMatch => 'Highest Ingredient Match';

  @override
  String get resetAllFilters => 'Reset All Filters';

  @override
  String showingRecipeCount(int count) => 'Showing $count recipes';

  @override
  String get recipesNotFoundTitle => 'No recipes found';

  @override
  String get recipesNotFoundNeedPantryHint =>
      'Add ingredients in the Ingredients tab first to see recipes ready to cook.';

  @override
  String get recipesNotFoundFilterHint =>
      'Try changing keywords or resetting category filters.';

  @override
  String get defaultRecipeDescription => 'Practical home-cooked recipe.';

  @override
  String get previewMainIngredientsTitle => 'Main Ingredients (Preview)';

  @override
  String get viewDetailsButton => 'View Details';

  @override
  String matchBadge(int percent) => '$percent% match';

  @override
  String get loadRecipesErrorPrefix => 'Failed to load recipes';

  @override
  String get recipeDetailTitle => 'Recipe Details';

  @override
  String get recipeNotFound => 'Recipe not found.';

  @override
  String get addToMealPlanButton => 'Add to Meal Plan';

  @override
  String get backTooltip => 'Back';

  @override
  String get removeFavoriteTooltip => 'Remove from favorites';

  @override
  String get saveFavoriteTooltip => 'Save to favorites';

  @override
  String get inputYourIngredientsBadge => 'Add your ingredients';

  @override
  String get ingredientsSectionTitle => 'Ingredients';

  @override
  String get allReadyLabel => 'All ready!';

  @override
  String ratioReadyLabel(int available, int total) =>
      '$available/$total ready';

  @override
  String get detailPantryEmptyBanner =>
      'Add ingredients in the Ingredients tab so Menumi can mark what you already have.';

  @override
  String missingIngredientsSummary(int count, String items) =>
      'Missing $count: $items';

  @override
  String get cookingStepsTitle => 'Cooking Steps';

  @override
  String get ingredientStatusAvailable => 'Available';

  @override
  String get ingredientStatusBasic => 'Pantry basic';

  @override
  String get ingredientStatusMissing => 'Missing';

  @override
  String get saveMealPlanError => 'Failed to save meal plan. Try again.';

  @override
  String mealPlanScheduledMessage(
    String title,
    String mealLabel,
    String time,
  ) =>
      '$title scheduled for $mealLabel ($time).';

  @override
  String get viewScheduleAction => 'View Plan';

  @override
  String get mealPlanTitle => 'Meal Plan';

  @override
  String get previousWeekTooltip => 'Previous week';

  @override
  String get nextWeekTooltip => 'Next week';

  @override
  String get backToTodayButton => 'Back to Today';

  @override
  String get addButton => 'Add';

  @override
  String addMenuForSlot(String slotLabel) => '+ Add $slotLabel Menu';

  @override
  String addMealPlanSheetTitle(String slotLabel) => 'Add $slotLabel Menu';

  @override
  String get deleteMealPlanError => 'Failed to delete schedule. Try again.';

  @override
  String mealPlanRemovedMessage(String title, String mealLabel) =>
      '$title removed from $mealLabel.';

  @override
  String get loadMealPlansErrorPrefix => 'Failed to load meal plans';

  @override
  String get changeDateButton => 'Change Date';

  @override
  String get chooseTimeTitle => 'Select Time';

  @override
  String get chooseRecipeTitle => 'Select Recipe';

  @override
  String get searchRecipeSheetHint => 'Search recipes...';

  @override
  String get sheetRecipesUnavailable =>
      'Recipes are unavailable. Check your internet connection and reload.';

  @override
  String sheetNoMatchingRecipes(String query) =>
      'No recipes match "$query".';

  @override
  String get cannotOpenPageError => 'Unable to open page.';

  @override
  String get updateNameFailed => 'Failed to update display name.';

  @override
  String displayNameUpdated(String name) =>
      'Profile name updated to $name.';

  @override
  String get avatarUpdatedSuccess => 'Profile photo updated.';

  @override
  String get avatarUploadFailed => 'Failed to upload profile photo.';

  @override
  String get passwordUpdatedSuccess => 'Password updated successfully.';

  @override
  String get passwordUpdateFailed => 'Failed to change password.';

  @override
  String get aboutAppVersion => 'Version 1.0.0';

  @override
  String get aboutAppDescription =>
      'A daily meal planning app that helps you cook using ingredients already available at home.';

  @override
  String get logoutDialogTitle => 'Log out?';

  @override
  String get logoutDialogBody => 'You will need to log in again to use the app.';

  @override
  String get logoutButton => 'Log Out';

  @override
  String get logoutFailed => 'Failed to log out.';

  @override
  String get accountDeletedSuccess =>
      'Your account and all data have been deleted.';

  @override
  String get deleteAccountFailed => 'Failed to delete account.';

  @override
  String get statAvailableIngredients => 'Available Ingredients';

  @override
  String get statScheduledMeals => 'Scheduled Meals';

  @override
  String get editProfileMenu => 'Edit Profile';

  @override
  String get changePasswordMenu => 'Change Password';

  @override
  String get privacyPolicyMenu => 'Privacy Policy';

  @override
  String get aboutAppMenu => 'About App';

  @override
  String get logoutMenuButton => 'Log Out';

  @override
  String get deleteAccountMenuButton => 'Delete Account';

  @override
  String get displayNameFieldLabel => 'Display Name';

  @override
  String get displayNameRequired => 'Name cannot be empty';

  @override
  String get newPasswordLabel => 'New Password';

  @override
  String get repeatNewPasswordLabel => 'Repeat New Password';

  @override
  String get repeatNewPasswordRequired => 'Please repeat your new password';

  @override
  String get passwordMismatchError => 'Passwords do not match';

  @override
  String get deleteConfirmKeyword => 'DELETE';

  @override
  String get deleteAccountDialogTitle => 'Delete account permanently?';

  @override
  String get deleteAccountDialogWarning =>
      'Your account, ingredient list, and meal plans will be permanently deleted and cannot be restored.';

  @override
  String deleteAccountTypeKeywordPrompt(String keyword) =>
      'Type $keyword to continue:';

  @override
  String get logoSemanticLabel => 'Menumi Logo';

  @override
  String get notificationChannelName => 'Meal Schedule Reminders';

  @override
  String get notificationChannelDescription =>
      'Local reminders 30 minutes before your scheduled meal time.';

  @override
  String notificationMealTitle(String mealTypeLabel) =>
      'Time to Prepare $mealTypeLabel!';

  @override
  String get notificationDefaultMenuTitle => 'Your planned meal';

  @override
  String notificationMealBody(String time, String menuTitle) =>
      'Scheduled meal ($time): $menuTitle';

  @override
  List<String> get shortWeekdays => const [
        'Mon',
        'Tue',
        'Wed',
        'Thu',
        'Fri',
        'Sat',
        'Sun',
      ];

  @override
  List<String> get fullWeekdays => const [
        'Monday',
        'Tuesday',
        'Wednesday',
        'Thursday',
        'Friday',
        'Saturday',
        'Sunday',
      ];

  @override
  List<String> get monthNames => const [
        'January',
        'February',
        'March',
        'April',
        'May',
        'June',
        'July',
        'August',
        'September',
        'October',
        'November',
        'December',
      ];

  @override
  String formatFullDate(DateTime date) =>
      '${fullWeekdays[date.weekday - 1]}, ${monthNames[date.month - 1]} ${date.day}, ${date.year}';

  @override
  String formatCookTimeMinutes(int? minutes) =>
      minutes == null ? '-' : '$minutes min';

  @override
  String formatCookTimeShort(int? minutes) =>
      minutes == null ? '-' : '$minutes min';

  @override
  String formatServings(int? servings) =>
      servings == null ? '-' : '$servings servings';

  @override
  String formatQuantityNumberUnit(double? quantity, String? unit) {
    final localizedUnit =
        (unit == null || unit.isEmpty) ? '' : unitLabel(unit);
    if (quantity == null) return localizedUnit;
    final number = quantity == quantity.roundToDouble()
        ? quantity.toInt().toString()
        : quantity.toString();
    return localizedUnit.isEmpty ? number : '$number $localizedUnit';
  }

  @override
  String mealTypeLabel(MealType type) {
    switch (type) {
      case MealType.breakfast:
        return 'Breakfast';
      case MealType.lunch:
        return 'Lunch';
      case MealType.dinner:
        return 'Dinner';
    }
  }

  @override
  String ingredientCategoryLabel(String rawCategory) {
    switch (rawCategory) {
      case 'Semua':
        return 'All';
      case 'Protein':
        return 'Protein';
      case 'Sayuran':
        return 'Vegetables';
      case 'Bumbu':
        return 'Spices';
      case 'Karbohidrat':
        return 'Carbs';
      case 'Lainnya':
        return 'Other';
      default:
        return rawCategory;
    }
  }

  @override
  String unitLabel(String rawUnit) {
    switch (rawUnit) {
      case 'butir':
        return 'pcs';
      case 'buah':
        return 'piece';
      case 'siung':
        return 'clove';
      case 'batang':
        return 'stalk';
      case 'lembar':
        return 'sheet';
      case 'ikat':
        return 'bunch';
      case 'gr':
        return 'g';
      case 'kg':
        return 'kg';
      case 'ml':
        return 'ml';
      case 'liter':
        return 'liter';
      case 'sdm':
        return 'tbsp';
      case 'sdt':
        return 'tsp';
      case 'piring':
        return 'plate';
      case 'bungkus':
        return 'pack';
      case 'potong':
        return 'slice';
      case 'ekor':
        return 'whole';
      default:
        return rawUnit;
    }
  }

  @override
  String exploreTagLabel(String rawTag) {
    switch (rawTag) {
      case 'Makanan Diet':
        return 'Diet Food';
      case 'Menu Kentang':
        return 'Potato Dishes';
      case 'Menu Wortel':
        return 'Carrot Dishes';
      case 'Snack':
        return 'Snacks';
      case 'Tinggi Protein':
        return 'High Protein';
      case 'Olahan Nasi':
        return 'Rice Dishes';
      case 'Rendah Kalori':
        return 'Low Calorie';
      case 'Favorit Saya':
        return 'My Favorites';
      default:
        return rawTag;
    }
  }

  @override
  String exploreShortcutLabel(ExploreShortcutType type) {
    switch (type) {
      case ExploreShortcutType.readyFromPantry:
        return 'Ready From\nPantry';
      case ExploreShortcutType.quickUnder20:
        return 'Quick & Easy\n(< 20 Min)';
      case ExploreShortcutType.budgetKos:
        return 'Budget\nMeals';
      case ExploreShortcutType.weeklyFavorite:
        return 'Weekly\nFavorites!';
    }
  }

  @override
  String recipeCategoryLabel(String? rawCategory) {
    switch (rawCategory) {
      case 'Cobain Bikin Snack Ini!':
        return 'Try Making These Snacks!';
      case 'Tanpa Daging Tapi Ada Protein!':
        return 'Meatless With Protein!';
      case 'Menu Hemat & Praktis Harian':
        return 'Budget & Practical Daily Meals';
      case 'Olahan Nasi & Mie':
        return 'Rice & Noodle Dishes';
      case 'Sayur & Kuah Segar':
        return 'Fresh Veggies & Soups';
      case 'Menu Utama Harian':
        return 'Daily Main Dishes';
      case null:
      case '':
        return 'Featured Menu';
      default:
        return rawCategory;
    }
  }
}
