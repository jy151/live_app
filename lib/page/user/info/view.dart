
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/page/setting/controller.dart';
import 'package:live/page/user/info/controller.dart';
import 'package:live/router/app_routers.dart';

class SettingInfoView extends GetView<SettingInfoController>{
  const SettingInfoView({super.key});


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar:_buildAppBar(),
      body: SizedBox(
        width: Get.width,
        child: SingleChildScrollView(
          child: Column(
            children: [

            SizedBox(height: 12,),
            Stack(
              children: [
                CircleAvatar(radius: 50,backgroundImage: NetworkImage("https://picsum.photos/200/200.jpg"),),
                Positioned(
                    right: 0,
                    bottom: 0,
                    child: Image.asset(Assets.images.common.edit2.path,width: 32,height: 32,))
              ],
            ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(children: [
                  _buildInput(label: "昵称"),
                  _buildInput(label: "手机号",readOnly: true,onTap: (){
                    Get.toNamed(AppRouters.user_bind_phone);
                  },suffix:Icon(Icons.chevron_right,size: 32,color: Colors.grey,)),
                  _buildInput(label: "地区",suffix:Icon(Icons.chevron_right,size: 32,color: Colors.grey,)),
                  _buildInput(label: " ID"),
                  _buildInput(label: "所属门店"),
                  _buildInput(label: "账号注销",defaultValue: "注销后无法恢复",suffix:Icon(Icons.chevron_right,size: 32,color: Colors.grey,),readOnly: true,onTap: (){

                  }),
                  SizedBox(height: 32,),
                  SizedBox(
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
                      onPressed: controller.save,
                      child: Text(
                        "保存修改",
                        style: TextStyle(fontSize: 18, color: Colors.white),
                      ),
                    ),
                  ),
                  SizedBox(height: 32,),

                ],),
              )

          ],),
        ),
      )
    );
  }

 Widget _buildInput({required String label,String? defaultValue,Widget? suffix, bool readOnly =  false,Function? onTap}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(height: 16,),
      Text(label,style: TextStyle(fontSize: 16,fontWeight: FontWeight.w500,color: Color(0xff78828A)),),
      SizedBox(height: 8,),
      Container(
        height: 53,
        decoration: BoxDecoration(
          border: Border.all(color: Color(0xFFF7B830)),
          borderRadius: BorderRadius.circular(100),
        ),
        child: Row(
          children: [
            Expanded(
              child: Center(
                child: TextField(
                  controller: TextEditingController(text: defaultValue),
                  onTap: ()=>onTap?.call(),

                  readOnly: readOnly,
                  style: TextStyle(fontSize: 16),
                  decoration: InputDecoration(

                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 16),
                  ),
                ),
              ),
            ),
            suffix ?? Container(),
            SizedBox(width: 16,)
          ],
        ),
      ),
    ],
  );
  }


  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      shadowColor: Colors.transparent,
      title: Text('个人信息', style: TextStyle(color: Colors.black)),
      iconTheme: IconThemeData(color: Colors.black),
      centerTitle: true,
    );
  }
}