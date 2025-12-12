import 'package:get/get.dart';
import 'package:live/router/app_routers.dart';

class ResetPasswordController extends GetxController{
  ResetPasswordState state = ResetPasswordState();

  void next() {
    Get.toNamed(AppRouters.auth_setting_password);
  }
}

class ResetPasswordState{
  String? account;
  String? captcha;
}