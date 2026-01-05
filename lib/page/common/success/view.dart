import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/page/common/success/controller.dart';

class SuccessView extends GetView<SuccessController> {
  const SuccessView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SuccessController>(
      builder: (context) {
        return Scaffold(
          appBar: _buildAppBar(title: controller.title ?? ""),
          body: Column(
            children: [
              SizedBox(height: 90),
              Image.asset(
                Assets.images.common.success.path,
                width: 117,
                height: 70,
              ),
              SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  controller.label ?? "操作成功",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
              ),
              Spacer(),
              Padding(
                padding: const EdgeInsets.all(32),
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
                      Get.back();
                    },
                    child: Text(
                      "返回",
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

  PreferredSizeWidget _buildAppBar({String title = "提示"}) {
    return AppBar(
      backgroundColor: Colors.white,
      shadowColor: Colors.transparent,
      title: Text(title, style: TextStyle(color: Colors.black)),
      iconTheme: IconThemeData(color: Colors.black),
      centerTitle: true,
    );
  }
}
