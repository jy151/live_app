import 'controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/wigets/checkbox.dart';
import 'package:live/wigets/errorImage.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_keyboard_visibility/flutter_keyboard_visibility.dart';

class OrderRefundReasonView extends GetView<OrderRefundReasonController> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<OrderRefundReasonController>(
      builder: (context) {
        return KeyboardDismissOnTap(
          child: Scaffold(
            backgroundColor: Color(0xfff7f7f7),
            appBar: _buildAppBar(),
            body: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Column(
                  children: [
                    _buildGoodsList(),
                    SizedBox(height: 12),
                    _buildOrderInfo(),
                    SizedBox(height: 12),
                    _buildReasonList(controller.state.refund_images),
                    SizedBox(height: 32),
                    _buildBottomButton(),
                    SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  ///底部按钮
  _buildBottomButton() {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.symmetric(horizontal: 16),
      width: Get.width,
      height: 54,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10), // 圆角大小
          ),
          backgroundColor: Color.fromRGBO(198, 101, 24, 1),
          shadowColor: WidgetStateColor.transparent,
        ),
        onPressed: () {
          controller.applyRefund();
        },
        child: Text(
          "申请退款",
          style: TextStyle(fontSize: 18, color: Colors.white),
        ),
      ),
    );
  }

  ///申请原因列表
  _buildReasonList(List<String> list) {
    // 模拟图片列表，正式实现时请用controller来管理
    final List<String> images = list; // 本地图片或网络图片的路径列表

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
            "申请说明",
            style: TextStyle(
              fontSize: 16,
              color: Color(0xFF222222),
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 12),
          Container(
            width: double.infinity,
            height: 90,
            decoration: BoxDecoration(
              color: Color(0xFFF7F7F7),
              borderRadius: BorderRadius.circular(10),
            ),
            padding: EdgeInsets.all(12),
            child: TextField(
              controller: TextEditingController(text: controller.state.text),
              onChanged: (value) {
                controller.state.text = value;
              },
              maxLines: null,
              minLines: 4,
              style: TextStyle(fontSize: 14, color: Color(0xFF333333)),
              decoration: InputDecoration(
                hintText: "请填写备注说明",
                hintStyle: TextStyle(color: Color(0xFFBDBDBD), fontSize: 14),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          SizedBox(height: 16),
          // 图片上传区域
          SizedBox(
            width: double.infinity,
            child: GridView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              // 只能上传 3 张图片
              itemCount: (images.length < 3) ? images.length + 1 : 3,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1,
              ),
              itemBuilder: (context, index) {
                // 不是最后一个就显示图片，否则显示上传按钮
                if (index < images.length) {
                  return Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          images[index],
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                                color: Color(0xFFF7F7F7),
                                child: Icon(
                                  Icons.broken_image,
                                  color: Colors.grey,
                                  size: 32,
                                ),
                              ),
                        ),
                      ),
                      Positioned(
                        right: 0,
                        top: 0,
                        child: InkWell(
                          onTap: () {
                            // 删除图片，实现方法请根据你的controller来写
                          },
                          child: Container(
                            padding: EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.5),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.close,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                } else {
                  // 上传图片按钮
                  return OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      side: BorderSide(color: Color(0xFFE6E6E6)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      backgroundColor: Colors.white,
                    ),
                    onPressed: () {
                      // 限制只能上传3张图片
                      if (images.length < 3) {
                        controller.uploadImage();
                      }
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.camera_alt_outlined,
                          color: Color(0xFFBDBDBD),
                          size: 28,
                        ),
                        SizedBox(height: 8),
                        Text(
                          "上传图片",
                          style: TextStyle(
                            color: Color(0xFF222222),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  ///订单信息
  _buildOrderInfo() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: DefaultTextStyle(
        style: TextStyle(fontSize: 16, color: Color(0xff333333)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: .spaceBetween,
              children: [
                Text("退款金额："),
                Text(
                  "-¥${controller.state.refund_amount}",
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 16,
                    color: Color(0xFFF15D39),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Divider(height: 4),
            ),
            GestureDetector(
              onTap: () {
                _showReturnType();
              },
              child: Row(
                mainAxisAlignment: .spaceBetween,
                children: [
                  Text("售后类型"),
                  Spacer(),
                  Text(
                    controller.state.returnGoods[controller.state.refund_type],
                  ),
                  ImageIcon(
                    Assets.images.common.right.provider(),
                    color: Color(0xff999999),
                    size: 16,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Divider(height: 4),
            ),
            Row(
              mainAxisAlignment: .spaceBetween,
              children: [Text("退货件数"), Text("*${controller.state.refund_num}")],
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Divider(height: 4),
            ),
            GestureDetector(
              onTap: () {
                _showReason();
              },
              child: Row(
                mainAxisAlignment: .spaceBetween,
                children: [
                  Text("申请原因"),
                  Spacer(),
                  Text("${controller.state.refund_reason_wap_explain} "),
                  ImageIcon(
                    Assets.images.common.right.provider(),
                    color: Color(0xff999999),
                    size: 16,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  ///商品列表
  _buildGoodsList() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: ListView.builder(
        padding: EdgeInsets.zero,
        shrinkWrap: true,
        physics: NeverScrollableScrollPhysics(),
        itemCount: controller.state.cartList.length,
        itemBuilder: (context, index) =>
            _buildGoodsItem(controller.state.cartList[index]),
      ),
    );
  }

  ///商品item
  _buildGoodsItem(item) {
    var productInfo = item['productInfo'];
    var attrInfo = productInfo['attrInfo'];
    return Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10), 
            child: CachedNetworkImage(
              errorWidget: (context, url, error) => Errorimage(),
              imageUrl: "${productInfo['image']}",
              width: 80,
              height: 80,
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  productInfo['store_name'] ?? '',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 9),
                Text(
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  "SKU:${attrInfo?['suk'] ?? ''}",
                  style: TextStyle(fontSize: 12, color: Color(0xff999999)),
                ),
                SizedBox(height: 9),
                Text(
                  "数量: ${item['cart_num'] ?? 0}",
                  style: TextStyle(fontSize: 12, color: Color(0xff999999)),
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
      title: Text("申请退货", style: TextStyle(color: Colors.black)),
      centerTitle: true,
      backgroundColor: Colors.white,
      elevation: 0,
      shadowColor: Colors.transparent,
      iconTheme: IconThemeData(color: Colors.black),
    );
  }

  _showReason() {
    showModalBottomSheet(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(10),
          topRight: Radius.circular(10),
        ),
      ),
      clipBehavior: Clip.hardEdge,
      context: Get.context!,
      builder: (context) => Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(color: Colors.white),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                child: Text(
                  "退款原因",
                  style: TextStyle(
                    fontSize: 16,
                    color: Color(0xFF222222),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: controller.state.refundReason.length,
                itemBuilder: (context, index) => GestureDetector(
                  onTap: () {
                    controller.selectReason(
                      controller.state.refundReason[index],
                    );
                  },
                  child: Container(
                    color: Colors.transparent,
                    child: Row(
                      children: [
                        // Checkbox(value: controller.state.returnGoods[index], onChanged: (value) {
                        //   controller.state.returnGoods[index] = value;
                        // }),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Text(
                            controller.state.refundReason[index],
                            style: TextStyle(fontSize: 16),
                          ),
                        ),
                        Spacer(),
                        AppCheckbox(
                          value:
                              controller.state.text ==
                              controller.state.refundReason[index],
                          onChanged: (value) {
                            controller.selectReason(
                              controller.state.refundReason[index],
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
      ),
    );
  }

  _showReturnType() {
    showModalBottomSheet(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(10),
          topRight: Radius.circular(10),
        ),
      ),
      clipBehavior: Clip.hardEdge,
      context: Get.context!,
      builder: (context) => Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(color: Colors.white),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                child: Text(
                  "退货类型",
                  style: TextStyle(
                    fontSize: 16,
                    color: Color(0xFF222222),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: controller.state.returnGoods.length,
                itemBuilder: (context, index) => GestureDetector(
                  onTap: () {
                    controller.selectReturnType(index);
                  },
                  child: Container(
                    color: Colors.transparent,
                    child: Row(
                      children: [
                        // Checkbox(value: controller.state.returnGoods[index], onChanged: (value) {
                        //   controller.state.returnGoods[index] = value;
                        // }),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Text(
                            controller.state.returnGoods[index],
                            style: TextStyle(fontSize: 16),
                          ),
                        ),
                        Spacer(),
                        AppCheckbox(
                          value: controller.state.refund_type == index,
                          onChanged: (value) {
                            controller.selectReturnType(index);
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
      ),
    );
  }
}
