import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/page/setting/about/controller.dart';

class AboutView extends GetView<AboutController> {
  const AboutView({super.key});


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: SizedBox(
        width:Get.width,
        child: Column(

          children: [
            SizedBox(height: 10),
            Image.asset(Assets.images.common.logo.path,height: 150,width: 150,),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(children: [
                      Text("版本号：",style: TextStyle(fontSize: 14,fontWeight: FontWeight.w500),),
                      Spacer(),
                      Text("更新版本",style: TextStyle(fontSize: 14,fontWeight: FontWeight.w500,color: Colors.blue),),
                      SizedBox(width: 10,),
                      Text("1.0.0",style: TextStyle(fontSize: 14,fontWeight: FontWeight.w500),),
                    ],),
                  ),
                  Divider(color: Colors.grey,thickness: 0.5,),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(children: [
                      Text("版本介绍",style: TextStyle(fontSize: 14,fontWeight: FontWeight.w500),),
                      Spacer(),
                      Text("详细介绍",style: TextStyle(fontSize: 14,fontWeight: FontWeight.w500),),
                    ],),
                  ),
                  Divider(color: Colors.grey,thickness: 0.5,),

                ],
              ),
            )


          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      shadowColor: Colors.transparent,
      title: Text('关于我们', style: TextStyle(color: Colors.black)),
      iconTheme: IconThemeData(color: Colors.black),
      centerTitle: true,
    );
  }
}