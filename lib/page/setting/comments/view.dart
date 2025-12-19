import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:get/get.dart';
import 'package:live/wigets/checkbox.dart';

import 'controller.dart';

class CommentsView extends GetView<CommentsController> {
  const CommentsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false, // 默认就是 true
      backgroundColor: Color(0xfff9f9f9),
      appBar: _buildAppBar(),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.only(left: 24,top: 24,bottom: 27),
              decoration: BoxDecoration(color: Colors.white),
              child: Row(
                children: [
                  CircleAvatar(radius: 33, backgroundColor: Colors.grey),
                  SizedBox(width: 16,),
                  Text("用户名",style: TextStyle(fontSize: 16,fontWeight: FontWeight.w600),)
                ],
              ),
            ),
            SizedBox(height: 12,),
            Container(
              color: Colors.white,
              height: 144,
              padding: EdgeInsets.all(12),
              child: TextField(
                maxLines: 4,
                style: TextStyle(color: Color(0xff999999)),
                decoration: InputDecoration(
                  hintText: "请输入您要反馈的问题",
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero
                ),
              )
            ),
            SizedBox(height: 12,),
            Row(children: [

              AppCheckbox(value: true),
              SizedBox(width: 4,),
              Text("匿名评价",style: TextStyle(color: Color(0xff666666)),)
            ],),
            Spacer(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: Get.width,
                height: 40,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10), // 圆角大小
                    ),
                    backgroundColor: Color.fromRGBO(198, 101, 24, 1),
                    shadowColor: WidgetStateColor.transparent,
                  ),
                  onPressed: (){},
                  child: Text(
                    "提交",
                    style: TextStyle(fontSize: 18, color: Colors.white),
                  ),
                ),
              ),
            ),
            SizedBox(height: 32,),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text("意见管理", style: TextStyle(color: Colors.black)),
      centerTitle: true,
      backgroundColor: Colors.white,
      elevation: 0,
      shadowColor: Colors.transparent,
      iconTheme: IconThemeData(color: Colors.black),
    );
  }
}
