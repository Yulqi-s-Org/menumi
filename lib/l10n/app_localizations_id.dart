import '../core/explore_catalog.dart';
import '../models/meal_plan.dart';
import 'app_localizations.dart';

/// Terjemahan Bahasa Indonesia (`id`, bahasa default aplikasi).
class AppLocalizationsId extends AppLocalizations {
  const AppLocalizationsId();

  @override
  String get languageCode => 'id';

  @override
  String get dateLocale => 'id_ID';

  @override
  String get currentLanguageName => 'Indonesia';

  @override
  String get languageMenuLabel => 'Bahasa';

  @override
  String get languageSheetTitle => 'Pilih Bahasa';

  @override
  String get languageSheetSubtitle =>
      'Perubahan bahasa langsung diterapkan ke seluruh tampilan aplikasi.';

  @override
  String get languageIndonesianName => 'Bahasa Indonesia';

  @override
  String get languageIndonesianSubtitle => 'Bahasa default aplikasi';

  @override
  String get languageEnglishName => 'English';

  @override
  String get languageEnglishSubtitle => 'Bahasa Inggris';

  @override
  String languageSwitchedFeedback(String languageName) =>
      'Bahasa diubah ke $languageName.';

  @override
  String get navHome => 'Home';

  @override
  String get navExplore => 'Explore';

  @override
  String get navIngredients => 'Bahan';

  @override
  String get navMealPlan => 'Jadwal';

  @override
  String get navProfile => 'Profil';

  @override
  String navIngredientsFirstTimeSemantics(String label) =>
      '$label, tambah bahan pertamamu';

  @override
  String get defaultUserName => 'Pengguna';

  @override
  String get retry => 'Coba Lagi';

  @override
  String get reload => 'Muat Ulang';

  @override
  String get cancel => 'Batal';

  @override
  String get save => 'Simpan';

  @override
  String get add => 'Tambah';

  @override
  String get close => 'Tutup';

  @override
  String get reset => 'Reset';

  @override
  String get undo => 'Urungkan';

  @override
  String get recipeFallbackTitle => 'Resep';

  @override
  String get networkError =>
      'Tidak dapat terhubung. Periksa koneksi internet kamu.';

  @override
  String get sessionExpiredError =>
      'Sesi pengguna tidak ditemukan. Silakan login ulang.';

  @override
  String serverError(String message) => 'Terjadi kesalahan server: $message';

  @override
  String get validatorNameRequired => 'Nama wajib diisi';

  @override
  String get validatorNameTooShort => 'Nama terlalu pendek';

  @override
  String get validatorEmailRequired => 'Email wajib diisi';

  @override
  String get validatorEmailInvalid => 'Format email tidak valid';

  @override
  String get validatorPasswordRequired => 'Password wajib diisi';

  @override
  String validatorPasswordMinLength(int minLength) =>
      'Password minimal $minLength karakter';

  @override
  String get authInvalidCredentials => 'Email atau password salah.';

  @override
  String get authEmailNotConfirmed =>
      'Email belum diverifikasi. Cek kotak masuk email kamu.';

  @override
  String get authEmailAlreadyRegistered =>
      'Email ini sudah terdaftar. Silakan login.';

  @override
  String get authPasswordTooShort => 'Password terlalu pendek.';

  @override
  String get authRateLimited =>
      'Terlalu banyak percobaan. Coba lagi beberapa saat.';

  @override
  String get loginTagline => 'Masak dari bahan yang kamu punya.';

  @override
  String get loginWelcomeTitle => 'Selamat Datang';

  @override
  String get loginWelcomeSubtitle => 'Masuk untuk melanjutkan rencana makanmu.';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get showPasswordTooltip => 'Tampilkan password';

  @override
  String get hidePasswordTooltip => 'Sembunyikan password';

  @override
  String get forgotPasswordButton => 'Lupa password?';

  @override
  String get loginButton => 'Masuk';

  @override
  String get loginFailed => 'Login gagal.';

  @override
  String get noAccountPrompt => 'Belum punya akun?';

  @override
  String get registerLink => 'Daftar';

  @override
  String get resetPasswordTitle => 'Reset password';

  @override
  String get resetPasswordPrompt =>
      'Masukkan email akunmu untuk menerima link reset password.';

  @override
  String get sendButton => 'Kirim';

  @override
  String resetPasswordSent(String email) =>
      'Link reset password telah dikirim ke $email.';

  @override
  String get resetPasswordFailed => 'Gagal mengirim email reset password.';

