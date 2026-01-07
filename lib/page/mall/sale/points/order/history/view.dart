import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/wigets/search_input.dart';
import 'package:live/wigets/category_list.dart';
import 'package:from_css_color/from_css_color.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:live/page/mall/sale/points/order/history/controller.dart';
import 'package:flutter_keyboard_visibility/flutter_keyboard_visibility.dart';

class PointsOrderHistoryView extends GetView<PointsOrderHistoryController> {
  const PointsOrderHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PointsOrderHistoryController>(
      builder: (controller) {
        return KeyboardDismissOnTap(
          child: Scaffold(
            backgroundColor: Color(0xfff7f7f7),
            appBar: _buildAppBar(),
            body: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SearchInput(hintText: "请输入订单号/商品名称/商品编码"),
                ),
                SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CategoryItem(label: "全部", select: true),
                      CategoryItem(label: "待付款"),
                      CategoryItem(label: "待发货"),
                      CategoryItem(label: "待收货/核销"),
                      CategoryItem(label: "待评价"),
                    ],
                  ),
                ),
                Expanded(
                  child: SmartRefresher(
                    controller: controller.refreshController,
                    onRefresh: () => controller.onRefresh(),
                    onLoading: () => controller.onLoading(),
                    enablePullDown: true,
                    enablePullUp: true,
                    child: ListView.builder(
                      padding: EdgeInsets.all(8),
                      itemCount: controller.state.list.length,
                      itemBuilder: (context, index) {
                        return _buildOrderItem(index);
                      },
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

  Widget _buildOrderItem(int index) {
    var item = controller.state.list[index];
    return GestureDetector(
      onTap: () => Get.toNamed(AppRouters.mall_order_refund),
      child: Container(
        width: Get.width,
        margin: EdgeInsets.only(bottom: 12),
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("订单号：28292929292781"),
                Text(
                  "待发货",
                  style: TextStyle(
                    color: Color(0xffFF6700),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),
            Row(
              children: [
                Container(
                  height: 68,
                  width: 68,
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(6),
                    image: DecorationImage(
                      image: CachedNetworkImageProvider(
                        "https://picsum.photos/300/400?random=2",
                      ),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "望驼有机全脂驼粉驼有机全脂驼粉驼有机全脂驼粉",
                        style: TextStyle(fontWeight: FontWeight.w500),
                      ),
                      Text(
                        "共1件",
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                      Row(
                        children: [
                          DefaultTextStyle(
                            style: TextStyle(color: Colors.grey, fontSize: 12),
                            child: Row(children: [Text("颜色："), Text("红色")]),
                          ),
                          Spacer(),
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(text: "¥"),
                                TextSpan(
                                  text: "17",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 18,
                                  ),
                                ),
                                TextSpan(text: ".00"),
                              ],
                            ),
                            style: TextStyle(color: fromCssColor("#F15D39")),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),
            //发货状态
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              width: Get.width,
              decoration: BoxDecoration(
                color: Color(0xfff5f5f5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Text(
                    "待发货 : ",
                    style: TextStyle(color: fromCssColor("#999999")),
                  ),

                  Text("查看物流"),
                  Spacer(),
                  ImageIcon(
                    Assets.images.common.right.provider(),
                    size: 16,
                    color: fromCssColor("#999999"),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text("我的订单", style: TextStyle(color: Colors.black)),
      centerTitle: true,
      backgroundColor: Color(0xfff7f7f7),
      elevation: 0,
      shadowColor: Colors.transparent,
      iconTheme: IconThemeData(color: Colors.black),
    );
  }
}
