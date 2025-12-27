import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/service/app_service.dart';

class FirstUseController extends GetxController {
  // 页面控制器，供 PageView 使用
  final PageController pageController = PageController();

  // 当前页索引，响应式
  final RxInt currentIndex = 0.obs;

  // 轮播图数量（根据资源修改）
  final int itemCount = 3;

  // 页面切换回调
  void onPageChanged(int index) {
    currentIndex.value = index;
  }

  // 点击指示器时跳转到指定页
  void jumpTo(int index) {
    if (index == currentIndex.value) return;
    pageController.animateToPage(
      index,
      duration: Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  void onInit() {
    Get.find<AppService>().setIsFirstUse();
    super.onInit();
    // TODO: Implement your initialization logic here
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }

  void nextPage() {
    if (currentIndex.value < itemCount - 1) {
      currentIndex.value++;
      pageController.nextPage(
        duration: Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void onConfirm() {
    // 设置不是初次使用 APP

    // 关闭当前页面
    Get.offAllNamed(AppRouters.mall_tabs);
  }
}
