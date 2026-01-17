import 'package:live/gen/assets.gen.dart';

import 'controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/wigets/errorImage.dart';
import 'package:live/wigets/loading_image.dart';
import 'package:live/wigets/category_list.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:cached_network_image/cached_network_image.dart';

class AdminGoodsListView extends GetView<AdminGoodsListController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xfff9f9f9),
      appBar: _buildAppBar(),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CategoryItem(label: "全部"),
                CategoryItem(label: "出售中"),
                CategoryItem(label: "仓库中"),
                CategoryItem(label: "已售馨"),
                CategoryItem(label: "库存警告"),
              ],
            ),
            SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: 10,
                itemBuilder: (context, index) =>
                    _buildGoodsItem(context, index),
              ),
            ),
          ],
        ),
      ),
    );
  }

  _buildGoodsItem(context, index) {
    return Container(
      padding: EdgeInsets.all(16),
      margin: EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Color(0xFFFFFFFF),
        boxShadow: [
          BoxShadow(
            color: Color.fromRGBO(175, 175, 175, 0.25),
            blurRadius: 4,
            offset: Offset(0, 0),
          ),
        ],
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: .start,
            children: [
              CachedNetworkImage(
                height: 68,
                width: 68,
                imageUrl: "imageUrl",
                errorWidget: (context, url, error) => Errorimage(),
                progressIndicatorBuilder: (context, url, progress) =>
                    LoadingImage(),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,

                  children: [
                    SizedBox(
                      height: 68,
                      child: Column(
                        crossAxisAlignment: .start,
                        children: [
                          Text(
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            "商品名称",
                          ),
                          Spacer(),
                          Text(
                            "销量：1000  库存：500",
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xff999999),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 8),
                    Row(
                      children: [
                        //金额
                        Row(
                          children: [
                            Assets.images.admin.integral.image(
                              width: 14,
                              height: 14,
                            ),
                            SizedBox(width: 8),

                            Text(
                              "99.00",
                              style: TextStyle(
                                fontSize: 20,
                                color: Color(0xffFF5722),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        Spacer(),
                        Container(
                          width: 65,
                          height: 30,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(100),
                            border: Border.all(
                              // border: 1px solid #C66518;
                              color: Color(0xffC66518),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            "下架",
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xffC66518),
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => showBottomSheet(),
                          child: Container(
                            width: 65,
                            height: 30,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(100),
                              color: Color(0xffC66518),
                            ),
                            child: Text(
                              "编辑",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white,
                              ),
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
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text("商品管理", style: TextStyle(color: Colors.black)),
      centerTitle: true,
      backgroundColor: Color(0xfff7f7f7),
      elevation: 0,
      shadowColor: Colors.transparent,
      iconTheme: IconThemeData(color: Colors.black),
    );
  }

  void showBottomSheet() {
    Get.bottomSheet(
      Container(
        color: Colors.white,
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Center(child: Text("修改积分余额")),
                onTap: () {
                  Get.toNamed("${Get.currentRoute}/integral");
                },
              ),
              Divider(height: 1),
              ListTile(
                title: Center(child: Text("修改库存")),
                onTap: () {
                  Get.toNamed("${Get.currentRoute}/stock");
                },
              ),
              Divider(height: 1),
              ListTile(
                title: Center(child: Text("取消")),
                onTap: () {
                  Get.back();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
