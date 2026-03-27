import 'package:get/get.dart';
import 'package:flutter/material.dart';

class CouponItem extends StatelessWidget {
  CouponItem({super.key, this.status = "normal", this.coupon = const {}});
  var status = "normal";
  var coupon = const {};

  var statuses = {
    "normal": {"textColor": Colors.white, "bgColor": Color(0xffFF9A6E)},
    "used": {"textColor": Colors.white, "bgColor": Color(0xffFFCBB5)},
    "expired": {"textColor": Colors.white, "bgColor": Color(0xff9A9A9A)},
    "used2": {"textColor": Color(0xff999999), "bgColor": Color(0xfff6f6f6)},
    "expired2": {"textColor": Color(0xff999999), "bgColor": Color(0xfff6f6f6)},
  };

  var types = {0: '通用券', 1: '品类券', 2: '商品券', 3: '品牌券'};

  @override
  Widget build(BuildContext context) {
    var statusInfo = statuses[status];
    return Stack(
      children: [
        DefaultTextStyle(
          style: TextStyle(color: statusInfo?["textColor"]),
          child: Container(
            margin: EdgeInsets.only(bottom: 12),
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              border: Border.all(color: Color(0xffDADADA)),
              color: statusInfo?["bgColor"],
              borderRadius: BorderRadius.circular(10),
            ),
            width: Get.width,
            child: Row(
              children: [
                Column(
                  children: [
                    Text(
                      "${coupon["coupon_title"]}",
                      style: TextStyle(fontSize: 16),
                    ),
                    Text(
                      "${coupon["coupon_price"]}元",
                      style: TextStyle(fontSize: 40),
                    ),
                    Builder(
                      builder: (context) {
                        if (coupon["use_min_price"] != null &&
                            coupon["use_min_price"] > 0) {
                          return Text(
                            "满${coupon["use_min_price"]}可用",
                            style: TextStyle(fontSize: 16),
                          );
                        } else {
                          return Text("无门槛券", style: TextStyle(fontSize: 16));
                        }
                      },
                    ),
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
                        Builder(
                          builder: (context) {
                            var type = types[coupon["type"]];
                            return Text(type ?? "");
                          },
                        ),
                        Builder(
                          builder: (context) {
                            if (coupon["coupon_time"] != null &&
                                coupon["coupon_time"] > 0) {
                              // 领取后X天内可用
                              return Text("领取后${coupon["coupon_time"]}天内可用");
                            } else {
                              // 显示有效期区间
                              // final startTime = coupon["start_time"];
                              final endTime = coupon["end_time"];
                              // String text = "";
                              // if (startTime != null &&
                              //     startTime.toString().isNotEmpty) {
                              //   text += "$startTime至";
                              // }
                              // if (endTime != null &&
                              //     endTime.toString().isNotEmpty) {
                              //   text += "$endTime";
                              // }
                              return Text("${endTime}到期");
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        // Positioned(
        //   top: 16,
        //   right: 16,
        //   child: SizedBox(
        //     height: 24,
        //     width: 80,
        //     child: ElevatedButton(
        //         style: ElevatedButton.styleFrom(
        //           elevation: 0,
        //           shape: RoundedRectangleBorder(borderRadius: BorderRadiusGeometry.circular(24)),
        //           backgroundColor: invalid? Color(0xff9A9A9A) : Color(0xffFF0000)
        //         ),
        //         onPressed: () {}, child: invalid? Text("已过期") : Text("去使用")),
        //   ),
        // ),
      ],
    );
  }
}
