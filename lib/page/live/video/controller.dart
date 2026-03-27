import 'dart:async';
import 'package:get/get.dart';
import 'package:flutter/services.dart';
import 'package:super_player/super_player.dart';

enum LiveVideoPlayStatus { loading, playing, failed, emptyUrl }

class LiveVideoController extends GetxController {
  late TXVodPlayerController playerController;
  StreamSubscription<dynamic>? _playerEventSubscription;

  String videoUrl = '';
  bool isFullScreen = false;
  bool isPlayerReady = false;
  bool _hasPlayed = false;
  LiveVideoPlayStatus playStatus = LiveVideoPlayStatus.loading;
  String errorMessage = '';

  @override
  void onInit() {
    const licenceURL =
        'https://1322268690.trtcube-license.cn/license/v2/1322268690_1/v_cube.license';
    const licenceKey = 'bbd27f7d12f6d306b5d9d4ee0ff06b1f';
    SuperPlayerPlugin.setGlobalLicense(licenceURL, licenceKey);

    final args = Get.arguments;
    if (args is Map) {
      videoUrl = (args['url'] ?? '').toString();
    }

    if (videoUrl.isEmpty) {
      playStatus = LiveVideoPlayStatus.emptyUrl;
    }
    playStatus = LiveVideoPlayStatus.loading;
    update();
    playerController = TXVodPlayerController();
    _playerEventSubscription = playerController.onPlayerEventBroadcast.listen(
      _handlePlayerEvent,
    );

    super.onInit();
  }

  void _handlePlayerEvent(dynamic event) {
    final currentEvent = event['event'];

    if (currentEvent == TXVodPlayEvent.PLAY_EVT_PLAY_LOADING) {
      playStatus = LiveVideoPlayStatus.loading;
      update();
      return;
    }

    if (currentEvent == TXVodPlayEvent.PLAY_EVT_PLAY_BEGIN ||
        currentEvent == TXVodPlayEvent.PLAY_EVT_VOD_LOADING_END) {
      _hasPlayed = true;
      playStatus = LiveVideoPlayStatus.playing;
      errorMessage = '';
      update();
      return;
    }

    if (currentEvent == TXVodPlayEvent.PLAY_ERR_NET_DISCONNECT && _hasPlayed) {
      playStatus = LiveVideoPlayStatus.failed;
      errorMessage = '网络断开，播放失败';
      update();
      return;
    }

    if (currentEvent == TXVodPlayEvent.PLAY_EVT_PLAY_END && _hasPlayed) {
      playStatus = LiveVideoPlayStatus.failed;
      errorMessage = '播放结束，可点击重试';
      update();
    }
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
    _hasPlayed = false;
    playStatus = LiveVideoPlayStatus.loading;
    errorMessage = '';
    update();

    try {
      final result = await playerController.startVodPlay(videoUrl);

    } catch (_) {
    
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
    _playerEventSubscription?.cancel();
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
