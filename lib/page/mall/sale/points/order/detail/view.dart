import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/wigets/errorImage.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:live/page/mall/sale/points/order/detail/controller.dart';

class PointsOrderDetailView extends GetView<PointsOrderDetailController> {
  @override
  Widget build(BuildContext context) {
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
                _buildAddressInfo(),
                SizedBox(height: 8),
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
          OutlinedButton(
            onPressed: () {
              // 查看物流按钮点击事件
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
          ),
          SizedBox(width: 12),
          ElevatedButton(
            onPressed: () {
              // 确认收货按钮点击事件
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
          ),
        ],
      ),
    );
  }

  Widget _buildOrderInfo() {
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
                Text("兑换时间："),
                SizedBox(height: 20),
                Text("发货时间："),
              ],
            ),
          ),
          Expanded(
            child: DefaultTextStyle(
              style: TextStyle(fontSize: 12, color: Colors.grey),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text("1234567890"),
                  SizedBox(height: 20),
                  Text("2025-01-01 12:00:00"),
                  SizedBox(height: 20),
                  Text("2025-01-01 12:00:00"),
                  SizedBox(height: 20),
                  Text("2025-01-01 12:00:00"),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoodsList() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      color: Colors.white,
      child: Column(
        children: [
          _buildGoodsItem(),
          SizedBox(height: 32),

          Row(
            mainAxisAlignment: .spaceBetween,

            children: [Text("商品总积分"), Text("1700")],
          ),
          SizedBox(height: 8),
          Row(
            mainAxisAlignment: .spaceBetween,

            children: [Text("实付积分"), Text("1300")],
          ),
          SizedBox(height: 8),
          Row(
            mainAxisAlignment: .spaceBetween,
            children: [
              Text("商品总积分", style: TextStyle(fontSize: 16, fontWeight: .w600)),
              Text("1700", style: TextStyle(fontSize: 16, fontWeight: .w600)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGoodsItem() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: CachedNetworkImage(
            errorWidget: (context, url, error) => Errorimage(),
            imageUrl: "https://img.yzcdn.cn/vant/ipad.png",
            width: 80,
            height: 80,
          ),
        ),
        SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("商品名称", style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 6),
              Text("商品描述", style: TextStyle(fontSize: 12, color: Colors.grey)),
              SizedBox(height: 16),
              Row(
                children: [
                  Text(
                    "￥100",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                  ),
                  Spacer(),
                  Text("1 份"),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAddressInfo() {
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
                  "上海市浦东新区川沙新镇川环南路1049号",
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                Text(
                  '张三 13800138000',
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
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: .start,
        children: [
          Text("待收货", style: TextStyle(fontSize: 24, fontWeight: .w600)),
          SizedBox(height: 6),
          Text(
            "商家已发货，等带收货",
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
