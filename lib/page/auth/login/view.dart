import 'package:get/get.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/router/app_routers.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:live/page/auth/widgets/widgets.dart';
import 'package:live/page/auth/login/controller.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_keyboard_visibility/flutter_keyboard_visibility.dart';

class LoginView extends GetView<LoginController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
         
      backgroundColor: Color.fromRGBO(255, 255, 255, 1),
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(height: 32),
              GetBuilder<LoginController>(
                builder: (context) {
                  return Text(
                    controller.state.mode == 'password' ? "密码登录" : '短信登录',
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                  );
                },
              ),
              SizedBox(height: 64),
              buildTextField(
                initValue: controller.state.account,
                onChanged: (value) => controller.state.account = value,
                hitText: "请输入手机号",
                label: "手机号",
                suffix: Icon(Icons.phone_android, color: Colors.grey),
              ),
              SizedBox(height: 16),
              GetBuilder<LoginController>(
                builder: (context) {
                  if (controller.state.mode == "password") {
                    return buildTextField(
                      initValue: controller.state.password,
                      onChanged: (value) => controller.state.password = value,
                      hitText: "请输入密码",
                      obscureText: true,
                      keyboardType: TextInputType.visiblePassword,
                      label: "密码",
                      suffix: Icon(Icons.lock_outline, color: Colors.grey),
                    );
                  }
                  return buildTextField(
                    initValue: controller.state.captcha,
                    onChanged: (value) => controller.state.captcha = value,
                    hitText: "请输入验证码",
                    label: "验证码",
                    suffix: GestureDetector(
                      onTap: () => controller.sendCaptcha(),
                      child: GetBuilder<LoginController>(
                        id: 'captcha',
                        builder: (controller) {
                          return Text(
                            controller.state.isTimerRunning
                                ? "${controller.state.timerSeconds}s"
                                : "获取验证码",
                            style: TextStyle(
                              color: Color.fromRGBO(244, 130, 103, 1),
                            ),
                          );
                        },
                      ),
                    ),
                  );
                },
              ),
              SizedBox(height: 16),
              //用户协议
              GetBuilder<LoginController>(
                builder: (controller) => buildAgreement(
                  value: controller.state.agree,
                  onChange: controller.changeAgree,
                  onUserAgreement: () => controller.toPrivacyPolicy('user'),
                  onPrivacyPolicy: () => controller.toPrivacyPolicy('privacy'),
                ),
              ),
             SizedBox(height: 100),
              SizedBox(
                width: Get.width,
                height: 54,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20), // 圆角大小
                    ),
                    backgroundColor: Color.fromRGBO(198, 101, 24, 1),
                    shadowColor: WidgetStateColor.transparent,
                  ),
                  onPressed: controller.login,
                  child: Text(
                    "登录",
                    style: TextStyle(fontSize: 18, color: Colors.white),
                  ),
                ),
              ),
              TextButton(
                style: TextButton.styleFrom(padding: EdgeInsets.all(0)),
                onPressed: controller.changeLoginMode,
                child: GetBuilder<LoginController>(
                  builder: (controller) {
                    return Text(
                      controller.state.mode == 'password' ? "短信登录" : '密码登录',
                      style: TextStyle(color: Colors.grey, fontSize: 18),
                    );
                  },
                ),
              ),
              SizedBox(height: 32),
              // _buildOtherAuth(),
              SizedBox(height: 16),
              _buildRegister(),
              SizedBox(height: 64),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      shadowColor: WidgetStateColor.transparent,
      iconTheme: IconThemeData(color: Colors.grey),
      centerTitle: true,
      title: Text(
        "望驼商城",
        style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
      ),
    );
  }

  ///其他登录或注册
  Widget _buildOtherAuth() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: () => controller.wxLogin(),
          child: CircleAvatar(
            radius: 22,
            backgroundImage: Assets.images.user.wx.provider(),
            backgroundColor: Color.fromRGBO(245, 246, 249, 1),
          ),
        ),
        // SizedBox(width: 8),
        // GestureDetector(
        //   onTap: () => EasyLoading.showToast('暂未开放'),
        //   child: CircleAvatar(
        //     backgroundImage: Assets.images.user.qq.provider(),
        //     radius: 22,
        //     backgroundColor: Color.fromRGBO(245, 246, 249, 1),
        //   ),
        // ),
        // SizedBox(width: 8),
        // GestureDetector(
        //   onTap: () => EasyLoading.showToast('暂未开放'),
        //   child: CircleAvatar(
        //     backgroundImage: Assets.images.user.zfb.provider(),
        //     radius: 22,
        //     backgroundColor: Color.fromRGBO(245, 246, 249, 1),
        //   ),
        // ),
      ],
    );
  }

  Widget _buildRegister() {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: "还没有账号？",
            style: TextStyle(color: Colors.grey),
          ),
          TextSpan(
            text: "前去注册",
            style: TextStyle(color: Color.fromRGBO(198, 101, 20, 1)),
            recognizer: TapGestureRecognizer()
              ..onTap = () => Get.toNamed(AppRouters.auth_register),
          ),
        ],
      ),
    );
  }
}
