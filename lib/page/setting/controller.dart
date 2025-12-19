import 'package:get/get.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/service/auth_service.dart';

class SettingController extends GetxController {
  AuthService authService = Get.find();
  // Add your controller logic here
  void save() {}

  void logout() {
    authService.logout();
    Get.offAllNamed(AppRouters.mall_tabs);
  }
}
