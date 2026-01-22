import 'dart:math';
import 'dart:async';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:live/wigets/view.dart';
import 'package:flutter/material.dart';
import 'package:live/utils/app_util.dart';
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
        if (!state.isCompleted && videoController!.value.isCompleted) {
          //提交
          try {
            if (state.isCompleted) return;
            state.timer?.cancel();
            state.isCompleted = true;
            await CommunityApi.rewarded(type: 'video');
            EasyLoading.showToast('奖励成功');
            Get.back();
          } catch (e) {
            showError(e, "网络异常");
            throw e;
          }
        }
      });

      state.timer = Timer.periodic(Duration(seconds: 1), (timer) async {
        if (state.verifiedIng) return;
        state.config_verification_time++;
        if (state.verification_count_total < state.verification_count &&
            state.config_verification_time == state.verification_time) {
          bool isSuccess = await verifyCode();
          if (!isSuccess) {
            EasyLoading.showToast('验证码错误');
          } else {
            state.verification_count_total++;
            state.config_verification_time = 0;
            state.verifiedIng = false;
          }
        }
      });

      update();
    } catch (e) {
      EasyLoading.showToast('暂无视频请联系管理员!');
      Get.back();
      throw e;
    }
  }

  Future<bool> verifyCode() async {
    state.verifiedIng = true;
    if (!(videoController?.value.isCompleted ?? true)) {
      videoController?.pause();
    }

    return await showRandomCodeDialog(
      Get.context!,
      onConfirm: (bool isSuccess) async {
        if (!isSuccess) {
          EasyLoading.showToast('验证码错误');
          Get.back(result: false);
        } else {
          if (!(videoController?.value.isCompleted ?? true)) {
            videoController?.play();
          }

          state.isVerified = true;
          Get.back(result: true);
        }
      },
    );
  }

  @override
  void onClose() {
    videoController?.removeListener(() {});
    videoController?.dispose();
    videoController = null;
    state.timer?.cancel();
    super.onClose();
  }

  ///
}

class SaleTodoVideoState {
  var is_short_video = 1;
  var verification_count = 1;
  var verification_count_total = 0;
  var verification_time = 50;

  var config_verification_time = 0;

  var videUrl = "";

  var randomCode = "";

  var timer;

  var isCompleted = false;

  //验证
  var isVerified = false;
  var verifiedIng = false;
}
