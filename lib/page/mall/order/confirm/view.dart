import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/wigets/checkbox.dart';
import 'package:live/router/app_routers.dart';
import 'package:from_css_color/from_css_color.dart';
import 'package:live/page/user/coupon/select/view.dart';
import 'package:live/page/mall/order/confirm/controller.dart';
import 'package:cached_network_image/cached_network_image.dart';

class OrderConfirmView extends GetView<OrderConfirmController> {
  const OrderConfirmView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xfff8f8f8),
      appBar: _buildAppBar(),
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              children: [
                //地址
                _buildAddress(),
                SizedBox(height: 12),
                //配送方式
                _buildDistributionMode(),
                SizedBox(height: 12),

                /// 购物车列表
                ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: 3,
                  padding: EdgeInsets.zero,
                  itemBuilder: (context, index) {
                    return _buildGoodsItem();
                  },
                ),
                //留言
                _buildComment(),
                //价格明细
                SizedBox(height: 12),
                _buildPriceDetail(context),
                SizedBox(height: 120),
              ],
            ),
          ),
          Positioned(bottom: 0, child: _buildConfirm()),
        ],
      ),
    );
  }

  Widget _buildConfirm() {
    return Container(
      width: Get.width,
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      color: Colors.white,
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Text(
              "￥300.00",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Color(0xffFF6700),
              ),
            ),
            Spacer(),
            SizedBox(
              height: 31,
              width: 90,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  elevation: 0,
                  backgroundColor: Color(0xffFF6700),
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () {
                  Get.toNamed(AppRouters.mall_order_pay);
                },
                child: Center(
                  child: Text("提交订单", style: TextStyle(color: Colors.white)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceDetail(BuildContext context) {
    return Container(
      width: Get.width,
      padding: EdgeInsets.all(12),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "价格明细",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
          ),
          Padding(
            padding: EdgeInsetsGeometry.symmetric(vertical: 10),
            child: Row(
              children: [
                Text("优惠劵"),
                Spacer(),
                GestureDetector(
                  onTap: () {
                    showAppBottomSheet(context, CouponSelectView());
                  },
                  child: Text("请选择", style: TextStyle(color: Colors.grey)),
                ),
                ImageIcon(
                  AssetImage(Assets.images.common.right.path),
                  size: 18,
                  color: Colors.grey,
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsetsGeometry.symmetric(vertical: 10),
            child: Row(
              children: [
                Text("商品总价"),
                Spacer(),
                Text("￥", style: TextStyle(fontSize: 16)),
                Text(
                  "300.00",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsetsGeometry.symmetric(vertical: 10),
            child: Row(
              children: [
                Text("配送费"),
                Spacer(),
                Text(
                  "￥300.00",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsetsGeometry.symmetric(vertical: 10),
            child: Row(
              children: [
                Text("优惠劵抵扣"),
                Spacer(),
                Text(
                  "￥300.00",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Color(0xffFF6700),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  ///留言
  Widget _buildComment() {
    return Container(
      padding: EdgeInsets.all(12),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("留言", style: TextStyle(fontSize: 16)),
          SizedBox(height: 12),
          Container(
            height: 94,
            padding: EdgeInsets.all(5),
            decoration: BoxDecoration(
              borderRadius: BorderRadiusGeometry.circular(4),
              border: Border.all(color: Color(0xffF1F1F1)),
            ),
            child: TextField(
              maxLines: 10,
              decoration: InputDecoration(
                isCollapsed: false,
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                hintText: "请输入留言",
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoodsItem() {
    return Container(
      height: 110,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),

      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Container(
            clipBehavior: Clip.hardEdge,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
            child: CachedNetworkImage(
              imageUrl: "https://picsum.photos/200/300.jpg",
              fit: BoxFit.cover,
              width: 80,
              height: 80,
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 4),
                Text(
                  "头戴式耳机/头戴式耳机",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 4),
                Text("规格：黑色", style: TextStyle(color: Colors.grey)),
                Spacer(),
                Row(
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: "¥"),
                          TextSpan(
                            text: "17",
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 20,
                            ),
                          ),
                          TextSpan(text: ".00"),
                        ],
                      ),
                      style: TextStyle(color: fromCssColor("#F15D39")),
                    ),
                    Spacer(),
                    Image.asset(
                      Assets.images.common.minus.path,
                      width: 16,
                      height: 16,
                    ),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        "1",
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 16,
                        ),
                      ),
                    ),

                    Image.asset(
                      Assets.images.common.add.path,
                      width: 16,
                      height: 16,
                    ),
                  ],
                ),
                SizedBox(height: 4),
              ],
            ),
          ),
        ],
      ),
    );
  }

  ///配送方式
  Widget _buildDistributionMode() {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.all(12),
      child: Row(
        children: [
          Image.asset(Assets.images.order.shop.path, width: 24, height: 24),
          SizedBox(width: 6),
          Text("商城配送", style: TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  /// 地址设置
  Widget _buildAddress() {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.all(12),
      child: Row(
        children: [
          Image.asset(Assets.images.common.local.path, width: 24, height: 24),
          SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        "湖南省长沙市岳麓区梅溪湖步步高鑫天气",
                        style: TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ),

                    Text("修改", style: TextStyle(color: Color(0xffFF6700))),
                    ImageIcon(
                      AssetImage(Assets.images.common.right.path),
                      size: 18,
                      color: Color(0xffFF6700),
                    ),
                  ],
                ),
                Text(
                  "张三 12029282938",
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text("提交订单", style: TextStyle(color: Colors.black)),
      centerTitle: true,
      backgroundColor: Colors.white,
      elevation: 0,
      shadowColor: Colors.transparent,
      iconTheme: IconThemeData(color: Colors.black),
    );
  }
}
