import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/date_symbol_data_file.dart';
import 'package:intl/intl.dart';
import 'package:myneeds/Models/budget_model.dart';
import 'package:myneeds/presentation/Onboarding/onboarding.screen.dart';
import 'package:myneeds/presentation/homepage/homepage.screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // await initializeDateFormatting('fr_FR', null); // call without second arg to satisfy null-safety
  Intl.defaultLocale = 'fr_FR';
  await Hive.initFlutter();
  await Hive.openBox('settings'); // Boîte pour flags

  Hive.registerAdapter(BudgetAdapter());
  final settings = Hive.box('settings');
  final bool showOnboarding = !(settings.get('onboardingSeen') ?? false);

  runApp(MyApp(showOnboarding: showOnboarding));
}
class MyApp extends StatelessWidget {
  final bool showOnboarding;
  const MyApp({Key? key, this.showOnboarding = false}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MyNeeds',
      theme: ThemeData(primarySwatch: Colors.deepOrange),
      home: showOnboarding ? OnboardingScreen() : HomepageScreen(),
    );
  }
}

