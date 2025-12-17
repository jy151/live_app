import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/wigets/fade_header_scaffold.dart';

import 'controller.dart';

class NewUserView extends GetView<NewUserController> {
  @override
  Widget build(BuildContext context) {
    return FadeHeaderScaffold(
      title: '新人专享',
      headerHeight: 226,
      appBarInitialColor: Colors.transparent,
      appBarCollapsedColor: Colors.white,
      leadingInitialColor: Colors.white,
      leadingCollapsedColor: Colors.black,
      titleInitialColor: Colors.white,
      titleCollapsedColor: Colors.black,
      header: Stack(
        children: [
          Image.asset(
            Assets.images.newUser.bg.path,
            fit: BoxFit.fitWidth,
            height: 300,
            width: Get.width,
          ),
          Positioned(
            top: 10,
            right: 16,
            child: SafeArea(
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  borderRadius: BorderRadiusGeometry.circular(100),
                  color: Colors.white.withOpacity(0.3),
                ),
                child: Center(child: Text("规则", style: TextStyle(color: Colors.white))),
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [_buildCouponItem(), _buildGoodsItem()]),
      ),
    );
  }

  /// 构建优惠券
  Widget _buildCouponItem() {
    return DefaultTextStyle(
      style: TextStyle(color: Colors.white),
      child: Container(
        margin: EdgeInsets.only(bottom: 12),
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),

        decoration: BoxDecoration(
          color: Color(0xffFF9A6E),
          borderRadius: BorderRadiusGeometry.circular(10),
        ),
        width: Get.width,

        child: Row(
          children: [
            Column(
              children: [
                Text("新人劵", style: TextStyle(fontSize: 16)),
                Text("70元", style: TextStyle(fontSize: 40)),
                Text("无门槛", style: TextStyle(fontSize: 16)),
              ],
            ),
            Row(
              children: [
                SizedBox(width: 12),
                Container(height: 56, width: 1, color: Colors.white),
                SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "商品无门槛70元劵",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text("2025.02.31至2025.04.31"),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGoodsItem() {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Color(0xffFF9A6E), width: 1),
        borderRadius: BorderRadiusGeometry.circular(10),
      ),
      child: Row(
        children: [
          Container(
            height: 104,
            width: 104,
            decoration: BoxDecoration(
              borderRadius: BorderRadiusGeometry.circular(10),
              image: DecorationImage(
                fit: BoxFit.fill,
                image: CachedNetworkImageProvider(
                  "https://picsum.photos/300/200?random=2",
                ),
              ),
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: SizedBox(
              height: 104,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "望驼有机全脂驼粉驼有机全脂驼粉驼有机全脂驼粉",
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),

                  Text(
                    "已有300人领取",
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  Spacer(),
                  Align(
                    alignment: Alignment.bottomRight,
                    child: SizedBox(
                      height: 26,
                      width: 70,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadiusGeometry.circular(12),
                          ),
                          elevation: 0,
                          backgroundColor: Color(0xffFF7100),
                        ),
                        onPressed: () {},
                        child: Text("立即领取"),
                      ),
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
}
