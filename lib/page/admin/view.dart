import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/service/user_service.dart';
import 'package:live/page/admin/controller.dart';
import 'package:from_css_color/from_css_color.dart';
import 'package:live/page/mall/tabs/user/view.dart';
import 'package:cached_network_image/cached_network_image.dart';

class AdminView extends GetView<AdminController> {
  UserService userService = Get.find();
  @override
  Widget build(BuildContext context) {
    return GetBuilder<AdminController>(
      builder: (controller) {
        return Container(
          decoration: BoxDecoration(
            color: fromCssColor("#F5F5F5"),
            image: DecorationImage(
              image: AssetImage(Assets.images.admin.bg.path),
              fit: BoxFit.fitWidth,
              alignment: Alignment.topCenter,
            ),
          ),
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: Column(
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      SizedBox(height: 16),
                      SafeArea(
                        bottom: false,
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 23,
                              backgroundImage: CachedNetworkImageProvider(
                               userService.user.value.avatar ?? '',
                              ),
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: .start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        controller
                                                .state
                                                .userInfo['staff_name'] ??
                                            '',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: .w500,
                                        ),
                                      ),
                                      Spacer(),
                                      GestureDetector(
                                        onTap: () {
                                                Get.toNamed("${AppRouters.admin}/share");
                                        },
                                        child: Assets.images.admin.qrcode.image(
                                          width: 20,
                                          height: 20,
                                        ),
                                      ),
                                      SizedBox(width: 8),
                                      GestureDetector(
                                        onTap: () {
                                          controller.toStoreVerifyPoint();
                                        },
                                        child: Assets.images.admin.scan.image(
                                          width: 20,
                                          height: 20,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Row(
                                    children: [
                                      Text(
                                        controller.state.userInfo['phone'] ??
                                            '',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Color(0xff999999),
                                        ),
                                      ),
                                      SizedBox(width: 4),
                                      Container(
                                        decoration: BoxDecoration(
                                          color: fromCssColor("#FFE6D1"),
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                        ),
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 4,
                                          vertical: 0,
                                        ),

                                        child: Text(
                                          controller.state.userInfo['role_name'] ?? '',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: fromCssColor("#C66518"),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    userService.user.value.phone ?? '',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Color(0xff999999),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 16),
                      GridView.builder(
                        padding: EdgeInsets.zero,
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: controller.state.data.length,

                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          childAspectRatio: 1.8,
                          mainAxisSpacing: 0,
                          crossAxisSpacing: 0,
                        ),
                        itemBuilder: (context, index) {
                          var item = controller.state.data[index];
                          return Column(
                            children: [
                              Text(
                                "${item['value']}${item['key']}",
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: .w500,
                                ),
                              ),
                              Text(
                                "${item['title']}",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xff999999),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      // Row(
                      //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      //   children: [
                      //     Column(
                      //       children: [
                      //         Text(
                      //           "100",
                      //           style: TextStyle(
                      //             fontSize: 15,
                      //             fontWeight: .w500,
                      //           ),
                      //         ),
                      //         Text(
                      //           "兑换总订单",
                      //           style: TextStyle(
                      //             fontSize: 12,
                      //             color: Color(0xff999999),
                      //           ),
                      //         ),
                      //       ],
                      //     ),
                      //     Column(
                      //       children: [
                      //         Text(
                      //           "100",
                      //           style: TextStyle(
                      //             fontSize: 15,
                      //             fontWeight: .w500,
                      //           ),
                      //         ),
                      //         Text(
                      //           "兑换总订单",
                      //           style: TextStyle(
                      //             fontSize: 12,
                      //             color: Color(0xff999999),
                      //           ),
                      //         ),
                      //       ],
                      //     ),
                      //     Column(
                      //       children: [
                      //         Text(
                      //           "100",
                      //           style: TextStyle(
                      //             fontSize: 15,
                      //             fontWeight: .w500,
                      //           ),
                      //         ),
                      //         Text(
                      //           "兑换总订单",
                      //           style: TextStyle(
                      //             fontSize: 12,
                      //             color: Color(0xff999999),
                      //           ),
                      //         ),
                      //       ],
                      //     ),
                      //     Column(
                      //       children: [
                      //         Text(
                      //           "100",
                      //           style: TextStyle(
                      //             fontSize: 15,
                      //             fontWeight: .w500,
                      //           ),
                      //         ),
                      //         Text(
                      //           "兑换总订单",
                      //           style: TextStyle(
                      //             fontSize: 12,
                      //             color: Color(0xff999999),
                      //           ),
                      //         ),
                      //       ],
                      //     ),
                      //   ],
                      // ),
                      SizedBox(height: 16),
                      SizedBox(
                        height: 60,
                        child: ClipPath(
                          clipper: AdjustableBottomArcClipper(arcHeight: 20),
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 16),
                            color: Color(0xff2f2a25),
                            child: Row(
                              children: [
                                Text(
                                  "今日总销售额",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Color(0xffFCDABE),
                                    fontFamily: "YouSheBiaoTiHei",
                                  ),
                                ),
                                SizedBox(width: 4),
                                Container(
                                  width: 1,
                                  height: 12,
                                  color: Colors.grey,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  "${controller.state.todayPrice}元",
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: Color(0xffFCDABE),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16),

                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    width: Get.width,
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: .start,
                      children: [
                        Text(
                          "店铺管理",
                          style: TextStyle(
                            fontSize: 17,
                            color: Color(0xff000000),
                            fontWeight: .w500,
                          ),
                        ),
                        SizedBox(height: 8),
                        GridView(
                          padding: EdgeInsets.zero,
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 4,
                                childAspectRatio: 1.2,
                              ),
                          children: [
                            GestureDetector(
                              onTap: () {
                                Get.toNamed("${AppRouters.admin}/goods_list");
                              },
                              child: Column(
                                children: [
                                  Assets.images.admin.goods.image(
                                    width: 40,
                                    height: 40,
                                  ),
                                  Text("商品名称", style: TextStyle(fontSize: 12)),
                                ],
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                controller.toStoreVerifyPoint();
                                
                              },
                              child: Column(
                                children: [
                                  Assets.images.admin.hexiao.image(
                                    width: 40,
                                    height: 40,
                                  ),
                                  Text("扫码核销", style: TextStyle(fontSize: 12)),
                                ],
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                Get.toNamed("${AppRouters.admin}/share");
                              },
                              child: Column(
                                children: [
                                  Assets.images.admin.haibao.image(
                                    width: 40,
                                    height: 40,
                                  ),
                                  Text("我的推广海报", style: TextStyle(fontSize: 12)),
                                ],
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                Get.toNamed("${AppRouters.admin}/user");
                              },
                              child: Column(
                                children: [
                                  Assets.images.admin.user.image(
                                    width: 40,
                                    height: 40,
                                  ),
                                  Text("用户管理", style: TextStyle(fontSize: 12)),
                                ],
                              ),
                            ),
                            GestureDetector(
                              onTap: () => controller.toOrderList(),
                              child: Column(
                                children: [
                                  Assets.images.admin.hxdd.image(
                                    width: 40,
                                    height: 40,
                                  ),
                                  Text("核销订单", style: TextStyle(fontSize: 12)),
                                ],
                              ),
                            ),
                            GestureDetector(
                              onTap: () => controller.toJfOrderList(),
                              child: Column(
                                children: [
                                  Assets.images.admin.jfdd.image(
                                    width: 40,
                                    height: 40,
                                  ),
                                  Text("积分订单", style: TextStyle(fontSize: 12)),
                                ],
                              ),
                            ),
                            GestureDetector(
                              onTap: () => Get.back(),
                              child: Column(
                                children: [
                                  Assets.images.admin.exit.image(
                                    width: 40,
                                    height: 40,
                                  ),
                                  Text("退出", style: TextStyle(fontSize: 12)),
                                ],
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
          ),
        );
      },
    );
  }
}
