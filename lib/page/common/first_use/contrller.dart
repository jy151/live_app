import 'dart:io';
import 'package:get/get.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:live/wigets/view.dart';
import 'package:live/api/store/user.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/service/app_service.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:hive_flutter/hive_flutter.dart';

class FirstUseController extends GetxController {
  // 页面控制器，供 PageView 使用
  final PageController pageController = PageController();

  // 当前页索引，响应式
  final RxInt currentIndex = 0.obs;

  // 轮播图数量（根据资源修改）
  final int itemCount = 3;

  var appService = Get.find<AppService>();

  @override
  void onInit() async {
    //初次启动协议弹窗弹窗
    if (appService.isFirstUse()) {
      // 读取文件字符串· assets/html/agreement.html
      var htmlStr = await DefaultAssetBundle.of(
        Get.context!,
      ).loadString('assets/html/agreement.html');
      showDialog(
        context: Get.context!,
        barrierDismissible: false,
        builder: (context) {
          return Dialog(
            clipBehavior: Clip.antiAlias,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Html(
                        onLinkTap: (url, attributes, element) {
                          if (url == 'privacy.html') {
                            toProtocol('privacy');
                          } else if (url == 'user.html') {
                            toProtocol('user');
                          }
                        },

                        data: htmlStr,
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () {
                          //退出应用
                          SystemNavigator.pop();
                        },
                        child: Text('不同意'),
                      ),
                      TextButton(
                        onPressed: () {
                          Get.back();
                        },
                        child: Text('同意'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      );
    }
    super.onInit();
  }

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

  void onConfirm() async {
    // 设置不是初次使用 APP
    await Get.find<AppService>().setIsFirstUse();
    // 关闭当前页面
    var listenable = Get.find<AppService>().box.listenable(
      keys: ['init_service'],
    );
    listenable.addListener(() {
      if (Get.find<AppService>().box.containsKey("init_service")) {
        Get.offAllNamed(AppRouters.mall_tabs);
        listenable.removeListener(() {});
      }
    });
  }

    void toProtocol(String s) async {
    var data = await UserApi.getProtocol(s);
    var title = '';
    switch (s) {
      case 'user':
        title = '用户协议';
        break;
      case 'privacy':
        title = '隐私协议';
        break;
      case 'cancel':
        title = '注销协议';
        break;
    }
    Get.toNamed(
      AppRouters.protocol,
      arguments: {'content': data['content'], 'title': title},
    );
  }
}
