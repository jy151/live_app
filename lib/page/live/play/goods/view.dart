import 'controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/wigets/errorImage.dart';
import 'package:live/wigets/search_input.dart';
import 'package:from_css_color/from_css_color.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:cached_network_image/cached_network_image.dart';

class LivePlayGoodsView extends GetView<LivePlayGoodsController> {
  const LivePlayGoodsView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<LivePlayGoodsController>(
      builder: (controller) {
        return Container(
          color: Colors.white,
          height: Get.height * 0.6,
          width: Get.width,
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: SearchInput(
                      hintText: "请输入商品名称",
                      initialValue: controller.state.keyword,
                      onChanged: (value) {
                        controller.state.keyword = value;
                      },
                    ),
                  ),
                  SizedBox(width: 16),
                  GestureDetector(
                    onTap: () => controller.showCart(),
                    child: Column(
                      children: [
                        Assets.images.live.cart2.image(width: 20, height: 20),
                        Text("购物车", style: TextStyle(fontSize: 10)),
                      ],
                    ),
                  ),
                  SizedBox(width: 16),
                  GestureDetector(
                    onTap: () => controller.toOrder(),
                    child: Column(
                      children: [
                        Assets.images.live.order.image(width: 20, height: 20),
                        Text("订单", style: TextStyle(fontSize: 10)),
                      ],
                    ),
                  ),
                ],
              ),
              Expanded(
                child: SmartRefresher(
                  controller: controller.refreshController,
                  // onRefresh: () => controller.onRefresh(),
                  onLoading: () => controller.onLoading(),
                  enablePullDown: false,
                  enablePullUp: true,
                  child: ListView.builder(
                    itemCount: controller.state.list.length,
                    padding: EdgeInsets.symmetric(vertical: 16),
                    itemBuilder: (context, index) {
                      return _buildGoodsItem(context, index);
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// 商品列表项
  Widget _buildGoodsItem(BuildContext context, int index) {
    var item = controller.state.list[index];
    return GestureDetector(
      onTap: () => controller.toGoodsDetail(item['product']['id']),
      child: Container(
        margin: EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        height: 104,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Container(
                  height: 104,
                  clipBehavior: Clip.hardEdge,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: CachedNetworkImage(
                    errorWidget: (context, url, error) => Errorimage(),
                    imageUrl: item['cover_img'] ?? "",
                    width: 104,
                    height: 104,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Builder(
                    builder: (context) {
                      if (controller.state.topGoodsId != item['product']['id']) {
                        return SizedBox.shrink();
                      }
                      return Container(
                        width: 52,
                        height: 24,
                        decoration: BoxDecoration(
                          color: Color.fromRGBO(255, 89, 89, 0.59),
                          borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(8),
                            bottomRight: Radius.circular(8),
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisAlignment: .center,
                          children: [
                            Assets.images.live.jiangjie.image(
                              width: 12,
                              height: 12,
                            ),
                            SizedBox(width: 4),
                            Text(
                              "讲解中",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                  ),
                ),
              ],
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['product']['store_name'] ?? "",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 4),
                  Text(
                    "已售${item['product']['sales'] ?? 0}${item['product']['sales_unit'] ?? "件"}",
                    style: TextStyle(
                      fontSize: 12,
                      color: fromCssColor("#999999"),
                    ),
                  ),
                  SizedBox(height: 4),

                  SizedBox(
                    height: 20,
                    child: ListView.builder(
                      padding: EdgeInsets.zero,
                      scrollDirection: Axis.horizontal,
                      itemCount: item['store_label']?.length ?? 0,
                      itemBuilder: (context, index) => _buildGoodsTag(
                        item['store_label'][index]['label_name'],
                      ),
                    ),
                  ),
                  Spacer(),

                  Row(
                    children: [
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(text: "¥"),
                            TextSpan(
                              text: item['price'] ?? "",
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        style: TextStyle(color: fromCssColor("#F15D39")),
                      ),
                      Spacer(),
                      GestureDetector(
                        onTap: () {
                          controller.toCart(item['product']['id']);
                        },
                        child: Container(
                          width: 70,
                          height: 26,
                          decoration: BoxDecoration(
                            color: fromCssColor("#FF7100"),
                            borderRadius: BorderRadius.circular(32),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            "加入购物车",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 5),

                      GestureDetector(
                        onTap: () =>
                            controller.toGoodsDetail(item['product']['id']),
                        child: Container(
                          width: 52,
                          height: 26,
                          decoration: BoxDecoration(
                            color: fromCssColor("#FF0000"),
                            borderRadius: BorderRadius.circular(32),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            "去抢购",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGoodsTag(String label) {
    return Container(
      margin: EdgeInsets.only(right: 8),
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: fromCssColor("#FFEEE4"),
        borderRadius: BorderRadius.all(Radius.circular(2)),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 10, color: fromCssColor("#F77924")),
      ),
    );
  }
}
