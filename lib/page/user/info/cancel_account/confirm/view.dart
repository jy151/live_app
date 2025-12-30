import 'controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/service/user_service.dart';
import 'package:flutter_keyboard_visibility/flutter_keyboard_visibility.dart';

class CancelAccountConfirmView extends GetView<CancelAccountConfirmController> {
  CancelAccountConfirmView({super.key});
  UserService userService = Get.find<UserService>();
  @override
  Widget build(BuildContext context) {
    return GetBuilder<CancelAccountConfirmController>(
      builder: (controller) {
        return KeyboardDismissOnTap(
          child: Scaffold(
            resizeToAvoidBottomInset: false,
            backgroundColor: Color(0xfff4f4f4),
            appBar: _buildAppBar(),
            body: SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          // 验证码输入区域
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  "请输入${hidePhoneNumber(userService.user.value.phone ?? "")}收到的短信验证码，已完成安全验证",
                                  style: TextStyle(fontSize: 16),
                                ),
                                SizedBox(height: 32),
                                TextField(
                                  onChanged: (value) {
                                    controller.state.code = value;
                                  },
                                  decoration: InputDecoration(
                                    contentPadding: EdgeInsets.zero,
                                    isCollapsed: true,
                                    suffixIcon: Builder(
                                      builder: (context) {
                                        if (controller.state.isSend) {
                                          return Text(
                                            "${controller.state.sendSeconds}s",
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: Color(0xffaf4c16),
                                            ),
                                          );
                                        }
                                        return GestureDetector(
                                          onTap: () {
                                            controller.sendCode();
                                          },
                                          child: Text(
                                            "获取验证码",
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: Color(0xffaf4c16),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                    border: InputBorder.none,
                                    hintText: "请输入验证码",
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  Builder(
                    builder: (context) {
                      if (controller.state.showTip) {
                        return Text(
                          "以向${hidePhoneNumber(userService.user.value.phone ?? "")}发送验证码",
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        );
                      }
                      return SizedBox.shrink();
                    },
                  ),
                  SizedBox(height: 16),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: () {
                          controller.confirmCancellation();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color.fromRGBO(198, 101, 24, 1),

                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          '我已知晓 申请注销',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 32),

                  // 底部操作区域
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// 手机号隐藏中间5位
  String hidePhoneNumber(String phoneNumber) {
    return phoneNumber.replaceRange(3, 8, '****');
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      shadowColor: Colors.transparent,
      title: Text('账号注销', style: TextStyle(color: Colors.black)),
      iconTheme: IconThemeData(color: Colors.black),
      centerTitle: true,
    );
  }
}
