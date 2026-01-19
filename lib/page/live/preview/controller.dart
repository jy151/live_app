import 'dart:async';
import 'dart:convert';
import 'package:get/get.dart';
import 'package:camera/camera.dart';
import 'package:logger/logger.dart';
import 'package:live/api/store/live.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/service/user_service.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

class LivePreviewController extends GetxController {
  final LivePreviewState state = LivePreviewState();
  late List<CameraDescription> _cameras;
  CameraController? controller;
  var logger = Logger();

  var userService = Get.find<UserService>();

  @override
  void onInit() async {
    if (Get.arguments == null || Get.arguments['id'] == null) {
      EasyLoading.showError('参数错误');
      Get.back();
      return;
    }

    state.liveId = Get.arguments['id'];
    await checkPermission();
    await getLiveToken();
    await _initializeCamera();
    super.onInit();
  }

  Future<void> _initializeCamera() async {
    _cameras = await availableCameras();
    if (_cameras.isNotEmpty) {
      state.camera = _cameras.last;
      controller = CameraController(state.camera!, ResolutionPreset.high);
      await controller!.initialize();
      update();
    } else {
      EasyLoading.showError('没有找到相机');
      Get.back();
    }
  }

  Future<void> checkPermission() async {
    // //有权限退出页面
    // var permission = await Permission.camera.request();
    // if (!permission.isGranted) {
    //   EasyLoading.showError('请授予相机权限');
    //   Get.back();
    // }
    // permission = await Permission.microphone.request();
    // if (!permission.isGranted) {
    //   EasyLoading.showError('请授予麦克风权限');
    //   Get.back();
    // }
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

    // 释放相机资源
    if (controller != null) {
      try {
        await controller!.dispose();
      } catch (e) {
        // 忽略 dispose 时的错误
      }
      controller = null;
    }

    // 清理状态
    state.camera = null;
    _cameras.clear();

    super.onClose();
  }

  Future<void> switchCamera() async {
    if (controller == null) return;

    //切换摄像头
    state.camera =
        _cameras[(_cameras.indexOf(state.camera!) + 1) % _cameras.length];

    // 先释放旧相机
    final oldController = controller;
    controller = null;
    try {
      await oldController!.dispose();
    } catch (e) {
      // 忽略 dispose 时的错误
    }

    // 创建新相机
    controller = CameraController(state.camera!, ResolutionPreset.high);

    //相机 id
    logger.d('相机 id: ${state.camera!.name}');
    await controller!.initialize();
    update();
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
              'watchType': 1, //0观看模式 1连麦模式
              'camera': state.camera!.name,
            },
          );
        } catch (e) {
          showError(e, "开始直播失败");
        }
      }
    });
  }
}

class LivePreviewState {
  String params = '';
  CameraDescription? camera;

  //直播倒计时
  int countdown = 3;
  Timer? countdownTimer;
  bool isCountdown = false;
  var liveId = 0;
}
