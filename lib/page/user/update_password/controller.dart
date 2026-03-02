import 'dart:async';
import 'package:get/get.dart';
import 'package:live/api/store/auth.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/service/user_service.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class UpdatePasswordController extends GetxController {
  final state = UpdatePasswordState();
  final UserService userService = Get.find();
  void sendCode() async {
    try {
      if (state.isSend) {
        return;
      }
      EasyLoading.show(status: "发送中...");
      var key = await StoreAuthApi.verifyCode();
      await StoreAuthApi.verify(
        userService.user.value.phone!,
        'reset',
        key['key'],
      );
      state.isSend = true;
      state.sendSeconds = 60;
      state.timer = Timer.periodic(Duration(seconds: 1), (timer) {
        if (state.sendSeconds > 0) {
          state.sendSeconds--;
          update(["sendCode"]); 
        } else {
          state.isSend = false;
          timer.cancel();
          update(["sendCode"]);
        }
      });
      EasyLoading.showSuccess("发送成功");
    } catch (e) {
      showError(e, "发送失败");
    }
  }

  void updatePassword() async {
    try {
      await StoreAuthApi.registerReset(
        userService.user.value.phone!,
        state.captcha,
        state.newPassword,
      );
      EasyLoading.showSuccess("修改成功");
      Get.back();
    } catch (e) {
      showError(e, "修改失败");
    }
  }
}

class UpdatePasswordState {
  String newPassword = '';
  String confirmPassword = '';
  String captcha = '';

  bool isSend = false;
  var timer;
  var sendSeconds = 60;
}
