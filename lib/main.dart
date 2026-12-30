import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app_router.dart';
import 'core/constants.dart';
import 'core/theme.dart';
import 'l10n/app_localizations.dart';
import 'providers/auth_provider.dart';
import 'providers/locale_provider.dart';
import 'providers/meal_plan_provider.dart';
import 'providers/pantry_provider.dart';
import 'providers/recipe_provider.dart';
import 'services/auth_service.dart';
import 'services/meal_plan_service.dart';
import 'services/notification_service.dart';
import 'services/pantry_service.dart';
import 'services/recipe_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  AppConstants.ensureConfigured();
  await Future.wait([
    initializeDateFormatting('id_ID'),
    initializeDateFormatting('en_US'),
  ]);

  final localeProvider = LocaleProvider();
  await localeProvider.loadSavedLocale();

  await Supabase.initialize(
    url: AppConstants.supabaseUrl,
    publishableKey: AppConstants.supabaseAnonKey,
  );

  final notifications = NotificationService();
  await notifications.init();

  final client = Supabase.instance.client;
  final authProvider = AuthProvider(AuthService(client));
  final pantryProvider = PantryProvider(service: PantryService(client));
  final recipeProvider = RecipeProvider(service: RecipeService(client));
  final mealPlanProvider = MealPlanProvider(
    service: MealPlanService(client),
    notificationService: notifications,
  );

  if (authProvider.isLoggedIn) {
    await Future.wait([
      pantryProvider.load(),
      recipeProvider.load(),
      mealPlanProvider.load(),
    ]);
  }

  runApp(
    MenumiApp(
      authProvider: authProvider,
      localeProvider: localeProvider,
      pantryProvider: pantryProvider,
      recipeProvider: recipeProvider,
      mealPlanProvider: mealPlanProvider,
    ),
  );
}

class MenumiApp extends StatefulWidget {
  const MenumiApp({
    super.key,
    required this.authProvider,
    this.localeProvider,
    this.pantryProvider,
    this.recipeProvider,
    this.mealPlanProvider,
  });

  final AuthProvider authProvider;
  final LocaleProvider? localeProvider;
  final PantryProvider? pantryProvider;
  final RecipeProvider? recipeProvider;
  final MealPlanProvider? mealPlanProvider;

  @override
  State<MenumiApp> createState() => _MenumiAppState();
}

class _MenumiAppState extends State<MenumiApp> {
  late final GoRouter _router = createRouter(widget.authProvider);
  late final LocaleProvider _localeProvider =
      widget.localeProvider ?? LocaleProvider();
  late final PantryProvider _pantryProvider =
      widget.pantryProvider ?? PantryProvider();
  late final RecipeProvider _recipeProvider =
      widget.recipeProvider ?? RecipeProvider();
  late final MealPlanProvider _mealPlanProvider =
      widget.mealPlanProvider ?? MealPlanProvider();

  String? _lastUserId;

  @override
  void initState() {
    super.initState();
    _lastUserId = widget.authProvider.user?.id;
    widget.authProvider.addListener(_onAuthChanged);
    if (_lastUserId != null && !_pantryProvider.hasLoaded) {
      _loadAllUserData();
    }
  }

  void _onAuthChanged() {
    final currentUserId = widget.authProvider.user?.id;
    if (currentUserId == _lastUserId) return;
    _lastUserId = currentUserId;

    if (currentUserId == null) {
      _pantryProvider.clear();
      _recipeProvider.clear();
      _mealPlanProvider.clear();
    } else {
      _pantryProvider.clear();
      _recipeProvider.clear();
      _mealPlanProvider.clear();
      _loadAllUserData();
    }
  }

  void _loadAllUserData() {
    Future.wait([
      _pantryProvider.load(),
      _recipeProvider.load(),
      _mealPlanProvider.load(),
    ]);
  }

  @override
  void dispose() {
    widget.authProvider.removeListener(_onAuthChanged);
    _router.dispose();
    if (widget.localeProvider == null) _localeProvider.dispose();
    if (widget.pantryProvider == null) _pantryProvider.dispose();
    if (widget.recipeProvider == null) _recipeProvider.dispose();
    if (widget.mealPlanProvider == null) _mealPlanProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<LocaleProvider>.value(value: _localeProvider),
        ChangeNotifierProvider<AuthProvider>.value(value: widget.authProvider),
        ChangeNotifierProvider<PantryProvider>.value(value: _pantryProvider),
        ChangeNotifierProvider<RecipeProvider>.value(value: _recipeProvider),
        ChangeNotifierProvider<MealPlanProvider>.value(
          value: _mealPlanProvider,
        ),
      ],
      child: Consumer<LocaleProvider>(
        builder: (context, localeProvider, _) {
          return MaterialApp.router(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            locale: localeProvider.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            localeResolutionCallback: (deviceLocale, supported) {
              for (final supportedLocale in supported) {
                if (supportedLocale.languageCode ==
                    deviceLocale?.languageCode) {
                  return supportedLocale;
                }
              }
              return AppLocalizations.fallbackLocale;
            },
            routerConfig: _router,
            // Jembatan sementara untuk package pihak ketiga (go_router, dll.)
            // yang masih memakai package:flutter/material.dart.
            // Hapus setelah semua dependency pindah ke material_ui.
            builder: (BuildContext context, Widget? child) {
              // ignore: deprecated_member_use
              return MaterialUiCompatibilityBridge(child: child!);
            },
          );
        },
      ),
    );
  }
}
