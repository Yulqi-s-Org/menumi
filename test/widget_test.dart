import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:menumi/core/constants.dart';
import 'package:menumi/core/ingredient_matcher.dart';
import 'package:menumi/core/theme.dart';
import 'package:menumi/l10n/app_localizations.dart';
import 'package:menumi/models/meal_plan.dart';
import 'package:menumi/models/pantry_item.dart';
import 'package:menumi/models/recipe.dart';
import 'package:menumi/models/recipe_detail_data.dart';
import 'package:menumi/providers/auth_provider.dart';
import 'package:menumi/providers/locale_provider.dart';
import 'package:menumi/providers/meal_plan_provider.dart';
import 'package:menumi/providers/pantry_provider.dart';
import 'package:menumi/providers/recipe_provider.dart';
import 'package:menumi/screens/auth/auth_validators.dart';
import 'package:menumi/screens/auth/login_screen.dart';
import 'package:menumi/screens/home/home_screen.dart';
import 'package:menumi/screens/ingredients/ingredients_screen.dart';
import 'package:menumi/screens/main_shell.dart';
import 'package:menumi/screens/meal_plan/meal_plan_screen.dart';
import 'package:menumi/screens/profile/profile_screen.dart';
import 'package:menumi/screens/recipes/recipe_detail_screen.dart';
import 'package:menumi/screens/recipes/recipes_screen.dart';
import 'package:menumi/widgets/menumi_logo.dart';

class _FakeAuthProvider extends ChangeNotifier implements AuthProvider {
  String _name = 'Rani Putri';
  String? lastResetEmail;
  String? lastUpdatedPassword;

  @override
  String get displayName => _name;

  @override
  String get email => 'rani@example.com';

  @override
  String? get avatarUrl => null;

  @override
  bool get isLoggedIn => true;

  @override
  bool get isLoading => false;

  @override
  String? get errorMessage => null;

  @override
  Future<bool> updateDisplayName(String name) async {
    _name = name.trim();
    notifyListeners();
    return true;
  }

  @override
  Future<bool> updatePassword(String newPassword) async {
    lastUpdatedPassword = newPassword;
    return true;
  }

  @override
  Future<bool> updateAvatar({
    required Uint8List bytes,
    required String extension,
  }) async {
    return true;
  }

