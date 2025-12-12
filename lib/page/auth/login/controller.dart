import 'package:get/get.dart';

class LoginController extends GetxController {
  var state = LoginPageModel();
  void login() {
    print("手机号${state.account}");
  }

  ///修改登录模式
  void changeLoginMode() {
    state.mode = state.mode == 'password' ? 'sms' : 'password';
    update();
  }

  void changeAgree(bool value) {
    state.agree = value;
    update();
  }
}

class LoginPageModel {
  String? account;
  String? captcha;
  String? password;
  bool agree = false;
  String mode = "sms";
}
