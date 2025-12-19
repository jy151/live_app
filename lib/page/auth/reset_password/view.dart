import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:live/page/auth/reset_password/controller.dart';
import 'package:live/page/auth/widgets/widgets.dart';

class ResetPasswordView extends GetView<ResetPasswordController> {
  const ResetPasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              SizedBox(height: 72),
              Text(
                '短信验证',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 72),
              buildTextField(
                initValue: controller.state.account,
                onChanged: (value) => controller.state.account = value,
                hitText: "请输入手机号",
                label: "手机号",
                suffix: Icon(Icons.phone_android, color: Colors.grey),
              ),
              SizedBox(height: 32,),
              buildTextField(
                initValue: controller.state.captcha,
                onChanged: (value) => controller.state.captcha = value,
                hitText: "请输入验证码",
                label: "验证码",
                suffix: Text(
                  "获取验证码",
                  style: TextStyle(color: Color.fromRGBO(244, 130, 103, 1)),
                ),
              ),
              Spacer(),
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
                  onPressed: controller.next,
                  child: Text(
                    "确认",
                    style: TextStyle(fontSize: 18, color: Colors.white),
                  ),
                ),
              ),
              SizedBox(
                height: 72,
              )





        ]),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      centerTitle: true,
      title: Text(
        "找回密码",
        style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
      ),
    );
  }
}
