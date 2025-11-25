import 'package:get/get.dart';

import '../../../../presentation/Statistiques/controllers/statistiques.controller.dart';

class StatistiquesControllerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<StatistiquesController>(
      () => StatistiquesController(),
    );
  }
}
