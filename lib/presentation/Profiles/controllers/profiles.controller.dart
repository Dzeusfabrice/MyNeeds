import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';

class ProfilesController extends GetxController {
  //TODO: Implement ProfilesController
  RxString name = "".obs;

  RxString email = "".obs;
  RxString phone = "".obs;
  RxString city = "".obs;
  RxString job = "".obs;
  RxString avatar = "assets/images/iconApp.png".obs;
 
  

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final jobController = TextEditingController();
  final cityController = TextEditingController();

  late Box userBox;

  @override
  void onInit() async {
    super.onInit();
    userBox = await Hive.openBox('user');
    loadUserData();
  }

  // 🔹 Charger les données depuis Hive
  void loadUserData() {
    name.value = userBox.get('name', defaultValue: 'Inconnu');
    email.value = userBox.get('email', defaultValue: 'exemple@email.com');
    job.value = userBox.get('job', defaultValue: 'Non défini');
    city.value = userBox.get('city', defaultValue: 'Non précisé');

    nameController.text = name.value;
    emailController.text = email.value;
    jobController.text = job.value;
    cityController.text = city.value;
  }

  // 🔹 Sauvegarder les modifications
  Future<void> saveProfile() async {
    await userBox.put('name', nameController.text.trim());
    await userBox.put('email', emailController.text.trim());
    await userBox.put('job', jobController.text.trim());
    await userBox.put('city', cityController.text.trim());

    loadUserData();
    Get.back();
    Get.snackbar(
      "Profil mis à jour",
      "Vos informations ont été enregistrées avec succès.",
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}


