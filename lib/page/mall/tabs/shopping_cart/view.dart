import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/wigets/checkbox.dart';
import 'package:from_css_color/from_css_color.dart';
import 'package:waterfall_flow/waterfall_flow.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:live/page/mall/tabs/shopping_cart/controller.dart';

class ShoppingCartView extends GetView<ShoppingCartController> {
  const ShoppingCartView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xffF8F8F8),
      body: Stack(
        children: [
          Column(
            children: [
              _buildAppBar(),
              SizedBox(height: 12),
              Expanded(
                child: SmartRefresher(
                  controller: controller.state.refreshController,
                  enablePullDown: true,
                  enablePullUp: false,
                  onRefresh: () => controller.onRefresh(),
                  onLoading: () => controller.onLoading(),
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        /// 购物车列表
                        _buildValidList(),

                        ///失效商品
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Column(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                  child: Row(
                                    children: [
                                      Text("失效商品 (1)"),
                                      Spacer(),
                                      Text(
                                        "一键清空",
                                        style: TextStyle(
                                          color: fromCssColor("#F15D39"),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Divider(height: 1),
                                _buildInvalidList(),
                              ],
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: _buildDivider(),
                        ),
                        //商品列表
                        _buildGoodsList(),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 商品列表
  Widget _buildGoodsList() {
    return GetBuilder<ShoppingCartController>(
      builder: (controller) {
        return WaterfallFlow.builder(
          //cacheExtent: 0.0,
          padding: EdgeInsets.zero,
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          itemCount: 10,
          gridDelegate: SliverWaterfallFlowDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 5.0,
            mainAxisSpacing: 5.0,
          ),
          itemBuilder: (BuildContext context, int index) {
            return Stack(
              children: [
                Container(
                  padding: EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.all(Radius.circular(9)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        clipBehavior: Clip.hardEdge,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.all(Radius.circular(9)),
                        ),
                        child: CachedNetworkImage(
                          imageUrl: index % 2 == 0
                              ? "https://picsum.photos/100/100?random=1"
                              : "https://picsum.photos/200/300.jpg",
                          fit: BoxFit.fitWidth,
                        ),
                      ),
                      SizedBox(height: 2),
                      Container(
                        padding: EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.all(Radius.circular(2)),
                          color: fromCssColor("#59CE32"),
                        ),
                        child: Text(
                          "新品",
                          style: TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      ),
                      SizedBox(height: 2),

                      Text(
                        "韩国X-5夹心巧克力代餐能量棒原味144g糖果送123123123123123",
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 16),
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: fromCssColor("#FFEEE4"),
                              borderRadius: BorderRadius.all(
                                Radius.circular(2),
                              ),
                            ),
                            child: Text(
                              "热卖单品",
                              style: TextStyle(
                                fontSize: 10,
                                color: fromCssColor("#F77924"),
                              ),
                            ),
                          ),
                          SizedBox(width: 4),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: fromCssColor("#FFEEE4"),
                              borderRadius: BorderRadius.all(
                                Radius.circular(2),
                              ),
                            ),
                            child: Text(
                              "热卖单品",
                              style: TextStyle(
                                fontSize: 10,
                                color: fromCssColor("#F77924"),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(text: "折后价"),
                            TextSpan(
                              text: "¥ 17.55",
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 20,
                              ),
                            ),
                          ],
                        ),
                        style: TextStyle(color: fromCssColor("#F15D39")),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  bottom: 8,
                  right: 9,
                  child: Image.asset(
                    Assets.images.common.car.path,
                    width: 28,
                    height: 28,
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  /// 失效列表
  Widget _buildInvalidList() {
    return ListView.builder(
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: 10,
      itemBuilder: (context, index) => Container(
        height: 110,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),

        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            SizedBox(width: 10),
            Container(
              clipBehavior: Clip.hardEdge,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
              ),
              child: CachedNetworkImage(
                imageUrl: "https://picsum.photos/200/300.jpg",
                fit: BoxFit.cover,
                width: 90,
                height: 90,
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 4),
                  Text("头戴式耳机/头戴式耳机", style: TextStyle(color: Colors.grey)),
                  SizedBox(height: 4),
                  Text("规格：黑色", style: TextStyle(color: Colors.grey)),
                  Spacer(),
                  Text("此商品已失效", style: TextStyle(color: Colors.grey)),
                  SizedBox(height: 4),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 有效列表
  Widget _buildValidList() {
    /// 获取商品列表

    return GetBuilder<ShoppingCartController>(
      builder: (controller) {
        return ListView.builder(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          itemCount: controller.state.valid.length,
          padding: EdgeInsets.symmetric(horizontal: 12),
          itemBuilder: (context, index) {
            var item = controller.state.valid[index];
            var productInfo = item['productInfo'];
            var attrInfo = productInfo['attrInfo'];
            return Container(
              height: 118,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              margin: EdgeInsets.only(bottom: 12),
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  AppCheckbox(
                    onChanged: (value) =>
                        controller.onSelectChanged(item['id']),
                    value: controller.state.selectIds.contains(item['id']),
                  ),
                  SizedBox(width: 10),
                  Container(
                    clipBehavior: Clip.hardEdge,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: CachedNetworkImage(
                      imageUrl: attrInfo['image'] ?? "",
                      fit: BoxFit.cover,
                      width: 90,
                      height: 90,
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 4),
                        Text(
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          "${productInfo['store_name']}",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 4),
                        Text(
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          "规格：${attrInfo?['suk'] ?? ''}",
                          style: TextStyle(color: Colors.grey),
                        ),
                        Spacer(),
                        Row(
                          children: [
                            Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(text: "¥"),
                                  TextSpan(
                                    text: getPriceUnit(
                                      attrInfo?['price'],
                                      type: 0,
                                    ),
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 20,
                                    ),
                                  ),
                                  TextSpan(
                                    text:
                                        ".${getPriceUnit(attrInfo?['price'], type: 1)}",
                                  ),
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
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              child: Text(
                                "${item['cart_num']}",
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
          },
        );
      },
    );
  }

  /// 分割线
  Widget _buildDivider() {
    return Row(
      children: [
        Spacer(),
        Container(
          width: 56,
          height: 2,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [Color.fromRGBO(217, 217, 217, 0), Color(0xFFD9D9D9)],
            ),
          ),
        ),
        Image.asset(
          Assets.images.shoppingCart.like.path,
          width: 25,
          height: 18,
        ),
        Text("您可能还喜欢"),
        Container(
          width: 56,
          height: 2,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [Color(0xFFD9D9D9), Color.fromRGBO(217, 217, 217, 0)],
            ),
          ),
        ),
        Spacer(),
      ],
    );
  }

  Widget _buildAppBar() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              "购物车",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            Text("（共2件宝贝）", style: TextStyle(fontSize: 16)),
            Spacer(),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                children: [
                  Image.asset(
                    Assets.images.shoppingCart.coupon.path,
                    width: 16,
                    height: 16,
                  ),
                  Text("优惠券"),
                ],
              ),
            ),
            SizedBox(width: 8),
            Text("管理", style: TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }
}
