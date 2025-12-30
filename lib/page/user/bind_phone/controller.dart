import 'dart:async';
import 'package:get/get.dart';
import 'package:live/api/store/auth.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/service/user_service.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class BindPhoneController extends GetxController {
  final state = BindPhoneState();
  final UserService userService = Get.find();
  void sendCode() async {
    try {
      if (state.isSend) {
        return;
      }
      EasyLoading.show(status: "发送中...");
      var key = await StoreAuthApi.verifyCode();
      await StoreAuthApi.verify(state.phone, state.type, key['key']);
      state.isSend = true;
      state.sendSeconds = 60;
      state.timer = Timer.periodic(Duration(seconds: 1), (timer) {
        if (state.sendSeconds > 0) {
          state.sendSeconds--;
          update();
        } else {
          state.isSend = false;
          timer.cancel();
          update();
        }
      });
      EasyLoading.showSuccess("发送成功");
    } catch (e) {
      showError(e, "发送失败");
    }
  }

  void bindPhone() async {
    try {
      await StoreAuthApi.bindPhone(state.phone, state.code);
      await EasyLoading.showSuccess("绑定成功");
      await userService.syncUserInfo();
      Get.back();
    } catch (e) {
      showError(e, "绑定失败");
    }
  }
}

class BindPhoneState {
  String phone = '';
  String code = '';
  String type = 'reset';

  var isSend = false;

  var sendSeconds = 60;

  var timer;
}
