import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:from_css_color/from_css_color.dart';
import 'package:get/get.dart';
import 'package:live/gen/assets.gen.dart';

import 'controller.dart';

class SkuView extends GetView<SkuController> {
  const SkuView({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadiusGeometry.only(
            topRight: Radius.circular(20),
            topLeft: Radius.circular(20),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 100,
                  width: 100,
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: CachedNetworkImageProvider(
                        "https://picsum.photos/400/400?random=1",
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: "¥"),
                          TextSpan(
                            text: "17",
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 20,
                            ),
                          ),
                          TextSpan(text: ".00"),
                        ],
                      ),
                      style: TextStyle(color: fromCssColor("#F15D39")),
                    ),
                    Text("库存：200", style: TextStyle(color: Colors.grey)),
                  ],
                ),
              ],
            ),
            //规格
            SizedBox(height: 8),
            ListView.builder(
              physics: NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: 2,
              itemBuilder: (context, index) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "颜色",
                    style: TextStyle(fontWeight: FontWeight.w500, fontSize: 16),
                  ),
                  SizedBox(height: 8),
                  //规格列表
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: List.generate(3, (i) {
                      return _buildTagItem(label: "属性");
                    }),
                  ),
                ],
              ),
            ),
            // 地址选择
            Text(
              "收货方式",
              style: TextStyle(fontWeight: FontWeight.w500, fontSize: 16),
            ),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _buildTagItem(label: "到店审核"),
                _buildTagItem(label: "邮寄"),
              ],
            ),
            SizedBox(height: 12),
            _buildAddress(),
            //数量
            Row(children: [
              Text("数量",style: TextStyle(fontSize: 16,fontWeight: FontWeight.w600),),
              Spacer(),
              Image.asset(Assets.images.common.minus.path, width: 16, height: 16),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text("1",style: TextStyle(fontWeight: FontWeight.w500,fontSize: 16)),
              ),

              Image.asset(Assets.images.common.add.path, width: 16, height: 16),
            ],),
            SizedBox(height: 74,),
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
                onPressed: (){
                  Get.back();
                },
                child: Text(
                  "确认",
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ),

            SizedBox(height: 32,)


          ],
        ),
      ),
    );
  }

  Widget _buildAddress() {
    return Container(
      height: 76,
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Color(0xffF9F9F9),
        borderRadius: BorderRadiusGeometry.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.asset(Assets.images.common.local.path, width: 24, height: 24),
          SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [Text("湖南省长沙市岳麓区梅溪湖步步高鑫天气"),
              Text("张三  12029282938",style: TextStyle(color: Colors.grey),)
              ],
            ),
          ),
          Center(child: Image.asset(Assets.images.common.right.path,width: 24,height: 24,),),

        ],
      ),
    );
  }

  Widget _buildTagItem({bool select = false, required String label}) {
    var statuses = {
      'select': {
        'borderColor': 0xffC66518,
        'bgColor': 0xffFEF5F0,
        'labelColor': 0xffC66518,
      },
      'unSelect': {
        'borderColor': 0xffF6F6F6,
        'bgColor': 0xffF6F6F6,
        'labelColor': 0xff4B4B4B,
      },
    };
    var status = select ? statuses['select'] : statuses['unSelect'];

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      decoration: BoxDecoration(
        color: Color(status!['bgColor']!),
        border: Border.all(color: Color(status['borderColor']!)),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(label, style: TextStyle(color: Color(status['labelColor']!))),
    );
  }
}
