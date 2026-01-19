import 'dart:async';
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:live/api/store/user.dart';
import 'package:live/api/store/auth.dart';
import 'package:live/router/app_routers.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class RegisterController extends GetxController {
  RegisterState state = RegisterState();
  final Logger _logger = Logger();

  /// 注册
  void register() async {
    if (!state.agree) {
      EasyLoading.showError("请先同意用户协议");
      return;
    }
    if (state.password != state.confirmPassword) {
      EasyLoading.showError("密码不一致");
      return;
    }
    if (state.captcha == null || state.captcha!.isEmpty) {
      EasyLoading.showError("请输入验证码");
      return;
    }

    try {
      EasyLoading.show(status: "注册中...");
      await StoreAuthApi.register(
        state.account!,
        state.password!,
        state.captcha!,
        state.spread,
      );
      EasyLoading.dismiss();
      Get.back();
    } catch (e) {
      if (e is DioException) {
        EasyLoading.showError(e.response?.data['msg']);
      } else {
        EasyLoading.showError("注册失败");
      }
    }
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

  /// 发送验证码
  void sendCaptcha() async {
    if (state.isTimerRunning) {
      return;
    }
    if (state.account == null || state.account!.isEmpty) {
      EasyLoading.showError("请输入手机号");
      return;
    }
    try {
      //获取验证码key
      var key = await StoreAuthApi.verifyCode();
      EasyLoading.show(status: "发送验证码中...");
      _logger.d("发送验证码: ${state.account}");
      await StoreAuthApi.verify(state.account!, "register", key['key']);
      state.isTimerRunning = true;
      update();
      state.timer = Timer.periodic(Duration(seconds: 1), (timer) {
        state.timerSeconds--;
        update(['captcha']);
        if (state.timerSeconds == 0) {
          cancelTimer();
        }
      });
      EasyLoading.dismiss();
    } catch (e) {
      if (e is DioException) {
        EasyLoading.showError(e.response?.data['msg']);
      } else {
        EasyLoading.showError("发送验证码失败");
      }
    }
  }

  /// 取消定时器
  void cancelTimer() {
    state.isTimerRunning = false;
    state.timer?.cancel();
    update();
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

  @override
  void onClose() {
    cancelTimer();
    super.onClose();
  }
}

class RegisterState {
  String? account;
  String? captcha;
  String? password;
  String? confirmPassword;
  String? spread;

  bool agree = false;
  //显示查看密码
  bool showPassword = false;
  //隐藏查看密码
  bool showConfirmPassword = false;

  int timerSeconds = 60;
  bool isTimerRunning = false;
  Timer? timer;
}
