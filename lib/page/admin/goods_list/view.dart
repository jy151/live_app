import 'controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/wigets/errorImage.dart';
import 'package:live/wigets/loading_image.dart';
import 'package:live/wigets/category_list.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:cached_network_image/cached_network_image.dart';


class AdminGoodsListView extends GetView<AdminGoodsListController> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<AdminGoodsListController>(
      builder: (controller) {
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
                    GestureDetector(
                      onTap: () {
                        controller.changeType(-1);
                      },
                      child: CategoryItem(label: "全部",select: controller.state.type == -1)),
                    GestureDetector(
                      onTap: () {
                        controller.changeType(1);
                      },
                      child: CategoryItem(label: "出售中",select: controller.state.type == 1)),
                    GestureDetector(
                      onTap: () {
                        controller.changeType(2);
                      },
                      child: CategoryItem(label: "仓库中",select: controller.state.type == 2)),
                    GestureDetector(
                      onTap: () {
                        controller.changeType(4);
                      },
                      child: CategoryItem(label: "已售馨",select: controller.state.type == 4)),
                    GestureDetector(
                      onTap: () {
                        controller.changeType(5);
                      },
                      child: CategoryItem(label: "库存警告",select: controller.state.type == 5)),
                  ],
                ),
                SizedBox(height: 16),
                Expanded(
                  child: SmartRefresher(
                    controller: controller.refreshController,
                    onRefresh: controller.onRefresh,
                    onLoading: controller.onLoading,
                    enablePullDown: true,
                    enablePullUp: true,
                    child: ListView.builder(
                      itemCount: controller.state.list.length,
                      itemBuilder: (context, index) =>
                          _buildGoodsItem(context, index),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }
    );
  }

  _buildGoodsItem(context, index) {
    var item = controller.state.list[index];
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
                imageUrl: item['image'],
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
                            "¥${item['title']}",
                          ),
                          Spacer(),
                          Text(
                            "销量：${item['sales']}  库存：${item['stock']}",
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
                            SizedBox(width: 8),
                            Text(
                              "${item['integral']}积分",
                              style: TextStyle(
                                fontSize: 16,
                                color: Color(0xffFF5722),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        Spacer(),
                        GestureDetector(
                          onTap: () => controller.onTakeGoods(item),
                          child: Container(
                            width: 65,
                            height: 30,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(100),
                              border: Border.all(
                                // border: 1px solid #C66518;
                                color: item['is_show'] == 1 ? Color(0xffC66518) : Color(0xff999999),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              item['is_show'] == 1 ? "下架" : "上架",
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xffC66518),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => showBottomSheet(item),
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

  void showBottomSheet(item) async {
   await  Get.bottomSheet(
      Container(
        color: Colors.white,
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Center(child: Text("修改积分余额")),
                onTap: () {
                  Get.back();
                  Get.toNamed("${Get.currentRoute}/integral", arguments: {'id': item['id'],'product_id': item['product_id']});
                },
              ),
              Divider(height: 1),
              ListTile(
                title: Center(child: Text("修改库存")),
                onTap: () { 
                  Get.back();
                  Get.toNamed("${Get.currentRoute}/stock", arguments: {'id': item['id'],'product_id': item['product_id']});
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