  @override
  String get backToLoginTooltip => 'Kembali ke login';

  @override
  String get registerTitle => 'Buat Akun';

  @override
  String get registerSubtitle =>
      'Daftar untuk menyimpan bahan dan jadwal makanmu.';

  @override
  String get nameLabel => 'Nama';

  @override
  String passwordHelperMinLength(int minLength) =>
      'Minimal $minLength karakter';

  @override
  String get confirmPasswordLabel => 'Ulangi Password';

  @override
  String get confirmPasswordRequired => 'Ulangi password kamu';

  @override
  String get passwordMismatch => 'Password tidak sama';

  @override
  String get registerButton => 'Daftar';

  @override
  String get alreadyHaveAccountPrompt => 'Sudah punya akun?';

  @override
  String get loginLink => 'Masuk';

  @override
  String get registerNeedsVerification =>
      'Akun dibuat. Cek email kamu untuk verifikasi, lalu login.';

  @override
  String get registerFailed => 'Pendaftaran gagal.';

  @override
  String get greetingMorning => 'Selamat Pagi';

  @override
  String get greetingAfternoon => 'Selamat Siang';

  @override
  String get greetingEvening => 'Selamat Sore';

  @override
  String get greetingNight => 'Selamat Malam';

  @override
  String get notificationsTooltip => 'Notifikasi';

  @override
  String get todayScheduleSheetTitle => 'Jadwal Makan Hari Ini';

  @override
  String get todayScheduleEmpty =>
      'Belum ada jadwal makan hari ini. Susun menu harianmu supaya lebih teratur.';

  @override
  String get todayScheduleReminderNote =>
      'Pengingat lokal otomatis aktif 30 menit sebelum jam makan yang kamu jadwalkan.';

  @override
  String get openMealPlanButton => 'Buka Jadwal Makan';

  @override
  String get onboardingTitle => 'Personalisasi Rekomendasi Menumu';

  @override
  String get onboardingBody =>
      'Menu utama akan lebih sesuai jika kamu memasukkan bahan yang tersedia di dapurmu. Ketuk tombol di bawah atau ikon Bahan (+) di tengah menu bawah.';

  @override
  String get onboardingAction => 'Tambah Bahan Sekarang';

  @override
  String get dismissGuideTooltip => 'Tutup panduan';

  @override
  String get homeQuestionTitle => 'Mau Makan Apa Hari Ini?';

  @override
  String get homeLoadingRecipes => 'Memuat rekomendasi resep...';

  @override
  String get homeNoRecipesMessage =>
      'Belum ada resep tersedia saat ini. Tarik ke bawah untuk memuat ulang.';

  @override
  String get previousRecipeTooltip => 'Resep sebelumnya';

  @override
  String get nextRecipeTooltip => 'Resep berikutnya';

  @override
  String get heroMainIngredientsLabel => 'Bahan Utama: ';

  @override
  String get heroTimeServingsLabel => 'Waktu & Porsi: ';

  @override
  String get heroStatusLabel => 'Status: ';

  @override
  String heroMatchFromPantry(int percent) => 'Cocok $percent% dari bahanmu';

  @override
  String get heroPromptAddIngredients =>
      'Input bahanmu untuk melihat kecocokan resep';

  @override
  String get homeTodayPlanTitle => 'Lihat Rencana Makanmu Hari ini!';

  @override
  String get homeEmptySlotShortLabel => 'Kosong';

  @override
  String get homeEmptyTodayTitle => 'Belum ada rencana makan hari ini';

  @override
  String get homeEmptyTodaySubtitle =>
      'Susun menu sarapan, makan siang, atau makan malammu di halaman Jadwal.';

  @override
  String get setScheduleButton => 'Atur Jadwal';

  @override
  String scheduledMealDefaultDescription(String time, String mealTypeLabel) =>
      'Menu terjadwal pukul $time ($mealTypeLabel).';

  @override
  String get seeRecipeButton => 'Lihat Resep';

  @override
  String get homeRiceCollectionTitle => 'Cuma Punya Nasi? Lihat Resep Ini!';

  @override
  String get homeLowCalCollectionTitle => 'Pilihan Makanan Rendah Kalori!';

  @override
  String get seeAllButton => 'Selengkapnya';

  @override
  String get myIngredientsTitle => 'Bahan Saya';

  @override
  String totalIngredientsAvailable(int count) =>
      'Total $count bahan tersedia';

  @override
  String get addIngredientFabHint => 'Tambah bahan di sini →';

  @override
  String get addIngredientTooltip => 'Tambah bahan';

