
import 'package:get/get.dart';

import '../controllers/team_controller.dart';

class TeamBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<TeamController>()) {
      Get.put(TeamController(), permanent: true);
    }
  }
}
