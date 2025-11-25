import 'package:get/get.dart';

import '../../../../presentation/Authentification/controllers/authentification.controller.dart';

class AuthentificationControllerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthentificationController>(
      () => AuthentificationController(),
    );
  }
}
