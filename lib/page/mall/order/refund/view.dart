import 'controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/wigets/checkbox.dart';
import 'package:live/wigets/errorImage.dart';
import 'package:from_css_color/from_css_color.dart';
import 'package:cached_network_image/cached_network_image.dart';

class OrderRefundView extends GetView<OrderRefundController> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<OrderRefundController>(
      builder: (context) {
        return Stack(
          children: [
            Scaffold(
              appBar: _buildAppBar(),
              body: ListView.builder(
                padding: EdgeInsets.all(16),
                itemCount: controller.state.list.length,
                itemBuilder: (context, index) => _buildItem(context, index),
              ),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                color: Colors.white,
                child: _buildBottom(),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBottom() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      color: Colors.white,
      child: Row(
        children: [
          Column(
            children: [
              Image.asset(
                Assets.images.common.kefu.path,
                width: 24,
                height: 24,
              ),
              Text("客服", style: TextStyle(fontSize: 12, color: Colors.grey)),
            ],
          ),
          Spacer(),
          //查看物流按钮
          // OutlinedButton(
          //   onPressed: () {
          //     // 查看物流按钮点击事件
          //   },
          //   style: OutlinedButton.styleFrom(
          //     minimumSize: Size(80, 31),
          //     shape: RoundedRectangleBorder(
          //       borderRadius: BorderRadius.circular(28),
          //     ),
          //     side: BorderSide(color: Color(0xFFC66518), width: 1),
          //     backgroundColor: Colors.white,
          //     elevation: 0,
          //   ),
          //   child: Text(
          //     "查看物流",
          //     style: TextStyle(color: Color(0xFFC66518), fontSize: 14),
          //   ),
          // ),
          SizedBox(width: 12),
          ElevatedButton(
            onPressed: () => controller.applyRefund(),
            style: ElevatedButton.styleFrom(
              minimumSize: Size(80, 31),
              backgroundColor: Color(0xFFC66518),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(33),
              ),
              elevation: 0,
            ),
            child: Text(
              "申请退款",
              style: TextStyle(color: Colors.white, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItem(BuildContext context, int index) {
    var item = controller.state.list[index];
    var cart_info = item['cart_info'];
    var productInfo = cart_info['productInfo'];
    var attrInfo = productInfo['attrInfo'];
    return Container(
      height: 110,
      padding: EdgeInsets.all(16),
      margin: EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          AppCheckbox(
            value: controller.state.selectedIds.contains(item['id']),
            onChanged: (value) => controller.selectCart(item),
          ),
          SizedBox(width: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: CachedNetworkImage(
              imageUrl: "${productInfo['image']}",
              width: 80,
              height: 80,
              errorWidget: (context, url, error) => Errorimage(),
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  productInfo['store_name'] ?? "",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 4),
                Text(
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  "${attrInfo?['suk'] ?? ''}",
                  style: TextStyle(fontSize: 12, color: Color(0xff999999)),
                ),
                Spacer(),
                Row(
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: "¥"),
                          TextSpan(
                            text: getPriceUnit(item?['pay_price'], type: 0),
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 20,
                            ),
                          ),
                          TextSpan(
                            text:
                                ".${getPriceUnit(item?['pay_price'], type: 1)}",
                          ),
                        ],
                      ),
                      style: TextStyle(color: fromCssColor("#F15D39")),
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
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        "${item['cart_num']}",
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 16,
                        ),
                      ),
                    ),

                    Visibility(
                      visible: item['cart_num'] < item['old_num'],
                      child: GestureDetector(
                        onTap: () => controller.addCartNum(item),
                        child: Image.asset(
                          Assets.images.common.add.path,
                          width: 16,
                          height: 16,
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
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text("申请退款", style: TextStyle(color: Colors.black)),
      centerTitle: true,
      backgroundColor: Colors.white,
      elevation: 0,
      shadowColor: Colors.transparent,
      iconTheme: IconThemeData(color: Colors.black),
    );
  }
}
