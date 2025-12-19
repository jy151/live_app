import 'controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/wigets/search_input.dart';
import 'package:from_css_color/from_css_color.dart';
import 'package:live/wigets/category_tag_list.dart';
import 'package:cached_network_image/cached_network_image.dart';

class AllGoodsView extends GetView<AllGoodsController> {
  AllGoodsView({super.key});

  @override
  AllGoodsController controller = Get.put(AllGoodsController());
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fromCssColor("#F5F5F5"),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            child: Column(
              children: [
                //搜索框
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    child: SearchInput(
                      hintText: "搜索商品、品牌",
                      readOnly: true,
                      tap: () {
                        Get.toNamed(AppRouters.search);
                      },
                    ),
                  ),
                ),
                //商品分类
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SizedBox(
                    height: 80,
                    child: Row(
                      children: [
                        Expanded(
                          child: GetBuilder<AllGoodsController>(
                            builder: (_) {
                              return ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount:
                                    controller.state.goodsCategory.length,
                                itemBuilder: (context, index) {
                                  return GestureDetector(
                                    onTap: () =>
                                        controller.changeCategory(index),
                                    child: _buildGoodsCategory(index),
                                  );
                                },
                              );
                            },
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(color: Colors.white),
                          child: Row(
                            children: [
                              Image.asset(Assets.images.allGoods.bubble.path),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: 14,
                                    child: Text(
                                      "全部",
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  Icon(Icons.arrow_drop_down_sharp),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 16),
              ],
            ),
          ),
          SizedBox(height: 8),

          ///商品列表部分
          Expanded(
            child: Stack(
              children: [
                Container(
                  color: Colors.white,
                  child: Row(
                    children: [
                      Container(
                        color: fromCssColor("#F7F7F7"),
                        width: 94,
                        child: GetBuilder<AllGoodsController>(
                          builder: (controller) {
                            return ListView.builder(
                              padding: EdgeInsets.only(bottom: 80),
                              itemCount:
                                  controller.state.subCategoryList.length,
                              itemBuilder: (context, index) => GestureDetector(
                                onTap: () =>
                                    controller.changeSubCategory(index),
                                child: _buildSubCategory(index),
                              ),
                            );
                          },
                        ),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            SizedBox(height: 12),

                            ///二级 分类
                            Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                height: 20,
                                child: Row(
                                  children: [
                                    Expanded(child: CategoryTagList()),
                                    Icon(Icons.keyboard_arrow_down, size: 18),
                                  ],
                                ),
                              ),
                            ),
                            //===========商品列表
                            Expanded(
                              child: ListView.builder(
                                padding: EdgeInsets.only(bottom: 80),
                                itemCount: 10,
                                itemBuilder: (index, context) => Container(
                                  margin: EdgeInsets.only(bottom: 16),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  height: 104,
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        height: 104,
                                        clipBehavior: Clip.hardEdge,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: CachedNetworkImage(
                                          imageUrl:
                                              "https://picsum.photos/200/300.jpg",
                                          width: 104,
                                          height: 104,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                      SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              "望驼有机全脂驼粉12312312313123",
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            SizedBox(height: 4),
                                            Text(
                                              "已售1234件",
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: fromCssColor("#999999"),
                                              ),
                                            ),
                                            SizedBox(height: 4),
                                            Row(
                                              children: [
                                                Container(
                                                  padding: EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 2,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: fromCssColor(
                                                      "#FFEEE4",
                                                    ),
                                                    borderRadius:
                                                        BorderRadius.all(
                                                          Radius.circular(2),
                                                        ),
                                                  ),
                                                  child: Text(
                                                    "热卖单品",
                                                    style: TextStyle(
                                                      fontSize: 10,
                                                      color: fromCssColor(
                                                        "#F77924",
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Spacer(),

                                            Row(
                                              children: [
                                                Text.rich(
                                                  TextSpan(
                                                    children: [
                                                      TextSpan(text: "¥"),
                                                      TextSpan(
                                                        text: "17.55",
                                                        style: TextStyle(
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          fontSize: 20,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  style: TextStyle(
                                                    color: fromCssColor(
                                                      "#F15D39",
                                                    ),
                                                  ),
                                                ),
                                                Spacer(),
                                                Image.asset(
                                                  Assets.images.common.car.path,
                                                  width: 28,
                                                  height: 28,
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                //购物车
                Positioned.fill(
                  bottom: 16,
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      margin: EdgeInsets.symmetric(horizontal: 16),
                      padding: EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.all(Radius.circular(31)),
                        boxShadow: [
                          BoxShadow(
                            color: Color.fromRGBO(191, 191, 191, 0.25),
                            blurRadius: 8,
                            spreadRadius: 0,
                            offset: Offset(0, 0),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Image.asset(
                            Assets.images.common.car2.path,
                            height: 32,
                            width: 32,
                          ),
                          SizedBox(width: 25),
                          SizedBox(
                            height: 43,
                            child: Column(
                              children: [
                                Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(text: "¥"),
                                      TextSpan(
                                        text: "17",
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 20,
                                        ),
                                      ),
                                      TextSpan(text: ".00"),
                                    ],
                                  ),
                                  style: TextStyle(
                                    color: fromCssColor("#F15D39"),
                                  ),
                                ),
                                Spacer(),
                                Text(
                                  "查看明细",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Spacer(),
                          SizedBox(
                            height: 36,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: fromCssColor("#C66518"),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(21),
                                ),
                                shadowColor: Colors.transparent,
                                padding: EdgeInsets.symmetric(horizontal: 16),
                              ),
                              onPressed: () {},
                              child: Text("去结算（10）"),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubCategory(int index) {
    var item = controller.state.subCategoryList[index];
    var label = item['cate_name'] ?? "暂无分类名称";
    var selected = item['id'] == controller.state.currentSubCategoryId;

    var selectStatus = {
      "selected": {
        'textStyle': TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
        'bgColor': fromCssColor("#ffffff"),
      },
      "unselected": {
        'textStyle': TextStyle(fontSize: 12, fontWeight: FontWeight.w400),
        'bgColor': fromCssColor("#f5f5f5"),
      },
    };

    var status = selected
        ? selectStatus['selected']
        : selectStatus['unselected'];

    return Container(
      decoration: BoxDecoration(color: status?['bgColor']! as Color),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Center(
          child: Text(label, style: status?['textStyle']! as TextStyle),
        ),
      ),
    );
  }

  Widget _buildGoodsCategory(int index) {
    return GetBuilder<AllGoodsController>(
      builder: (controller) {
        var selectStatus = {
          "selected": {
            'labelColor': fromCssColor("#FFFFFF"),
            'labelBgColor': fromCssColor("#C66518"),
            'borderColor': fromCssColor("#C66518"),
          },
          "unselected": {
            'labelColor': fromCssColor("#999999"),
            'labelBgColor': Colors.transparent,
            'borderColor': Colors.transparent,
          },
        };
        var item = controller.state.goodsCategory[index];
        var selected = item['id'] == controller.state.currentCategoryId;
        var label = item['cate_name'] ?? "暂无分类名称";
        Map<String, Color>? status = selected
            ? selectStatus['selected']
            : selectStatus['unselected'];

        return Padding(
          padding: const EdgeInsets.only(right: 16),
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: status!['borderColor']!, width: 1),
                  borderRadius: BorderRadius.circular(1000),
                ),
                child: Center(
                  child: CachedNetworkImage(
                    imageUrl: item['big_pic'] ?? "",
                    width: 46,
                    height: 46,
                  ),
                ),
              ),
              SizedBox(height: 6),
              Container(
                decoration: BoxDecoration(
                  color: status['labelBgColor']!,
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                child: Text(
                  label ?? "",
                  style: TextStyle(color: status['labelColor']!),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
