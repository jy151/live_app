import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:from_css_color/from_css_color.dart';

class GoodsItem extends StatelessWidget {
  const GoodsItem({Key? key}) : super(key: key);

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
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6)
            ), 
            child: CachedNetworkImage(
              imageUrl: "https://picsum.photos/300/300?random=2",
            ),
          ),
          SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "望驼有机全脂驼粉营养健康/官11123123132",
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
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: fromCssColor("#FFEEE4"),
                        borderRadius: BorderRadius.all(Radius.circular(2)),
                      ),
                      child: Text(
                        "热卖单品",
                        style: TextStyle(
                          fontSize: 10,
                          color: fromCssColor("#F77924"),
                        ),
                      ),
                    ),
                    SizedBox(width: 4),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: fromCssColor("#FFEEE4"),
                        borderRadius: BorderRadius.all(Radius.circular(2)),
                      ),
                      child: Text(
                        "热卖单品",
                        style: TextStyle(
                          fontSize: 10,
                          color: fromCssColor("#F77924"),
                        ),
                      ),
                    ),
                  ],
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
                            text: "17",
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 17,
                            ),
                          ),
                          TextSpan(text: ".00"),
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
                        onPressed: () {},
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
