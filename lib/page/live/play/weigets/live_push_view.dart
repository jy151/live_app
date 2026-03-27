import 'dart:async';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live_flutter_plugin/v2_tx_live_def.dart';
import 'package:live_flutter_plugin/v2_tx_live_pusher.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:live_flutter_plugin/v2_tx_live_premier.dart';
import 'package:live_flutter_plugin/widget/v2_tx_live_video_widget.dart';


class LivePushView extends StatefulWidget {
  final String url;
  final String role;
  final bool isReady;
  final Function(bool) onReady;

  LivePushView({Key? key, required this.url, required this.role, required this.onReady, required this.isReady})
    : super(key: key);

  @override
  _LivePushViewState createState() => _LivePushViewState();
}

class _LivePushViewState extends State<LivePushView> {
  late V2TXLivePusher _livePusher;

  late bool isReady;
  bool _isCountingDown = false;
  int _countdownSeconds = 3;
  Timer? _countdownTimer;
  bool _isFrontCamera = true;

  @override
  void initState()  {
  
    super.initState();
    isReady = widget.isReady;
    // 当前应用的License LicenseUrl
    var LICENSEURL =
        "https://1322268690.trtcube-license.cn/license/v2/1322268690_1/v_cube.license";
    // 当前应用的License Key
    var LICENSEURLKEY = "bbd27f7d12f6d306b5d9d4ee0ff06b1f";
    V2TXLivePremier.setLicence(LICENSEURL, LICENSEURLKEY);
    _livePusher = V2TXLivePusher(V2TXLiveMode.v2TXLiveModeRTMP);
   if (isReady) {
      startPush();
    }
  }



  @override
  void dispose() {
    _countdownTimer?.cancel();
    _livePusher.stopCamera();
    _livePusher.stopPush();
    _livePusher.destroy();
    super.dispose();
  }

  void startPush() async {
    await _livePusher.startCamera(_isFrontCamera);
       // 打开麦克风
    await _livePusher.startMicrophone();
    // 开始推流
    await _livePusher.startPush(widget.url);
 
    setState(() {
      isReady = true;
      widget.onReady(true);
    });
  }

  void _startCountdownThenPush() {
    if (_isCountingDown || isReady) return;

    setState(() {
      _isCountingDown = true;
      _countdownSeconds = 3;
    });

    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (_countdownSeconds <= 1) {
        timer.cancel();
        setState(() {
          _isCountingDown = false;
          _countdownSeconds = 3;
        });
        startPush();
      } else {
        setState(() {
          _countdownSeconds -= 1;
        });
      }
    });
  }

  void _switchCamera() async {
    _isFrontCamera = !_isFrontCamera;
    await _livePusher.stopCamera();
    await _livePusher.startCamera(_isFrontCamera);
    if (mounted) {
      setState(() {});
    }
  }

  Widget _buildCountdownOverlay() {
    return Positioned(
      bottom: 128,
      left: 0,
      right: 0,
      child: IgnorePointer(
        child: Container(
          color: Colors.black.withOpacity(0.45),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$_countdownSeconds',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 92,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  '即将开始直播',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SizedBox(
          width: Get.width,
          height: Get.height,
          child: V2TXLiveVideoWidget(
            onViewCreated: (viewId) async {
              /// 设置视频渲染View
              _livePusher.setRenderViewID(viewId);

              /// 开启摄像头预览
              _livePusher.startCamera(_isFrontCamera);
            },
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Builder(
            builder: (context) {
              if (!isReady) {
                return _buildBottomBar();
              } else {
                return SizedBox.shrink();
              }
            },
          ),
        ),
        Positioned(
          top: 80,
          right: 20,
          child: SafeArea(
            child: TextButton(
              onPressed: _switchCamera,
              child: const Column(
                children: [
                  Icon(Icons.switch_camera, color: Colors.white),
                  Text(
                    '切换摄像头',
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (_isCountingDown) _buildCountdownOverlay(),
      ],
    );
  }

  ///底部控制
  Widget _buildBottomBar() {
    if (widget.role == "anchor") {
      return SafeArea(
        child: Container(
          margin: EdgeInsets.only(bottom: 20),
          padding: EdgeInsets.symmetric(horizontal: 20),
          width: Get.width,
          height: 50,
          child: Center(
            child: ElevatedButton(
              onPressed: _startCountdownThenPush,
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
    } else {
      return SizedBox.shrink();
    }
  }
}
