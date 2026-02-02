import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/wigets/view.dart';
import 'package:live/api/store/common.dart';
import 'package:live/config/app_config.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/service/app_service.dart';
import 'package:live/service/auth_service.dart';
import 'package:live/service/live_service.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:live/page/mall/goods/sku/controller.dart';
import 'package:live/page/mall/tabs/user/controller.dart';
import 'package:live/page/mall/tabs/all_goods/controller.dart';

class TabsController extends GetxController {
  TabsState state = TabsState();

  UserController userController = Get.find();
  AuthService authService = Get.find();
  LiveService liveService = Get.find();
  AppService appService = Get.find();

  @override
  void onInit() async {
    await liveService.initSdk();
    await getVersionApp();
    super.onInit();
  }

  /// 获取版本更新信息
  Future<void> getVersionApp() async {
    var res = await CommonApi.versionApp();
    var version = res['version'];
    var  url = res['download_link'];
    appService.apply.value = res['apply'] == 1; 
    if (version != AppConfig.version) {
      showConfirmDialog(context: Get.context!, title: '版本更新', content: '请更新到最新版本', onConfirm: () {
        launchUrl(Uri.parse(url));
      });
      
    }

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
