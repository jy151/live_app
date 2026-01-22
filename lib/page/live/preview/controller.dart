import 'dart:async';
import 'dart:convert';
import 'package:get/get.dart';
import 'package:camera/camera.dart';
import 'package:live/api/store/live.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/config/app_config.dart';
import 'package:live/utils/logger_util.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/service/user_service.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

class LivePreviewController extends GetxController {
  final LivePreviewState state = LivePreviewState();
  late List<CameraDescription> _cameras;
  var logger = AppLogger.create(); 

  var userService = Get.find<UserService>();
  InAppWebViewController? webViewController;

  @override
  void onInit() async {
    if (Get.arguments == null || Get.arguments['id'] == null) {
      EasyLoading.showError('参数错误');
      Get.back();
      return;
    }

    state.liveId = Get.arguments['id'];

    await getLiveToken();

    super.onInit();
  }

  Future<void> getLiveToken() async {
    var token = await LiveApi.getLiveToken(userService.user.value.uid!);
    //将 json 装换成 url参数
    token['userId'] = userService.user.value.uid!;
    var url = Uri.encodeComponent(json.encode(token));
    state.params = url;
    update();
  }

  @override
  void onClose() async {
    // 取消倒计时定时器
    state.countdownTimer?.cancel();
    state.countdownTimer = null;
    state.isCountdown = false;

    // 清理状态
    state.camera = null;
    _cameras.clear();

    super.onClose();
  }

  /// 开始直播
  Future<void> startLive() async {
    if (state.isCountdown) return;
    state.isCountdown = true;
    state.countdown = 3;
    update(["countdown"]);
    state.countdownTimer = Timer.periodic(Duration(seconds: 1), (timer) async {
      state.countdown--;
      update(["countdown"]);
      if (state.countdown <= 0) {
        state.countdownTimer?.cancel();
        state.isCountdown = false;
        update(["countdown"]);
        try {
          ///进入直播页面
          await LiveApi.startRecording(
            userService.user.value.uid!,
            state.liveId,
            state.liveId,
          );
          Get.back();
          Get.toNamed(
            AppRouters.live_play,
            arguments: {
              'id': state.liveId, //测试id
              'channelProfile': 'communication',
              'camera': state.cameraIndex.toString(),
              'whiteningLevel': state.whiteningLevel,
              'smoothnessLevel': state.smoothnessLevel,
            },
          );
        } catch (e) {
          showError(e, "开始直播失败");
        }
      }
    });
  }

  void initWebViewController(InAppWebViewController webViewController) async {
    this.webViewController = webViewController;

    /// 初始化 SDK
    await callWebViewMethod('initSdk', {
      "appId": AppConfig.aliLiveConnectAppId,
      "appKey": AppConfig.aliLiveConnectAppKey,
      'userId': userService.user.value.uid!.toString(),
      'channelId': DateTime.now().millisecondsSinceEpoch.toString(),
      'anchor_id': userService.user.value.uid!.toString(),
    });

    /// 开启直播
    await callWebViewMethod('startLive', {'channelProfile': 'communication'});
  }

  ///调用wevview 方法
  Future<void> callWebViewMethod(String method, Map? params) async {
    if (webViewController == null) {
      logger.w('WebViewController is null, cannot call $method');
      return;
    }
    try {
      await webViewController?.evaluateJavascript(
        source: 'window.$method(${jsonEncode(params)})',
      );
    } catch (e) {
      logger.e('Error calling WebView method $method: $e');
      // 如果 WebViewController 已被 dispose，忽略错误
      if (e.toString().contains('disposed')) {
        logger.w('WebViewController was disposed, ignoring error');
        return;
      }
      rethrow;
    }
  }

  Future<void> switchCamera() async {
        state.cameraIndex = state.cameraIndex == 0 ? 1 : 0;
    await callWebViewMethod('switchCamera', {'index': state.cameraIndex});

  }

  void setBeauty() async {
    logger.i('setBeauty: ${state.whiteningLevel}, ${state.smoothnessLevel}');
    await callWebViewMethod('setBeauty', {
      'whitening': (state.whiteningLevel * 100).toInt(),
      'smoothnessLevel': (state.smoothnessLevel * 100).toInt(),
    });
  }
}

class LivePreviewState {
  String params = '';
  CameraDescription? camera;
  var cameraIndex = 0;

  //直播倒计时
  int countdown = 3;
  Timer? countdownTimer;
  bool isCountdown = false;
  var liveId = 0;

  var whiteningLevel = 0.0;
  var smoothnessLevel = 0.0;
}
