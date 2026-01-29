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
  var cameras = [];
  var logger = AppLogger.create();

  var userService = Get.find<UserService>();
  InAppWebViewController? webViewController;
  URLRequest? urlRequest;
  @override
  void onInit() async {
    if (Get.arguments == null || Get.arguments['id'] == null) {
      EasyLoading.showError('参数错误');
      Get.back();
      return;
    }

    state.liveId = Get.arguments['id'];

    //构建参数
    /**
     *   appId: '', //阿里云appId
        appKey: '', //阿里云appKey
        anchorId: '', //主播id
        userId: '', //用户id
        channelId: '', //频道 ID
        licenseKey:'' //🈚美颜
     */
    var params = <String, String>{
      "appId": AppConfig.aliLiveConnectAppId, //阿里云appId.
      "appKey": AppConfig.aliLiveConnectAppKey, //阿里云appKey
      "anchorId": userService.user.value.uid.toString(), //主播id
      "userId": userService.user.value.uid.toString(), //用户id
      "channelId": state.liveId.toString(), //频道 ID
      "licenseKey": AppConfig.aliLiveBeauty, //🈚美颜
    };
    // Url 参数

    final uri = Uri(
      queryParameters: params.map(
        (key, value) => MapEntry(key, value.toString()),
      ),
    );

    urlRequest = URLRequest(
      url: WebUri("${AppConfig.baseApi}/live/#/preview?${uri.query}"),
    );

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
              'role':'interactive', 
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
  }

  ///调用wevview 方法
  /// 仅支持 async / Promise 的 WebView 方法
  Future<dynamic> callWebViewMethod(
    String method,
    Map<String, dynamic>? params,
  ) async {
    if (webViewController == null) {
      logger.w('WebViewController is null, cannot call $method');
      return null;
    }

    final js =
        '''
    (async function () {
      const fn = window['$method'];
      if (typeof fn !== 'function') {
        throw new Error('JS method "$method" is not defined');
      }

      const result = fn(${jsonEncode(params ?? {})});

      if (!(result instanceof Promise)) {
        throw new Error('JS method "$method" must return a Promise');
      }

      return await result;
    })();
  ''';

    try {
      return await webViewController!.evaluateJavascript(source: js);
    } catch (e) {
      logger.e('Error calling WebView async method $method: $e');

      if (e.toString().contains('disposed')) {
        logger.w('WebViewController was disposed, ignoring error');
        return null;
      }
      rethrow;
    }
  }

  Future<void> switchCamera() async {
    if (cameras.isEmpty) return; 
    /// 获取前置摄像头
    var frontCamera = cameras.firstWhere((element) => element['label'].contains('Front') || element['label'].contains('front'));
    /// 获取后置摄像头
    var backCamera = cameras.firstWhere((element) => !element['label'].contains('Front') && !element['label'].contains('front'));
    if (state.deviceId == frontCamera['deviceId']) {
      state.deviceId = backCamera['deviceId'];
    } else {
      state.deviceId = frontCamera['deviceId'];
    }
    callWebViewMethod("switchCamera", {"deviceId":state.deviceId});
  }

  void setBeauty() async {
    logger.i('setBeautyEffect: ${state.whiteningLevel}, ${state.smoothnessLevel}');
    var whiteningLevel = (state.whiteningLevel * 100).toInt();
    var smoothnessLevel = (state.smoothnessLevel * 100).toInt();

    await callWebViewMethod('setBeautyEffect', {
      'whiteningLevel': whiteningLevel ,
      'smoothnessLevel': smoothnessLevel,
    });




  }

  ///设置相机列表
  void setCameraList(argument) {
    cameras = argument;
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

  var deviceId = '';
}
