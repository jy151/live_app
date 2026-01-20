import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/service/auth_service.dart';
import 'package:live/service/live_service.dart';
import 'package:live/page/mall/goods/sku/controller.dart';
import 'package:live/page/mall/tabs/user/controller.dart';
import 'package:live/page/mall/tabs/all_goods/controller.dart';

class TabsController extends GetxController {
  TabsState state = TabsState();

  UserController userController = Get.find();
  AuthService authService = Get.find();
  LiveService liveService = Get.find();

  @override
  void onInit() async {
    super.onInit();
  }

  var pageController = PageController(initialPage: 0);
  void changeTab(int index) {
    state.tabIndex = index;
    update();
    pageController.jumpToPage(index);
  }

  void onPageChanged(int index) {
    state.tabIndex = index;
    if (index == 1) {
      _checkLogin();
      Get.find<AllGoodsController>().init();
    }
    if (index == 2) {
      _checkLogin();
    }
    if (index == 3) {
      _checkLogin();
    }
    if (index == 4) {
      Get.find<UserController>().init();
    }
    update();
  }

  void _checkLogin() {
    if (!authService.isLogin.value) {
      pageController.jumpToPage(0);
      Get.toNamed(AppRouters.auth_login);
    }
  }
}

class AuthController {}

class TabsState {
  int tabIndex = 0;
}
