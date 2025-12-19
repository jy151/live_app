import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/service/auth_service.dart';
import 'package:live/page/mall/tabs/user/controller.dart';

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

    /// 用户页面初始化
    // if (index == 4) {
    //   userController.init();
    // }

    update();
  }
}

class TabsState {
  int tabIndex = 0;
}
