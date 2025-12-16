import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:live/page/setting/address/controller.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/wigets/checkbox.dart';

class AddressView extends GetView<AddressController> {
  const AddressView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xfff9f9f9),
      appBar: _buildAppBar(),
      body: Stack(
        children: [
          ListView.builder(
            itemCount: 20,
            padding: EdgeInsets.only(left:  12,right: 12,bottom: 110),
            itemBuilder: (BuildContext context, int index) => Container(
              width: Get.width,
              padding: EdgeInsets.all(12),
              margin: EdgeInsets.only(bottom: 6, top: 6),
              decoration: BoxDecoration(color: Colors.white),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "详细地址详细地址详细地址",
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                  Text(
                    "湖南省-长沙市-岳麓区",
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  SizedBox(height: 8),
                  Text(
                    "张文-1511475630",
                    style: TextStyle(fontSize: 12, color: Color(0xff333333)),
                  ),
                  Divider(),
                  Row(
                    children: [
                      AppCheckbox(value: false),
                      SizedBox(width: 5),
                      Text("默认", style: TextStyle(fontSize: 12)),
                      Spacer(),
                      SizedBox(
                        height: 23,
                        width: 44,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.zero,
                          ),
                          onPressed: () {},
                          child: Text(
                            "删除",
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 8),
                      SizedBox(
                        height: 23,
                        width: 44,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.zero,
                          ),
                          onPressed: () {},
                          child: Text(
                            "修改",
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                ],
              ),
            ),
          ),
          Positioned(
            bottom: 32,

            child:    Container(
              padding: EdgeInsets.symmetric(horizontal: 16),
            width: Get.width,
            height: 54,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10), // 圆角大小
                ),
                backgroundColor: Color.fromRGBO(198, 101, 24, 1),
                shadowColor: WidgetStateColor.transparent,
              ),
              onPressed: (){
                Get.toNamed("${AppRouters.setting_address}/detail");
              },
              child: Text(
                "新增收货地址",
                style: TextStyle(fontSize: 18, color: Colors.white),
              ),
            ),
          ),)
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text("地址管理", style: TextStyle(color: Colors.black)),
      centerTitle: true,
      backgroundColor: Colors.white,
      elevation: 0,
      shadowColor: Colors.transparent,
      iconTheme: IconThemeData(color: Colors.black),
    );
  }
}
