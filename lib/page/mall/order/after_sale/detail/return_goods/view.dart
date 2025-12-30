import 'controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/wigets/errorImage.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ReturnGoodsView extends GetView<ReturnGoodsController> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<ReturnGoodsController>(
      builder: (controller) {
        return Scaffold(
          backgroundColor: Color(0xffF5F5F5),
          appBar: _buildAppBar(),
          body: SingleChildScrollView(
            padding: EdgeInsets.only(bottom: 80),
            child: Column(
              children: [
                SizedBox(height: 8),
                _buildGoodsCard(controller),
                SizedBox(height: 8),
                _buildFastReturnInfo(controller),
                SizedBox(height: 8),
                _buildExpressForm(),
                SizedBox(height: 8),
                _buildReturnDesc(),
              ],
            ),
          ),
          bottomNavigationBar: _buildBottomButton(),
        );
      },
    );
  }

  /// 顶部商品信息卡片
  Widget _buildGoodsCard(ReturnGoodsController controller) {
    final orderInfo = controller.state.orderInfo;
    if (orderInfo.isEmpty) {
      return SizedBox.shrink();
    }
    final goodsList = orderInfo['cartInfo'] ?? [];
    if (goodsList.isEmpty) {
      return SizedBox.shrink();
    }
    final item = goodsList[0];
    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: _buildGoodsItem(item),
    );
  }

  Widget _buildGoodsItem(dynamic item) {
    final productInfo = item['productInfo'] ?? {};
    final attrInfo = productInfo['attrInfo'] ?? {};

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
                "${productInfo['store_name'] ?? ''}",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 6),
              Text(
                "${attrInfo['suk'] ?? ''}",
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              SizedBox(height: 16),
              Row(
                children: [
                  Text(
                    "￥${item['pay_price'] ?? ''}",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                  ),
                  Spacer(),
                  Text("${item['cart_num'] ?? 0} 份"),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// 快递退回信息卡片
  Widget _buildFastReturnInfo(ReturnGoodsController controller) {
    final orderInfo = controller.state.orderInfo;
    if (orderInfo.isEmpty) {
      return SizedBox.shrink();
    }
    return Container(
      width: Get.width,
      color: Colors.white,
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "快速退回信息",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
          SizedBox(height: 8),
          Text(
            "${orderInfo['real_name'] ?? ''}  ${orderInfo['user_phone'] ?? ''}",
            style: TextStyle(fontSize: 14, color: Colors.black),
          ),
          SizedBox(height: 4),
          Text(
            "${orderInfo['user_address'] ?? ''}",
            style: TextStyle(fontSize: 13, color: Color(0xff999999)),
          ),
        ],
      ),
    );
  }

  /// 物流公司、物流单号
  Widget _buildExpressForm() {
    return Container(
      width: Get.width,
      color: Colors.white,
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Column(
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text("物流公司"),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                GetBuilder<ReturnGoodsController>(
                  builder: (controller) {
                    final selected = controller.state.selectedExpress;
                    final name = selected != null ? selected['name'] ?? '' : '';
                    return Text(
                      name.isEmpty ? "请选择快递公司" : name,
                      style: TextStyle(color: Color(0xff333333)),
                    );
                  },
                ),
                Icon(Icons.chevron_right, size: 18, color: Color(0xffC4C4C4)),
              ],
            ),
            onTap: () {
              _showExpressList();
            },
          ),
          Divider(height: 1),
          SizedBox(height: 4),
          Row(
            children: [
              Text("物流单号"),
              SizedBox(width: 24),
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    hintText: "请输入退货的物流单号",
                    hintStyle: TextStyle(
                      fontSize: 14,
                      color: Color(0xffC4C4C4),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 快递公司选择弹窗
  void _showExpressList() {
    final controller = Get.find<ReturnGoodsController>();
    final list = controller.state.express_list;
    if (list.isEmpty) return;

    showModalBottomSheet(
      context: Get.context!,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(10),
          topRight: Radius.circular(10),
        ),
      ),
      clipBehavior: Clip.hardEdge,
      builder: (context) {
        return Container(
          width: double.infinity,
          height: 400, // 固定高度，内部可滚动
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          color: Colors.white,
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "选择快递公司",
                  style: TextStyle(
                    fontSize: 16,
                    color: Color(0xFF222222),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 8),
                Expanded(
                  child: ListView.builder(
                    itemCount: list.length,
                    itemBuilder: (context, index) {
                      final item = list[index] as Map<String, dynamic>;
                      final selected =
                          controller.state.selectedExpress?['id'] == item['id'];
                      return GestureDetector(
                        onTap: () {
                          controller.selectExpress(item);
                          Navigator.of(context).pop();
                        },
                        child: Container(
                          color: Colors.transparent,
                          child: Row(
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12.0,
                                ),
                                child: Text(
                                  item['name'] ?? '',
                                  style: TextStyle(fontSize: 16),
                                ),
                              ),
                              Spacer(),
                              if (selected)
                                Icon(
                                  Icons.check,
                                  size: 18,
                                  color: Color(0xffC66518),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// 退货说明 + 上传凭证
  Widget _buildReturnDesc() {
    final images = controller.state.refund_img;
    return Container(
      width: Get.width,
      color: Colors.white,
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "退货说明",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              Text(
                "0/100",
                style: TextStyle(fontSize: 12, color: Color(0xff999999)),
              ),
            ],
          ),
          SizedBox(height: 8),
          Container(
            height: 120,
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Color(0xffF7F7F7),
              borderRadius: BorderRadius.circular(8),
            ),
            child: TextField(
              maxLines: null,
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: "选填，请您详细填写备注说明",
                hintStyle: TextStyle(fontSize: 13, color: Color(0xffC4C4C4)),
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
                            controller.deleteImage(index);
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

  Widget _buildBottomButton() {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: SafeArea(
        top: false,
        child: SizedBox(
          width: double.infinity,
          height: 44,
          child: ElevatedButton(
            onPressed: () {
              controller.submitExpress();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFFC66518),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              elevation: 0,
            ),
            child: Text(
              "申请退款",
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text("退回商品", style: TextStyle(color: Colors.black)),
      centerTitle: true,
      backgroundColor: Colors.white,
      elevation: 0,
      shadowColor: Colors.transparent,
      iconTheme: IconThemeData(color: Colors.black),
    );
  }
}
