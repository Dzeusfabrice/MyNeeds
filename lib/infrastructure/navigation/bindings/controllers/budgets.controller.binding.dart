import 'package:get/get.dart';

import '../../../../presentation/Budgets/controllers/budgets.controller.dart';

class BudgetsControllerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<BudgetsController>(
      () => BudgetsController(),
    );
  }
}
