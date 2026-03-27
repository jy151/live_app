import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/wigets/checkbox.dart';
import 'package:live/wigets/errorImage.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:live/page/mall/order/evaluate/controller.dart';
import 'package:cached_network_image/cached_network_image.dart';

class OrderEvaluateView extends GetView<OrderEvaluateController> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<OrderEvaluateController>(
      builder: (controller) {
        return Scaffold(
          appBar: _buildAppBar(),
          body: Column(
            children: [
              _buildHeader(),
              SizedBox(height: 10),
              Expanded(child: _buildFooter()),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.all(16),
      color: Colors.white,
      child: Column(
        children: [
          Row(
            children: [
              CachedNetworkImage(
                imageUrl: controller.state.product['image'] ?? '',
                width: 40,
                height: 40,
                errorWidget: (context, url, error) => Errorimage(),
              ),
              SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("${controller.state.product['store_name']}", style: TextStyle(fontWeight: FontWeight.bold)),
                    Text(
                            "${controller.state.product['attrInfo']['suk']}",
                            style: TextStyle(fontSize:12, color: Color(0xff999999,)),
                          ),
                ],
              ),
            ],
          ),
          SizedBox(height: 10),
          Row(
            children: [
              Text("商品评价", style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(width: 10),
              GestureDetector(
                onTap: () => controller.changeReplyScore(1),
                child: _buildLevel(
                  "差评",
                  Assets.images.evaluate.c.image(width: 28, height: 28),
                  Assets.images.evaluate.cSelect.image(width: 28, height: 28),
                  isSelected: controller.state.reply_scorereply_score == 1,
                ),
              ),
              SizedBox(width: 10),
              GestureDetector(
                onTap: () => controller.changeReplyScore(2),
                child: _buildLevel(
                  "中评",
                  Assets.images.evaluate.z.image(width: 28, height: 28),
                  Assets.images.evaluate.zSelect.image(width: 28, height: 28),
                  isSelected: controller.state.reply_scorereply_score == 2,
                ),
              ),
              SizedBox(width: 10),
              GestureDetector(
                onTap: () => controller.changeReplyScore(3),
                child: _buildLevel(
                  "好评",
                  Assets.images.evaluate.h.image(width: 28, height: 28),
                  Assets.images.evaluate.hSelect.image(width: 28, height: 28),
                  isSelected: controller.state.reply_scorereply_score == 3,
                ),
              ),
            ],
          ),
          SizedBox(height: 10),
          Container(
            height: 135,
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Color(0xffF5F5F5),
              borderRadius: BorderRadius.circular(10),
            ),
            child: TextField(
              maxLines: 5,
              onChanged: (value) {
                controller.state.comment = value;
              },
              decoration: InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                hintText: "商品满足你的期待么？说说你的想法，分享给想买的他们吧～（最多输入100字）",
              ),
            ),
          ),
          SizedBox(height: 10),
          // 图片上传区域
          Builder(
            builder: (context) {
              var images = controller.state.pics;
              return SizedBox(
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
                                controller.deletePic(index);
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
              );
            },
          ),
          SizedBox(height: 10),
          // Row(
          //   children: [
          //     AppCheckbox(value: false, onChanged: (value) {}),
          //     SizedBox(width: 5),
          //     Text(
          //       "匿名评价",
          //       style: TextStyle(fontSize: 12, color: Color(0xff999999)),
          //     ),
          //   ],
          // ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: EdgeInsets.all(16),
      color: Colors.white,
      child: Column(
        children: [
          Row(
            children: [
              Text("商品质量", style: TextStyle(fontSize: 15, fontWeight: .w500)),
              SizedBox(width: 10),
              RatingBar.builder(
                itemSize: 18,
                initialRating: controller.state.product_score.toDouble(),
                minRating: 1,
                direction: Axis.horizontal,
                allowHalfRating: true,
                itemCount: 5,
                tapOnlyMode: true,
                itemPadding: EdgeInsets.symmetric(horizontal: 4.0),
                itemBuilder: (context, _) =>
                    Icon(Icons.star, color: Colors.amber),
                onRatingUpdate: (rating) {
                  controller.state.product_score = rating.toInt();
                  controller.update();
                },
              ),
            ],
          ),
          SizedBox(height: 10),
          Row(
            children: [
              Text("服务态度", style: TextStyle(fontSize: 15, fontWeight: .w500)),
              SizedBox(width: 10),
              RatingBar.builder(
                itemSize: 18,
                initialRating: controller.state.service_score.toDouble(),
                minRating: 1,
                direction: Axis.horizontal,
                allowHalfRating: true,
                itemCount: 5,
                tapOnlyMode: true,
                itemPadding: EdgeInsets.symmetric(horizontal: 4.0),
                itemBuilder: (context, _) =>
                    Icon(Icons.star, color: Colors.amber),
                onRatingUpdate: (rating) {
                  controller.state.service_score = rating.toInt();
                  controller.update();
                },
              ),
            ],
          ),
          SizedBox(height: 10),
          Row(
            children: [
              Text("物流服务", style: TextStyle(fontSize: 15, fontWeight: .w500)),
              SizedBox(width: 10),
              RatingBar.builder(
                itemSize: 18,
                initialRating: controller.state.delivery_score.toDouble(),
                minRating: 1,
                maxRating: 5,
                direction: Axis.horizontal,
                allowHalfRating: true,
                tapOnlyMode: true,
                itemCount: 5,
                itemPadding: EdgeInsets.symmetric(horizontal: 4.0),
                itemBuilder: (context, _) =>
                    Icon(Icons.star, color: Colors.amber),
                onRatingUpdate: (rating) {
                  controller.state.delivery_score = rating.toInt();
                  controller.update();
                },
              ),
            ],
          ),
          Spacer(),
          SizedBox(
            width: 316,
            height: 46,
            child: ElevatedButton(
              onPressed: () {
                // 提交评价按钮点击事件
                controller.submitEvaluate();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFFC66518),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 0,
              ),
              child: Text(
                "提交评价",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          Spacer(),
        ],
      ),
    );
  }

  Widget _buildLevel(
    String level,
    Widget icon,
    Widget selectedIcon, {
    bool isSelected = false,
  }) {
    return Row(
      children: [
        isSelected ? selectedIcon : icon,
        Text(
          level,
          style: TextStyle(
            fontSize: 12,
            color: isSelected ? Color(0xffF15D39) : Color(0xff999999),
            fontWeight: .w500,
          ),
        ),
      ],
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text("商品评价", style: TextStyle(color: Colors.black)),
      centerTitle: true,
      backgroundColor: Colors.white,
      elevation: 0,
      shadowColor: Colors.transparent,
      iconTheme: IconThemeData(color: Colors.black),
    );
  }
}
