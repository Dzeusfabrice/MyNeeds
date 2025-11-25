import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// === MODELS ===
import 'package:myneeds/Models/budget_model.dart';
import 'package:myneeds/Models/need_model.dart';
import 'package:myneeds/Models/income_model.dart';
import 'package:myneeds/Models/expense_model.dart';

// === PRESENTATION ===
import 'package:myneeds/presentation/Authentification/authentification.screen.dart';
import 'package:myneeds/presentation/Authentification/controllers/authentification.controller.dart';
import 'package:myneeds/presentation/Budgets/controllers/budgets.controller.dart';
import 'package:myneeds/presentation/Expenses/controllers/expenses.controller.dart';
import 'package:myneeds/presentation/Onboarding/onboarding.screen.dart';
import 'package:myneeds/presentation/Parametres/controllers/parametres.controller.dart';
import 'package:myneeds/presentation/homepage/homepage.screen.dart';

// === APP COLORS ===
import 'package:myneeds/AppTools/appColor.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 🌍 Initialisation localisation
  await initializeDateFormatting('fr_FR', null);
  Intl.defaultLocale = 'fr_FR';

  // 💾 Hive init
  await Hive.initFlutter();
  await Hive.openBox('settings');
  Hive.registerAdapter(BudgetAdapter());
  Hive.registerAdapter(NeedAdapter());
  Hive.registerAdapter(IncomeAdapter());
  Hive.registerAdapter(ExpenseAdapter());

  final settings = Hive.box('settings');
  final bool showOnboarding = !(settings.get('onboardingSeen') ?? false);
  final userBox = await Hive.openBox('user');
  final bool isRegistered = userBox.get('name') != null;

  // ⚙️ Injection des contrôleurs globaux
  Get.put(BudgetsController(), permanent: true);
  Get.put(ExpensesController(), permanent: true);
  Get.put(ParametresController(), permanent: true);

  runApp(MyApp(showOnboarding: showOnboarding, isRegistered: isRegistered));
}

class MyApp extends StatelessWidget {
  final bool showOnboarding;
  final bool isRegistered;

  const MyApp({
    Key? key,
    this.showOnboarding = false,
    required this.isRegistered,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final settingsController = Get.find<ParametresController>();

    return ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      builder: (context, child) {
        return Obx(() => GetMaterialApp(
              debugShowCheckedModeBanner: false,
              title: 'MyNeeds',

              // 🧭 Navigation initiale
              home: showOnboarding
                  ? const OnboardingScreen()
                  : (!isRegistered
                      ? const AuthentificationScreen()
                      : const HomepageScreen()),

              // 🎨 THEMES DYNAMIQUES
              themeMode: settingsController.currentTheme,
              theme: _lightTheme,
              darkTheme: _darkTheme,

              // 🌍 LANGUES
              locale: settingsController.currentLocale,
              localizationsDelegates: const [
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: const [
                Locale('fr', 'FR'),
                Locale('en', 'US'),
              ],
            ));
      },
    );
  }
}

//
// 🔆 THEME CLAIR
//
final ThemeData _lightTheme = ThemeData(
  brightness: Brightness.light,
  useMaterial3: true,
  scaffoldBackgroundColor: const Color(0xFFF8F9FE),
  colorScheme: ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    primary: AppColors.primary,
    secondary: Colors.orangeAccent,
    brightness: Brightness.light,
  ),
  cardColor: Colors.white,
  iconTheme: const IconThemeData(color: Colors.black87),
  textTheme: const TextTheme(
    bodyLarge: TextStyle(color: Colors.black87),
    bodyMedium: TextStyle(color: Colors.black87),
    titleLarge: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: Colors.white,
    foregroundColor: Colors.black,
    elevation: 0,
  ),
);

//
// 🌙 THEME SOMBRE
//
final ThemeData _darkTheme = ThemeData(
  brightness: Brightness.dark,
  useMaterial3: true,
  scaffoldBackgroundColor: const Color(0xFF0E1116),
  colorScheme: ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    primary: AppColors.primary,
    secondary: Colors.orangeAccent,
    brightness: Brightness.dark,
  ),
  cardColor: const Color(0xFF1B1E23),
  iconTheme: const IconThemeData(color: Colors.white70),
  textTheme: const TextTheme(
    bodyLarge: TextStyle(color: Colors.white),
    bodyMedium: TextStyle(color: Colors.white),
    titleLarge: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: Color(0xFF1B1E23),
    foregroundColor: Colors.white,
    elevation: 0,
  ),
);
