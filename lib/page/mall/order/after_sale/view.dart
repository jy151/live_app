import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/wigets/search_input.dart';
import 'package:live/wigets/category_list.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:from_css_color/from_css_color.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:live/page/mall/order/after_sale/controller.dart';
import 'package:flutter_keyboard_visibility/flutter_keyboard_visibility.dart';

class AfterSaleView extends GetView<AfterSaleController> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<AfterSaleController>(
      builder: (context) {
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
                    onChanged: (value) => controller.state.search = value,
                    onSubmitted: (value) => controller.onSearch(),
                  ),
                ),
                SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: () => controller.setRefundType(5),
                        child: CategoryItem(
                          label: "待处理",
                          select: controller.state.refund_type == 5,
                        ),
                      ),
                      SizedBox(width: 64),
                      GestureDetector(
                        onTap: () => controller.setRefundType(4),
                        child: CategoryItem(
                          label: "已退款",
                          select: controller.state.refund_type == 4,
                        ),
                      ),
                      SizedBox(width: 64),
                      GestureDetector(
                        onTap: () => controller.setRefundType(-1),
                        child: CategoryItem(
                          label: "申请记录",
                          select: controller.state.refund_type == -1,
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
            GetBuilder<AfterSaleController>(
              builder: (context) {
                return ListView.builder(
                  itemCount: item['cartInfo'].length,
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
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
                                  "${attrInfo['image']}",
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
                                    Text.rich(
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
                  Text("${status['status_name']} "),
                  Expanded(
                    child: Text(
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      "${status['desc']} ",
                      style: TextStyle(color: fromCssColor("#999999")),
                    ),
                  ),

                  ImageIcon(
                    Assets.images.common.right.provider(),
                    size: 16,
                    color: fromCssColor("#999999"),
                  ),
                ],
              ),
            ),
            SizedBox(height: 8),
            Row(
              children: [
                Text(
                  "需退款：¥${item['refund_price']}",
                  style: TextStyle(fontWeight: .w500),
                ),
                Spacer(),
                if ([0, 1, 2, 4, 5].contains(item['refund_type']) &&
                    item['is_cancel'] == 0)
                  Builder(
                    builder: (context) {
                      return OutlinedButton(
                        onPressed: () => controller.toDetail(item),
                        style: OutlinedButton.styleFrom(
                          minimumSize: Size(80, 31),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            side: BorderSide(
                              color: Color(0xffC66518),
                              width: 1,
                            ),
                            borderRadius: BorderRadius.circular(100),
                          ),
                        ),
                        child: Text(
                          "撤销申请",
                          style: TextStyle(color: Color(0xffC66518)),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text("订单售后", style: TextStyle(color: Colors.black)),
      centerTitle: true,
      backgroundColor: Color(0xfff7f7f7),
      elevation: 0,
      shadowColor: Colors.transparent,
      iconTheme: IconThemeData(color: Colors.black),
    );
  }
}
