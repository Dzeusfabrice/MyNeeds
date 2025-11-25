import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:flutter/material.dart';

class ParametresController extends GetxController {
  RxBool notificationsEnabled = true.obs;
  RxBool darkMode = false.obs;
  RxString language = 'Français'.obs;
  RxBool autoBackup = false.obs;

  ThemeMode get currentTheme => darkMode.value ? ThemeMode.dark : ThemeMode.light;
  Locale get currentLocale => language.value == 'Anglais'
      ? const Locale('en', 'US')
      : const Locale('fr', 'FR');

  @override
  void onInit() {
    super.onInit();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final box = await Hive.openBox('settings');
    notificationsEnabled.value = box.get('notifications', defaultValue: true);
    darkMode.value = box.get('darkMode', defaultValue: false);
    language.value = box.get('language', defaultValue: 'Français');
    autoBackup.value = box.get('autoBackup', defaultValue: false);
  }

  Future<void> toggleDarkMode(bool value) async {
    darkMode.value = value;
    final box = await Hive.openBox('settings');
    await box.put('darkMode', value);
    Get.changeThemeMode(currentTheme);
  }

  Future<void> changeLanguage(String? lang) async {
    language.value = lang ?? 'Français';
    final box = await Hive.openBox('settings');
    await box.put('language', language.value);
    Get.updateLocale(currentLocale);
  }

  Future<void> toggleNotification(bool value) async {
    notificationsEnabled.value = value;
    final box = await Hive.openBox('settings');
    await box.put('notifications', value);
  }

  Future<void> toggleAutoBackup(bool value) async {
    autoBackup.value = value;
    final box = await Hive.openBox('settings');
    await box.put('autoBackup', value);
  }

  Future<void> logout() async {
    final userBox = await Hive.openBox('user');
    await userBox.clear();
    Get.offAllNamed('/auth');
  }
}
