import 'package:get/get.dart';

class RegisterController extends GetxController{
  RegisterState state = RegisterState();

  void register() {

  }

  void changeAgree(bool value) {
    state.agree = value;
    update();
  }

  void changeShowPassword() {
    state.showPassword = !state.showPassword;
    update();
  }

  void changeShowConfirmPassword() {
    state.showConfirmPassword = !state.showConfirmPassword;
    update();
  }
}

class RegisterState{
  String? account;
  String? captcha;
  String? password;
  String? confirmPassword;

  bool agree = false;
  //显示查看密码
  bool showPassword = false;
  //隐藏查看密码
  bool showConfirmPassword = false;



}