  @override
  Future<bool> resetPassword(String email) async {
    lastResetEmail = email.trim();
    return true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

List<Recipe> _sampleRecipes() => const [
      Recipe(
        id: 'r-nasgor',
        title: 'Nasi Goreng Telur',
        description: 'Nasi goreng rumahan cepat dan gurih.',
        cookTime: 15,
        servings: 2,
        category: 'Olahan Nasi & Mie',
        tags: ['Olahan Nasi', 'Cepat & Praktis', 'Favorit'],
        suitableMealTypes: ['breakfast', 'lunch', 'dinner'],
        steps: ['Tumis bawang.', 'Orak-arik telur.', 'Masukkan nasi dan kecap.'],
        ingredients: [
          RecipeIngredient(
            id: 'i1',
            recipeId: 'r-nasgor',
            name: 'nasi',
            quantityText: '2 piring',
          ),
          RecipeIngredient(
            id: 'i2',
            recipeId: 'r-nasgor',
            name: 'telur',
            quantityText: '2 butir',
          ),
          RecipeIngredient(
            id: 'i3',
            recipeId: 'r-nasgor',
            name: 'garam',
            quantityText: 'secukupnya',
          ),
          RecipeIngredient(
            id: 'i4',
            recipeId: 'r-nasgor',
            name: 'terasi',
            quantityText: '1 sdt',
          ),
        ],
      ),
      Recipe(
        id: 'r-tempe',
        title: 'Tempe Bacem Manis',
        description: 'Tempe ungkep bumbu ketumbar dan gula merah.',
        cookTime: 35,
        servings: 4,
        category: 'Tanpa Daging Tapi Ada Protein!',
        tags: ['Tinggi Protein', 'Makanan Diet', 'Menu Hemat Anak Kos'],
        suitableMealTypes: ['lunch', 'dinner'],
        steps: ['Ungkep tempe dengan bumbu.', 'Goreng sebentar.'],
        ingredients: [
          RecipeIngredient(
            id: 'i5',
            recipeId: 'r-tempe',
            name: 'tempe',
            quantityText: '1 papan',
          ),
          RecipeIngredient(
            id: 'i6',
            recipeId: 'r-tempe',
            name: 'kecap manis',
            quantityText: '2 sdm',
          ),
        ],
      ),
      Recipe(
        id: 'r-sup',
        title: 'Sup Kentang Wortel',
        description: 'Sup bening hangat rendah kalori.',
        cookTime: 20,
        servings: 3,
        category: 'Sayur & Kuah Segar',
        tags: ['Menu Kentang', 'Menu Wortel', 'Rendah Kalori'],
        suitableMealTypes: ['lunch', 'dinner'],
        steps: ['Rebus kentang dan wortel sampai empuk.'],
        ingredients: [
          RecipeIngredient(
            id: 'i7',
            recipeId: 'r-sup',
            name: 'kentang',
            quantityText: '2 buah',
          ),
          RecipeIngredient(
            id: 'i8',
            recipeId: 'r-sup',
            name: 'wortel',
            quantityText: '2 buah',
          ),
        ],
      ),
    ];

List<PantryItem> _samplePantryItems() => const [
      PantryItem(
        id: 'p1',
        userId: 'u1',
        name: 'Telur Ayam',
        quantity: 5,
        unit: 'butir',
        category: 'Protein',
      ),
      PantryItem(
        id: 'p2',
        userId: 'u1',
        name: 'Nasi Putih',
        quantity: 2,
        unit: 'piring',
        category: 'Karbohidrat',
      ),
      PantryItem(
        id: 'p3',
        userId: 'u1',
        name: 'Bawang Merah',
        quantity: 5,
        unit: 'siung',
        category: 'Bumbu',
      ),
      PantryItem(
        id: 'p4',
        userId: 'u1',
        name: 'Wortel',
        quantity: 2,
        unit: 'buah',
        category: 'Sayuran',
      ),
      PantryItem(
        id: 'p5',
        userId: 'u1',
        name: 'Kentang',
        quantity: 3,
        unit: 'buah',
        category: 'Karbohidrat',
      ),
      PantryItem(
        id: 'p6',
        userId: 'u1',
        name: 'Tempe',
        quantity: 1,
        unit: 'potong',
        category: 'Protein',
      ),
    ];

void main() {
  group('AuthValidators', () {
    test('email kosong dan format salah ditolak', () {
      expect(AuthValidators.email(''), isNotNull);
      expect(AuthValidators.email('bukan-email'), isNotNull);
      expect(AuthValidators.email('user@mail.com'), isNull);
    });

    test('password minimal 6 karakter', () {
      expect(AuthValidators.password('12345'), isNotNull);
      expect(AuthValidators.password('123456'), isNull);
    });

    test('nama wajib diisi', () {
      expect(AuthValidators.name('  '), isNotNull);
      expect(AuthValidators.name('Yulqia'), isNull);
    });
  });

  group('PantryItem', () {
    test('nama bahan dinormalisasi ke lowercase', () {
      expect(PantryItem.normalizeName('  Bawang   Merah '), 'bawang merah');
    });

    test('label jumlah tanpa desimal yang tidak perlu', () {
      const item = PantryItem(
        id: '1',
        userId: 'u',
        name: 'telur',
        quantity: 5,
        unit: 'butir',
      );
      expect(item.quantityLabel, '5 butir');
    });
  });

  group('AppTheme Figma Palette', () {
    test('menggunakan warna Maroon, Krem Hangat, dan Blush', () {
      final theme = AppTheme.light;
      expect(AppColors.primary, const Color(0xFF600008));
      expect(AppColors.background, const Color(0xFFF5EBDC));
      expect(AppColors.blush, const Color(0xFFECCAC5));
      expect(theme.scaffoldBackgroundColor, AppColors.background);
      expect(theme.colorScheme.primary, AppColors.primary);
      expect(theme.cardTheme.color, AppColors.blush);
    });
  });

  group('IngredientMatcher', () {
    test('mencocokkan sinonim dan variasi bahan Indonesia', () {
      expect(
        IngredientMatcher.isIngredientMatch('telur', 'Telur Ayam'),
        isTrue,
      );
      expect(IngredientMatcher.isIngredientMatch('telur', 'telor'), isTrue);
      expect(IngredientMatcher.isIngredientMatch('ayam', 'Dada Ayam'), isTrue);
      expect(IngredientMatcher.isIngredientMatch('nasi', 'Nasi Putih'), isTrue);
      expect(IngredientMatcher.isIngredientMatch('tahu', 'Tahu Putih'), isTrue);
      expect(
        IngredientMatcher.isIngredientMatch('cabai merah', 'Cabe Merah'),
        isTrue,
      );
      expect(IngredientMatcher.isIngredientMatch('serai', 'Sereh'), isTrue);
      expect(IngredientMatcher.isIngredientMatch('kol', 'Kubis'), isTrue);
      expect(
        IngredientMatcher.isIngredientMatch('ikan', 'Ikan Kembung'),
        isTrue,
      );
      expect(IngredientMatcher.isIngredientMatch('sawi', 'Sawi Hijau'), isTrue);
    });

    test('mencegah false positive untuk bahan berbeda', () {
      expect(
        IngredientMatcher.isIngredientMatch('bawang merah', 'bawang putih'),
        isFalse,
      );
      expect(
        IngredientMatcher.isIngredientMatch('daun bawang', 'bawang merah'),
        isFalse,
      );
      expect(
        IngredientMatcher.isIngredientMatch('bawang bombay', 'bawang merah'),
        isFalse,
      );
      expect(
        IngredientMatcher.isIngredientMatch('cabai merah', 'cabai rawit'),
        isFalse,
      );
      expect(
        IngredientMatcher.isIngredientMatch('gula', 'gula merah'),
        isFalse,
      );
      expect(
        IngredientMatcher.isIngredientMatch('kacang tanah', 'kacang panjang'),
        isFalse,
      );
      expect(IngredientMatcher.isIngredientMatch('tahu', 'tauge'), isFalse);
      expect(
        IngredientMatcher.isIngredientMatch('tomat', 'saus tomat'),
        isFalse,
      );
    });

    test('menghitung alwaysAvailableIngredients sebagai tersedia', () {
      final summary = IngredientMatcher.evaluate(
        requiredIngredients: [
          'telur',
          'nasi',
          'garam',
          'minyak goreng',
          'kecap manis',
        ],
        ownedIngredients: ['Telur Ayam', 'Nasi Putih'],
      );
      expect(summary.matchedIngredients, ['telur', 'nasi']);
      expect(summary.pantryBasicIngredients, ['garam', 'minyak goreng']);
      expect(summary.missingIngredients, ['kecap manis']);
      expect(summary.matchPercent, 80);
    });
  });

  group('UI Components & Live Onboarding Flows', () {
    testWidgets('MenumiLogo merender aset logo_menumi.png', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: Center(child: MenumiLogo())),
        ),
      );
      expect(find.byType(Image), findsOneWidget);
    });

