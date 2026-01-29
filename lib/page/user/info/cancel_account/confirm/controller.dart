import 'dart:async';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/wigets/view.dart';
import 'package:live/api/store/auth.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/service/auth_service.dart';
import 'package:live/service/user_service.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class CancelAccountConfirmController extends GetxController {
  final UserService userService = Get.find();
  final AuthService authService = Get.find();
  final state = CancelAccountConfirmState();
  void confirmCancellation() {
    showConfirmDialog(
      title: "确认注销",
      content: "确认注销后，将无法恢复",
      confirmText: "确认",
      cancelText: "取消",
      confirmColor: Color.fromRGBO(198, 101, 24, 1),
      cancelTextColor: Colors.grey,
      showCloseButton: true,
      context: Get.context!,
      onConfirm: () async {
        try {
          await StoreAuthApi.cancelAccount(
            userService.user.value.phone ?? "",
            state.code,
          );
          EasyLoading.showSuccess("注销成功");
          authService.logout();
          Get.offAllNamed(AppRouters.mall_tabs);
          Get.back();
        } catch (e) {
          showError(e, "注销失败");
        }
      },
    );
  }

  void sendCode() async {
    try {
      if (state.isSend) {
        return;
      }
      EasyLoading.show(status: "发送中...");
      var key = await StoreAuthApi.verifyCode();
      await StoreAuthApi.verify(
        userService.user.value.phone ?? "",
        "cancel",
        key['key'],
      );
      state.isSend = true;
      state.sendSeconds = 60;
      state.showTip = true;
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
}

class CancelAccountConfirmState {
  String code = "";
  var isSend = false;

  var sendSeconds = 60;

  var timer;

  var showTip = false;
}
