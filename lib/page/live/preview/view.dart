import 'package:get/get.dart';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:live/app_bootstrap.dart';
import 'package:from_css_color/from_css_color.dart';
import 'package:live/page/live/preview/controller.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

class LivePreviewView extends GetView<LivePreviewController> {
  LivePreviewView({super.key});
  @override
  final LivePreviewController controller = Get.put(LivePreviewController());

  Future<void> _ensureCameraAndMicPermission() async {
    // Android 需要运行时权限；否则 WebView 的 getUserMedia 可能黑屏且不触发回调
    await [Permission.camera].request();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      // 支持麦克风和摄像头
      body: GetBuilder<LivePreviewController>(
        builder: (controller) {
          if (controller.controller == null) {
            return CupertinoActivityIndicator(color: Colors.black);
          }
          return FutureBuilder(
            future: _ensureCameraAndMicPermission(),
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return CupertinoActivityIndicator(color: Colors.black);
              }
              return Stack(
                children: [
                  SizedBox.expand(
                    child: FittedBox(
                      fit: BoxFit.cover,
                      child: SizedBox(
                        width: controller.controller!.value.previewSize!.height,
                        height: controller.controller!.value.previewSize!.width,
                        child: CameraPreview(controller.controller!),
                      ),
                    ),
                  ),

                  /// 顶部控制
                  Positioned(top: 0, child: _buildTopBar()),

                  /// 底部控制
                  Positioned(bottom: 0, child: _buildBottomBar()),

                  /// 倒计时
                  Positioned(child: _buildCountdown()),
                ],
              );
            },
          );
        },
      ),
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
