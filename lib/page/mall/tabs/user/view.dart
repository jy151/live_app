import 'controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/service/auth_service.dart';
import 'package:from_css_color/from_css_color.dart';

class UserView extends GetView<UserController> {
  UserView({super.key});
  @override
  final UserController controller = Get.put(UserController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            _baseUserInfo(controller),

            SizedBox(height: 16),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  SizedBox(height: 16),

                  /// 订单菜单
                  _orderStatusList(),

                  Obx(() {
                    var user = controller.userService.user.value;
                    if (user.belongStoreId == null || user.belongStoreId == 0) {
                      return SizedBox.shrink();
                    }
                    return Column(
                      children: [
                        SizedBox(height: 16),
                        GestureDetector(
                          onTap: () => controller.toPoints(),
                          child: GestureDetector(
                            child: AspectRatio(
                              aspectRatio: 350 / 60,
                              child: Container(
                                decoration: BoxDecoration(
                                  image: DecorationImage(
                                    image: Assets.images.user.jfsc.provider(),
                                    fit: BoxFit.fill,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  }),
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
                                onTap: () {
                                  Get.toNamed(AppRouters.mall_sale_todo);
                                },
                              ),
                              _buildMenuItem(
                                iconPath: Assets.images.user.item7.path,
                                title: "领劵中心",
                                onTap: () {
                                  Get.toNamed(AppRouters.user_coupon_center);
                                },
                              ),
                              _buildMenuItem( 
                                iconPath: Assets.images.user.item8.path,
                                title: "售后/退款",
                                onTap: () {
                                  Get.toNamed(AppRouters.mall_order_after_sale);
                                },
                              ),
                              _buildMenuItem( 
                                iconPath: Assets.images.user.fd.path,
                                title: "福袋统计",
                                onTap: () {
                                  Get.toNamed(AppRouters.user_lucky_list);
                                },
                              ),
                              _buildMenuItem( 
                                iconPath: Assets.images.user.redBag.path,
                                title: "直播红包",
                                onTap: () {
                                  Get.toNamed(AppRouters.user_red_bag_list);
                                },
                              ), 
                              _buildMenuItem(  
                                iconPath: Assets.images.user. jfmx.path,
                                title: "积分明细",
                                onTap: () {
                                  Get.toNamed("${AppRouters.mall_sale_points}/detail");
                                },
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
                                onTap: () =>
                                    Get.toNamed(AppRouters.setting_store_phone),
                              ),
                            
                              _buildMenuItem(
                                iconPath: Assets.images.user.item11.path,
                                title: "平台电话",
                                onTap: () => Get.toNamed(
                                  AppRouters.setting_platform_phone,
                                ),
                              ),
                                Obx(
                                (){
                                  if(controller.userService.user.value.is_store != 1) {
                                    return SizedBox.shrink();
                                  }
                                  return _buildMenuItem(
                                  iconPath: Assets.images.user.item11.path,
                                  title: "门店管理",
                                  onTap: () {
                                    Get.toNamed(AppRouters.admin);
                                  },
                                );}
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

  /// 基础用户信息
  Widget _baseUserInfo(UserController controller) {
    final AuthService authService = Get.find();

    return ClipPath(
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
                      Obx(() {
                        if (!authService.isLogin.value) {
                          return Container(
                            height: 54,
                            width: 54,
                            decoration: BoxDecoration(
                              image: DecorationImage(
                                image: Assets.images.common.def.provider(),
                                fit: BoxFit.cover,
                              ),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                          );
                        }
                        return Container(
                          height: 54,
                          width: 54,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            image: DecorationImage(
                              image: NetworkImage(
                                controller.userService.user.value.avatar ?? "",
                              ),
                              fit: BoxFit.cover,
                            ),
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                        );
                      }),
                      Obx(() {
                        if (!authService.isLogin.value) {
                          return GestureDetector(
                            onTap: () => Get.toNamed(AppRouters.auth_login),
                            child: Padding(
                              padding: const EdgeInsets.only(left: 16),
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
                        return Obx(() {
                          var user = controller.userService.user.value;
                          return Padding(
                            padding: const EdgeInsets.only(left: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height: 16),
                                Text(
                                  user.nickname ?? "暂无昵称",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    SizedBox(height: 8),
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      children: [
                                        Text(
                                          user.phone ?? "暂无手机号",
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 14,
                                          ),
                                        ),
                                        SizedBox(width: 8),
                                        GestureDetector(
                                          onTap: () {
                                            Get.toNamed(
                                              AppRouters.user_bind_phone,
                                            );
                                          },
                                          child: Image.asset(
                                            Assets.images.common.edit.path,
                                            width: 14,
                                            height: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      "ID ${user.uid?.toString() ?? "暂无ID"}",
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
                        });
                      }),
                    ],
                  ),
                  SizedBox(height: 16),
                  Obx(() {
                    var user = controller.userService.user.value;
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        GestureDetector(
                          onTap: () => Get.toNamed(AppRouters.user_balance),
                          child: Column(
                            children: [
                              Text(
                                "${user.nowMoney ?? 0}",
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
                        ),
                        GestureDetector(
                          onTap: ()=>Get.toNamed(AppRouters.user_coupon_center),
                          child: Column(
                            children: [
                              Text(
                                "${user.couponNum ?? 0}",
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
                        ),
                        GestureDetector(
                          onTap: () => Get.toNamed(AppRouters.mall_goods_visit),
                          child: Column(
                            children: [
                              Text(  
                                  "${controller.state.visitNum}",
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
                        ),
                        GestureDetector(
                          onTap: () => Get.toNamed(AppRouters.mall_sale_todo),
                          child: Column(
                            children: [
                              Text(
                                "${user.integral ?? 0}",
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
                        ),
                      ],
                    );
                  }),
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
                          image: AssetImage(Assets.images.user.vipBg.path),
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
                              fontFamily: 'YouSheBiaoTiHei',
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            child: VerticalDivider(
                              width: 30,
                              color: fromCssColor("#FCDABE"),
                            ),
                          ),

                          Text(
                            "会员中心 查看会员权益 ",
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              
                              color: fromCssColor("#FCDABE")),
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
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text("查看详情", style: TextStyle(fontSize: 12)),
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
                  // Image.asset(
                  //   Assets.images.user.qrCode.path,
                  //   width: 24,
                  //   height: 24,
                  // ),
                  // SizedBox(width: 16),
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
                  GestureDetector(
                    onTap: () {
                      Get.toNamed(AppRouters.setting_message);
                    },
                    child: Image.asset(
                      Assets.images.user.messageNotif.path,
                      width: 24,
                      height: 24,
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

  /// 收发货状态列表
  Widget _orderStatusList() {
    return DefaultTextStyle(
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
              count: controller.state.unpaidCount,
              onTap: () {
                Get.toNamed(
                  AppRouters.mall_order_history,
                  arguments: {'status': 0},
                );
              },
            ),
            _buildOrderMenuItem(
              iconPath: Assets.images.user.toBeShipp.path,
              title: "待发货",
              count: controller.state.unshippedCount,
              onTap: () {
                Get.toNamed(
                  AppRouters.mall_order_history,
                  arguments: {'status': 1}, 
                );
              },
            ),
            _buildOrderMenuItem(
              iconPath: Assets.images.user.writeOff.path,
              title: "待收货/核销",
              count: controller.state.receivedCount,
              onTap: () {
                Get.toNamed(
                  AppRouters.mall_order_history,
                  arguments: {'status': 10},
                );
              },
            ),
            _buildOrderMenuItem(
              iconPath: Assets.images.user.evaluate.path,
              title: "待评价",
              count: controller.state.evaluatedCount,
              onTap: () {
                Get.toNamed(
                  AppRouters.mall_order_history,
                  arguments: {'status': 3},
                );
              },
            ),
            _buildOrderMenuItem(
              iconPath: Assets.images.user.refund.path,
              title: "售后/退款",
              count: controller.state.refundingCount,
              onTap: () {
                Get.toNamed(AppRouters.mall_order_after_sale);
              },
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
    required String count,
  }) {
    return Stack(
      children: [
        GestureDetector(
          onTap: () => onTap?.call(),
          child: Column(
            children: [
              Image.asset(iconPath, width: 24, height: 24),
              SizedBox(height: 2),
              Text(title),
            ],
          ),
        ),
        Builder(
          builder: (context) {
            if(count == '0') {
              return SizedBox.shrink();
            }
            return Positioned(
              top: 1,
              right: 1,
              child: Container(
                height: 12,
                width: 12,
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(child: Text(count, style: TextStyle(fontSize: 10, color: Colors.white))),
              ),
            );
          }
        ),
      ],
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
