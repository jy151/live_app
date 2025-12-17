import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CouponItem extends StatelessWidget {
  const CouponItem({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        DefaultTextStyle(
          style: TextStyle(color: Colors.white),
          child: Container(
            margin: EdgeInsets.only(bottom: 12),
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              color: Color(0xffFF9A6E),
              borderRadius: BorderRadiusGeometry.circular(10),
            ),
            width: Get.width,

            child: Row(
              children: [
                Column(
                  children: [
                    Text("新人劵", style: TextStyle(fontSize: 16)),

                    Text("70元", style: TextStyle(fontSize: 40)),
                    Text("无门槛", style: TextStyle(fontSize: 16)),
                  ],
                ),
                Row(
                  children: [
                    SizedBox(width: 12),
                    Container(height: 56, width: 1, color: Colors.white),
                    SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "商品无门槛70元劵",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text("2025.02.31至2025.04.31"),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        Positioned(
          top: 16,
          right: 16,
          child: SizedBox(
            height: 24,
            width: 80,
            child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadiusGeometry.circular(24)),
                  backgroundColor: Color(0xffFF0000)
                ),
                onPressed: () {}, child: Text("去使用")),
          ),
        ),
      ],
    );
  }
}
