import 'dart:async';
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:fluwx/fluwx.dart';
import 'package:logger/logger.dart';
import 'package:live/api/store/user.dart';
import 'package:live/api/store/auth.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/service/app_service.dart';
import 'package:live/service/user_service.dart';
import 'package:live/service/auth_service.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class LoginController extends GetxController {
  final Logger _logger = Logger();
  var state = LoginPageModel();
  AuthService authService = Get.find();
  AppService appService = Get.find();
  UserService userService = Get.find();

  var _wxListen;

  @override
  void onInit() {
    _wxListen = (response) async {
      print(response);
      if (response is WeChatAuthResponse) {
        var errStr = response.errStr;
        var errCode = response.errCode;
        if (errCode == 0) {
          
        }
      }
    };
    appService.fluwx.addSubscriber(_wxListen);

    super.onInit();
  }

  void wxLogin() async {
       await appService.fluwx.authBy(which: NormalAuth(scope: 'snsapi_userinfo', state: 'wechat_sdk_demo_test'));
  }

  void login() async {
    if (!state.agree) {
      EasyLoading.showError("请先同意用户协议");
      return;
    }
    if (state.account == null || state.account!.isEmpty) {
      EasyLoading.showError("请输入手机号");
      return;
    }
    if (state.mode == 'sms') {
      if (state.captcha == null || state.captcha!.isEmpty) {
        EasyLoading.showError("请输入验证码");
        return;
      }
    } else {
      if (state.password == null || state.password!.isEmpty) {
        EasyLoading.showError("请输入密码");
        return;
      }
    }
    try {
      EasyLoading.show(status: "登录中...");
      var data = {};
      if (state.mode == 'sms') {
        data = await StoreAuthApi.loginMobile(state.account!, state.captcha!);
      } else {
        data = await StoreAuthApi.loginPassword(
          state.account!,
          state.password!,
        );
      }

      /// 保存token
      authService.saveToken(data['token'], data['expires_time']);
      await userService.syncUserInfo();
      EasyLoading.dismiss();

      Get.offAllNamed(AppRouters.mall_tabs);
    } catch (e) {
      showError(e, "登录失败");
    }
  }

  ///修改登录模式
  void changeLoginMode() {
    state.mode = state.mode == 'password' ? 'sms' : 'password';
    update();
  }

  /// 修改协议
  void changeAgree(bool value) {
    state.agree = value;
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
      await StoreAuthApi.verify(state.account!, "login", key['key']);
      state.isTimerRunning = true;
      update(['captcha']);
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

  void cancelTimer() {
    state.isTimerRunning = false;
    state.timer?.cancel();
    update();
  }

  @override
  void onClose() {
    appService.fluwx.removeSubscriber(_wxListen);
    cancelTimer();
    super.onClose();
  }
}

class LoginPageModel {
  String? account;
  String? captcha;
  String? password;
  bool agree = false;
  String mode = "sms";
  bool isTimerRunning = false;
  Timer? timer;
  int timerSeconds = 60;
}
