import 'dart:math';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:from_css_color/from_css_color.dart';
import 'package:get/get.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/router/app_routers.dart';



///商品选项
class GoodsItem extends StatelessWidget {
  const GoodsItem({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        GestureDetector(
          onTap:(){
            Get.toNamed(AppRouters.mall_goods_detail);
          },
          child: Container(
            padding: EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.all(Radius.circular(9)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  clipBehavior: Clip.hardEdge,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.all(
                      Radius.circular(9),
                    ),
                  ),
                  child: CachedNetworkImage(
                    imageUrl: Random().nextInt(3) % 2 == 0
                        ? "https://picsum.photos/100/100?random=1"
                        : "https://picsum.photos/200/300.jpg",
                    fit: BoxFit.fitWidth,
                  ),
                ),
                SizedBox(height: 2),
                Container(
                  padding: EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.all(
                      Radius.circular(2),
                    ),
                    color: fromCssColor("#59CE32"),
                  ),
                  child: Text(
                    "新品",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                    ),
                  ),
                ),
                SizedBox(height: 2),

                Text(
                  "韩国X-5夹心巧克力代餐能量棒原味144g糖果送123123123123123",
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 16),
                Row(
                  children: [
                    GoodsTag(),
                    SizedBox(width: 4),
                    GoodsTag(),
                  ],
                ),
                SizedBox(height: 16),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: "折后价 "),
                      TextSpan(text: "¥17.55",style: TextStyle(fontWeight: FontWeight.w600,fontSize: 20)),
                    ],
                  ),
                  style: TextStyle(color: fromCssColor("#F15D39")),
                ),
              ],
            ),
          ),
        ),
        Positioned(
            bottom: 8,
            right: 9,
            child: Image.asset(Assets.images.common.car.path,width: 28,height: 28,)
        )
      ],
    );
  }







}


/// 商品表情
class GoodsTag extends StatelessWidget{
  const GoodsTag({super.key});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: fromCssColor("#FFEEE4"),
        borderRadius: BorderRadius.all(
          Radius.circular(2),
        ),
      ),
      child: Text(
        "热卖单品",
        style: TextStyle(
          fontSize: 10,
          color: fromCssColor("#F77924"),
        ),
      ),
    );
  }
}


///商品详情弹窗