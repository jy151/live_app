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
      appBar: _buildAppBar(),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            Row(
              children: [
                CategoryItem(label: "全部"),
                CategoryItem(label: "出售中"),
                CategoryItem(label: "仓库中"),
                CategoryItem(label: "已售馨"),
                CategoryItem(label: "库存警告"),
              ],
            ),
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
            children: [
              CachedNetworkImage(
                imageUrl: "imageUrl",
                errorWidget: (context, url, error) => Errorimage(),
                progressIndicatorBuilder: (context, url, progress) =>
                    LoadingImage(),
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
}
