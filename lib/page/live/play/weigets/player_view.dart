import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:super_player/super_player.dart';

class PlayerView extends StatefulWidget {
  String url;
  PlayerView({Key? key, required this.url}) : super(key: key);

  @override
  _PlayerViewState createState() => _PlayerViewState();
}

class _PlayerViewState extends State<PlayerView> {
  late TXLivePlayerController controller;

  @override
  void initState() {
    String licenceURL = "https://1322268690.trtcube-license.cn/license/v2/1322268690_1/v_cube.license"; // 获取到的 licence url
    String licenceKey = "bbd27f7d12f6d306b5d9d4ee0ff06b1f"; // 获取到的 licence key
    SuperPlayerPlugin.setGlobalLicense(licenceURL, licenceKey);
    controller = TXLivePlayerController();
    controller.onPlayerEventBroadcast.listen((event) {
      if (event["event"] == TXVodPlayEvent.PLAY_EVT_GET_MESSAGE) {
        String msg = event[TXVodPlayEvent.EVT_GET_MSG];
      } else if (event["event"] == TXVodPlayEvent.PLAY_EVT_PLAY_END) {
        print("主播结束");
      } else if (event["event"] == TXVodPlayEvent.PLAY_ERR_NET_DISCONNECT) {
        print("网络断开，拉流失败");
      }
    });
    super.initState();
  }

  @override
  void dispose() async {
 
    super.dispose();
    await controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: Get.width,
          height: Get.height,
          child: TXPlayerVideo(
            onRenderViewCreatedListener: (viewId) {
              controller.setPlayerView(viewId);
              controller.startLivePlay(widget.url);
            },
          ),
        ),
      ],
    );
  }
}
