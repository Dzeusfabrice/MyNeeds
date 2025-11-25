import 'package:get/get.dart';

import '../../../../presentation/Profil/controllers/profil.controller.dart';

class ProfilControllerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProfilController>(
      () => ProfilController(),
    );
  }
}
