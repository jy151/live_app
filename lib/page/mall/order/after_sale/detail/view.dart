import 'controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/wigets/errorImage.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:cached_network_image/cached_network_image.dart';

class AfterSalesDetailView extends GetView<AfterSalesDetailController> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<AfterSalesDetailController>(
      builder: (controller) {
        return Stack(
          children: [
            Scaffold(
              appBar: _buildAppBar(),
              body: Column(
                children: [
                  _buildOrderStatus(),
                  SizedBox(height: 8),
                  _buildStoreInfo(),
                  SizedBox(height: 8),
                  _buildGoodsList(),
                  SizedBox(height: 8),
                  _buildRefundInfo(),
                  SizedBox(height: 8),
                  _buildOrderInfo(),
                ],
              ),
            ),
            Positioned(bottom: 0, left: 0, right: 0, child: _buildBottom()),
          ],
        );
      },
    );
  }

  Widget _buildStoreInfo() {
    final orderInfo = controller.state.orderInfo;
    if (orderInfo['refund_type'] == 4 &&
        orderInfo['is_cancel'] == 0 &&
        orderInfo['apply_type'] == 2) {
      var _status = orderInfo['_status'];
      return Container(
        color: Colors.white,
        width: Get.width,
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  "商家地址信息",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
                Spacer(),
                IconButton(
                  onPressed: () {
                    copyText(
                      "${_status['refund_name']} ${_status['refund_phone']} ${_status['refund_address']}",
                    );
                  },
                  icon: Icon(Icons.copy, size: 16, color: Color(0xff78828A)),
                ),
              ],
            ),
            SizedBox(height: 8),
            Row(
              children: [
                Text("${_status['refund_name']}"),
                SizedBox(width: 8),
                Text("${_status['refund_phone']}"),
                Spacer(),

                // 复制按钮
              ],
            ),
            SizedBox(height: 8),
            Text("${_status['refund_address']}"),
          ],
        ),
      );
    } else {
      return SizedBox.shrink();
    }
  }

  Widget _buildBottom() {
    if (controller.state.orderInfo.isEmpty) {
      return SizedBox.shrink();
    }
    return Container(
      width: Get.width,
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      color: Colors.white,
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Text(
              "￥${controller.state.orderInfo['refund_price']}",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Color(0xffFF6700),
              ),
            ),
            Spacer(),
            Builder(
              builder: (context) {
                final orderInfo = controller.state.orderInfo;
                if (orderInfo['refund_type'] == 4 &&
                    orderInfo['is_cancel'] == 0 &&
                    orderInfo['apply_type'] == 2) {
                  return ElevatedButton(
                    onPressed: () {
                      controller.returnGoods();
                    },
                    style: ElevatedButton.styleFrom(
                      minimumSize: Size(80, 31),
                      backgroundColor: Color(0xFFC66518),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(33),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      "退回商品",
                      style: TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  );
                }
                return SizedBox.shrink();
              },
            ),
            SizedBox(width: 12),
            //查看物流按钮
            Builder(
              builder: (context) {
                final orderInfo = controller.state.orderInfo;
                if ([0, 1, 2, 4, 5].contains(orderInfo['refund_type']) &&
                    orderInfo['is_cancel'] == 0) {
                  return OutlinedButton(
                    onPressed: () {
                      controller.cancelRefund();
                    },
                    style: OutlinedButton.styleFrom(
                      minimumSize: Size(80, 31),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                      side: BorderSide(color: Color(0xFFC66518), width: 1),
                      backgroundColor: Colors.white,
                      elevation: 0,
                    ),
                    child: Text(
                      "撤销退款",
                      style: TextStyle(color: Color(0xFFC66518), fontSize: 14),
                    ),
                  );
                } else {
                  return SizedBox.shrink();
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  ///订单信息
  Widget _buildOrderInfo() {
    if (controller.state.orderInfo.isEmpty) {
      return SizedBox.shrink();
    }
    var orderInfo = controller.state.orderInfo;
    return Container(
      color: Colors.white,
      width: Get.width,
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [Text("订单编号："), Text("${orderInfo['store_order_sn']}")],
          ),
          SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [Text("申请时间："), Text("${orderInfo['_add_time']}")],
          ),
          SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("售后类型："),
              Builder(
                builder: (context) {
                  final orderInfo = controller.state.orderInfo;
                  final applyType = orderInfo['apply_type'];
                  String typeText = '';
                  if (applyType == 1) {
                    typeText = '仅退款';
                  } else if (applyType == 4) {
                    typeText = '商家主动退款';
                  } else if ([2, 3].contains(applyType)) {
                    typeText = '退货退款';
                  }
                  return Text(typeText);
                },
              ),
            ],
          ),
          SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [Text("售后单号："), Text("${orderInfo['order_id']}")],
          ),
          SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("退款方式："),
              Text("${orderInfo['refund_price_type']}"),
            ],
          ),
        ],
      ),
    );
  }

  /// 退款信息
  Widget _buildRefundInfo() {
    if (controller.state.orderInfo.isEmpty) {
      return SizedBox.shrink();
    }
    var orderInfo = controller.state.orderInfo;
    return Container(
      color: Colors.white,
      width: Get.width,
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [Text("退款备注："), Text("${orderInfo['refund_reason']}")],
          ),
          SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [Text("退款原因："), Text("${orderInfo['refund_explain']}")],
          ),
          SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [Text("退款金额："), Text("¥${orderInfo['refund_price']}")],
          ),
          SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [Text("申请件数："), Text("${orderInfo['refund_num']} 件")],
          ),
        ],
      ),
    );
  }

  /// 获取商品列表
  Widget _buildGoodsList() {
    if (controller.state.orderInfo.isEmpty) {
      return SizedBox.shrink();
    }
    var goodsList = controller.state.orderInfo['cartInfo'];
    return Container(
      color: Colors.white,
      width: Get.width,
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: ListView.builder(
        shrinkWrap: true,
        physics: NeverScrollableScrollPhysics(),
        itemCount: goodsList.length,
        itemBuilder: (context, index) {
          return _buildGoodsItem(goodsList[index]);
        },
      ),
    );
  }

  Widget _buildGoodsItem(var item) {
    var productInfo = item['productInfo'];
    var attrInfo = productInfo['attrInfo'];
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: CachedNetworkImage(
              errorWidget: (context, url, error) => Errorimage(),
              imageUrl: attrInfo['image'] ?? '',
              width: 80,
              height: 80,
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
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 6),
                Text(
                  "${attrInfo['suk']}",
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                SizedBox(height: 16),
                Row(
                  children: [
                    Text(
                      "￥${item['pay_price']}",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                    Spacer(),
                    Text("${item['cart_num']} 份"),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  ///订单状态
  Widget _buildOrderStatus() {
    if (controller.state.orderInfo.isEmpty) {
      return SizedBox.shrink();
    }
    var orderInfo = controller.state.orderInfo;
    var status = orderInfo['_status'];
    var statusList = controller.statusList(
      type: status['_type'],
      applyType: orderInfo['apply_type'],
    );
    var indexActive = controller.indexActive(
      type: status['_type'],
      applyType: orderInfo['apply_type'],
    );
    return Container(
      color: Colors.white,
      width: Get.width,
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "${status['_msg']}",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
          ),
          Text(
            "${status['desc']}",
            style: TextStyle(fontSize: 12, color: Color(0xff999999)),
          ),
          SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ...List.generate(statusList.length, (i) {
                return _timeLineItem(i <= indexActive, statusList[i]);
              }),
            ],
          ),
        ],
      ),
    );
  }

  Widget _timeLineItem(bool active, String text) {
    return Row(
      children: [
        ImageIcon(
          active
              ? Assets.images.afterSale.check.provider()
              : Assets.images.afterSale.right.provider(),
          size: 16,
          color: active ? Color(0xffF77924) : Color(0xff999999),
        ),
        SizedBox(width: 10),
        Text(
          text,
          style: TextStyle(
            fontSize: 16,
            color: active ? Color(0xffF77924) : Color(0xff999999),
          ),
        ),
      ],
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text("售后详情", style: TextStyle(color: Colors.black)),
      centerTitle: true,
      backgroundColor: Colors.white,
      elevation: 0,
      shadowColor: Colors.transparent,
      iconTheme: IconThemeData(color: Colors.black),
    );
  }
}
