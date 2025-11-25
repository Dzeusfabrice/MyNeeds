import 'package:get/get.dart';

import '../../../../presentation/Profiles/controllers/profiles.controller.dart';

class ProfilesControllerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProfilesController>(
      () => ProfilesController(),
    );
  }
}
