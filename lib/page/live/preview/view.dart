import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/app_bootstrap.dart';
import 'package:from_css_color/from_css_color.dart';
import 'package:live/page/live/preview/controller.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

class LivePreviewView extends GetView<LivePreviewController> {
  LivePreviewView({super.key});
  @override
  final LivePreviewController controller = Get.put(LivePreviewController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fromCssColor("#F8F7F5"),
      // 支持麦克风和摄像头
      body: GetBuilder<LivePreviewController>(
        builder: (controller) {
          if (controller.state.params.isEmpty) {
            return const Center(child: Text('加载中...'));
          }
          return InAppWebView(
            initialUrlRequest: URLRequest(
              url: WebUri(
                'http://localhost:9991/#/?params=${controller.state.params}',
              ),
            ),
            // 通用权限请求（支持 Android 和 iOS）
            onPermissionRequest: (controller, request) async {
              // 自动授予所有权限请求，包括相机和麦克风
              return PermissionResponse(
                resources: request.resources,
                action: PermissionResponseAction.GRANT,
              );
            },
            initialSettings: InAppWebViewSettings(
              mediaPlaybackRequiresUserGesture: false,
              allowsInlineMediaPlayback: true,
              javaScriptEnabled: true,
              // 允许访问相机和麦克风
              allowsAirPlayForMediaPlayback: true,
              // iOS 特定设置
              allowsBackForwardNavigationGestures: true,
              // 启用控制台消息
              javaScriptCanOpenWindowsAutomatically: true,
            ),
            onWebViewCreated: (controller) {
              // 注册 JavaScript handler 来捕获 console 消息
              controller.addJavaScriptHandler(
                handlerName: 'consoleLog',
                callback: (args) {
                  print('[WebView JS Console.log]: ${args[0]}');
                },
              );
              controller.addJavaScriptHandler(
                handlerName: 'consoleWarn',
                callback: (args) {
                  print('[WebView JS Console.warn]: ${args[0]}');
                },
              );
              controller.addJavaScriptHandler(
                handlerName: 'consoleError',
                callback: (args) {
                  print('[WebView JS Console.error]: ${args[0]}');
                },
              );
            },
            onLoadStart: (controller, url) async {},

            webViewEnvironment: webViewEnvironment,
            onConsoleMessage: (controller, consoleMessage) {
              // 输出 console.log 日志到 flutter 控制台（原生方式）
              print(
                '[WebView Console ${consoleMessage.messageLevel}]: ${consoleMessage.message}',
              );
            },
          );
        },
      ),
    );
  }
}
