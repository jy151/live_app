import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:live/page/auth/setting_password/controller.dart';
import 'package:live/page/auth/widgets/widgets.dart';

class SettingPasswordView extends GetView<SettingPasswordController>{
  const SettingPasswordView({super.key});


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body:  Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(height: 72),
              Text(
                '设置密码',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 72),
              GetBuilder<SettingPasswordController>(
                  builder: (context) {
                    return buildTextField(
                        initValue: controller.state.password,
                        onChanged: (value) => controller.state.password = value,
                        hitText: "请输入密码",
                        obscureText:controller.state.showPassword,
                        keyboardType: TextInputType.visiblePassword,
                        label: "密码",
                        suffix:GestureDetector(
                          onTap: controller.changeShowPassword,
                          child: GetBuilder<SettingPasswordController>(
                              builder: (context) {
                                if(controller.state.showPassword){
                                  return Icon(Icons.visibility_off, color: Colors.grey);
                                }
                                return Icon(Icons.visibility, color: Colors.grey);
                              }
                          ),
                        )
                    );
                  }
              ),
              SizedBox(height: 32,),
              GetBuilder<SettingPasswordController>(
                  builder: (context) {
                    return buildTextField(
                        initValue: controller.state.confirmPassword,
                        onChanged: (value) => controller.state.confirmPassword = value,
                        hitText: "请确认密码",
                        obscureText:controller.state.showConfirmPassword,
                        keyboardType: TextInputType.visiblePassword,
                        label: "确认密码",
                        suffix:GestureDetector(
                          onTap: controller.changeShowConfirmPassword,
                          child: GetBuilder<SettingPasswordController>(
                              builder: (context) {
                                if(controller.state.showConfirmPassword){
                                  return Icon(Icons.visibility_off, color: Colors.grey);
                                }
                                return Icon(Icons.visibility, color: Colors.grey);
                              }
                          ),
                        )
                    );
                  }
              ),
              Spacer(),
              SizedBox(
                width: Get.width,
                height: 54,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20), // 圆角大小
                    ),
                    backgroundColor: Color.fromRGBO(198, 101, 24, 1),
                    shadowColor: WidgetStateColor.transparent,
                  ),
                  onPressed: controller.next,
                  child: Text(
                    "下一步",
                    style: TextStyle(fontSize: 18, color: Colors.white),
                  ),
                ),
              ),
              SizedBox(
                height: 72,
              )

            ])),

    );
  }


  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      shadowColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      iconTheme: IconThemeData(color: Colors.grey),
      title: Text(
        "找回密码",
        style: TextStyle(  fontWeight: FontWeight.bold),
      ),
    );
  }
}