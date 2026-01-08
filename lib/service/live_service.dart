import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/config/app_config.dart';
import 'package:live/utils/live_message.dart';
import 'package:live/service/app_service.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class LiveService extends GetxService {
  Logger _logger = Logger();
  Future<LiveService> init() async {
    await initSdk();
    return this;
  }

  Future<void> initSdk() async {
    final isInited = await LiveMessageUtil.isInited();
    try {
      if (!isInited) {
        EasyLoading.show(status: "正在加载资源");
        await LiveMessageUtil.initSdk(
          appId: AppConfig.aliLiveMessageAppId,
          appSign: AppConfig.aliLiveMessageAppSign,
        );
      }
      EasyLoading.dismiss();
      _logger.i('直播消息 SDK 初始化成功');
    } catch (e) {
      EasyLoading.dismiss();
      // showError(e, "初始化直播消息 SDK失败");
      _logger.e('初始化直播消息 SDK失败: $e');
      // rethrow;
    }
  }

  Future<void> login(String userId, String username) async {
    // if (await LiveMessageUtil.isLogin()) {
    //   return;
    // }
    try {
      await LiveMessageUtil.login(
        appId: AppConfig.aliLiveMessageAppId,
        appKey: AppConfig.aliLiveMessageAppKey,
        userId: userId,
        username: username,
        role: 'user',
      );
    } catch (e) {
      _logger.e('登录失败: $e');
    }
    _logger.i('登录成功');
  }
}
