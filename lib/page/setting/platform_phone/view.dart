import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:from_css_color/from_css_color.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:live/page/setting/platform_phone/controller.dart';

class PlatformPhoneView extends GetView<PlatformPhoneController> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<PlatformPhoneController>(
      builder: (controller) {
        return Scaffold(
          appBar: _buildAppBar(),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 22),
                Text("有问题请随时联系我们", style: TextStyle(fontWeight: .w600)),
                SizedBox(height: 10),
                Container(
                  width: Get.width,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    crossAxisAlignment: .start,
                    children: [
                      Padding(
                        padding: EdgeInsets.all(10),
                        child: Text(
                          "门店电话",
                          style: TextStyle(fontWeight: .w500),
                        ),
                      ),
                      Container(
                        height: 1,

                        width: Get.width,
                        color: fromCssColor("#E5E5E5"),
                      ),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: controller.list.length,
                        itemBuilder: (context, index) {
                          return _buildPhoneItem(controller.list[index]);
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  _buildPhoneItem(item) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 16),
      child: Row(
        children: [
          Text("门店电话：${item}", style: TextStyle(color: Colors.grey)),
          Spacer(),
          SizedBox(
            height: 30,
            width: 85,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                elevation: 0,
                padding: EdgeInsets.zero,
                backgroundColor: fromCssColor("#FE6F09"),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(6)),
                ),
              ),
              onPressed: () {
                controller.callPhone(item);
              },
              child: Row(
                mainAxisAlignment: .spaceAround,
                children: [
                  Image.asset(
                    Assets.images.common.phone.path,
                    width: 16,
                    height: 16,
                  ),

                  Text("呼叫"),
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
      backgroundColor: Colors.white,
      shadowColor: Colors.transparent,
      title: Text('平台电话', style: TextStyle(color: Colors.black)),
      iconTheme: IconThemeData(color: Colors.black),
      centerTitle: true,
    );
  }
}
