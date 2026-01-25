import 'package:live/service/app_service.dart';

import 'controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/page/auth/widgets/widgets.dart';
import 'package:flutter_keyboard_visibility/flutter_keyboard_visibility.dart';

///注册
class RegisterView extends GetView<RegisterController> {
   RegisterView({super.key});
   AppService appService = Get.find();

  @override
  Widget build(BuildContext context) {
    return KeyboardDismissOnTap(
      child: Scaffold(
    
        backgroundColor: Colors.white,
        appBar: _buildAppBar(),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(height: 32),
                Text(
                  '注册',
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 32),
                buildTextField(
                  initValue: controller.state.account,
                  onChanged: (value) => controller.state.account = value,
                  hitText: "请输入手机号",
                  label: "手机号",
                  suffix: Icon(Icons.phone_android, color: Colors.grey),
                ),
                SizedBox(height: 32),
                buildTextField(
                  
                  initValue: controller.state.captcha,
                  onChanged: (value) => controller.state.captcha = value,
                  hitText: "请输入验证码",
                  label: "验证码",
                  suffix: GestureDetector(
                    onTap: controller.sendCaptcha,
                    child: GetBuilder<RegisterController>(
                      id: 'captcha',
                      builder: (context) {
                        if (controller.state.isTimerRunning) {
                          return Text(
                            "${controller.state.timerSeconds}s",
                            style: TextStyle(
                              color: Color.fromRGBO(244, 130, 103, 1),
                            ),
                          );
                        }
                        return Text(
                          "获取验证码",
                          style: TextStyle(
                            color: Color.fromRGBO(244, 130, 103, 1),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                SizedBox(height: 32),
                GetBuilder<RegisterController>(
                  builder: (context) {
                    return buildTextField(
                      initValue: controller.state.password,
                      onChanged: (value) => controller.state.password = value,
                      hitText: "请输入密码",
                      obscureText: !controller.state.showPassword,
                      keyboardType: TextInputType.visiblePassword,
                      label: "密码",
                      suffix: GestureDetector(
                        onTap: controller.changeShowPassword,
                        child: GetBuilder<RegisterController>(
                          builder: (context) {
                            if (controller.state.showPassword) {
                              return Icon(
                                Icons.visibility_off,
                                color: Colors.grey,
                              );
                            }
                            return Icon(Icons.visibility, color: Colors.grey);
                          },
                        ),
                      ),
                    );
                  },
                ),
                SizedBox(height: 32),
                GetBuilder<RegisterController>(
                  builder: (context) {
                    return buildTextField(
                      initValue: controller.state.confirmPassword,
                      onChanged: (value) =>
                          controller.state.confirmPassword = value,
                      hitText: "请确认密码",
                      obscureText: !controller.state.showConfirmPassword,
                      keyboardType: TextInputType.visiblePassword,
                      label: "确认密码",
                      suffix: GestureDetector(
                        onTap: controller.changeShowConfirmPassword,
                        child: GetBuilder<RegisterController>(
                          builder: (context) {
                            if (controller.state.showConfirmPassword) {
                              return Icon(
                                Icons.visibility_off,
                                color: Colors.grey,
                              );
                            }
                            return Icon(Icons.visibility, color: Colors.grey);
                          },
                        ),
                      ),
                    );
                  },
                ),
                SizedBox(height: 32),
                Obx(
                    ()=> appService.apply.value ? SizedBox.shrink() : GetBuilder<RegisterController>(
                    builder: (context) {
                      return buildTextField(
                        initValue: controller.state.spread,
                        onChanged: (value) => controller.state.spread = value,
                        hitText: "邀请码（选填）",
                        keyboardType: TextInputType.text,
                        label: "邀请码（选填）",
                      );
                    },
                  ),
                ),
                  SizedBox(height: 32),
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
                    onPressed: controller.register,
                    child: Text(
                      "同意协议并注册",
                      style: TextStyle(fontSize: 18, color: Colors.white),
                    ),
                  ),
                ),
                SizedBox(height: 16),
                GetBuilder<RegisterController>(
                  builder: (controller) => buildAgreement(
                    value: controller.state.agree,
                    onChange: controller.changeAgree,
                    onUserAgreement: () => controller.toPrivacyPolicy('user'),
                    onPrivacyPolicy: () => controller.toPrivacyPolicy('privacy'),
                  ),
                ),
                  SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      centerTitle: true,
      shadowColor: WidgetStateColor.transparent,
      iconTheme: IconThemeData(color: Colors.grey),
      title: Text(
        "望驼商城",
        style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
      ),
    );
  }
}
