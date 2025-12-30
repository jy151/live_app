import 'controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';

class BindPhoneView extends GetView<BindPhoneController> {
  const BindPhoneView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<BindPhoneController>(
      builder: (controller) {
        return Scaffold(
          resizeToAvoidBottomInset: false,
          backgroundColor: Color(0xfff4f4f4),
          appBar: _buildAppBar(),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildInput(
                  hintText: '请输入手机号',
                  onChanged: (value) {
                    controller.state.phone = value;
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildInput(
                  hintText: '请输入验证码',
                  suffix: GestureDetector(
                    onTap: () {
                      controller.sendCode();
                    },
                    child: Builder(
                      builder: (context) {
                        if (controller.state.isSend) {
                          return Text(
                            '${controller.state.sendSeconds}秒后重新发送',
                            style: TextStyle(
                              color: Color(0xff999999),
                              fontSize: 14,
                            ),
                          );
                        }
                        return Text(
                          '发送验证码',
                          style: TextStyle(
                            color: Color(0xffF15D39),
                            fontSize: 16,
                          ),
                        );
                      },
                    ),
                  ),
                  onChanged: (value) {
                    controller.state.code = value;
                  },
                ),
              ),
              Spacer(),
              Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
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
                    onPressed: () {
                      controller.bindPhone();
                    },
                    child: Text(
                      "确定",
                      style: TextStyle(fontSize: 18, color: Colors.white),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 32),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInput({
    Widget? suffix,
    String? hintText,
    Function(String)? onChanged,
  }) {
    return Column(
      children: [
        SizedBox(height: 16),
        Container(
          height: 54,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Center(
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: onChanged,
                    decoration: InputDecoration(
                      hintText: hintText ?? '',
                      hintStyle: TextStyle(
                        color: Color(0xff999999),
                        fontSize: 14,
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.only(left: 16, right: 16),
                    ),
                  ),
                ),
                suffix ?? SizedBox(),
                SizedBox(width: 16),
              ],
            ),
          ),
        ),
      ],
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      shadowColor: Colors.transparent,
      title: Text('绑定手机号', style: TextStyle(color: Colors.black)),
      iconTheme: IconThemeData(color: Colors.black),
      centerTitle: true,
    );
  }
}
