import 'dart:io';
import 'package:get/get.dart';
import 'router/app_pages.dart';
import 'package:hive/hive.dart';
import 'config/app_config.dart';
import 'router/app_routers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:live/service/app_service.dart';
import 'package:live/service/auth_service.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

// WebViewEnvironment? webViewEnvironment;

Future<void> appBootstrap({required String env}) async {
  WidgetsFlutterBinding.ensureInitialized();

  ///初始化 Hive
  var path = (await getApplicationDocumentsDirectory()).path;
  Hive.init(path);

  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.windows) {
    final availableVersion = await WebViewEnvironment.getAvailableVersion();
    assert(
      availableVersion != null,
      'Failed to find an installed WebView2 Runtime or non-stable Microsoft Edge installation.',
    );

    // webViewEnvironment = await WebViewEnvironment.create(
    //     settings: WebViewEnvironmentSettings(userDataFolder: 'YOUR_CUSTOM_PATH'));
  }

  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    await InAppWebViewController.setWebContentsDebuggingEnabled(kDebugMode);
  }
  //初始化应用配置
  await AppConfig.initialization(env);

  await initService();
}

/// 初始化 GetService
Future<void> initService() async {
  await Get.putAsync<AuthService>(() async => AuthService().init());
  await Get.putAsync<AppService>(() async => AppService().init());
}
