import 'package:get/get.dart';
import 'package:flutter/services.dart';
import 'package:super_player/super_player.dart';

enum LiveVideoPlayStatus { loading, playing, failed, emptyUrl }

class LiveVideoController extends GetxController {
  late TXVodPlayerController playerController;

  String videoUrl = '';
  bool isFullScreen = false;
  bool isPlayerReady = false;
  LiveVideoPlayStatus playStatus = LiveVideoPlayStatus.loading;
  String errorMessage = '';

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map) {
      videoUrl = (args['url'] ?? '').toString();
    }

    if (videoUrl.isEmpty) {
      playStatus = LiveVideoPlayStatus.emptyUrl;
    }

    playerController = TXVodPlayerController();
  }

  Future<void> onRenderViewCreated(int viewId) async {
    playerController.setPlayerView(viewId);
    isPlayerReady = true;

    if (videoUrl.isEmpty) {
      playStatus = LiveVideoPlayStatus.emptyUrl;
      update();
      return;
    }

    await _startPlay();
  }

  Future<void> _startPlay() async {
    playStatus = LiveVideoPlayStatus.loading;
    errorMessage = '';
    update();

    try {
      final result = await playerController.startVodPlay(videoUrl);
      if (result == 0) {
        playStatus = LiveVideoPlayStatus.playing;
      } else {
        playStatus = LiveVideoPlayStatus.failed;
        errorMessage = '播放失败，请重试';
      }
    } catch (_) {
      playStatus = LiveVideoPlayStatus.failed;
      errorMessage = '播放失败，请重试';
    }

    update();
  }

  Future<void> retryPlay() async {
    if (!isPlayerReady || videoUrl.isEmpty) return;
    await playerController.stop();
    await _startPlay();
  }

  Future<void> toggleFullScreen() async {
    if (isFullScreen) {
      await exitFullScreen();
    } else {
      await enterFullScreen();
    }
  }

  Future<void> enterFullScreen() async {
    isFullScreen = true;
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    update();
  }

  Future<void> exitFullScreen() async {
    isFullScreen = false;
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    update();
  }

  Future<void> onBackPressed() async {
    if (isFullScreen) {
      await exitFullScreen();
      return;
    }
    Get.back();
  }

  @override
  void onClose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    playerController.stop();
    playerController.dispose();
    super.onClose();
  }
}
