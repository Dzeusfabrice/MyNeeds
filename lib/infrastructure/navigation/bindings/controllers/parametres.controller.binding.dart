import 'package:get/get.dart';

import '../../../../presentation/Parametres/controllers/parametres.controller.dart';

class ParametresControllerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ParametresController>(
      () => ParametresController(),
    );
  }
}
