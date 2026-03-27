import 'controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/wigets/search_input.dart';
import 'package:live/wigets/category_list.dart';
import 'package:from_css_color/from_css_color.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_keyboard_visibility/flutter_keyboard_visibility.dart';

class OrderHistoryView extends GetView<OrderHistoryController> {
  const OrderHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<OrderHistoryController>(
      builder: (controller) {
        return KeyboardDismissOnTap(
          child: Scaffold(
            backgroundColor: Color(0xfff7f7f7),
            appBar: _buildAppBar(),
            body: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SearchInput(
                    initialValue: controller.state.search,
                    hintText: "请输入订单号/商品名称/商品编码",
                    onSubmitted: (value) => controller.search(value),
                  ),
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
                      GestureDetector(
                        onTap: () => controller.setStatus(-1),
                        child: CategoryItem(
                          label: "全部",
                          select: controller.state.status == -1,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => controller.setStatus(0),
                        child: CategoryItem(
                          label: "待付款",
                          select: controller.state.status == 0,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => controller.setStatus(1),
                        child: CategoryItem(
                          label: "待发货",
                          select: controller.state.status == 1,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => controller.setStatus(10),
                        child: CategoryItem(
                          label: "待收货/核销",
                          select: controller.state.status == 10,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => controller.setStatus(3),
                        child: CategoryItem(
                          label: "待评价",
                          select: controller.state.status == 3,
                        ),
                      ),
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
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          Builder(
                            builder: (context) {
                              if (controller.state.list.isNotEmpty) {
                                return ListView.builder(
                                  shrinkWrap: true,
                                  physics: NeverScrollableScrollPhysics(),
                                  padding: EdgeInsets.all(8),
                                  itemCount: controller.state.list.length,
                                  itemBuilder: (context, index) {
                                    return _buildOrderItem(index);
                                  },
                                );
                              }
                              return Column(
                                children: [
                                  Image.asset(
                                    Assets.images.common.empty.path,
                                    width: 200,
                                    height: 200,
                                  ),
                                  Text(
                                    "暂无订单",
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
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
    var status = item['_status'];
    return GestureDetector(
      onTap: () => controller.toDetail(item),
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
                Text("订单号：${item['order_id']}"),
                Text(
                  "${status['_title']}",
                  style: TextStyle(
                    color: Color(0xffFF6700),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),
            GetBuilder<OrderHistoryController>(
              builder: (context) {
                return ListView.builder(
                  itemCount: item['cartInfo'].length,
                  padding: .zero,
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index) {
                    var cart = item['cartInfo'][index];
                    var productInfo = cart['productInfo'];
                    var attrInfo = productInfo['attrInfo'];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Row(
                        children: [
                          Container(
                            height: 68,
                            width: 68,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(6),
                              image: DecorationImage(
                                image: CachedNetworkImageProvider(
                                  "${productInfo['image']}",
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
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  "${productInfo['store_name']}",
                                  style: TextStyle(fontWeight: FontWeight.w500),
                                ),
                                Text(
                                  "共${cart['cart_num']}件",
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12,
                                  ),
                                ),
                                Row(
                                  children: [
                                    DefaultTextStyle(
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 12,
                                      ),
                                      child: Text(attrInfo['suk'] ?? ''),
                                    ),
                                    Spacer(),
                                    Builder(
                                      builder: (context) {
                                        if (controller.state.type == 4) {
                                          return Row(
                                            children: [
                                              Assets.images.order.jf.image(
                                                width: 16,
                                                height: 16,
                                              ),
                                              SizedBox(width: 4),
                                              Text(
                                                "${item['pay_integral']}积分",
                                                style: TextStyle(color: fromCssColor("#F15D39")),
                                              ),
                                            ],
                                          );
                                        }
                                        return Text.rich(
                                          TextSpan(
                                            children: [
                                              TextSpan(text: "¥"),
                                              TextSpan(
                                                text: getPriceUnit(
                                                  cart['pay_price'],
                                                  type: 0,
                                                ),
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 18,
                                                ),
                                              ),
                                              TextSpan(
                                                text:
                                                    ".${getPriceUnit(cart['pay_price'], type: 1)}",
                                              ),
                                            ],
                                          ),
                                          style: TextStyle(
                                            color: fromCssColor("#F15D39"),
                                          ),
                                        );
                                      }
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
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
                    "${status['_msg']} ",
                    style: TextStyle(color: fromCssColor("#999999")),
                  ),

                  // Text("查看物流"),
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
