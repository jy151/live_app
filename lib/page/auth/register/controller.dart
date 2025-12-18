import 'dart:async';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:live/api/store/auth.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class RegisterController extends GetxController {
  RegisterState state = RegisterState();
  final Logger _logger = Logger();

  void register() {
    StoreAuthApi.register(
      state.account!,
      state.password!,
      state.captcha!,
      state.spread!,
    );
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
      _logger.d(key);

      EasyLoading.show(status: "发送验证码中...");
      _logger.d("发送验证码: ${state.account}");
      await StoreAuthApi.verify(state.account!, "register", key['key']);
      state.isTimerRunning = true;
      update();
      state.timer = Timer.periodic(Duration(seconds: 1), (timer) {
        state.timerSeconds--;
        update();
        if (state.timerSeconds == 0) {
          state.isTimerRunning = false;
          state.timer?.cancel();
          update();
        }
      });
      EasyLoading.dismiss();
    } catch (e) {
      print(e);
      EasyLoading.showError("发送验证码失败");
    }
  }

  void cancelTimer() {
    state.isTimerRunning = false;
    state.timer?.cancel();
    update();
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
