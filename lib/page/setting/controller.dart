import 'package:get/get.dart';
import 'package:fluwx/fluwx.dart';
import 'package:live/api/store/user.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/service/app_service.dart';
import 'package:live/service/auth_service.dart';

class SettingController extends GetxController {
  AuthService authService = Get.find();


  // Add your controller logic here
  void save() {}

  void logout() {
    authService.logout();
    Get.offAllNamed(AppRouters.mall_tabs);
  }

  void toPrivacyPolicy(String s) async {
    var data = await UserApi.getProtocol(s);
    var title = '';
    switch (s) {
      case 'user':
        title = '用户协议';
        break;
      case 'privacy':
        title = '隐私协议';
        break;
      case 'cancel':
        title = '注销协议';
        break;
    }
    Get.toNamed(
      AppRouters.protocol,
      arguments: {'content': data['content'], 'title': title},
    );
  }
}
