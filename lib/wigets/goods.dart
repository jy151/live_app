import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/wigets/errorImage.dart';
import 'package:live/router/app_routers.dart';
import 'package:from_css_color/from_css_color.dart';
import 'package:cached_network_image/cached_network_image.dart';

///商品选项
class GoodsItem extends StatelessWidget {
  GoodsItem({super.key, this.item = const {}, this.onTap});
  var item = {};
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        GestureDetector(
          onTap: () {
            onTap?.call();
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
                    borderRadius: BorderRadius.all(Radius.circular(9)),
                  ),
                  child: CachedNetworkImage(
                    errorWidget: (context, url, error) => Errorimage(),
                    imageUrl: item['image'] ?? "",
                    fit: BoxFit.fitWidth,
                  ),
                ),
                // SizedBox(height: 2),
                // Container(
                //   padding: EdgeInsets.all(2),
                //   decoration: BoxDecoration(
                //     borderRadius: BorderRadius.all(Radius.circular(2)),
                //     color: fromCssColor("#59CE32"),
                //   ),
                //   child: Text(
                //     "新品",
                //     style: TextStyle(color: Colors.white, fontSize: 12),
                //   ),
                // ),
                SizedBox(height: 2),

                Text(
                  "${item['store_name']}",
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),

                Builder(
                  builder: (context) {
                    if (item['store_label']?.isEmpty ?? true) {
                      return SizedBox.shrink();
                    }
                    return Column(
                      children: [
                        SizedBox(height: 8),
                        SizedBox(
                          height: 20,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: item['store_label']?.length ?? 0,
                            itemBuilder: (context, index) {
                              var label = item['store_label'][index];

                              return GoodsTag(text: label['label_name'] ?? "");
                            },
                          ),
                        ),
                      ],
                    );
                  },
                ),
                SizedBox(height: 8),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: "折后价 "),
                      TextSpan(
                        text: "${item['price']}",
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 18,
                        ),
                      ),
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
          child: Image.asset(
            Assets.images.common.car.path,
            width: 28,
            height: 28,
          ),
        ),
      ],
    );
  }
}

/// 商品表情
class GoodsTag extends StatelessWidget {
  GoodsTag({super.key, this.text = ""});
  var text = "";
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: fromCssColor("#FFEEE4"),
        borderRadius: BorderRadius.all(Radius.circular(2)),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 10, color: fromCssColor("#F77924")),
      ),
    );
  }
}


///商品详情弹窗