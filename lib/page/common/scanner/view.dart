import 'controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class ScannerView extends GetView<ScannerController> {
  ScannerView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: _buildAppBar(),
      body: Stack(
        children: [
          // 相机预览
          MobileScanner(
            controller: controller.scannerController,
            onDetect: controller.onDetect,
          ),
          // 遮罩层和扫描框
          _buildOverlay(context),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.black,
      elevation: 0,
      leading: IconButton(
        icon: Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => Get.back(),
      ),
      title: Text(
        '扫一扫',
        style: TextStyle(color: Colors.white, fontSize: 18),
      ),
      centerTitle: true,
    );
  }

  Widget _buildOverlay(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final scanAreaSize = size.width * 0.7;
    final scanAreaOffset = (size.width - scanAreaSize) / 2;
    final scanAreaTop = (size.height - scanAreaSize) / 2 - 50;

    return Stack(
      children: [
        // 半透明遮罩
        CustomPaint(
          painter: OverlayPainter(
            scanAreaSize: scanAreaSize,
            scanAreaOffset: scanAreaOffset,
            scanAreaTop: scanAreaTop,
          ),
          size: size,
        ),
        // 扫描框
        Positioned(
          left: scanAreaOffset,
          top: scanAreaTop,
          child: Container(
            width: scanAreaSize,
            height: scanAreaSize,
            child: Stack(
              children: [
                // 四个角的L形标记
                _buildCornerMarkers(scanAreaSize),
                // 扫描线
                _buildScanLine(scanAreaSize),
              ],
            ),
          ),
        ),
        // 提示文字
        Positioned(
          bottom: size.height * 0.2,
          left: 0,
          right: 0,
          child: Center(
            child: Text(
              '请将二维码放在去景框内即可',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCornerMarkers(double size) {
    final cornerLength = 20.0;
    final cornerWidth = 3.0;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          // 左上角
          Positioned(
            left: 0,
            top: 0,
            child: SizedBox(
              width: cornerLength,
              height: cornerLength,
              child: Stack(
                children: [
                  // 横线
                  Positioned(
                    left: 0,
                    top: 0,
                    child: Container(
                      width: cornerLength,
                      height: cornerWidth,
                      color: Colors.white,
                    ),
                  ),
                  // 竖线
                  Positioned(
                    left: 0,
                    top: 0,
                    child: Container(
                      width: cornerWidth,
                      height: cornerLength,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // 右上角
          Positioned(
            right: 0,
            top: 0,
            child: SizedBox(
              width: cornerLength,
              height: cornerLength,
              child: Stack(
                children: [
                  // 横线
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: cornerLength,
                      height: cornerWidth,
                      color: Colors.white,
                    ),
                  ),
                  // 竖线
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: cornerWidth,
                      height: cornerLength,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // 左下角
          Positioned(
            left: 0,
            bottom: 0,
            child: SizedBox(
              width: cornerLength,
              height: cornerLength,
              child: Stack(
                children: [
                  // 横线
                  Positioned(
                    left: 0,
                    bottom: 0,
                    child: Container(
                      width: cornerLength,
                      height: cornerWidth,
                      color: Colors.white,
                    ),
                  ),
                  // 竖线
                  Positioned(
                    left: 0,
                    bottom: 0,
                    child: Container(
                      width: cornerWidth,
                      height: cornerLength,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // 右下角
          Positioned(
            right: 0,
            bottom: 0,
            child: SizedBox(
              width: cornerLength,
              height: cornerLength,
              child: Stack(
                children: [
                  // 横线
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: cornerLength,
                      height: cornerWidth,
                      color: Colors.white,
                    ),
                  ),
                  // 竖线
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: cornerWidth,
                      height: cornerLength,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScanLine(double size) {
    return ScanLineAnimation(size: size);
  }
}

// 扫描线动画组件
class ScanLineAnimation extends StatefulWidget {
  final double size;

  const ScanLineAnimation({Key? key, required this.size}) : super(key: key);

  @override
  State<ScanLineAnimation> createState() => _ScanLineAnimationState();
}

class _ScanLineAnimationState extends State<ScanLineAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat();

    _animation = Tween<double>(
      begin: 0,
      end: widget.size,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.linear,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Positioned( 
          left: 0,
          top: _animation.value,
          child: Container(
            width: widget.size,
            height: 2,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  Colors.white,
                  Colors.transparent,
                ],
                stops: [0.0, 0.5, 1.0],
              ),
            ),
          ),
        );
      },
    );
  }
}

// 自定义绘制器，用于创建扫描区域的半透明遮罩
class OverlayPainter extends CustomPainter {
  final double scanAreaSize;
  final double scanAreaOffset;
  final double scanAreaTop;

  OverlayPainter({
    required this.scanAreaSize,
    required this.scanAreaOffset,
    required this.scanAreaTop,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black.withOpacity(0.5);

    // 使用 Path 创建带孔的遮罩
    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height)),
        Path()..addRect(Rect.fromLTWH(
          scanAreaOffset,
          scanAreaTop,
          scanAreaSize,
          scanAreaSize,
        )),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}