  @override
  String get emptyPantryTitle => 'Dapurmu masih kosong';

  @override
  String get emptyPantryBody =>
      'Tambahkan bahan yang kamu punya sekarang supaya Menumi bisa merekomendasikan resep yang paling cocok untukmu.';

  @override
  String get addFirstIngredientButton => 'Tambah Bahan Pertama';

  @override
  String get whatYouCanMakeTitle => 'Yang Anda Bisa Buat';

  @override
  String get whatYouCanMakeEmptyHint =>
      'Rekomendasi resep berdasarkan stok bahan di kulkasmu akan muncul di sini setelah kamu menambahkan minimal 1 bahan.';

  @override
  String get fromPantrySubtitle => 'Dari bahan di kulkas';

  @override
  String get loadingRecipeRecommendations =>
      'Memuat rekomendasi resep dari database...';

  @override
  String get searchPantryHint => 'Cari bahan di kulkas...';

  @override
  String get clearSearchTooltip => 'Hapus pencarian';

  @override
  String get ingredientsNotFoundTitle => 'Bahan tidak ditemukan';

  @override
  String get ingredientsNotFoundSubtitle =>
      'Coba ubah pencarian/kategori atau tambahkan bahan baru.';

  @override
  String get resetFilterButton => 'Reset Filter';

  @override
  String get showLessIngredients => 'Tampilkan lebih sedikit';

  @override
  String showMoreIngredients(int remainingCount) =>
      'Selengkapnya ($remainingCount bahan lainnya)';

  @override
  String get saveIngredientError => 'Gagal menyimpan bahan. Coba lagi.';

  @override
  String ingredientAddedMessage(String name, String quantityLabel) =>
      '$name ($quantityLabel) ditambahkan.';

  @override
  String ingredientUpdatedMessage(String name, String quantityLabel) =>
      '$name ($quantityLabel) diperbarui.';

  @override
  String get deleteIngredientError => 'Gagal menghapus bahan. Coba lagi.';

  @override
  String ingredientDeletedMessage(String name) =>
      '$name dihapus dari daftar bahan.';

  @override
  String editItemTooltip(String name) => 'Edit $name';

  @override
  String deleteItemTooltip(String name) => 'Hapus $name';

  @override
  String get match100Percent => 'Cocok 100%';

  @override
  String matchPercentWithMissing(int percent, int missingCount) =>
      'Cocok $percent% • kurang $missingCount';

  @override
  String get loadPantryErrorPrefix => 'Gagal memuat bahan';

  @override
  String get editIngredientTitle => 'Edit Bahan';

  @override
  String get addIngredientTitle => 'Tambah Bahan';

  @override
  String get ingredientFormSubtitle =>
      'Catat bahan yang tersedia di kulkasmu.';

  @override
  String get ingredientNameLabel => 'Nama Bahan';

  @override
  String get ingredientNameHint => 'Contoh: Telur Ayam';

  @override
  String get ingredientNameRequired => 'Nama bahan wajib diisi';

  @override
  String get quantityLabel => 'Jumlah';

  @override
  String get quantityHint => 'Mis. 5';

  @override
  String get quantityRequired => 'Wajib diisi';

  @override
  String get quantityMustBePositive => 'Angka > 0';

  @override
  String get unitLabelTitle => 'Satuan';

  @override
  String get categoryLabelTitle => 'Kategori';

  @override
  String get exploreSearchHint => 'Cari resep, mis. Nasi Goreng, Tempe...';

  @override
  String get sortRecipesTooltip => 'Urutkan resep';

  @override
  String get sortSheetTitle => 'Urutkan Resep';

  @override
  String get sortRecommended => 'Rekomendasi Kurasi';

  @override
  String get sortFastest => 'Waktu Masak Tercepat';

  @override
  String get sortHighestMatch => 'Kecocokan Bahan Tertinggi';

  @override
  String get resetAllFilters => 'Reset Semua Filter';

  @override
  String showingRecipeCount(int count) => 'Menampilkan $count resep';

  @override
  String get recipesNotFoundTitle => 'Resep tidak ditemukan';

  @override
  String get recipesNotFoundNeedPantryHint =>
      'Tambahkan bahan di tab Bahan terlebih dahulu untuk melihat resep yang siap dimasak.';

  @override
  String get recipesNotFoundFilterHint =>
      'Coba ubah kata kunci atau reset filter kategori.';

  @override
  String get defaultRecipeDescription => 'Resep masakan rumahan praktis.';

  @override
  String get previewMainIngredientsTitle => 'Bahan Utama (Preview)';

