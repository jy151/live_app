import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:live/wigets/goods.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:card_swiper/card_swiper.dart';
import 'package:live/service/user_service.dart';
import 'package:from_css_color/from_css_color.dart';
import 'package:waterfall_flow/waterfall_flow.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:live/page/user/member/controller.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:live/wigets/scroll_fade_header_scaffold.dart';
import 'package:cached_network_image/cached_network_image.dart';

class MemberView extends StatefulWidget {
  const MemberView({super.key});

  @override
  State<MemberView> createState() => _MemberViewState();
}

class _MemberViewState extends State<MemberView> {
  final MemberController controller = Get.find();
  final UserService userService = Get.find();

  @override
  Widget build(BuildContext context) {
    return ScrollFadeHeaderScaffold(
      title: '会员中心',
      backgroundColor: const Color(0xfff5f6f8),
      appBarInitialColor: Colors.transparent,
      appBarCollapsedColor: Colors.white,
      leadingInitialColor: Colors.black,
      leadingCollapsedColor: Colors.black,
      titleInitialColor: Colors.black,
      titleCollapsedColor: Colors.black,
      body: SmartRefresher(
        key: const ValueKey('member_refresher'),
        controller: controller.refreshController,
        onRefresh: controller.onRefresh,
        onLoading: controller.onLoading,
        enablePullDown: true,

        enablePullUp: true,
        child: GetBuilder<MemberController>(
   
          builder: (controller) {
            if (controller.state.levelList.isEmpty) {
              return Center(child: CupertinoActivityIndicator());
            }
            var currentItem = controller.state.levelList[controller.state.currentIndex];
            return Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    fromCssColor(currentItem['color'] ?? '#000000'),
                    fromCssColor(currentItem['color'] ?? '#000000').withOpacity(0.1),
                  ],
                  stops: [0.0, 0.2],
                ),
              ),
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(child: _buildLevelCard()),
                  GetBuilder<MemberController>(
                    builder: (controller) {
                      return SliverToBoxAdapter(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            // 计算可用高度：屏幕高度 - 状态栏 - AppBar - 头图卡片高度
                            final screenHeight = MediaQuery.of(context).size.height;
                            final statusBarHeight = MediaQuery.of(
                              context,
                            ).padding.top;
                            final appBarHeight = kToolbarHeight;
                            // 估算头图卡片高度（可以根据实际调整）
                            final headerCardHeight = 280.0;
                            final minContentHeight =
                                screenHeight -
                                statusBarHeight -
                                appBarHeight -
                                headerCardHeight;
              
                            return Container(
                              width: Get.width,
                              constraints: BoxConstraints(
                                minHeight: minContentHeight > 0
                                    ? minContentHeight
                                    : 0,
                              ),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(10),
                                  topRight: Radius.circular(10),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Padding(
                                    padding: EdgeInsets.all(12),
                                    child: Text(
                                      "精选好物",
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    height: minContentHeight > 0
                                        ? minContentHeight - 12 - 16 - 12
                                        : null,
                                    child: WaterfallFlow.builder(
                                      padding: EdgeInsets.zero,
                                      shrinkWrap: true,
                                      physics: const NeverScrollableScrollPhysics(),
                                      itemCount: controller.state.goodsList.length,
                                      gridDelegate:
                                          const SliverWaterfallFlowDelegateWithFixedCrossAxisCount(
                                            crossAxisCount: 2,
                                            crossAxisSpacing: 5.0,
                                            mainAxisSpacing: 5.0,
                                          ),
                                      itemBuilder: (BuildContext context, int index) {
                                        return GoodsItem(
                                          item: controller.state.goodsList[index],
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ],
              ),
            );
          }
        ),
      ),
    );
  }

  /// ===== 头图卡片 =====
  Widget _buildLevelCard() {
    return Stack(
      children: [
        SizedBox(
          width: Get.width,
          child: Container(
            padding: EdgeInsets.only(top: 120, left: 16, right: 16, bottom: 16),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AspectRatio(
                  aspectRatio: 341 / 165,
                  child: GetBuilder<MemberController>(
                    builder: (controller) {
                      if (controller.state.levelList.isEmpty) {
                        return Center(child: CupertinoActivityIndicator());
                      }
                      return Swiper(
                        controller: controller.swiperController,

                        itemCount: controller.state.levelList.length,
                        onIndexChanged: controller.onIndexChanged,
                        itemBuilder: (BuildContext context, int index) {
                          var item = controller.state.levelList[index];
                          return Container(
                            padding: EdgeInsets.only(
                              top: 32,
                              left: 16,
                              bottom: 16,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              image: DecorationImage(
                                fit: BoxFit.fitWidth,
                                image: CachedNetworkImageProvider(
                                  item['image'] ?? '',
                                ),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,

                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      backgroundColor: Colors.grey,
                                      radius: 18,
                                      backgroundImage:
                                          CachedNetworkImageProvider(
                                            controller.state.userInfo['avatar'],
                                          ),
                                    ),
                                    SizedBox(width: 8),
                                    DefaultTextStyle(
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${controller.state.userInfo['nickname'] ?? ''}',
                                            style: TextStyle(fontSize: 16),
                                          ),
                                          SizedBox(height: 4),
                                          Text(
                                            '${item['name'] ?? ''}',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w400,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                // Spacer(),
                                // SizedBox(
                                //   height: 32,
                                //   width: 117,
                                //   child: ElevatedButton(
                                //     style: ElevatedButton.styleFrom(
                                //       backgroundColor: Colors.white,
                                //       elevation: 0,
                                //       shape: RoundedRectangleBorder(
                                //         borderRadius:
                                //             BorderRadiusGeometry.circular(20),
                                //       ),
                                //     ),
                                //     onPressed: () {
                                //       if (controller.levelIndex >= index) {
                                //         return;
                                //       }
                                //       EasyLoading.showToast("请联系管理员升级会员");
                                //       return;
                                //     },
                                //     child: Text(
                                //       controller.levelIndex >= index ? "已解锁" : "待解锁",
                                //       style: TextStyle(
                                //         color: fromCssColor(
                                //           item['color'] ?? '#000000',
                                //         ),
                                //       ),
                                //     ),
                                //   ),
                                // ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
                SizedBox(height: 16),
                // Builder(
                //   builder: (context) {
                //     if (controller.state.levelList.isEmpty) {
                //       return Center(child: CupertinoActivityIndicator());
                //     }
                //     return Text(
                //       "${controller.state.levelList[controller.state.currentIndex]['name']}专享会员特权",
                //       style: TextStyle(
                //         color: Colors.white,
                //         fontWeight: .w500,
                //         fontSize: 16,
                //       ),
                //     );
                //   },
                // ),
                Row(
                  children: [
                    Expanded(
                      child: Stack(
                        children: [
                          Container(
                            height: 86,
                            padding: EdgeInsets.only(left: 16, right: 16),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              color: Colors.white,
                            ),
                            child: Row(
                              children: [
                                Assets.images.member.icon3.image(
                                  width: 34,
                                  height: 34,
                                ),
                                SizedBox(width: 8),
                                Column(
                                  mainAxisAlignment: .center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "专属标志",
                                      style: TextStyle(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 13,
                                      ),
                                    ),

                                    Text(
                                      "基础特权大礼包",
                                      style: TextStyle(
                                        color: Color(0xff999999),

                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Positioned(
                            top: 0,
                            left: 0,
                            child: Container(
                              width: 52,
                              height: 16,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                gradient: LinearGradient(
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                  colors: [
                                    Color(0xFFEBBD8C),
                                    Color(0xFFF7D9B5),
                                  ],
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  "推荐特权",
                                  style: TextStyle(
                                    color: Color(0xff7D5121),
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        height: 86,
                        padding: EdgeInsets.only(left: 16, right: 16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color: Colors.white,
                        ),
                        child: Row(
                          children: [
                            Assets.images.member.icon3.image(
                              width: 34,
                              height: 34,
                            ),
                            SizedBox(width: 8),
                            Column(
                              mainAxisAlignment: .center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "敬请期待",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 13,
                                  ),
                                ),

                                Text(
                                  "会员权益更新中",
                                  style: TextStyle(
                                    color: Color(0xff999999),

                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class ArcLinePainter extends CustomPainter {
  final double curveHeight;
  final Color color;
  final double strokeWidth;

  /// 节点显示控制
  final bool leftNodeVisible;
  final bool centerNodeVisible;
  final bool rightNodeVisible;

  /// 圆点配置
  final double dotRadius;
  final double haloRadius;
  final double haloOpacity;

  /// 节点文字
  final List<String> nodeLabels;

  ArcLinePainter({
    required this.curveHeight,
    required this.color,
    this.strokeWidth = 2,
    this.leftNodeVisible = true,
    this.centerNodeVisible = true,
    this.rightNodeVisible = true,
    this.dotRadius = 4,
    this.haloRadius = 8,
    this.haloOpacity = 0.5,
    this.nodeLabels = const ['V2', 'V3（未达到）', 'V3'],
  }) : assert(nodeLabels.length == 3, 'nodeLabels must have exactly 3 items');

  @override
  void paint(Canvas canvas, Size size) {
    final centerY = size.height / 2;

    /// ===== 弧线 =====
    final linePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [color.withOpacity(0), color, color.withOpacity(0)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final path = Path()
      ..moveTo(0, centerY)
      ..quadraticBezierTo(
        size.width / 2,
        centerY - curveHeight,
        size.width,
        centerY,
      );

    canvas.drawPath(path, linePaint);

    /// ===== 贝塞尔点 =====
    final p0 = Offset(0, centerY);
    final p1 = Offset(size.width / 2, centerY - curveHeight);
    final p2 = Offset(size.width, centerY);

    Offset getPoint(double t) {
      final x =
          (1 - t) * (1 - t) * p0.dx + 2 * (1 - t) * t * p1.dx + t * t * p2.dx;
      final y =
          (1 - t) * (1 - t) * p0.dy + 2 * (1 - t) * t * p1.dy + t * t * p2.dy;
      return Offset(x, y);
    }

    final points = [
      getPoint(0.15), // 左节点
      getPoint(0.5), // 中节点
      getPoint(0.85), // 右节点
    ];

    /// ===== 圆点 + 文字 =====
    final visibilities = [leftNodeVisible, centerNodeVisible, rightNodeVisible];

    for (int i = 0; i < points.length; i++) {
      final point = points[i];
      final isVisible = visibilities[i];
      final isCenter = i == 1;

      if (!isVisible) continue; // 不显示跳过

      final opacity = _calcOpacity(point.dx, size.width);

      // 圆点（内 + 外）
      _drawDot(canvas, point, opacity);

      // 文字（全部在圆点正上方）
      _drawText(canvas, nodeLabels[i], point, opacity, isCenter: isCenter);
    }
  }

  /// ===== 画圆点 =====
  void _drawDot(Canvas canvas, Offset center, double opacity) {
    // 外圈
    canvas.drawCircle(
      center,
      haloRadius,
      Paint()..color = color.withOpacity(opacity * haloOpacity),
    );

    // 内圆
    canvas.drawCircle(
      center,
      dotRadius,
      Paint()..color = color.withOpacity(opacity),
    );
  }

  /// ===== 文字 =====
  void _drawText(
    Canvas canvas,
    String text,
    Offset point,
    double opacity, {
    required bool isCenter,
  }) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: isCenter ? 14 : 12,
          fontWeight: isCenter ? FontWeight.bold : FontWeight.normal,
          color: (isCenter ? color : Colors.grey).withOpacity(opacity),
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();

    // 垂直间距 = 外圆半径 + 4
    final verticalOffset = haloRadius + 4;

    textPainter.paint(
      canvas,
      Offset(
        point.dx - textPainter.width / 2, // 水平居中
        point.dy - verticalOffset - textPainter.height, // 正上方
      ),
    );
  }

  double _calcOpacity(double dx, double width) {
    final center = width / 2;
    final distance = (dx - center).abs();
    final maxDistance = center;
    return (1 - distance / maxDistance).clamp(0.0, 1.0);
  }

  @override
  bool shouldRepaint(covariant ArcLinePainter oldDelegate) {
    return oldDelegate.curveHeight != curveHeight ||
        oldDelegate.color != color ||
        oldDelegate.dotRadius != dotRadius ||
        oldDelegate.haloRadius != haloRadius ||
        oldDelegate.haloOpacity != haloOpacity ||
        oldDelegate.leftNodeVisible != leftNodeVisible ||
        oldDelegate.centerNodeVisible != centerNodeVisible ||
        oldDelegate.rightNodeVisible != rightNodeVisible ||
        oldDelegate.nodeLabels != nodeLabels;
  }
}
