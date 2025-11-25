import 'package:get/get.dart';

import '../../../../presentation/Income/controllers/income.controller.dart';

class IncomeControllerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<IncomeController>(
      () => IncomeController(),
    );
  }
}
