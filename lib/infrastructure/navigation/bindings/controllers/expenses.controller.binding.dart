import 'package:get/get.dart';

import '../../../../presentation/Expenses/controllers/expenses.controller.dart';

class ExpensesControllerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ExpensesController>(
      () => ExpensesController(),
    );
  }
}
