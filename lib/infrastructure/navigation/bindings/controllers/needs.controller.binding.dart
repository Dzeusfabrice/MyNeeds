import 'package:get/get.dart';

import '../../../../presentation/Needs/controllers/needs.controller.dart';

class NeedsControllerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<NeedsController>(
      () => NeedsController(),
    );
  }
}
