import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:from_css_color/from_css_color.dart';
import 'package:live/page/common/first_use/contrller.dart';

class FirstUseView extends GetView<FirstUseController> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<FirstUseController>(
      builder: (controller) {
        return Scaffold(
          resizeToAvoidBottomInset: false,
          backgroundColor: Colors.white,
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Spacer(),
                Assets.images.init.logo.image(width: 85, height: 59),
                Text(
                  "欢迎来到望驼商城",
                  style: TextStyle(fontSize: 16, color: Color(0xFF999999)),
                ),
                SizedBox(height: 95),
                SizedBox(
                  height: 245,
                  width: 245,
                  child: PageView(
                    //禁止滑动
                    physics: NeverScrollableScrollPhysics(),
                    controller: controller.pageController,
                    onPageChanged: controller.onPageChanged,
                    children: [
                      Assets.images.init.item1.image(width: 245, height: 245),
                      Assets.images.init.item2.image(width: 245, height: 245),
                      Assets.images.init.item3.image(width: 245, height: 245),
                    ],
                  ),
                ),
                SizedBox(height: 20),
                // 轮播指示器
                Obx(() {
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(controller.itemCount, (index) {
                      final bool active =
                          controller.currentIndex.value == index;
                      return AnimatedContainer(
                        duration: Duration(milliseconds: 200),
                        margin: EdgeInsets.symmetric(horizontal: 6),
                        width: active ? 18 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: active
                              ? fromCssColor('#FF7643')
                              : Colors.grey[300],
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }),
                  );
                }),
                Spacer(),
                Obx(() {
                  final bool isLast =
                      controller.currentIndex.value == controller.itemCount - 1;
                  return SizedBox(
                    width: 335,
                    height: 56,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        backgroundColor: fromCssColor('#C66518'),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      onPressed: () {
                        if (isLast) {
                          controller.onConfirm();
                        } else {
                          controller.nextPage();
                        }
                      },
                      child: Text(
                        isLast ? '确认' : '下一步',
                        style: TextStyle(fontSize: 18, color: Colors.white),
                      ),
                    ),
                  );
                }),
                Spacer(),
              ],
            ),
          ),
        );
      },
    );
  }
}
