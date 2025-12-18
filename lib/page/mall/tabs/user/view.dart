import 'controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/router/app_routers.dart';
import 'package:from_css_color/from_css_color.dart';

class UserView extends GetView<UserController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            ClipPath(
              clipper: AdjustableBottomArcClipper(arcHeight: 20),
              child: Stack(
                children: [
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage(Assets.images.user.infoBg.path),
                        fit: BoxFit.cover,
                      ),
                    ),
                    child: SafeArea(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Container(
                                height: 54,
                                width: 54,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 2,
                                  ),
                                ),
                              ),
                              Builder(
                                builder: (context) {
                                  if (true) {
                                    return GestureDetector(
                                      onTap: () =>
                                          Get.toNamed(AppRouters.auth_login),
                                      child: Padding(
                                        padding: const EdgeInsets.only(
                                          left: 16,
                                        ),
                                        child: Text(
                                          "未登录",
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    );
                                  }
                                  return Padding(
                                    padding: const EdgeInsets.only(left: 16),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        SizedBox(height: 16),
                                        Text(
                                          "Sooyaa",
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),

                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          children: [
                                            SizedBox(height: 8),
                                            Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                              children: [
                                                Text(
                                                  "156****8888",
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 14,
                                                  ),
                                                ),
                                                SizedBox(width: 8),
                                                GestureDetector(
                                                  onTap: () {
                                                    Get.toNamed(
                                                      AppRouters
                                                          .user_bind_phone,
                                                    );
                                                  },
                                                  child: Image.asset(
                                                    Assets
                                                        .images
                                                        .common
                                                        .edit
                                                        .path,
                                                    width: 14,
                                                    height: 14,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Text(
                                              "ID 292982",
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 14,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                          SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              Column(
                                children: [
                                  Text(
                                    "0",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    "余额",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                children: [
                                  Text(
                                    "0",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    "优惠券",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                children: [
                                  Text(
                                    "0",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    "浏览记录",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                children: [
                                  Text(
                                    "0",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    "积分",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          SizedBox(height: 75),
                        ],
                      ),
                    ),
                  ),

                  /// Vip按钮
                  Positioned.fill(
                    bottom: 0,
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: GestureDetector(
                        onTap: () => Get.toNamed(AppRouters.user_member),
                        child: AspectRatio(
                          aspectRatio: 350 / 62,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              height: 30,
                              decoration: BoxDecoration(
                                image: DecorationImage(
                                  image: AssetImage(
                                    Assets.images.user.vipBg.path,
                                  ),
                                  fit: BoxFit.cover,
                                ),
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(16),
                                  topRight: Radius.circular(16),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    "VIP",
                                    style: TextStyle(
                                      color: fromCssColor("#FCDABE"),
                                      fontSize: 24,
                                      fontWeight: FontWeight.normal,
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 20,
                                    ),
                                    child: VerticalDivider(
                                      width: 30,
                                      color: fromCssColor("#FCDABE"),
                                    ),
                                  ),

                                  Text(
                                    "会员中心 查看会员权益 ",
                                    style: TextStyle(
                                      color: fromCssColor("#FCDABE"),
                                    ),
                                  ),
                                  Spacer(),
                                  Container(
                                    height: 24,
                                    width: 80,
                                    decoration: BoxDecoration(
                                      color: fromCssColor("#FCDABE"),
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          "查看详情",
                                          style: TextStyle(fontSize: 12),
                                        ),
                                        SizedBox(width: 4),
                                        Icon(Icons.arrow_forward_ios, size: 8),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  ///顶部设置按钮
                  Positioned(
                    top: 16,
                    right: 16,
                    child: SafeArea(
                      child: Row(
                        children: [
                          Image.asset(
                            Assets.images.user.qrCode.path,
                            width: 24,
                            height: 24,
                          ),
                          SizedBox(width: 16),
                          GestureDetector(
                            onTap: () {
                              Get.toNamed(AppRouters.setting);
                            },
                            child: Image.asset(
                              Assets.images.user.setting.path,
                              width: 24,
                              height: 24,
                            ),
                          ),
                          SizedBox(width: 16),
                          Image.asset(
                            Assets.images.user.messageNotif.path,
                            width: 24,
                            height: 24,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            /// 订单菜单
            SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  DefaultTextStyle(
                    style: TextStyle(fontSize: 12, color: Colors.black),
                    child: Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildOrderMenuItem(
                            iconPath: Assets.images.user.pendingPayment.path,
                            title: "待付款",
                            onTap: () {
                              Get.toNamed(AppRouters.mall_order_history);
                            },
                          ),
                          _buildOrderMenuItem(
                            iconPath: Assets.images.user.toBeShipp.path,
                            title: "待发货",
                            onTap: () {
                              Get.toNamed(AppRouters.mall_order_history);
                            },
                          ),
                          _buildOrderMenuItem(
                            iconPath: Assets.images.user.writeOff.path,
                            title: "待收货/核销",
                            onTap: () {
                              Get.toNamed(AppRouters.mall_order_history);
                            },
                          ),
                          _buildOrderMenuItem(
                            iconPath: Assets.images.user.evaluate.path,
                            title: "待评价",
                            onTap: () {
                              Get.toNamed(AppRouters.mall_order_history);
                            },
                          ),
                          _buildOrderMenuItem(
                            iconPath: Assets.images.user.refund.path,
                            title: "售后/退款",
                            onTap: () {
                              Get.toNamed(AppRouters.mall_order_history);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 16),
                  AspectRatio(
                    aspectRatio: 350 / 60,
                    child: Container(
                      decoration: BoxDecoration(
                        image: DecorationImage(
                          image: Assets.images.user.pointsBg.provider(),
                          fit: BoxFit.fill,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          "积分商城",
                          style: TextStyle(color: Colors.white, fontSize: 32),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 16),
                  Container(
                    width: MediaQuery.of(context).size.width,
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 16),
                        Text(
                          "我的服务",
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 16),
                        DefaultTextStyle(
                          style: TextStyle(fontSize: 11, color: Colors.black),
                          child: GridView(
                            shrinkWrap: true,
                            padding: EdgeInsets.zero,
                            physics: NeverScrollableScrollPhysics(),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 4,
                                  crossAxisSpacing: 0,
                                  mainAxisSpacing: 1,
                                  childAspectRatio: 1.2,
                                  mainAxisExtent: 65,
                                ),
                            children: [
                              _buildMenuItem(
                                iconPath: Assets.images.user.item1.path,
                                title: "我的关注",
                                onTap: () {
                                  Get.toNamed(AppRouters.live_follow);
                                },
                              ),
                              _buildMenuItem(
                                iconPath: Assets.images.user.item2.path,
                                title: "意见反馈",
                                onTap: () {
                                  Get.toNamed(AppRouters.setting_comments);
                                },
                              ),
                              _buildMenuItem(
                                iconPath: Assets.images.user.item3.path,
                                title: "地址管理",
                                onTap: () {
                                  Get.toNamed(AppRouters.user_address);
                                },
                              ),
                              _buildMenuItem(
                                iconPath: Assets.images.user.item4.path,
                                title: "我的余额",
                                onTap: () {
                                  Get.toNamed(AppRouters.user_balance);
                                },
                              ),
                              _buildMenuItem(
                                iconPath: Assets.images.user.item5.path,
                                title: "新人专享",
                                onTap: () {
                                  Get.toNamed(AppRouters.user_new_user);
                                },
                              ),
                              _buildMenuItem(
                                iconPath: Assets.images.user.item6.path,
                                title: "任务大厅",
                              ),
                              _buildMenuItem(
                                iconPath: Assets.images.user.item7.path,
                                title: "领劵中心",
                              ),
                              _buildMenuItem(
                                iconPath: Assets.images.user.item8.path,
                                title: "售后/退款",
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 16),
                  Container(
                    width: MediaQuery.of(context).size.width,
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 16),
                        Text(
                          "更多推荐",
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 16),
                        DefaultTextStyle(
                          style: TextStyle(fontSize: 11, color: Colors.black),
                          child: GridView(
                            shrinkWrap: true,
                            padding: EdgeInsets.zero,
                            physics: NeverScrollableScrollPhysics(),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 4,
                                  crossAxisSpacing: 0,
                                  mainAxisSpacing: 1,
                                  childAspectRatio: 1.2,
                                  mainAxisExtent: 60,
                                ),
                            children: [
                              _buildMenuItem(
                                iconPath: Assets.images.user.item9.path,
                                title: "我的优惠券",
                                onTap: () {
                                  Get.toNamed(AppRouters.user_coupon);
                                },
                              ),
                              _buildMenuItem(
                                iconPath: Assets.images.user.item10.path,
                                title: "门店电话",
                              ),
                              _buildMenuItem(
                                iconPath: Assets.images.user.item11.path,
                                title: "门店管理",
                              ),
                              _buildMenuItem(
                                iconPath: Assets.images.user.item11.path,
                                title: "平台电话",
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderMenuItem({
    required String iconPath,
    required String title,
    Function()? onTap,
  }) {
    return GestureDetector(
      onTap: () => onTap?.call(),
      child: Column(
        children: [
          Image.asset(iconPath, width: 24, height: 24),
          SizedBox(height: 2),
          Text(title),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required String iconPath,
    required String title,
    Function()? onTap,
  }) {
    return GestureDetector(
      onTap: () => onTap?.call(),
      child: Container(
        color: Colors.transparent,
        child: Column(
          children: [
            Image.asset(iconPath, width: 24, height: 24),
            SizedBox(height: 2),
            Text(title),
          ],
        ),
      ),
    );
  }
}

class AdjustableBottomArcClipper extends CustomClipper<Path> {
  final double arcHeight; // 弧线向下凸出的高度

  AdjustableBottomArcClipper({this.arcHeight = 40});

  @override
  Path getClip(Size size) {
    Path path = Path()
      ..lineTo(0, size.height - arcHeight)
      ..quadraticBezierTo(
        size.width / 2,
        size.height + arcHeight, // 控制点，让弧线凸出 arcHeight
        size.width,
        size.height - arcHeight,
      )
      ..lineTo(size.width, 0)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
