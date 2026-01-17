import 'dart:math';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'config/app_config.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:live/service/app_service.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:live/service/live_service.dart';
import 'package:live/service/user_service.dart';
import 'package:live/service/auth_service.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

WebViewEnvironment? webViewEnvironment;
var start = false;
Future<void> appBootstrap({required String env}) async {
  WidgetsFlutterBinding.ensureInitialized();
    await Permission.camera.request();
  await Permission.microphone.request();
  configLoading();

  ///初始化 Hive
  var path = (await getApplicationDocumentsDirectory()).path;
  Hive.init(path);
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.windows) {
    final availableVersion = await WebViewEnvironment.getAvailableVersion();
    assert(
      availableVersion != null,
      'Failed to find an installed WebView2 Runtime or non-stable Microsoft Edge installation.',
    );

    webViewEnvironment = await WebViewEnvironment.create(
      settings: WebViewEnvironmentSettings(userDataFolder: 'YOUR_CUSTOM_PATH'),
    );
  }

  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    await InAppWebViewController.setWebContentsDebuggingEnabled(kDebugMode);
  }
  //初始化应用配置

  var localhostServer = InAppLocalhostServer(
    port: 9991,
    directoryIndex: 'index.html',
    documentRoot: 'assets/web',
  );



  await localhostServer.start();


  await AppConfig.initialization(env);
  await initService();
  //初始化阿里直播互动消息 SDK
}

/// 初始化 GetService
Future<void> initService() async {
  var appService = await Get.putAsync<AppService>(
    () async => AppService().init(),
  );

  appService.box.listenable(keys: ['is_first_use']).addListener(() async {
    if (appService.box.containsKey("is_first_use")) {
      await Get.putAsync<AuthService>(() async => AuthService().init());
      await Get.putAsync<UserService>(() async => UserService().init());
      await Get.putAsync<LiveService>(() async => LiveService().init());
      await appService.box.put("init_service", Random().nextInt(1000000));
    }
  });
  if (appService.box.containsKey("is_first_use")) {
    await Get.putAsync<AuthService>(() async => AuthService().init());
    await Get.putAsync<UserService>(() async => UserService().init());
    await Get.putAsync<LiveService>(() async => LiveService().init());
  }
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
