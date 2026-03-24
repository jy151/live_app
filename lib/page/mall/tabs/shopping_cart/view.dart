import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/wigets/goods.dart';
import 'package:live/wigets/coupon.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/wigets/checkbox.dart';
import 'package:live/wigets/errorImage.dart';
import 'package:live/wigets/category_list.dart';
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
                  enablePullUp: true,
                  onRefresh: () => controller.onRefresh(),
                  onLoading: () => controller.onLoading(),
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        GetBuilder<ShoppingCartController>(
                          builder: (controller) {
                            return controller.state.valid.isEmpty
                                ? Center(
                                    child: Column(
                                      children: [
                                        Image.asset(
                                          Assets.images.cart.empty.path,
                                          width: 200,
                                          height: 200,
                                        ),
                                        Text("暂无数据"),
                                        SizedBox(height: 10),
                                      ],
                                    ),
                                  )
                                : SizedBox.shrink();
                          },
                        ),

                        /// 购物车列表
                        _buildValidList(),

                        ///失效商品
                        GetBuilder<ShoppingCartController>(
                          builder: (context) {
                            if (controller.state.invalid.isEmpty) {
                              return SizedBox.shrink();
                            }
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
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
                                          GetBuilder<ShoppingCartController>(
                                            builder: (controller) {
                                              return Text(
                                                "失效商品 (${controller.state.invalid.length})",
                                              );
                                            },
                                          ),
                                          Spacer(),
                                          GestureDetector(
                                            onTap: () =>
                                                controller.clearInvalid(),
                                            child: Text(
                                              "一键清空",
                                              style: TextStyle(
                                                color: fromCssColor("#F15D39"),
                                              ),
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
                            );
                          },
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
              SizedBox(height: 55),
            ],
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.all(12),
              width: double.infinity,
              height: 55,
              color: Colors.white,
              child: _buildBottom(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottom() {
    return GetBuilder<ShoppingCartController>(
      builder: (controller) {
        if (controller.state.isManage) {
          return Row(
            children: [
              AppCheckbox(
                value: controller.state.selectAll,
                onChanged: (value) => controller.onAllSelectChanged(value),
              ),
              SizedBox(width: 10),
              Text("全选"),
              Spacer(),
              SizedBox(
                width: 120,
                height: 31,
                child: OutlinedButton(
                  onPressed: () => controller.onDeleteSelected(),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: fromCssColor("#C66518")),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(100),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      "删除",
                      style: TextStyle(color: fromCssColor("#C66518")),
                    ),
                  ),
                ),
              ),
            ],
          );
        }
        return Row(
          children: [
            AppCheckbox(
              value: controller.state.selectAll,
              onChanged: (value) => controller.onAllSelectChanged(value),
            ),
            SizedBox(width: 10),
            Text("全选"),

            Spacer(),
            Text("合计：", style: TextStyle(fontSize: 12)),
            Text(
              "¥ ${controller.state.sumPrice}",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: fromCssColor("#C66518"),
              ),
            ),
            SizedBox(width: 10),
            SizedBox(
              width: 120,
              height: 31,
              child: ElevatedButton(
                onPressed: controller.toOrderConfirm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: fromCssColor("#C66518"),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
                child: Center(
                  child: Text("去结算（${controller.state.selectIds.length}）"),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  /// 商品列表
  Widget _buildGoodsList() {
    return GetBuilder<ShoppingCartController>(
      key: Key("goods_list"),
      builder: (controller) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: WaterfallFlow.builder(
            //cacheExtent: 0.0,
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: controller.state.goodsList.length,
            gridDelegate: SliverWaterfallFlowDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 5.0,
              mainAxisSpacing: 5.0,
            ),
            itemBuilder: (BuildContext context, int index) {
              var item = controller.state.goodsList[index];
              return GoodsItem(
                item: item,
                toCartCallBack: (data) {
                  controller.state.refreshController.requestRefresh();
                },
              );
            },
          ),
        );
      },
    );
  }

  /// 失效列表
  Widget _buildInvalidList() {
    return GetBuilder<ShoppingCartController>(
      key: Key("invalid_list"),
      builder: (controller) {
        return ListView.builder(
          padding: EdgeInsets.zero,
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          itemCount: controller.state.invalid.length,
          itemBuilder: (context, index) {
            var item = controller.state.invalid[index];
            var productInfo = item['productInfo'];
            var attrInfo = productInfo['attrInfo'];
            return Container(
              height: 110,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
              ),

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
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          "${productInfo['store_name'] ?? ''}",
                          style: TextStyle(color: Colors.grey),
                        ),
                        SizedBox(height: 4),
                        Text(
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          "规格：${attrInfo?['suk'] ?? ''}",
                          style: TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                        Spacer(),
                        Text("此商品已失效", style: TextStyle(color: Colors.grey)),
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

  /// 有效列表
  Widget _buildValidList() {
    /// 获取商品列表

    return GetBuilder<ShoppingCartController>(
      key: Key("valid_list"),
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
            var isVerify = productInfo['is_verify'] ?? true;
            return GestureDetector(
              onTap: () => controller.toGoodsDetail(productInfo['id']),
              child: Container(
                height: 130,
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
                      child: AspectRatio(
                        aspectRatio: 1 / 1,
                        child: CachedNetworkImage(
                          imageUrl: productInfo['image'] ?? "",
                          errorWidget: (context, url, error) => Errorimage(),
                          fit: BoxFit.cover,
                        ),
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
                          GestureDetector(
                            onTap: () => controller.resetCart(
                              item['id'],
                              productInfo['id'],
                            ),
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                vertical: 1,
                                horizontal: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black12.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: .spaceAround,
                                children: [
                                  Text(
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    "规格：${attrInfo?['suk'] ?? ''}",
                                    style: TextStyle(
                                      color: Colors.grey,
                                      fontSize: 12,
                                    ),
                                  ),
                                  SizedBox(width: 5),
                                  Icon(
                                    Icons.expand_more,
                                    size: 16,
                                    color: Colors.grey,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Spacer(),
                          Builder(
                            builder: (context) {
                              var attrStatus = item['attrStatus'] ?? true;
                              if (!attrStatus) {
                                return Row(
                                  children: [
                                    Text("请重新选择规格"),
                                    Spacer(),
                                    OutlinedButton(
                                      style: OutlinedButton.styleFrom(
                                        fixedSize: const Size(30, 28), // 宽，高
                                        //设置大小
                                        shape: RoundedRectangleBorder(
                                          side: BorderSide(
                                            color: fromCssColor('#c66515'),
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            100,
                                          ),
                                        ),
                                      ),
                                      onPressed: () => controller.resetCart(
                                        item['id'],
                                        productInfo['id'],
                                      ),
                                      child: Text(
                                        "重选",
                                        style: TextStyle(
                                          color: fromCssColor('#c66515'),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              }
                              return Row(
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
                                    style: TextStyle(
                                      color: fromCssColor("#F15D39"),
                                    ),
                                  ),
                                  Spacer(),
                                  Visibility(
                                    visible: item['cart_num'] > 1,
                                    child: GestureDetector(
                                      onTap: () => controller.subCartNum(item),
                                      child: Image.asset(
                                        Assets.images.common.minus.path,
                                        width: 16,
                                        height: 16,
                                      ),
                                    ),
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

                                  GestureDetector(
                                    onTap: () => controller.sumCartNum(item),
                                    child: Image.asset(
                                      Assets.images.common.add.path,
                                      width: 16,
                                      height: 16,
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                          SizedBox(height: 4),
                        ],
                      ),
                    ),
                  ],
                ),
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
        child: GetBuilder<ShoppingCartController>(
          builder: (context) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  "购物车",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                Text(
                  "（共${controller.state.valid.length}件宝贝）",
                  style: TextStyle(fontSize: 16),
                ),
                Spacer(),
                GestureDetector(
                  onTap: () => controller.onShowCoupons(),
                  child: Container(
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
                ),
                SizedBox(width: 8),
                GestureDetector(
                  onTap: () => controller.onManageChanged(),
                  child: Builder(
                    builder: (context) {
                      if (controller.state.isManage) {
                        return Text("取消", style: TextStyle(fontSize: 16));
                      }
                      return Text("管理", style: TextStyle(fontSize: 16));
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// 优惠券
}