    testWidgets(
      'MainShell menampilkan urutan tab Figma dan highlight Bahan saat pantry kosong',
      (tester) async {
        final pantry = PantryProvider(initialLoaded: true);
        final router = GoRouter(
          initialLocation: '/home',
          routes: [
            StatefulShellRoute.indexedStack(
              builder: (context, state, shell) =>
                  MainShell(navigationShell: shell),
              branches: [
                StatefulShellBranch(
                  routes: [
                    GoRoute(
                      path: '/home',
                      builder: (_, _) => const Center(child: Text('TAB_HOME')),
                    ),
                  ],
                ),
                StatefulShellBranch(
                  routes: [
                    GoRoute(
                      path: '/recipes',
                      builder: (_, _) =>
                          const Center(child: Text('TAB_EXPLORE')),
                    ),
                  ],
                ),
                StatefulShellBranch(
                  routes: [
                    GoRoute(
                      path: '/ingredients',
                      builder: (_, _) =>
                          const Center(child: Text('TAB_BAHAN')),
                    ),
                  ],
                ),
                StatefulShellBranch(
                  routes: [
                    GoRoute(
                      path: '/meal-plan',
                      builder: (_, _) =>
                          const Center(child: Text('TAB_JADWAL')),
                    ),
                  ],
                ),
                StatefulShellBranch(
                  routes: [
                    GoRoute(
                      path: '/profile',
                      builder: (_, _) =>
                          const Center(child: Text('TAB_PROFIL')),
                    ),
                  ],
                ),
              ],
            ),
          ],
        );
        addTearDown(router.dispose);

        await tester.pumpWidget(
          ChangeNotifierProvider<PantryProvider>.value(
            value: pantry,
            child: MaterialApp.router(
              theme: AppTheme.light,
              routerConfig: router,
              builder: (context, child) {
                // ignore: deprecated_member_use
                return MaterialUiCompatibilityBridge(child: child!);
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Label teks pendek bottom nav tampil jelas
        expect(find.text('Home'), findsOneWidget);
        expect(find.text('Explore'), findsOneWidget);
        expect(find.text('Bahan'), findsOneWidget);
        expect(find.text('Jadwal'), findsOneWidget);
        expect(find.text('Profil'), findsOneWidget);

        // Highlight muncul saat di Home & pantry masih kosong
        expect(find.byKey(const Key('nav_bahan_highlight')), findsOneWidget);

        await tester.tap(find.byTooltip('Bahan'));
        await tester.pumpAndSettle();
        expect(find.text('TAB_BAHAN'), findsOneWidget);
        // Hilang saat berada di tab Bahan
        expect(find.byKey(const Key('nav_bahan_highlight')), findsNothing);

        // Tambah bahan -> kembali ke Home -> highlight tidak lagi muncul
        await pantry.addItem(_samplePantryItems().first);
        await tester.tap(find.byTooltip('Home'));
        await tester.pumpAndSettle();
        expect(find.text('TAB_HOME'), findsOneWidget);
        expect(find.byKey(const Key('nav_bahan_highlight')), findsNothing);
      },
    );

    testWidgets(
      'HomeScreen menampilkan onboarding user baru & jadwal kosong saat belum ada data',
      (tester) async {
        await initializeDateFormatting('id_ID');
        final auth = _FakeAuthProvider();
        final pantry = PantryProvider(initialLoaded: true);
        final recipes = RecipeProvider(initialRecipes: _sampleRecipes());
        final mealPlans = MealPlanProvider(initialLoaded: true);

        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider<AuthProvider>.value(value: auth),
              ChangeNotifierProvider<PantryProvider>.value(value: pantry),
              ChangeNotifierProvider<RecipeProvider>.value(value: recipes),
              ChangeNotifierProvider<MealPlanProvider>.value(value: mealPlans),
            ],
            child: MaterialApp(
              theme: AppTheme.light,
              home: const HomeScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Rani Putri'), findsOneWidget);
        expect(find.byKey(const Key('home_onboarding_card')), findsOneWidget);
        expect(find.text('Personalisasi Rekomendasi Menumu'), findsOneWidget);
        expect(find.text('Tambah Bahan Sekarang'), findsOneWidget);
        expect(find.text('Nasi Goreng Telur'), findsOneWidget);
        expect(
          find.textContaining('Input bahanmu untuk melihat kecocokan resep'),
          findsOneWidget,
        );
        expect(find.text('Belum ada rencana makan hari ini'), findsOneWidget);
        expect(find.text('Atur Jadwal'), findsOneWidget);
      },
    );

    testWidgets(
      'IngredientsScreen menampilkan panduan kosong + hint FAB lalu menyembunyikannya setelah bahan ditambah',
      (tester) async {
        final pantry = PantryProvider(initialLoaded: true);
        final recipes = RecipeProvider(initialRecipes: _sampleRecipes());

        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider<PantryProvider>.value(value: pantry),
              ChangeNotifierProvider<RecipeProvider>.value(value: recipes),
            ],
            child: MaterialApp(
              theme: AppTheme.light,
              home: const IngredientsScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Total 0 bahan tersedia'), findsOneWidget);
        expect(find.text('Dapurmu masih kosong'), findsOneWidget);
        expect(
          find.byKey(const Key('fab_add_ingredient_hint')),
          findsOneWidget,
        );

        await tester.tap(find.byTooltip('Tambah bahan'));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Nama Bahan'),
          'Telur Ayam',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Jumlah'),
          '5',
        );
        await tester.tap(find.text('Tambah'));
        await tester.pumpAndSettle();

        expect(find.text('Total 1 bahan tersedia'), findsOneWidget);
        expect(find.text('Telur Ayam'), findsOneWidget);
        expect(find.byKey(const Key('fab_add_ingredient_hint')), findsNothing);
        expect(find.text('Dapurmu masih kosong'), findsNothing);
      },
    );

    testWidgets(
      'IngredientsScreen menampilkan filter, expand, dan rekomendasi resep real',
      (tester) async {
        final pantry = PantryProvider(initialItems: _samplePantryItems());
        final recipes = RecipeProvider(initialRecipes: _sampleRecipes());

        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider<PantryProvider>.value(value: pantry),
              ChangeNotifierProvider<RecipeProvider>.value(value: recipes),
            ],
            child: MaterialApp(
              theme: AppTheme.light,
              home: const IngredientsScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Total 6 bahan tersedia'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('Selengkapnya (1 bahan lainnya)'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.text('Selengkapnya (1 bahan lainnya)'));
        await tester.pumpAndSettle();
        expect(find.text('Tempe'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('Yang Anda Bisa Buat'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Nasi Goreng Telur'), findsOneWidget);
      },
    );

    testWidgets(
      'RecipesScreen (Explore) mendukung search, tag, Favorit Saya, dan preview sheet',
      (tester) async {
        final pantry = PantryProvider(initialItems: _samplePantryItems());
        final recipes = RecipeProvider(
          initialRecipes: _sampleRecipes(),
          initialFavoriteIds: {'r-tempe'},
        );

        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider<PantryProvider>.value(value: pantry),
              ChangeNotifierProvider<RecipeProvider>.value(value: recipes),
            ],
            child: MaterialApp(
              theme: AppTheme.light,
              home: const RecipesScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Tempe Bacem Manis'), findsOneWidget);

        // Filter tag Menu Kentang (saat masih di bagian atas layar)
        await tester.tap(find.text('Menu Kentang'));
        await tester.pumpAndSettle();
        expect(find.text('Sup Kentang Wortel'), findsOneWidget);
        expect(find.text('Nasi Goreng Telur'), findsNothing);

        await tester.tap(find.text('Reset'));
        await tester.pumpAndSettle();

        // Filter tag Favorit Saya
        await tester.drag(find.byType(ListView).first, const Offset(-500, 0));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Favorit Saya'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Favorit Saya'));
        await tester.pumpAndSettle();
        expect(find.text('Tempe Bacem Manis'), findsOneWidget);
        expect(find.text('Sup Kentang Wortel'), findsNothing);

        await tester.tap(find.text('Reset'));
        await tester.pumpAndSettle();

        // Pastikan Nasi Goreng Telur tampil di section-nya
        await tester.scrollUntilVisible(
          find.text('Nasi Goreng Telur'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Nasi Goreng Telur'), findsOneWidget);

        // Kembali ke atas lewat fling lalu uji search bar
        await tester.fling(
          find.byType(CustomScrollView),
          const Offset(0, 900),
          2000,
        );
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField), 'Tempe');
        await tester.pumpAndSettle();
        expect(find.text('Tempe Bacem Manis'), findsOneWidget);
        expect(find.text('Nasi Goreng Telur'), findsNothing);

        await tester.ensureVisible(find.text('Tempe Bacem Manis'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Tempe Bacem Manis'));
        await tester.pumpAndSettle();
        expect(find.text('Bahan Utama (Preview)'), findsOneWidget);
        await tester.tap(find.text('Tutup'));
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'MealPlanScreen mulai kosong di hari ini, mendukung tambah & hapus jadwal real',
      (tester) async {
        final recipes = RecipeProvider(initialRecipes: _sampleRecipes());
        final mealPlans = MealPlanProvider(initialLoaded: true);

        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider<RecipeProvider>.value(value: recipes),
              ChangeNotifierProvider<MealPlanProvider>.value(value: mealPlans),
            ],
            child: MaterialApp(
              theme: AppTheme.light,
              home: const MealPlanScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('+ Tambah Menu Sarapan'), findsOneWidget);
        expect(find.text('+ Tambah Menu Makan Siang'), findsOneWidget);
        expect(find.text('+ Tambah Menu Makan Malam'), findsOneWidget);

        await tester.tap(find.text('+ Tambah Menu Sarapan'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Simpan'));
        await tester.pumpAndSettle();

        expect(mealPlans.totalCount, 1);
        expect(find.text('+ Tambah Menu Sarapan'), findsNothing);
        expect(find.text('Nasi Goreng Telur'), findsOneWidget);

        await tester.tap(find.byTooltip('Hapus Nasi Goreng Telur'));
        await tester.pumpAndSettle();
        expect(mealPlans.totalCount, 0);
        expect(find.text('+ Tambah Menu Sarapan'), findsOneWidget);
      },
    );

    testWidgets(
      'RecipeDetailScreen menampilkan takaran bahan via IngredientMatcher & menambah ke MealPlanProvider',
      (tester) async {
        final pantry = PantryProvider(
          initialItems: _samplePantryItems().take(2).toList(),
        );
        final recipes = RecipeProvider(initialRecipes: _sampleRecipes());
        final mealPlans = MealPlanProvider(initialLoaded: true);

        final detail = RecipeDetailData.fromRecipe(_sampleRecipes().first);

        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider<PantryProvider>.value(value: pantry),
              ChangeNotifierProvider<RecipeProvider>.value(value: recipes),
              ChangeNotifierProvider<MealPlanProvider>.value(value: mealPlans),
            ],
            child: MaterialApp(
              theme: AppTheme.light,
              home: RecipeDetailScreen(
                recipeId: detail.id,
                initialRecipe: detail,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Cocok 75%'), findsOneWidget);
        expect(find.text('3/4 siap'), findsOneWidget);
        expect(find.text('nasi (2 piring)'), findsOneWidget);
        expect(find.text('telur (2 butir)'), findsOneWidget);
        expect(find.text('Bahan dasar'), findsOneWidget);
        expect(find.text('Kurang 1: terasi'), findsOneWidget);

        await tester.tap(find.text('Tambah ke Jadwal Makan'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Simpan'));
        await tester.pumpAndSettle();

        expect(mealPlans.totalCount, 1);
      },
    );

    testWidgets(
      'ProfileScreen menampilkan 0 untuk user baru, sinkron saat data berubah, & Edit Profil berjalan',
      (tester) async {
        final auth = _FakeAuthProvider();
        final pantry = PantryProvider(initialLoaded: true);
        final mealPlans = MealPlanProvider(initialLoaded: true);

        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider<AuthProvider>.value(value: auth),
              ChangeNotifierProvider<PantryProvider>.value(value: pantry),
              ChangeNotifierProvider<MealPlanProvider>.value(value: mealPlans),
            ],
            child: MaterialApp(
              theme: AppTheme.light,
              home: const ProfileScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Rani Putri'), findsOneWidget);
        expect(find.text('rani@example.com'), findsOneWidget);
        expect(find.text('0'), findsNWidgets(2));

        await pantry.addItem(_samplePantryItems().first);
        await mealPlans.addEntry(
          MealPlan(
            id: 'mp-1',
            userId: 'u1',
            recipeId: 'r-nasgor',
            date: DateTime.now(),
            mealType: MealType.breakfast,
            recipe: _sampleRecipes().first,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('1'), findsNWidgets(2));

        await tester.tap(find.text('Edit Profil'));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Nama Tampilan'),
          'Salman Hadi',
        );
        await tester.tap(find.text('Simpan'));
        await tester.pumpAndSettle();
        expect(find.text('Salman Hadi'), findsOneWidget);

        // Tunggu SnackBar hilang sebelum membuka sheet Ubah Password
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Ubah Password'));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Password Baru'),
          'Baru1234',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Ulangi Password Baru'),
          'Beda1234',
        );
        await tester.tap(find.text('Simpan'));
        await tester.pumpAndSettle();
        expect(find.text('Password tidak sama'), findsOneWidget);

        await tester.enterText(
          find.widgetWithText(TextFormField, 'Ulangi Password Baru'),
          'Baru1234',
        );
        await tester.tap(find.text('Simpan'));
        await tester.pumpAndSettle();
        expect(auth.lastUpdatedPassword, 'Baru1234');

        // Uji clear() saat logout
        pantry.clear();
        mealPlans.clear();
        await tester.pumpAndSettle();
        expect(find.text('0'), findsNWidgets(2));
      },
    );

    testWidgets(
      'LoginScreen membuka dialog Lupa password dan memvalidasi email',
      (tester) async {
        final auth = _FakeAuthProvider();

        await tester.pumpWidget(
          ChangeNotifierProvider<AuthProvider>.value(
            value: auth,
            child: MaterialApp(
              theme: AppTheme.light,
              home: const LoginScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Lupa password?'));
        await tester.pumpAndSettle();
        expect(find.text('Reset password'), findsOneWidget);

        await tester.tap(find.text('Kirim'));
        await tester.pumpAndSettle();
        expect(find.text('Email wajib diisi'), findsOneWidget);

        await tester.enterText(
          find.byType(TextFormField).last,
          'user@example.com',
        );
        await tester.tap(find.text('Kirim'));
        await tester.pumpAndSettle();
        expect(auth.lastResetEmail, 'user@example.com');
      },
    );
  });

  group('Localization & Language Option', () {
    tearDown(() {
      AppLocalizations.setCurrentLocale(AppLocalizations.fallbackLocale);
    });

    test('LocaleProvider default ke id, fallback aman, dan persist ke storage', () async {
      SharedPreferences.setMockInitialValues({});
      final provider = LocaleProvider();
      expect(provider.locale, const Locale('id'));
      expect(provider.isIndonesian, isTrue);

      await provider.setLocale(const Locale('fr'));
      expect(provider.locale, const Locale('id'));

      await provider.setLocale(const Locale('en'));
      expect(provider.locale, const Locale('en'));
      expect(provider.isEnglish, isTrue);
      expect(AppLocalizations.current.languageCode, 'en');

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(LocaleProvider.storageKey), 'en');

      final restored = LocaleProvider();
      await restored.loadSavedLocale();
      expect(restored.locale, const Locale('en'));
      expect(AppLocalizations.current.languageCode, 'en');
    });

    test('AppLocalizations menerjemahkan kategori, satuan, dan fallback locale', () {
      final id = AppLocalizations.forLocale(const Locale('id'));
      final en = AppLocalizations.forLocale(const Locale('en'));
      final fallback = AppLocalizations.forLocale(const Locale('ja'));

      expect(id.languageCode, 'id');
      expect(en.languageCode, 'en');
      expect(fallback.languageCode, 'id');

      expect(id.ingredientCategoryLabel('Sayuran'), 'Sayuran');
      expect(en.ingredientCategoryLabel('Sayuran'), 'Vegetables');
      expect(en.unitLabel('butir'), 'pcs');
      expect(en.mealTypeLabel(MealType.breakfast), 'Breakfast');
    });

    testWidgets(
      'ProfileScreen mengganti bahasa ke English melalui sheet dan langsung memperbarui UI',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final auth = _FakeAuthProvider();
        final localeProvider = LocaleProvider();
        final pantry = PantryProvider(initialLoaded: true);
        final mealPlans = MealPlanProvider(initialLoaded: true);

        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider<LocaleProvider>.value(
                value: localeProvider,
              ),
              ChangeNotifierProvider<AuthProvider>.value(value: auth),
              ChangeNotifierProvider<PantryProvider>.value(value: pantry),
              ChangeNotifierProvider<MealPlanProvider>.value(value: mealPlans),
            ],
            child: Consumer<LocaleProvider>(
              builder: (context, lp, _) {
                return MaterialApp(
                  theme: AppTheme.light,
                  locale: lp.locale,
                  supportedLocales: AppLocalizations.supportedLocales,
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  home: const ProfileScreen(),
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Bahasa'), findsOneWidget);
        expect(find.text('Indonesia'), findsOneWidget);
        expect(find.text('Edit Profil'), findsOneWidget);

        await tester.ensureVisible(find.byKey(const Key('profile_language_tile')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('profile_language_tile')));
        await tester.pumpAndSettle();

        expect(find.text('Pilih Bahasa'), findsOneWidget);
        await tester.tap(find.byKey(const Key('language_option_en')));
        await tester.pumpAndSettle();

        expect(localeProvider.languageCode, 'en');
        expect(find.text('Language'), findsOneWidget);
        expect(find.text('English'), findsOneWidget);
        expect(find.text('Edit Profile'), findsOneWidget);
        expect(find.text('Available Ingredients'), findsOneWidget);
        expect(find.text('Scheduled Meals'), findsOneWidget);
        expect(find.text('Log Out'), findsOneWidget);
        expect(AuthValidators.email(''), 'Email is required');
      },
    );

    testWidgets(
      'MainShell, HomeScreen, dan LoginScreen langsung merender bahasa Inggris tanpa overflow',
      (tester) async {
        await initializeDateFormatting('en_US');
        SharedPreferences.setMockInitialValues({'menumi_language_code': 'en'});
        final localeProvider = LocaleProvider();
        await localeProvider.loadSavedLocale();

        final auth = _FakeAuthProvider();
        final pantry = PantryProvider(initialLoaded: true);
        final recipes = RecipeProvider(initialRecipes: _sampleRecipes());
        final mealPlans = MealPlanProvider(initialLoaded: true);

        final router = GoRouter(
          initialLocation: '/home',
          routes: [
            StatefulShellRoute.indexedStack(
              builder: (context, state, shell) =>
                  MainShell(navigationShell: shell),
              branches: [
                StatefulShellBranch(
                  routes: [
                    GoRoute(
                      path: '/home',
                      builder: (_, _) => const HomeScreen(),
                    ),
                  ],
                ),
                StatefulShellBranch(
                  routes: [
                    GoRoute(
                      path: '/recipes',
                      builder: (_, _) => const RecipesScreen(),
                    ),
                  ],
                ),
                StatefulShellBranch(
                  routes: [
                    GoRoute(
                      path: '/ingredients',
                      builder: (_, _) => const IngredientsScreen(),
                    ),
                  ],
                ),
                StatefulShellBranch(
                  routes: [
                    GoRoute(
                      path: '/meal-plan',
                      builder: (_, _) => const MealPlanScreen(),
                    ),
                  ],
                ),
                StatefulShellBranch(
                  routes: [
                    GoRoute(
                      path: '/profile',
                      builder: (_, _) => const ProfileScreen(),
                    ),
                  ],
                ),
              ],
            ),
          ],
        );
        addTearDown(router.dispose);

        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider<LocaleProvider>.value(
                value: localeProvider,
              ),
              ChangeNotifierProvider<AuthProvider>.value(value: auth),
              ChangeNotifierProvider<PantryProvider>.value(value: pantry),
              ChangeNotifierProvider<RecipeProvider>.value(value: recipes),
              ChangeNotifierProvider<MealPlanProvider>.value(value: mealPlans),
            ],
            child: Consumer<LocaleProvider>(
              builder: (context, lp, _) {
                return MaterialApp.router(
                  theme: AppTheme.light,
                  locale: lp.locale,
                  supportedLocales: AppLocalizations.supportedLocales,
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  routerConfig: router,
                  builder: (context, child) {
                    // ignore: deprecated_member_use
                    return MaterialUiCompatibilityBridge(child: child!);
                  },
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Ingredients'), findsOneWidget);
        expect(find.text('Meal Plan'), findsOneWidget);
        expect(find.text('Profile'), findsOneWidget);
        expect(find.text('What to Eat Today?'), findsOneWidget);
        expect(find.text('Set Schedule'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider<LocaleProvider>.value(
                value: localeProvider,
              ),
              ChangeNotifierProvider<AuthProvider>.value(value: auth),
            ],
            child: MaterialApp(
              theme: AppTheme.light,
              locale: localeProvider.locale,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              home: const LoginScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('login_language_switcher')), findsOneWidget);
        expect(find.text('EN'), findsOneWidget);
        expect(find.text('Welcome Back'), findsOneWidget);
        expect(find.text('Log In'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
