import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/wigets/errorImage.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:live/page/mall/sale/points/order/verify/controller.dart';

class PointsOrderVerifyView extends GetView<PointsOrderVerifyController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),

      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            _buildOrderStatus(),
            SizedBox(height: 12),
            _buildStoreInfo(),
            SizedBox(height: 12),

            ///订单操作
            _buildOrderAction(),
            SizedBox(height: 12),
            _buildGoodsList(),
            SizedBox(height: 12),
            _buildOrderInfo(),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderInfo() {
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
                Text("兑换时间："),
                SizedBox(height: 20),
                Text("发货时间："),
                SizedBox(height: 20),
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
                  Text("1234567890"),
                  SizedBox(height: 20),
                  Text("2025-01-01 12:00:00"),
                  SizedBox(height: 20),
                  Text("2025-01-01 12:00:00"),
                  SizedBox(height: 20),
                  Text("2025-01-01 12:00:00"),
                  SizedBox(height: 20),
                  Text("微信支付"),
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
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),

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
          Column(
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
          Column(
            children: [
              Image.asset(Assets.images.order.kefu.path, width: 48, height: 48),
              Text(
                "联系核销",
                style: TextStyle(fontSize: 12, color: Color(0xff999999)),
              ),
            ],
          ),
          Column(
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
        ],
      ),
    );
  }

  ///门店消息
  Widget _buildStoreInfo() {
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
              imageUrl: "https://img.yzcdn.cn/vant/ipad.png",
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
                  Text("门店电话", style: TextStyle(fontWeight: .w500)),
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
                  Text("门店名称", style: TextStyle(fontWeight: .w500)),
                ],
              ),
              SizedBox(height: 4),
              Text(
                "地址：长沙市岳麓区西中心a1栋1121",
                style: TextStyle(fontSize: 12, color: Color(0xff999999)),
              ),
              Text(
                "营业时间：每日09:00-09:00",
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
          Text("待核销", style: TextStyle(fontSize: 24, fontWeight: .w600)),
          SizedBox(height: 8),
          Text(
            "待核销，请到核销点进行核销",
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
}
