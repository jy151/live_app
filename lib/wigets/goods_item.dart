import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/wigets/goods.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/router/app_routers.dart';
import 'package:from_css_color/from_css_color.dart';
import 'package:cached_network_image/cached_network_image.dart';

class HorizontalGoodsItem extends StatelessWidget {
  HorizontalGoodsItem({super.key, required this.goods});
  var goods;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Container(
            height: 104,
            width: 104,
            clipBehavior: Clip.hardEdge,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(6)),
            child: CachedNetworkImage(imageUrl: goods['image']),
          ),
          SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  goods['store_name'],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    "已售300件",
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ),
                SizedBox(
                  height: 20,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: goods['store_label']?.length ?? 0,
                    itemBuilder: (context, index) {
                      var label = goods['store_label'][index];

                      return Padding(
                        padding: const EdgeInsets.only(right: 3),
                        child: GoodsTag(text: label['label_name'] ?? ""),
                      );
                    },
                  ),
                ),

                ///价格
                Spacer(),
                Row(
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: "¥"),
                          TextSpan(
                            text: getPriceUnit(goods['price'], type: 0),
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 17,
                            ),
                          ),
                          TextSpan(
                            text: ".${getPriceUnit(goods['price'], type: 1)}",
                          ),
                        ],
                      ),
                      style: TextStyle(color: fromCssColor("#F15D39")),
                    ),
                    Spacer(),
                    SizedBox(
                      width: 80,
                      height: 31,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          //圆角
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          backgroundColor: Color(0xffC66518),
                          padding: EdgeInsets.all(0),
                          elevation: 0,
                        ),
                        onPressed: () {
                          Get.toNamed(
                            AppRouters.mall_goods_detail,
                            arguments: {'id': goods['id']},
                          );
                        },
                        child: Text("立即购买"),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