  @override
  String get viewDetailsButton => 'Lihat Detail';

  @override
  String matchBadge(int percent) => 'Cocok $percent%';

  @override
  String get loadRecipesErrorPrefix => 'Gagal memuat resep';

  @override
  String get recipeDetailTitle => 'Detail Resep';

  @override
  String get recipeNotFound => 'Resep tidak ditemukan.';

  @override
  String get addToMealPlanButton => 'Tambah ke Jadwal Makan';

  @override
  String get backTooltip => 'Kembali';

  @override
  String get removeFavoriteTooltip => 'Hapus dari favorit';

  @override
  String get saveFavoriteTooltip => 'Simpan favorit';

  @override
  String get inputYourIngredientsBadge => 'Input bahanmu';

  @override
  String get ingredientsSectionTitle => 'Bahan-Bahan';

  @override
  String get allReadyLabel => 'Semua siap!';

  @override
  String ratioReadyLabel(int available, int total) => '$available/$total siap';

  @override
  String get detailPantryEmptyBanner =>
      'Tambahkan bahan di tab Bahan agar Menumi bisa menandai bahan yang sudah kamu miliki.';

  @override
  String missingIngredientsSummary(int count, String items) =>
      'Kurang $count: $items';

  @override
  String get cookingStepsTitle => 'Langkah Memasak';

  @override
  String get ingredientStatusAvailable => 'Tersedia';

  @override
  String get ingredientStatusBasic => 'Bahan dasar';

  @override
  String get ingredientStatusMissing => 'Kurang';

  @override
  String get saveMealPlanError => 'Gagal menyimpan jadwal makan. Coba lagi.';

  @override
  String mealPlanScheduledMessage(
    String title,
    String mealLabel,
    String time,
  ) =>
      '$title dijadwalkan untuk $mealLabel ($time).';

  @override
  String get viewScheduleAction => 'Lihat Jadwal';

  @override
  String get mealPlanTitle => 'Rencana Makan';

  @override
  String get previousWeekTooltip => 'Minggu sebelumnya';

  @override
  String get nextWeekTooltip => 'Minggu berikutnya';

  @override
  String get backToTodayButton => 'Kembali ke Hari Ini';

  @override
  String get addButton => 'Tambah';

  @override
  String addMenuForSlot(String slotLabel) => '+ Tambah Menu $slotLabel';

  @override
  String addMealPlanSheetTitle(String slotLabel) => 'Tambah Menu $slotLabel';

  @override
  String get deleteMealPlanError => 'Gagal menghapus jadwal. Coba lagi.';

  @override
  String mealPlanRemovedMessage(String title, String mealLabel) =>
      '$title dihapus dari $mealLabel.';

  @override
  String get loadMealPlansErrorPrefix => 'Gagal memuat jadwal';

  @override
  String get changeDateButton => 'Ubah Tanggal';

  @override
  String get chooseTimeTitle => 'Pilih Jam';

  @override
  String get chooseRecipeTitle => 'Pilih Resep';

  @override
  String get searchRecipeSheetHint => 'Cari resep...';

  @override
  String get sheetRecipesUnavailable =>
      'Resep belum tersedia. Pastikan koneksi internet aktif lalu muat ulang.';

  @override
  String sheetNoMatchingRecipes(String query) =>
      'Tidak ada resep yang cocok dengan pencarian "$query".';

  @override
  String get cannotOpenPageError => 'Tidak dapat membuka halaman.';

  @override
  String get updateNameFailed => 'Gagal memperbarui nama.';

  @override
  String displayNameUpdated(String name) =>
      'Nama profil diperbarui menjadi $name.';

  @override
  String get avatarUpdatedSuccess => 'Foto profil berhasil diperbarui.';

  @override
  String get avatarUploadFailed => 'Gagal mengunggah foto profil.';

  @override
  String get passwordUpdatedSuccess => 'Password berhasil diperbarui.';

  @override
  String get passwordUpdateFailed => 'Gagal mengubah password.';

  @override
  String get aboutAppVersion => 'Versi 1.0.0';

  @override
  String get aboutAppDescription =>
      'Aplikasi perencana menu harian yang membantumu memasak dari bahan yang sudah tersedia di rumah.';

  @override
  String get logoutDialogTitle => 'Keluar?';

  @override
  String get logoutDialogBody =>
      'Kamu perlu login lagi untuk memakai aplikasi.';

  @override
  String get logoutButton => 'Keluar';

  @override
  String get logoutFailed => 'Gagal keluar.';

