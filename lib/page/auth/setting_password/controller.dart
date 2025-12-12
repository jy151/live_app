import 'package:get/get.dart';


class SettingPasswordState{
  String? password;
  String? confirmPassword;
  //显示查看密码
  bool showPassword = false;
  //隐藏查看密码
  bool showConfirmPassword = false;



}



class SettingPasswordController extends GetxController{
  SettingPasswordState state = SettingPasswordState();


  void changeShowPassword() {
    state.showPassword = !state.showPassword;
    update();
  }

  void changeShowConfirmPassword() {
    state.showConfirmPassword = !state.showConfirmPassword;
    update();
  }

  void next() {
  }
}

