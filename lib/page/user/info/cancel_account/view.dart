import 'controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/wigets/checkbox.dart';
import 'package:live/service/user_service.dart';

class CancelAccountView extends GetView<CancelAccountController> {
  const CancelAccountView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const SizedBox(height: 40),
                    // 警告图标
                    _buildWarningIcon(),
                    const SizedBox(height: 24),
                    // 账户信息
                    _buildAccountInfo(),
                    const SizedBox(height: 32),
                    // 关联事项
                    _buildAssociatedItems(),
                  ],
                ),
              ),
            ),
            // 底部操作区域
            _buildBottomActions(),
          ],
        ),
      ),
    );
  }

  /// ===== 警告图标 =====
  Widget _buildWarningIcon() {
    return Stack(
      alignment: Alignment.center,
      children: [
        // 外层虚线边框
        SizedBox(
          width: 120,
          height: 120,
          child: CustomPaint(
            painter: DashedCirclePainter(
              color: Colors.red.withOpacity(0.3),
              strokeWidth: 2,
            ),
          ),
        ),
        // 红色圆形背景和感叹号
        Container(
          width: 100,
          height: 100,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.red,
          ),
          child: const Center(
            child: Text(
              '!',
              style: TextStyle(
                color: Colors.white,
                fontSize: 60,
                fontWeight: FontWeight.bold,
                height: 1,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// ===== 账户信息 =====
  Widget _buildAccountInfo() {
    UserService userService = Get.find<UserService>();
    return Text(
      '注销 ${hidePhoneNumber(userService.user.value.phone ?? "")}绑定的账户',
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: Colors.grey[800],
      ),
      textAlign: TextAlign.center,
    );
  }

  /// ===== 关联事项 =====
  Widget _buildAssociatedItems() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '申请注销的关联事项:',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.grey[900],
          ),
        ),
        const SizedBox(height: 16),
        ...List.generate(4, (index) => _buildAssociatedItem(index)),
      ],
    );
  }

  /// ===== 单个关联事项 =====
  Widget _buildAssociatedItem(int index) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 序号
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.grey[200],
            ),
            child: Center(
              child: Text(
                '${index + 1}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[700],
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // 内容
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '账号处于安全状态',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[800],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '账号为是后生可畏万家灯火问问我和动画为i为i呃呃呃呃呃呃呃呃呃',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[600],
                    height: 1.5,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// ===== 底部操作区域 =====
  Widget _buildBottomActions() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white),
      child: Column(
        children: [
          // 隐私协议复选框
          GetBuilder<CancelAccountController>(
            builder: (controller) {
              return Row(
                children: [
                  AppCheckbox(
                    value: controller.agreedToPrivacy ?? false,
                    onChanged: (value) {
                      controller.togglePrivacyAgreement(value);
                    },
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                        children: [
                          const TextSpan(text: '我已阅读并同意'),
                          WidgetSpan(
                            child: GestureDetector(
                              onTap: () {
                                // 打开隐私协议
                                controller.openPrivacyPolicy();
                              },
                              child: const Text(
                                '《隐私协议》',
                                style: TextStyle(
                                  color: Colors.orange,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          // 申请注销按钮
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: () {
                controller.submitCancellation();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Color.fromRGBO(198, 101, 24, 1),

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 0,
              ),
              child: const Text(
                '我已知晓 申请注销',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      shadowColor: Colors.transparent,
      title: Text('账号注销', style: TextStyle(color: Colors.black)),
      iconTheme: IconThemeData(color: Colors.black),
      centerTitle: true,
    );
  }

  /// 手机号隐藏中间5位
  String hidePhoneNumber(String phoneNumber) {
    return phoneNumber.replaceRange(3, 8, '****');
  }
}

/// ===== 虚线圆形画笔 =====
class DashedCirclePainter extends CustomPainter {
  final Color color;
  final double strokeWidth;

  DashedCirclePainter({required this.color, this.strokeWidth = 2});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    // 绘制虚线圆
    const dashWidth = 4.0;
    const dashSpace = 4.0;
    double startAngle = 0;
    const totalAngle = 2 * 3.14159;

    while (startAngle < totalAngle) {
      final sweepAngle = dashWidth / radius;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        paint,
      );
      startAngle += sweepAngle + dashSpace / radius;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
