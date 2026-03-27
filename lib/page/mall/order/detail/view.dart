import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/wigets/errorImage.dart';
import 'package:live/page/mall/order/detail/controller.dart';
import 'package:cached_network_image/cached_network_image.dart';

class OrderDetailView extends GetView<OrderDetailController> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<OrderDetailController>(
      builder: (controller) {
        return Stack(
          children: [
            Scaffold(
              backgroundColor: Color(0xfff6f6f6),
              appBar: _buildAppBar(),
              body: SingleChildScrollView(
                child: Column(
                  children: [
                    _buildOrderStatus(),
                    SizedBox(height: 8),
                    Builder(
                      builder: (context) {
                        if (controller.state.shipping_type == 2) {
                          return SizedBox.shrink();
                        }
                        return Column(
                          children: [
                            _buildAddressInfo(),
                            SizedBox(height: 8),
                          ],
                        );
                      }
                    ),
                    _buildGoodsList(),
                    SizedBox(height: 8),
                    _buildOrderInfo(),
                  ],
                ),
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
          GestureDetector(
            onTap: () {
              controller.toChat();
            },
            child: Column(
              children: [
                Image.asset(
                  Assets.images.common.kefu.path,
                  width: 24,
                  height: 24,
                ),
                Text("客服", style: TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ),
          Spacer(),
          //查看物流按钮
          Builder(
            builder: (context) {
              if (controller.state.showExpressButton) {
                return OutlinedButton(
                  onPressed: () {
                    controller.toOrderExpress();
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
                    "查看物流",
                    style: TextStyle(color: Color(0xFFC66518), fontSize: 14),
                  ),
                );
              }
              return SizedBox.shrink();
            },
          ),
          SizedBox(width: 12),
          Builder(
            builder: (context) {
              final status = controller.state.status;
              final split = controller.state.split;
              if ((status['class_status'] == 3) &&
                  (split.isEmpty || split.isEmpty)) {
                return ElevatedButton(
                  onPressed: () {
                    // 确认收货按钮点击事件
                    controller.orderTake();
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
                    "确认收货",
                    style: TextStyle(color: Colors.white, fontSize: 14),
                  ),
                );
              }
              return SizedBox.shrink();
            },
          ),
          Builder(
            builder: (context) {
              final status = controller.state.status;

              if ((status['type'] == 0)) {
                return ElevatedButton(
                  onPressed: () {
                    // 确认收货按钮点击事件
                    controller.toPay();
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
                    "立即支付",
                    style: TextStyle(color: Colors.white, fontSize: 14),
                  ),
                );
              }
              return SizedBox.shrink();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildOrderInfo() {
    var orderInfo = controller.state.orderInfo;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("订单编号："),
                SizedBox(height: 20),
                Text("下单时间："),
                SizedBox(height: 20),
                Text("支付时间："),
                // SizedBox(height: 20),
                // Text("发货时间："),
                SizedBox(height: 20),
                Text("支付方式："),
              ],
            ),
          ),
          Expanded(
            child: DefaultTextStyle(
              style: TextStyle(fontSize: 12, color: Colors.grey),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text("${orderInfo['order_id'] ?? '--'}"),
                  SizedBox(height: 20),
                  Text("${orderInfo['_add_time'] ?? '--'}"),
                  SizedBox(height: 20),
                  Text("${orderInfo['_pay_time'] ?? '--'}"),
                  SizedBox(height: 20),
                  // Text("${orderInfo['_delivery_time'] ?? '--'}"),
                  // SizedBox(height: 20),
                  Text(
                    "${orderInfo['_status'] != null ? orderInfo['_status']['_payType'] ?? '--' : '--'}",
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoodsList() {
    var orderInfo = controller.state.orderInfo;
    if (orderInfo.isEmpty) {
      return SizedBox.shrink();
    }
    var goodsList = orderInfo['cartInfo'];
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      color: Colors.white,
      child: Column(
        children: [
          ListView.builder(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: goodsList.length,
            itemBuilder: (context, index) {
              return _buildGoodsItem(goodsList[index]);
            },
          ),
          SizedBox(height: 32),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("商品总价："),
              Text(
                "￥${((double.tryParse(orderInfo['total_price'].toString()) ?? 0) + (double.tryParse(orderInfo['vip_true_price'].toString()) ?? 0)).toStringAsFixed(2)}",
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          SizedBox(height: 8),
          SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "实付金额：",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              Text(
                "¥ ${orderInfo['pay_price']}",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGoodsItem(var item) {
    var productInfo = item['productInfo'];
    var attrInfo = productInfo['attrInfo'];
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12, top: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: CachedNetworkImage(
                  errorWidget: (context, url, error) => Errorimage(),
                  imageUrl: productInfo['image'] ?? '',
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

                    Text(
                      "${item['cart_num']} 份",
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    Row(
                      children: [
                        Text(
                          "￥${item['pay_price']}",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Spacer(),
                        Builder(
                          builder: (context) {
                            if (controller.showRefundButton(item)) {
                              return OutlinedButton(
                                onPressed: () {
                                  controller.toRefund(item);
                                },
                                style: OutlinedButton.styleFrom(
                                  minimumSize: Size(80, 31),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(33),
                                  ),
                                  side: BorderSide(
                                    color: Color(0xFFC66518),
                                    width: 1,
                                  ),
                                  backgroundColor: Colors.white,
                                  elevation: 0,
                                ),
                                child: Text(
                                  "申请退款",
                                  style: TextStyle(
                                    color: Color(0xFFC66518),
                                    fontSize: 14,
                                  ),
                                ),
                              );
                            }
                            return SizedBox.shrink();
                          },
                        ),
                        Builder(
                          builder: (context) {
                            if (controller.canEvaluate(item)) {
                              return Row(
                                children: [
                                  SizedBox(width: 12),
                                  OutlinedButton(
                                    onPressed: () {
                                      controller.toEvaluate(item);
                                    },
                                    style: OutlinedButton.styleFrom(
                                    minimumSize: Size(80, 31),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(28),
                                      ),
                                      side: BorderSide(
                                        color: Color(0xFFC66518),
                                        width: 1,
                                      ),
                                      backgroundColor: Colors.white,
                                      elevation: 0,
                                    ),
                                    child: Text(
                                      "立即评价",
                                      style: TextStyle(
                                        color: Color(0xFFC66518),
                                                fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            }
                            return SizedBox.shrink();
                          },
                        ),
                        // Builder(
                        //   builder: (context) {
                        //     if (showBatchrefreshButton()) {
                        //       return OutlinedButton(
                        //         onPressed: () => controller.toBathRefund(),
                        //         style: OutlinedButton.styleFrom(
                        //           minimumSize: Size(80, 31),
                        //           shape: RoundedRectangleBorder(
                        //             borderRadius: BorderRadius.circular(28),
                        //           ),
                        //           side: BorderSide(
                        //             color: Color(0xFFC66518),
                        //             width: 1,
                        //           ),
                        //           backgroundColor: Colors.white,
                        //           elevation: 0,
                        //         ),
                        //         child: Text(
                        //           "申请退款",
                        //           style: TextStyle(
                        //             color: Color(0xFFC66518),
                        //             fontSize: 14,
                        //           ),
                        //         ),
                        //       );
                        //     }
                        //     return SizedBox.shrink();
                        //   },
                        // ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Divider(height: 1, color: Color(0xFFE5E5E5)),
      ],
    );
  }

  bool showBatchrefreshButton() {
    var orderInfo = controller.state.orderInfo;
    var cartInfo = orderInfo['cartInfo'] ?? [];
    bool showApplyRefund =
        orderInfo['is_apply_refund'] == true &&
        orderInfo['refund_status'] == 0 &&
        cartInfo.length > 1 &&
        (orderInfo['paid'] == 1 ||
            (num.tryParse(orderInfo['paid']?.toString() ?? '0') != null &&
                num.parse(orderInfo['paid'].toString()) > 0)) &&
        orderInfo['type'] != 10 &&
        (orderInfo['type'] != 9 || orderInfo['shipping_type'] == 2) &&
        (orderInfo['type'] != 0 || (orderInfo['_status']?['_type'] != 2));
    return showApplyRefund;
  }

  Widget _buildAddressInfo() {
    var orderInfo = controller.state.orderInfo;
    if (orderInfo.isEmpty) {
      return SizedBox.shrink();
    }
    var realName = orderInfo['real_name'];
    var address = orderInfo['user_address'];
    var phone = orderInfo['user_phone'];
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      color: Colors.white,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.asset(Assets.images.common.local.path, width: 24, height: 24),
          SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("收货地址", style: TextStyle(fontWeight: FontWeight.w500)),
                SizedBox(height: 6),
                Text(
                  "$address",
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                Text(
                  '$realName $phone',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderStatus() {
    var orderInfo = controller.state.orderInfo;
    if (orderInfo.isEmpty) {
      return SizedBox.shrink();
    }
    var status = orderInfo['_status'];
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: .start,
        children: [
          Text(
            "${status['_title']}",
            style: TextStyle(fontSize: 24, fontWeight: .w600),
          ),
          SizedBox(height: 6),
          Text(
            "${status['_msg']}",
            style: TextStyle(fontSize: 14, color: Color(0xff999999)),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text("订单详情", style: TextStyle(color: Colors.black)),
      centerTitle: true,
      backgroundColor: Colors.white,
      elevation: 0,
      shadowColor: Colors.transparent,
      iconTheme: IconThemeData(color: Colors.black),
    );
  }
}
