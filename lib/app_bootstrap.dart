import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'config/app_config.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:live/utils/live_message.dart';
import 'package:live/service/app_service.dart';
import 'package:live/service/live_service.dart';
import 'package:live/service/user_service.dart';
import 'package:live/service/auth_service.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

// WebViewEnvironment? webViewEnvironment;

Future<void> appBootstrap({required String env}) async {
  WidgetsFlutterBinding.ensureInitialized();

  ///初始化 Hive
  var path = (await getApplicationDocumentsDirectory()).path;
  Hive.init(path);
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,

  ]);
  // if (!kIsWeb && defaultTargetPlatform == TargetPlatform.windows) {
  // final availableVersion = await WebViewEnvironment.getAvailableVersion();
  // assert(
  //   availableVersion != null,
  //   'Failed to find an installed WebView2 Runtime or non-stable Microsoft Edge installation.',
  // );

  // webViewEnvironment = await WebViewEnvironment.create(
  //     settings: WebViewEnvironmentSettings(userDataFolder: 'YOUR_CUSTOM_PATH'));
  // }

  // if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
  //   await InAppWebViewController.setWebContentsDebuggingEnabled(kDebugMode);
  // }
  //初始化应用配置
  await AppConfig.initialization(env);
  configLoading();
  await initService();
  //初始化阿里直播互动消息 SDK
}

/// 初始化 GetService
Future<void> initService() async {
  await Get.putAsync<AuthService>(() async => AuthService().init());
  await Get.putAsync<AppService>(() async => AppService().init());
  await Get.putAsync<UserService>(() async => UserService().init());
  await Get.putAsync<LiveService>(() async => LiveService().init());
}

void configLoading() {
  EasyLoading.instance
    ..displayDuration = const Duration(milliseconds: 2000)
    ..indicatorType = EasyLoadingIndicatorType.fadingCircle
    ..loadingStyle = EasyLoadingStyle.dark
    ..indicatorSize = 45.0
    ..radius = 10.0
    ..backgroundColor = Colors.black12
    ..maskType = EasyLoadingMaskType.custom
    ..maskColor = Colors.black.withOpacity(0.3)
    ..userInteractions = false
    ..dismissOnTap = false;
}
