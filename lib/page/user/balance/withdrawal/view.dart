import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/wigets/checkbox.dart';

import 'controller.dart';

class WithdrawalView extends GetView<WithdrawalController> {
  const WithdrawalView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false, // 默认就是 true
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: EdgeInsets.only(top: 20, bottom: 30, left: 12, right: 12),
            child: Row(
              children: [
                Text("提现方式"),
                SizedBox(width: 8),
                Image.asset(
                  Assets.images.common.wechat.path,
                  height: 16,
                  width: 16,
                ),
                SizedBox(width: 8),
                Text("提现到微信零钱", style: TextStyle(fontWeight: FontWeight.w500)),
                Spacer(),
                AppCheckbox(value: true),
              ],
            ),
          ),
          Expanded(
            child: Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Color(0xfff9f9f9),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(10),
                  topRight: Radius.circular(10),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 20),
                  Row(
                    children: [
                      Container(width: 3, height: 16, color: Color(0xffE0A21D)),
                      SizedBox(width: 5,),
                      Text("提现金额",style: TextStyle(fontWeight: FontWeight.w500),)
                    ],
                  ),
                  SizedBox(height: 20),
                  SizedBox(
                    height: 59,
                    child: Row(children: [
                      Text("￥",style: TextStyle(fontSize: 32,fontWeight: FontWeight.bold),),
                      SizedBox(width: 6,),
                      Container(height: 50,width: 2,color: Color(0xffD9D9D9),),
                      SizedBox(width: 6,),
                      Expanded(child: TextField(
                        style: TextStyle(fontSize: 32),
                        decoration: InputDecoration(
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                        hintText: "请输入充值金额"

                      ),))


                    ],),
                  ),
                  SizedBox(height: 5,),
                  Divider(height: 2, color: Color(0xffF1F1F1),),
                  SizedBox(height: 5,),
                  Text.rich(TextSpan(children: [
                    TextSpan(text: "可提现800.22元，"),
                    TextSpan(text: "全部提现",style:TextStyle(color: Color(0xffF15D39))),

                  ])),
                  Spacer(),
                  Container(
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
                        Get.toNamed(AppRouters.common_success,arguments: {
                          "title":"提现成功",
                          "label":"提现成功"
                        });
                      },
                      child: Text(
                        "确定提取",
                        style: TextStyle(fontSize: 18, color: Colors.white),
                      ),
                    ),
                  ),
                  SizedBox(height: 32,),


                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text("提现", style: TextStyle(color: Colors.black)),
      centerTitle: true,
      backgroundColor: Colors.white,
      elevation: 0,
      shadowColor: Colors.transparent,
      iconTheme: IconThemeData(color: Colors.black),
    );
  }
}
