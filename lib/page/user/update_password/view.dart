import 'controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';

class UpdatePasswordView extends GetView<UpdatePasswordController> {
  const UpdatePasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false, // 默认就是 true
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // _buildInput(label: '旧密码',hitText: "请输入8至16位密码"),
            _buildInput(
              label: '新密码',
              obscureText: true,
              hitText: "请输入8至16位密码",
              onChanged: (value) => controller.state.newPassword = value,
            ),
            _buildInput(
              label: '确认密码',
              obscureText: true,
              hitText: "请输入8至16位密码",
              onChanged: (value) => controller.state.confirmPassword = value,
            ),
            _buildInput(
              label: '验证码',
              hitText: "请输入验证码",
              onChanged: (value) => controller.state.captcha = value,
              suffix: GestureDetector(
                onTap: () => controller.sendCode(),
                child: GetBuilder<UpdatePasswordController>(
                  id: "sendCode",
                  builder: (context) {
                    if (controller.state.isSend) {
                      return Text(
                        '${controller.state.sendSeconds}秒后重新获取',
                        style: TextStyle(
                          color: Color.fromRGBO(198, 101, 24, 1),
                        ),
                      );
                    }
                    return Text(
                      '获取短信验证码',
                      style: TextStyle(color: Color.fromRGBO(198, 101, 24, 1)),
                    );
                  },
                ),
              ),
            ),
            Spacer(),
            SizedBox(
              width: Get.width,
              height: 54,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10), // 圆角大小
                  ),
                  backgroundColor: Color.fromRGBO(198, 101, 24, 1),
                  shadowColor: WidgetStateColor.transparent,
                ),
                onPressed: () => controller.updatePassword(),
                child: Text(
                  "确定",
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ),
            SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildInput({
    required String label,
    String? hitText,
    Widget? suffix,
    bool obscureText = false,
    Function(String value)? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 16),
        Text(
          label,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Color(0xff78828A),
          ),
        ),
        SizedBox(height: 8),
        Container(
          height: 53,
          decoration: BoxDecoration(
            border: Border.all(color: Color(0xFFF7B830)),
            borderRadius: BorderRadius.circular(100),
          ),
          child: Row(
            children: [
              Expanded(
                child: Center(
                  child: TextField(
                    obscureText: obscureText,
                    onChanged: onChanged,
                    style: TextStyle(fontSize: 16),
                    decoration: InputDecoration(
                      hintText: hitText,
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 16),
                    ),
                  ),
                ),
              ),
              suffix ?? Container(),
              SizedBox(width: 16),
            ],
          ),
        ),
      ],
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      shadowColor: Colors.transparent,
      title: Text('修改登录密码', style: TextStyle(color: Colors.black)),
      iconTheme: IconThemeData(color: Colors.black),
      centerTitle: true,
    );
  }
}
