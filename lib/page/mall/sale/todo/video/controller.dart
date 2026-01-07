import 'dart:math';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:flutter/material.dart';
import 'package:live/api/store/community.dart';
import 'package:video_player/video_player.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class SaleTodoVideoController extends GetxController {
  var state = SaleTodoVideoState();
  VideoPlayerController? videoController;

  final Logger _logger = Logger();
  @override
  void onInit() async {
    await getVideoConfig();
    await getVideoList();

    super.onInit();
  }

  Future<void> getVideoConfig() async {
    var data = await CommunityApi.getVideoConfig();

    state.is_short_video = data['is_short_video'];
    state.verification_count = data['verification_count'];
    state.verification_time = data['verification_time'];
    update();
  }

  Future<void> getVideoList() async {
    try {
      var data = await CommunityApi.getVideoList();
      if (data.isEmpty) {
        EasyLoading.showToast('暂无视频请联系管理员');
        Get.back();
        return;
      }
      state.videUrl = data[0]['video_url'];
      videoController = VideoPlayerController.networkUrl(
        Uri.parse(state.videUrl),
      );
      await videoController!.initialize();
      await videoController!.play();
      //监听视频播放完成
      videoController!.addListener(() async {
        if (videoController!.value.isCompleted) {}
      });
      update();
    } catch (e) {
      EasyLoading.showToast('暂无视频请联系管理员!');
      Get.back();
      throw e;
    }
  }

  ///生成四位数验证码
  void generateRandomCode() {
    state.randomCode = Random().nextInt(10000).toString().padLeft(4, '0');
  }

  @override
  void onClose() {
    videoController?.dispose();
    videoController = null;
    super.onClose();
  }
}

class SaleTodoVideoState {
  var is_short_video = 1;
  var verification_count = 1;
  var verification_time = 50;

  var videUrl = "";

  var randomCode = "";

  //当前视频索引
}