  @override
  String get accountDeletedSuccess => 'Akun dan semua datamu sudah dihapus.';

  @override
  String get deleteAccountFailed => 'Gagal menghapus akun.';

  @override
  String get statAvailableIngredients => 'Bahan Tersedia';

  @override
  String get statScheduledMeals => 'Menu Terjadwal';

  @override
  String get editProfileMenu => 'Edit Profil';

  @override
  String get changePasswordMenu => 'Ubah Password';

  @override
  String get privacyPolicyMenu => 'Kebijakan Privasi';

  @override
  String get aboutAppMenu => 'Tentang Aplikasi';

  @override
  String get logoutMenuButton => 'Keluar (Logout)';

  @override
  String get deleteAccountMenuButton => 'Hapus Akun';

  @override
  String get displayNameFieldLabel => 'Nama Tampilan';

  @override
  String get displayNameRequired => 'Nama tidak boleh kosong';

  @override
  String get newPasswordLabel => 'Password Baru';

  @override
  String get repeatNewPasswordLabel => 'Ulangi Password Baru';

  @override
  String get repeatNewPasswordRequired => 'Ulangi password baru kamu';

  @override
  String get passwordMismatchError => 'Password tidak sama';

  @override
  String get deleteConfirmKeyword => 'HAPUS';

  @override
  String get deleteAccountDialogTitle => 'Hapus akun permanen?';

  @override
  String get deleteAccountDialogWarning =>
      'Akun, daftar bahan, dan jadwal makanmu akan dihapus dan tidak bisa dikembalikan.';

  @override
  String deleteAccountTypeKeywordPrompt(String keyword) =>
      'Ketik $keyword untuk melanjutkan:';

  @override
  String get logoSemanticLabel => 'Logo Menumi';

  @override
  String get notificationChannelName => 'Pengingat Jadwal Makan';

  @override
  String get notificationChannelDescription =>
      'Pengingat lokal 30 menit sebelum waktu makan yang dijadwalkan.';

  @override
  String notificationMealTitle(String mealTypeLabel) =>
      'Waktunya Menyiapkan $mealTypeLabel!';

  @override
  String get notificationDefaultMenuTitle => 'Menu pilihanmu';

  @override
  String notificationMealBody(String time, String menuTitle) =>
      'Menu terjadwal ($time): $menuTitle';

  @override
  List<String> get shortWeekdays => const [
        'Sen',
        'Sel',
        'Rab',
        'Kam',
        'Jum',
        'Sab',
        'Min',
      ];

  @override
  List<String> get fullWeekdays => const [
        'Senin',
        'Selasa',
        'Rabu',
        'Kamis',
        'Jumat',
        'Sabtu',
        'Minggu',
      ];

  @override
  List<String> get monthNames => const [
        'Januari',
        'Februari',
        'Maret',
        'April',
        'Mei',
        'Juni',
        'Juli',
        'Agustus',
        'September',
        'Oktober',
        'November',
        'Desember',
      ];

  @override
  String formatFullDate(DateTime date) =>
      '${fullWeekdays[date.weekday - 1]}, ${date.day} ${monthNames[date.month - 1]} ${date.year}';

  @override
  String formatCookTimeMinutes(int? minutes) =>
      minutes == null ? '-' : '$minutes menit';

  @override
  String formatCookTimeShort(int? minutes) =>
      minutes == null ? '-' : '$minutes mnt';

  @override
  String formatServings(int? servings) =>
      servings == null ? '-' : '$servings porsi';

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
  String mealTypeLabel(MealType type) => type.label;

  @override
  String ingredientCategoryLabel(String rawCategory) => rawCategory;

  @override
  String unitLabel(String rawUnit) => rawUnit;

  @override
  String exploreTagLabel(String rawTag) => rawTag;

  @override
  String exploreShortcutLabel(ExploreShortcutType type) {
    switch (type) {
      case ExploreShortcutType.readyFromPantry:
        return 'Siap Masak dari\nBahanmu';
      case ExploreShortcutType.quickUnder20:
        return 'Cepat & Praktis\n(< 20 Menit)';
      case ExploreShortcutType.budgetKos:
        return 'Menu Hemat\nAnak Kos';
      case ExploreShortcutType.weeklyFavorite:
        return 'Favorit Minggu\nIni!';
    }
  }

  @override
  String recipeCategoryLabel(String? rawCategory) =>
      (rawCategory == null || rawCategory.trim().isEmpty)
          ? 'Menu Pilihan'
          : rawCategory;
}
