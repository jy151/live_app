import 'dart:async';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:super_player/super_player.dart';

enum PlayerStatus { loading, playing, ended, error }

class PlayerViewController {
  Future<void> Function()? _refreshHandler;
  Future<void> Function()? _stopHandler;

  void _bind({
    required Future<void> Function() refreshHandler,
    required Future<void> Function() stopHandler,
  }) {
    _refreshHandler = refreshHandler;
    _stopHandler = stopHandler;
  }

  void _unbind() {
    _refreshHandler = null;
    _stopHandler = null;
  }

  Future<void> refresh() async {
    await _refreshHandler?.call();
  }

  Future<void> stop() async {
    await _stopHandler?.call();
  }
}

class PlayerView extends StatefulWidget {
  String url;
  final PlayerViewController? playerController;

  PlayerView({Key? key, required this.url, this.playerController})
    : super(key: key);

  @override
  _PlayerViewState createState() => _PlayerViewState();
}

class _PlayerViewState extends State<PlayerView>
    with SingleTickerProviderStateMixin {
  late TXLivePlayerController controller;
  PlayerStatus _status = PlayerStatus.loading;
  String _errorMsg = '';
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  Timer? _loadingTimer;

  @override
  void initState() {
    super.initState();
    widget.playerController?._bind(
      refreshHandler: _refresh,
      stopHandler: _stop,
    );
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    String licenceURL =
        "https://1322268690.trtcube-license.cn/license/v2/1322268690_1/v_cube.license";
    String licenceKey = "bbd27f7d12f6d306b5d9d4ee0ff06b1f";
    SuperPlayerPlugin.setGlobalLicense(licenceURL, licenceKey);
    FTXLivePlayConfig config = FTXLivePlayConfig();
    config.connectRetryCount = 1;
    config.connectRetryInterval = 1;

    controller = TXLivePlayerController();

    controller.setConfig(config);
    _startLoadingTimeout();
    controller.onPlayerEventBroadcast.listen((event) {
      if (!mounted) return;
      final e = event["event"];
      if (e == TXVodPlayEvent.PLAY_EVT_GET_MESSAGE) {
        // ignore message events
      } else if (e == TXVodPlayEvent.PLAY_EVT_PLAY_BEGIN) {
        _cancelLoadingTimeout();
        setState(() => _status = PlayerStatus.playing);
      } else if (e == TXVodPlayEvent.PLAY_EVT_PLAY_LOADING) {
        _startLoadingTimeout();
        setState(() => _status = PlayerStatus.loading);
      } else if (e == TXVodPlayEvent.PLAY_EVT_VOD_LOADING_END) {
        _cancelLoadingTimeout();
        setState(() => _status = PlayerStatus.playing);
      } else if (e == TXVodPlayEvent.PLAY_EVT_PLAY_END || e == -8) {
        _cancelLoadingTimeout();
        setState(() => _status = PlayerStatus.ended);
      } else if (e == TXVodPlayEvent.PLAY_ERR_NET_DISCONNECT) {
        _cancelLoadingTimeout();
        setState(() => _status = PlayerStatus.ended);
      }
    });
  }

  void _startLoadingTimeout() {
    _loadingTimer?.cancel();
    _loadingTimer = Timer(const Duration(seconds: 5), () {
      if (!mounted || _status != PlayerStatus.loading) return;
      setState(() => _status = PlayerStatus.ended);
    });
  }

  void _cancelLoadingTimeout() {
    _loadingTimer?.cancel();
    _loadingTimer = null;
  }

  @override
  void dispose() {
    widget.playerController?._unbind();
    _cancelLoadingTimeout();
    _pulseController.dispose();
    controller.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    setState(() => _status = PlayerStatus.loading);
    _startLoadingTimeout();
    await controller.stop();
    await controller.startLivePlay(widget.url);
  }

  Future<void> _stop() async {
    _cancelLoadingTimeout();
    await controller.stop();
    if (!mounted) return;
    setState(() => _status = PlayerStatus.ended);
  }

 

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // ── 播放器底层 ──────────────────────────────────────────
        SizedBox(
          width: Get.width,
          height: Get.height,
          child: TXPlayerVideo(
            onRenderViewCreatedListener: (viewId) {
              controller.setPlayerView(viewId);
              controller.startLivePlay(widget.url);
            },
          ),
        ),
        

        // ── 加载中 ──────────────────────────────────────────────
        if (_status == PlayerStatus.loading)
          _LoadingOverlay(pulseAnimation: _pulseAnimation),

        // ── 播放结束 ────────────────────────────────────────────
        if (_status == PlayerStatus.ended) _EndedOverlay(onRefresh: _refresh),

        // ── 网络错误 ────────────────────────────────────────────
        if (_status == PlayerStatus.error)
          _ErrorOverlay(message: _errorMsg, onRefresh: _refresh),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 加载中蒙层
// ─────────────────────────────────────────────────────────────────────────────
class _LoadingOverlay extends StatelessWidget {
  final Animation<double> pulseAnimation;
  const _LoadingOverlay({required this.pulseAnimation});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withOpacity(0.55),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 52,
              height: 52,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                valueColor: AlwaysStoppedAnimation<Color>(
                  const Color(0xFFFF5C5C),
                ),
              ),
            ),
            const SizedBox(height: 16),
            FadeTransition(
              opacity: pulseAnimation,
              child: const Text(
                '直播加载中…',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 1.2,
                  decoration: TextDecoration.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 播放结束蒙层
// ─────────────────────────────────────────────────────────────────────────────
class _EndedOverlay extends StatelessWidget {
  final VoidCallback onRefresh;
  const _EndedOverlay({required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withOpacity(0.72),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white24, width: 1.5),
                color: Colors.white10,
              ),
              child: const Icon(
                Icons.live_tv_rounded,
                color: Colors.white54,
                size: 36,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              '直播已结束',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.5,
                decoration: TextDecoration.none,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              '主播暂时离开，稍后再来看看吧',
              style: TextStyle(
                color: Colors.white54,
                fontSize: 13,
                decoration: TextDecoration.none,
              ),
            ),
            const SizedBox(height: 32),
            _RefreshButton(label: '重新连接', onTap: onRefresh),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 网络错误蒙层
// ─────────────────────────────────────────────────────────────────────────────
class _ErrorOverlay extends StatelessWidget {
  final String message;
  final VoidCallback onRefresh;
  const _ErrorOverlay({required this.message, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withOpacity(0.72),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.redAccent, width: 1.5),
                color: Colors.red.withOpacity(0.12),
              ),
              child: const Icon(
                Icons.wifi_off_rounded,
                color: Colors.redAccent,
                size: 36,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              '网络异常',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.5,
                decoration: TextDecoration.none,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message.isNotEmpty ? message : '信号不稳定，请检查网络后重试',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 13,
                decoration: TextDecoration.none,
              ),
            ),
            const SizedBox(height: 32),
            _RefreshButton(label: '刷新重试', onTap: onRefresh),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 通用刷新按钮
// ─────────────────────────────────────────────────────────────────────────────
class _RefreshButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _RefreshButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFF5C5C), Color(0xFFFF8C42)],
          ),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFF5C5C).withOpacity(0.35),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.refresh_rounded, color: Colors.white, size: 18),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.8,
                decoration: TextDecoration.none,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
