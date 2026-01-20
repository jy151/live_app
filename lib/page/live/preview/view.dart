import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:live/config/app_config.dart';
import 'package:live/page/live/preview/controller.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

class LivePreviewView extends GetView<LivePreviewController> {
  LivePreviewView({super.key});
  @override
  final LivePreviewController controller = Get.put(LivePreviewController());

 Future<void> _ensureCameraAndMicPermission() async {
    // Android 和 iOS 都需要运行时权限；否则 WebView 的 getUserMedia 可能黑屏且不触发回调
    // iOS WebView 的 WebRTC 需要原生权限先授予，否则无法推流
    await [Permission.camera, Permission.microphone].request();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          backgroundColor: Colors.black,
          // 支持麦克风和摄像头
          body: FutureBuilder(
                future: _ensureCameraAndMicPermission(), 
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                     return CupertinoActivityIndicator(color: Colors.white);
                  }
                  return Stack(
                    children: [
                      InAppWebView(
                              initialUrlRequest: URLRequest(
                                url: WebUri('${AppConfig.baseApi}/live2/'), 
                              ),
                              // Android WebRTC 权限桥接：必须实现，否则页面里请求相机/麦克风会被默认拒绝或黑屏
                              // 通用权限请求（支持 Android 和 iOS）
                              onPermissionRequest: (controller, request) async {
                                // 自动授予所有权限 同意请求，包括相机和麦克风
                                return PermissionResponse(
                                  resources: request.resources,
                                  action: PermissionResponseAction.GRANT,
                                );
                              },
                              initialSettings: InAppWebViewSettings( 
                                mediaPlaybackRequiresUserGesture: false,
                                allowsInlineMediaPlayback: true,
                                // 允许跨域请求
                                allowsLinkPreview: true, 
                                // Android 特定设置：允许混合内容（HTTP/HTTPS）
                                mixedContentMode: MixedContentMode.MIXED_CONTENT_ALWAYS_ALLOW,
                                // 允许 JavaScript 访问其他域
                                javaScriptCanOpenWindowsAutomatically: true,
                                // 允许不安全的内容
                                useHybridComposition: true,
                              ),
                              onLoadStop: (webViewController, url) async {
                                controller.initWebViewController(webViewController);
                              },
                              onWebViewCreated: (webViewController) {
                                // // 注册 JavaScript handler 来捕获 console 消息
                                // /// 下播
                                // webViewController.addJavaScriptHandler(
                                //   handlerName: 'changeDowncast',
                                //   callback: (args) {
                                //     controller.changeDowncast(args);
                                //   },
                                // );
                              },
                      
                              onConsoleMessage: (controller, consoleMessage) {
                                // 输出 console.log 日志到 flutter 控制台（原生方式）
                                print(
                                  '[WebView Console ${consoleMessage.messageLevel}]: ${consoleMessage.message}',
                                );
                              },
                              onReceivedServerTrustAuthRequest:
                                  (controller, challenge) async {
                                    final protectionSpace = challenge.protectionSpace;
                                    final host = protectionSpace.host;
                                    final sslError = protectionSpace.sslError;
                                    final sslCertificate = protectionSpace.sslCertificate;
                      
                                    // 记录 SSL 证书验证请求
                                    print(
                                      '[SSL] 证书验证请求: host=$host, '
                                      'protocol=${protectionSpace.protocol}, '
                                      'port=${protectionSpace.port}, '
                                      'sslErrorCode=${sslError?.code}, ' 
                                      'sslErrorMessage=${sslError?.message}, '
                                      'hasCertificate=${sslCertificate != null}', 
                                    );
                                    print('[SSL] 明确接受证书并继续连接: $host');
                                    return ServerTrustAuthResponse(
                                      action: ServerTrustAuthResponseAction.PROCEED,
                                    );
                                  },
                            ),
                             
                    ],
                  );
                }
              )
        ),
        Positioned( 
          bottom: 16,
          child: _buildBottomBar()),
        Positioned(
          top: 16,
          child: _buildTopBar()),
        Positioned(
          right: 16,
          top: 100,
          child: _buildBeauty()),
        _buildCountdown(),
      ],
    );
  }

  ///底部控制
  Widget _buildBottomBar() {
    return SafeArea(
      child: Container(
        margin: EdgeInsets.only(bottom: 20),
        padding: EdgeInsets.symmetric(horizontal: 20),
        width: Get.width,
        height: 50,
        child: Center(
          child: ElevatedButton(
            onPressed: () {
              controller.startLive();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xfffc5b08),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.live_tv, color: Colors.white),
                  SizedBox(width: 10),
                  Text("开始直播", style: TextStyle(color: Colors.white)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBeauty(){
    return GestureDetector(
      onTap: () {
        showBeauty();
      },
      child: SafeArea(
        child: Column(
          children: [
            Icon(Icons.face, color: Colors.white),
            Text('美颜', style: TextStyle(color: Colors.white)),
          ],
        ),
      ),
    );
  }

  void showBeauty() async{
    // 用 StatefulBuilder 做局部重建，避免拖动时整块 BottomSheet 被 GetBuilder 频繁重建导致手势被打断
    double whiteningLevel = controller.state.whiteningLevel;
    double smoothnessLevel = controller.state.smoothnessLevel;

    await Get.bottomSheet(
      StatefulBuilder(
        builder: (context, setState) {
          return Container(
            padding: EdgeInsets.all(16),
            width: Get.width,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(10),
                topRight: Radius.circular(10),
              ),
            ),
            child: SafeArea(
              child: SizedBox(
                width: Get.width,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('美颜'),
                    // 可拖动进度条
                    Row(
                      children: [
                        Text('美白'),
                        Expanded(
                          child: Slider(
                            min: 0.0,
                            max: 1.0,
                            divisions: 100,
                            value: whiteningLevel.clamp(0.0, 1.0),
                            onChanged: (value) {
                              setState(() {
                                whiteningLevel = value;
                              });
                              // 同步到全局状态（需要持久化时用）
                              controller.state.whiteningLevel = value;
                            },
                          ),
                        ),
                      ],
                    ), 
                    Row(
                      children: [
                        Text('磨皮'),
                        Expanded(
                          child: Slider(
                            min: 0.0,
                            max: 1.0,
                            divisions: 100,
                            value: smoothnessLevel.clamp(0.0, 1.0),
                            onChanged: (value) {
                              setState(() {
                                smoothnessLevel = value;
                              });
                              controller.state.smoothnessLevel = value;
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );

    controller.setBeauty();
  }

  ///顶部控制
  Widget _buildTopBar() {
    return SafeArea(
      child: SizedBox(
        width: Get.width,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton(
              onPressed: () {
                Get.back();
              },
              child: Row(
                children: [
                  const Icon(Icons.arrow_back, color: Colors.white),
                  const Text('返回', style: TextStyle(color: Colors.white)),
                ],
              ),
            ),
            Text("准备直播", style: TextStyle(color: Colors.white, fontSize: 16)),
            //切换摄像头
            TextButton(
              onPressed: () {
                /// 切换相机
                controller.switchCamera();
              },
              child: const Icon(Icons.switch_camera, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }

  ///倒计时
  Widget _buildCountdown() {
    return GetBuilder<LivePreviewController>(
      id: "countdown",
      builder: (controller) {
        if (!controller.state.isCountdown) return SizedBox.shrink();
        return Container(
          width: Get.width,
          height: Get.height,
          color: Colors.black.withOpacity(0.5),
          child: Center(
            child: Text(
              controller.state.countdown.toString(),
              style: TextStyle(
                color: Colors.white,
                fontSize: 120,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      },
    );
  }
}
