import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/page/mall/goods/detail/controller.dart';
import 'package:live/page/mall/goods/sku/view.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/wigets/goods.dart';
import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';

class GoodsDetailView extends GetView<GoodsDetailController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xfff8f8f8),
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              children: [
                _buildGoodsBaseInfo(),
                SizedBox(height: 6),
                _buildComment(),
                SizedBox(height: 6),
                _buildGoodsIntroduce(),
              ],
            ),
          ),
          Positioned(
            bottom: 0,
            child: Container(
              width: Get.width,
              color: Colors.white,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12,vertical: 16),
                  child: Row(
                    children: [
                      Column(
                        children: [
                          Image.asset(
                            Assets.images.goodsDetail.customerService.path,
                            width: 32,
                            height: 32,
                          ),
                          Text("客服", style: TextStyle(fontSize: 10)),
                        ],
                      ),
                      SizedBox(width: 32),
                      Column(
                        children: [
                          Image.asset(
                            Assets.images.goodsDetail.cart.path,
                            width: 32,
                            height: 32,
                          ),
                          Text("购物车", style: TextStyle(fontSize: 10)),
                        ],
                      ),
                      Spacer(),
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(32),
                                bottomLeft: Radius.circular(32),
                              ),
                              color: Color(0xffff7100),
                            ),
                            child: Center(
                              child: Text(
                                "加入购物车",
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () async {

                             await showMaterialModalBottomSheet(
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadiusGeometry.only(
                                    topRight: Radius.circular(20),
                                    topLeft: Radius.circular(20),
                                  )),
                                  context: context,builder: (context)=>SkuView());
                             //进入订单确认页面
                              Get.toNamed(AppRouters.mall_order_confirm);

                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 32,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.only(
                                  topRight: Radius.circular(10),
                                  bottomRight: Radius.circular(10),
                                ),
                                color: Color(0xffff3366),
                              ),
                              child: Center(
                                child: Text(
                                  "立即购买",
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoodsIntroduce() {
    return Column(
      children: [
        Container(
          width: Get.width,
          padding: EdgeInsets.all(12),
          color: Colors.white,
          child: Text(
            "宝贝详情",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
        ListView.builder(
          padding: EdgeInsets.zero,
          itemCount: 5,
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          itemBuilder: (context, index) => CachedNetworkImage(
            fit: BoxFit.fitWidth,
            imageUrl: "https://picsum.photos/400/400?random=1",
          ),
        ),
      ],
    );
  }

  /// 构建列表
  Widget _buildComment() {
    return Container(
      width: Get.width,
      padding: EdgeInsets.all(12),
      color: Colors.white,
      child: Column(
        children: [
          Row(
            children: [
              Text(
                "评价（1202）",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              Spacer(),
              Text("查看全部", style: TextStyle(fontSize: 12, color: Colors.grey)),
              ImageIcon(
                AssetImage(Assets.images.common.right.path),
                size: 12,
                color: Colors.grey,
              ),
            ],
          ),
          SizedBox(height: 12),
          ListView.builder(
            itemCount: 2,
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemBuilder: (context, index) => Column(
              children: [
                Row(
                  children: [
                    CircleAvatar(backgroundColor: Colors.grey, radius: 10),
                    SizedBox(width: 8),
                    Text("匿名评价", style: TextStyle(fontWeight: FontWeight.w500)),
                  ],
                ),

                ///评论
                SizedBox(height: 5),
                Row(
                  children: [
                    Expanded(
                      child: Text("我是好评我是好评我是好评我是好评我是好评我是好评我是好评我是好评我是好评"),
                    ),
                    SizedBox(width: 5),
                    Container(
                      width: 78,
                      height: 78,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadiusDirectional.circular(5),
                        image: DecorationImage(
                          image: CachedNetworkImageProvider(
                            "https://picsum.photos/300/300?random=1",
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 5),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 商品基础信息
  Widget _buildGoodsBaseInfo() {
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          Stack(
            children: [
              AspectRatio(
                aspectRatio: 1,
                child: CachedNetworkImage(
                  imageUrl: "https://picsum.photos/400/400?random=1",
                  fit: BoxFit.fill,
                ),
              ),
              Positioned.fill(
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: () => Get.back(),
                            child: Image.asset(
                              Assets.images.goodsDetail.back.path,
                              width: 24,
                              height: 24,
                            ),
                          ),
                          Spacer(),
                          Image.asset(
                            Assets.images.goodsDetail.share.path,
                            width: 24,
                            height: 24,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          Container(
            height: 64,
            color: Color(0xffFF191D),
            padding: EdgeInsets.symmetric(vertical: 8, horizontal: 22),
            child: DefaultTextStyle(
              style: TextStyle(color: Colors.white),
              child: Column(
                children: [
                  Row(
                    children: [
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(text: "￥"),
                            TextSpan(
                              text: "200.00",
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Spacer(),
                      Text("已售：10万+", style: TextStyle(fontSize: 12)),
                    ],
                  ),
                  Spacer(),
                  Row(
                    children: [
                      Text("¥2032"),
                      Text("原价", style: TextStyle(fontSize: 12)),
                      Spacer(),
                      Image.asset(
                        Assets.images.common.right.path,
                        width: 14,
                        height: 14,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          ///名称和SKU
          SizedBox(height: 12),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12),
            width: Get.width,
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    image: DecorationImage(
                      image: CachedNetworkImageProvider(
                        "https://picsum.photos/400/400?random=1",
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 10),
                Column(
                  children: [
                    Text("8款", style: TextStyle(fontSize: 12)),
                    Text("可选", style: TextStyle(fontSize: 12)),
                  ],
                ),
                SizedBox(width: 10),
                Expanded(
                  child: SizedBox(
                    height: 46,
                    child: ListView.builder(
                      itemCount: 10,
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.zero,
                      itemBuilder: (context, index) => Container(
                        width: 46,
                        height: 46,
                        margin: EdgeInsets.only(left: 10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(6),
                          image: DecorationImage(
                            image: CachedNetworkImageProvider(
                              "https://picsum.photos/400/400?random=1",
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              "望驼有机全脂驼粉营养健康 有机全脂驼乳粉 选用生驼乳 有机牧场 有机奶源 官方正品",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
            ),
          ),
          SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                GoodsTag(),
                SizedBox(width: 8),
                GoodsTag(),
                Spacer(),
                Text(
                  "库存：10万+",
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
          SizedBox(height: 10),
        ],
      ),
    );
  }
}
