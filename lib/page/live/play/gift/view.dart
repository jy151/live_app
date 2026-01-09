import 'controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class LivePlayGiftView extends GetView<LivePlayGiftController> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<LivePlayGiftController>(
      builder: (controller) => Container(
        decoration: BoxDecoration(
          color: Color(0xff111123),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(10),
            topRight: Radius.circular(10),
          ),
        ),
        width: Get.width,
        height: 380,
        child: Column(
          children: [
            SizedBox(height: 16),
            ShaderMask(
              shaderCallback: (Rect bounds) {
                return LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFF496FF), Color(0xFF90A1FC)],
                  transform: GradientRotation(
                    64.29006080641456 * 3.1415926 / 180,
                  ),
                ).createShader(bounds);
              },
              child: Text(
                "我的礼物",
                textAlign: TextAlign.left,
                style: TextStyle(
                  fontFamily: 'PangMenZhengDao',
                  fontWeight: FontWeight.w400,
                  fontSize: 24,
                  fontStyle: FontStyle.normal,
                  textBaseline: TextBaseline.alphabetic,
                  color: Colors.white, // Will be masked by shader
                  letterSpacing: 0,
                ),
              ),
            ),
            Expanded(
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  childAspectRatio: 110 / 166,
                  crossAxisCount: 4,
                  mainAxisSpacing: 5,
                  crossAxisSpacing: 5,
                ),
                itemCount: controller.state.list.length,
                padding: EdgeInsets.only(left: 10, right: 10, top: 10),
                itemBuilder: (context, index) {
                  var item = controller.state.list[index];

                  ///选中样式
                  if (controller.state.selectIndex == index) {
                    return GestureDetector(
                      onTap: () => controller.sendGift(item),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Color.fromRGBO(255, 255, 255, 0.37),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          children: [
                            AspectRatio(
                              aspectRatio: 1,
                              child: CachedNetworkImage(
                                imageUrl: item['image'],
                                fit: BoxFit.cover,
                              ),
                            ),
                            Spacer(),
                            Text(
                              item['title'],
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                            Spacer(),
                            // INSERT_YOUR_CODE
                            Container(
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: Color(0xFFD799FE),
                                borderRadius: BorderRadius.only(
                                  bottomLeft: Radius.circular(10),
                                  bottomRight: Radius.circular(10),
                                ),
                              ),
                              padding: EdgeInsets.symmetric(vertical: 2),
                              child: Center(
                                child: Text(
                                  "送TA",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return GestureDetector(
                    onTap: () => controller.selectGift(index),
                    child: Container(
                      color: Colors.transparent,
                      child: Column(
                        children: [
                          CachedNetworkImage(
                            imageUrl: item['image'],
                            width: 100,
                            height: 100,
                          ),
                          Spacer(),
                          Text(
                            item['title'],
                            style: TextStyle(color: Colors.white, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
