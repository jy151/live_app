import 'dart:io';
import 'dart:async';
import 'package:dio/dio.dart';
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
import 'package:app_installer/app_installer.dart';
import 'package:path_provider/path_provider.dart';
import 'package:live/page/mall/goods/sku/controller.dart';
import 'package:live/page/mall/tabs/user/controller.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:live/page/mall/tabs/all_goods/controller.dart';

class TabsController extends GetxController {
  TabsState state = TabsState();

  UserController userController = Get.find();
  AuthService authService = Get.find();
  LiveService liveService = Get.find();
  AppService appService = Get.find();

  /// 更新进度
  var updateProgress = 0.0.obs;

  @override
  void onInit() async {
  await appService.initWxSdk();
    await getVersionApp();
    super.onInit();
  }

  /// 获取版本更新信息
  Future<void> getVersionApp() async {
    /// 是否是安卓系统
    if (Platform.isAndroid) { 
      var res = await CommonApi.versionApp();
      var version = res['version'];
      var url = res['download_link'];
      appService.apply.value = res['apply'] == 1;
      // if (version != AppConfig.version) {
      //   showUpdateDialog(url);
      // }
    }
  }

  void showUpdateDialog(String url) async {
    updateProgress.value = 0.0;

    Directory? externalDir = await getExternalStorageDirectory();
    if (externalDir == null) {
      EasyLoading.showToast('无法获取存储目录');
      return;
    }

    var dio = Dio();

    /// 下载资源目录

    var downloadPath = '${externalDir.path}/update.apk';
    dio.download(
      url,
      downloadPath,
      onReceiveProgress: (received, total) {
        /// 保留两位小数
        updateProgress.value = received / total;
        if (updateProgress.value >= 1.0) {
          /// 启动安装
          AppInstaller.installApk(downloadPath);
        }
      },
    );
    showDialog(
      barrierDismissible: false,
      context: Get.context!,
      builder: (context) {
        return AlertDialog(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          title: Text('软件更新'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Obx(() {
                return Row(
                  children: [
                    Expanded(
                      child: LinearProgressIndicator(
                        value: updateProgress.value,
                      ),
                    ),
                    SizedBox(width: 16),
                    Text('${(updateProgress.value * 100).toStringAsFixed(2)}%'),
                  ],
                );
              }),
            ],
          ),
        );
      },
    );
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
