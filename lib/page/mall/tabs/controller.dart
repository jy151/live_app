import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/page/mall/goods/sku/controller.dart';
import 'package:live/page/mall/tabs/user/controller.dart';
import 'package:live/page/mall/tabs/all_goods/controller.dart';

class TabsController extends GetxController {
  TabsState state = TabsState();
  UserController userController = Get.find();

  var pageController = PageController(initialPage: 0);
  void changeTab(int index) {
    state.tabIndex = index;
    update();
    pageController.jumpToPage(index);
  }

  void onPageChanged(int index) {
    state.tabIndex = index;
    if (index == 1) {
      Get.find<AllGoodsController>().init();
    }

    update();
  }
}

class TabsState {
  int tabIndex = 0;
}
