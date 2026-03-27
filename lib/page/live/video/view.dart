import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:super_player/super_player.dart';
import 'package:live/page/live/video/controller.dart';

class LiveVideoView extends StatelessWidget {
  const LiveVideoView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<LiveVideoController>(
      init: LiveVideoController(),
      builder: (controller) {
        return WillPopScope(
          onWillPop: () async {
            await controller.onBackPressed();
            return false;
          },
          child: Scaffold(
            backgroundColor: Colors.black,
            body: Stack(
              children: [
                Positioned.fill(
                  child: Center(
                          child: AspectRatio(
                      aspectRatio: controller.isFullScreen ? 16 / 9 : 9 / 16,
                            child: TXPlayerVideo(
                              onRenderViewCreatedListener:
                                  controller.onRenderViewCreated,
                            ),
                          ),
                        ),
                ),
                Positioned.fill(child: _buildStatusOverlay(controller)),
                Positioned(
                  top: MediaQuery.of(context).padding.top + 8,
                  left: 8,
                  right: 8,
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: controller.onBackPressed,
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                      ),
                      const SizedBox(width: 4),
                       Expanded(
                        child: Text(
                          '${Get.arguments['name']}',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                if (controller.videoUrl.isNotEmpty)
                  Positioned(
                    right: 16,
                    bottom: MediaQuery.of(context).padding.bottom + 20,
                    child: IconButton(
                      onPressed: controller.toggleFullScreen,
                      icon: Icon(
                        controller.isFullScreen
                            ? Icons.fullscreen_exit
                            : Icons.fullscreen,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusOverlay(LiveVideoController controller) {
    switch (controller.playStatus) {
      case LiveVideoPlayStatus.loading:
        return _buildOverlay(
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: Colors.white),
              SizedBox(height: 12),
              Text('加载中...', style: TextStyle(color: Colors.white)),
            ],
          ),
        );
      case LiveVideoPlayStatus.failed:
        return _buildOverlay(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                controller.errorMessage.isEmpty
                    ? '加载失败，请重试'
                    : controller.errorMessage,
                style: const TextStyle(color: Colors.white),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: controller.retryPlay,
                child: const Text('重试播放'),
              ),
            ],
          ),
        );
      case LiveVideoPlayStatus.emptyUrl:
        return _buildOverlay(
          child: const Text(
            '视频地址不能为空',
            style: TextStyle(color: Colors.white),
          ),
        );
      case LiveVideoPlayStatus.playing:
        return const SizedBox.shrink();
    }
  }

  Widget _buildOverlay({required Widget child}) {
    return IgnorePointer(
      ignoring: false,
      child: Container(
        color: Colors.black45,
        alignment: Alignment.center,
        child: child,
      ),
    );
  }
}
