import 'controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/wigets/errorImage.dart';
import 'package:pretty_qr_code/pretty_qr_code.dart';
import 'package:cached_network_image/cached_network_image.dart';

class OrderVerifyView extends GetView<OrderVerifyController> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<OrderVerifyController>(
      builder: (controller) {
        return Stack(
          children: [
            Scaffold(
              appBar: _buildAppBar(),

              body: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      _buildOrderStatus(),
                
                      Builder(
                        builder: (context) {
                          if (controller.isAdmin) {
                            return SizedBox.shrink();
                          }
                          return Column(
                            children: [
                                    SizedBox(height: 12),
                              _buildStoreInfo(),
                            ],
                          );
                        }
                      ),
                      SizedBox(height: 12),

                      ///订单操作
                      Builder(
                        builder: (context) {
                          if (controller.isAdmin) {
                            return SizedBox.shrink();
                          }
                          return _buildOrderAction();
                        }
                      ),
                      SizedBox(height: 12),
                      _buildGoodsList(),
                      SizedBox(height: 12),
                      _buildOrderInfo(),
                      SizedBox(height: 90),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Builder(
                builder: (context) {
                  if (controller.isAdmin) {
                    return SizedBox.shrink();
                  }
                  return Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    color: Colors.white,
                    child: _buildBottom(),
                  );
                }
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
            onTap: ()=> controller.toChat(),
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
              if (!showBatchrefreshButton()) {
                return SizedBox.shrink();
              }
              return OutlinedButton(
                onPressed: () => controller.toRefund(),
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
                  "申请退款",
                  style: TextStyle(color: Color(0xFFC66518), fontSize: 14),
                ),
              );
            },
          ),
          // SizedBox(width: 12),
          // ElevatedButton(
          //   onPressed: () {
          //     // 确认收货按钮点击事件
          //   },
          //   style: ElevatedButton.styleFrom(
          //     minimumSize: Size(80, 31),
          //     backgroundColor: Color(0xFFC66518),
          //     shape: RoundedRectangleBorder(
          //       borderRadius: BorderRadius.circular(33),
          //     ),
          //     elevation: 0,
          //   ),
          //   child: Text(
          //     "确认收货",
          //     style: TextStyle(color: Colors.white, fontSize: 14),
          //   ),
          // ),
        ],
      ),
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

  Widget _buildOrderInfo() {
    var orderInfo = controller.state.orderInfo;
    if (orderInfo.isEmpty) {
      return SizedBox.shrink();
    }
    var status = orderInfo['_status'];
    var payType = orderInfo['_payType'];
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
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
                SizedBox(height: 20),
                // Text("发货时间："),
                // SizedBox(height: 20),
                Text("支付方式"),
              ],
            ),
          ),
          Expanded(
            child: DefaultTextStyle(
              style: TextStyle(fontSize: 12, color: Colors.grey),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text("${orderInfo['order_id']}"),
                  SizedBox(height: 20),
                  Text("${orderInfo['_add_time']}"),
                  SizedBox(height: 20),
                  Text("${orderInfo['_pay_time']}"),
                  // SizedBox(height: 20),
                  // Text("2025-01-01 12:00:00"),
                  SizedBox(height: 20),
                  Text("${status['_payType']}"),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  ///商品列表
  Widget _buildGoodsList() {
    var orderInfo = controller.state.orderInfo;
    if (orderInfo.isEmpty) {
      return SizedBox.shrink();
    }
    var cartInfo = orderInfo['cartInfo'];
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),

      child: Column(
        children: [
          ListView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: _buildGoodsItem(cartInfo[index]),
              );
            },
            itemCount: cartInfo.length,
          ),
          SizedBox(height: 32),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("商品总价："),
              Builder(
                builder: (context) {
                  if (controller.state.isPoints) {
                    return Text( 
                      "${orderInfo['pay_integral']}积分",
                      style: TextStyle(fontWeight: FontWeight.w600),
                    );
                  }
                  return Text(
                    "￥${((double.tryParse(orderInfo['total_price'].toString()) ?? 0) + (double.tryParse(orderInfo['vip_true_price'].toString()) ?? 0)).toStringAsFixed(2)}",
                    style: TextStyle(fontWeight: FontWeight.w600),
                  );
                }
              ),
            ],
          ),
          // SizedBox(height: 8),
          // Row(
          //   mainAxisAlignment: .spaceBetween,

          //   children: [Text("实付金额："), Text("${orderInfo['pay_price']}")],
          // ),
          SizedBox(height: 8),
          Row(
            mainAxisAlignment: .spaceBetween,
            children: [
              Text("实付金额：", style: TextStyle(fontSize: 16, fontWeight: .w600)),
              Text(
                "¥ ${orderInfo['pay_price']}",
                style: TextStyle(fontSize: 16, fontWeight: .w600),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGoodsItem(cart) {
    var productInfo = cart['productInfo'];
    var attrInfo = productInfo['attrInfo'];
    return Row(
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
                "${productInfo['store_name']}",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 6),
              Text(
                "${attrInfo['suk']}",
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              Text(
                "${cart['cart_num'] ?? 1} 份",
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              SizedBox(height: 16),
              Row(
                children: [
                  Builder(
                    builder: (context) {
                      if (controller.state.isPoints) {
                        return Text(
                          "${cart['integral']}积分",
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                        );
                      }
                      return Text(
                        "￥${cart['pay_price']}",
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                      );
                    }
                  ),
                  Spacer(),
                  Builder(
                    builder: (context) {
                      if (controller.showRefundButton(cart)) {
                        return OutlinedButton(
                          onPressed: () {
                            controller.toRefundOneGoods(cart);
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
                      if (controller.canEvaluate(cart)) {
                        return Row(
                          children: [
                            SizedBox(width: 12),
                            OutlinedButton(
                              onPressed: () {
                                controller.toEvaluate(cart);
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
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  ///订单操作
  Widget _buildOrderAction() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: _showQrCode,
            child: Column(
              children: [
                Image.asset(
                  Assets.images.order.qrcode.path,
                  width: 48,
                  height: 48,
                ),
                Text(
                  "出示核销码",
                  style: TextStyle(fontSize: 12, color: Color(0xff999999)),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => controller.callPhone(),
            child: Column(
              children: [
                Image.asset(Assets.images.order.kefu.path, width: 48, height: 48),
                Text(
                  "联系核销",
                  style: TextStyle(fontSize: 12, color: Color(0xff999999)),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => controller.toAmap(),
            child: Column(
              children: [
                Image.asset(
                  Assets.images.order.local.path,
                  width: 48,
                  height: 48,
                ),
                Text(
                  "导航核销点",
                  style: TextStyle(fontSize: 12, color: Color(0xff999999)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  ///门店消息
  Widget _buildStoreInfo() {
    var orderInfo = controller.state.orderInfo;
    if (orderInfo.isEmpty) {
      return SizedBox.shrink();
    }
    var systemStore = orderInfo['system_store'];
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: CachedNetworkImage(
              errorWidget: (context, url, error) => Errorimage(),
              imageUrl: systemStore['image'] ?? '',
              width: 80,
              height: 80,
            ),
          ),
          SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Image.asset(
                    Assets.images.order.pgone.path,
                    width: 20,
                    height: 20,
                  ),
                  Text(
                    "${systemStore['phone']}",
                    style: TextStyle(fontWeight: .w500),
                  ),
                ],
              ),
              SizedBox(height: 10),
              Row(
                children: [
                  Image.asset(
                    Assets.images.order.store.path,
                    width: 20,
                    height: 20,
                  ),
                  Text(
                    "${systemStore['name']}",
                    style: TextStyle(fontWeight: .w500),
                  ),
                ],
              ),
              SizedBox(height: 4),
              Text(
                "地址：${systemStore['address']}",
                style: TextStyle(fontSize: 12, color: Color(0xff999999)),
              ),
              Text(
                "营业时间：每日${systemStore['day_time']}",
                style: TextStyle(fontSize: 12, color: Color(0xff999999)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  ///订单状态
  Widget _buildOrderStatus() {
    var orderInfo = controller.state.orderInfo;
    if (orderInfo.isEmpty) {
      return SizedBox.shrink();
    }
    var status = orderInfo['_status'];
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "${status['_title']}",
            style: TextStyle(fontSize: 24, fontWeight: .w600),
          ),
          SizedBox(height: 8),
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
      title: Text("订单核销", style: TextStyle(color: Colors.black)),
      centerTitle: true,
      backgroundColor: Colors.white,
      elevation: 0,
      shadowColor: Colors.transparent,
      iconTheme: IconThemeData(color: Colors.black),
    );
  }

  _showQrCode() async {
    controller.startScan();

    var orderInfo = controller.state.orderInfo;
    final qrCode = QrCode(8, QrErrorCorrectLevel.H)
      ..addData(orderInfo['verify_code']);
     await Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          width: 250,
          height: 270,
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: .spaceAround,
            children: [
              Text("核销信息", style: TextStyle(fontSize: 16, fontWeight: .w600)),
              SizedBox(
                width: 150,
                height: 150,
                child: PrettyQrView(
                  qrImage: QrImage(qrCode),
                  decoration: const PrettyQrDecoration(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    controller.stopScan();
  }
}
