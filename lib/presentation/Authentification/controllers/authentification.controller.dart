import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter/material.dart';
import 'package:myneeds/AppTools/loading.dart';
import 'package:myneeds/Helpers/snackbar.dart';
import 'package:myneeds/presentation/Authentification/authentification.screen.dart';
import 'package:myneeds/presentation/homepage/homepage.screen.dart';

class AuthentificationController extends GetxController {
  final nameController = TextEditingController();
  final passwordController = TextEditingController();
  final isFirstLaunch = true.obs;

  void toggleMode() => isFirstLaunch.value = !isFirstLaunch.value;

  Future<void> register() async {
    final name = nameController.text.trim();
    final pass = passwordController.text.trim();

    if (name.isEmpty || pass.isEmpty) {
      SnackbarHelper.error('Erreur', "Veuillez remplir tous les champs");
      return;
    }

    final userBox = await Hive.openBox('user');

    CustomLoading.show(message: "Inscription...");
    await Future.delayed(const Duration(seconds: 4));
    await userBox.put('name', name);
    await userBox.put('password', pass);
    CustomLoading.hide();
    Get.offAll(() => const HomepageScreen());
    SnackbarHelper.success('Succes', "Inscription réussie !");
  }

  Future<void> login() async {
     CustomLoading.show(message: "Connexion...");
    await Future.delayed(const Duration(seconds: 4));
    final userBox = await Hive.openBox('user');
    final savedName = userBox.get('name');
    final savedPass = userBox.get('password');
    final enteredPass = passwordController.text.trim();
      CustomLoading.hide();
    if (savedName == null || savedPass == null) {
      SnackbarHelper.error('Erreur', "Aucun profil enregistré !");
      return;
    }
 
    if (enteredPass == savedPass) {
      Get.offAll(() => const HomepageScreen());
    } else {
      SnackbarHelper.error('Erreur', "Mot de passe incorrect");
    }
 
  }

  Future<void> logout() async {
    final userBox = await Hive.openBox('user');

    // Supprimer les infos utilisateur
    CustomLoading.show(message: "Déconnexion...");
    await Future.delayed(const Duration(seconds: 4));

    await userBox.clear();
    CustomLoading.hide();
    // 🔄 Rediriger vers la page d’authentification
    Get.offAll(
      () => const AuthentificationScreen(),
      transition: Transition.fadeIn,
      duration: const Duration(milliseconds: 600),
    );
    SnackbarHelper.success('Succès', "Déconnecté avec succès !");
  }
}
