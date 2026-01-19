import 'controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/gen/assets.gen.dart';


class LuckyBagView extends GetView<LuckyBagController> {
  const LuckyBagView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<LuckyBagController>(
      builder: (controller) {
        return Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Color(0xff111123),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(10),
              topRight: Radius.circular(10),
            ),
          ),
          width: Get.width,
        
          child: Column(
            mainAxisSize: MainAxisSize.min,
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
                  "超级福袋",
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
              SizedBox(height: 16),
        
              /// 倒计时时间
              GetBuilder<LuckyBagController>(
                id: 'lucky_bag_countdown',
                builder: (controller) {
        
        
        
                  
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Assets.images.live.dot.image(width: 6, height: 6),
                      SizedBox(width: 4),
                      Container(
                        height: 16,
                        width: 16,
                  
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(3),
                          color: Color.fromRGBO(255, 255, 255, 0.3),
                        ),
                        child: Center(
                          child: Text(
                            controller.state.time[0], 
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          ":",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                      Container(
                        height: 16,
                        width: 16,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(3),
                          color: Color.fromRGBO(255, 255, 255, 0.3),
                        ),
                        child: Center(
                          child: Text(
                            controller.state.time[1],
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                      ),
                      Text(
                        "后开奖",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      SizedBox(width: 4),
                      Assets.images.live.dot.image(width: 6, height: 6),
                    ],
                  );
                }
              ),
              SizedBox(height: 16),
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFF2B3372),
                      Color(0x402B3372), // rgba(43,51,114,0.25) = 0x40 alpha
                    ],
                  ),
                ),
                child: Row(
                  children: [
                    Assets.images.live.gift.image(width: 100, height: 100),
                    SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: .start,
                      children: [
                        Text(
                          "${controller.state.info['name'] ?? ''} ",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 16),
                        Text(
                          "${controller.state.info['number'] ?? 0}个福袋",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFF2B3372),
                      Color(0x402B3372), // rgba(43,51,114,0.25) = 0x40 alpha
                    ],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    Text(
                      "参与任务",
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                    SizedBox(height: 16),
                    Row(
                      children: [
                        Text(
                          "关注主播",
                          style: TextStyle(color: Colors.white, fontSize: 14),
                        ),
                        Spacer(),
                        Text(
                          controller.state.isLike ? "已完成" : "未完成",
                          style: TextStyle(color: Colors.white, fontSize: 14),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Text(
                          "和主播互动一次",
                          style: TextStyle(
                            color: Color.fromRGBO(255, 255, 255, 0.34),
                            fontSize: 14,
                          ),
                        ),
                        Spacer(),
                        Text(
                          controller.state.isMessageTask ? "已完成" : "未完成",
                          style: TextStyle(
                            color: Color.fromRGBO(255, 255, 255, 0.34),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16),
        
              SafeArea(
                top: false,
                child: GetBuilder<LuckyBagController>(
                  builder: (controller) {
                 
                    return Container(
                      width: Get.width,
                      height: 38,
                      decoration: BoxDecoration(
                        color: controller.state.info['user_status'] == 1 ? Color.fromARGB(255, 211, 184, 87) : Color(0xFFFF7100),
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                      ),
                      child: TextButton(
                        onPressed: () {
                          controller.toParticipate();
                        },
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          controller.state.info['user_status'] == 1 ? '已参与' : '立即参与',
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ),
                    );
                  }
                ),
              ),
              SizedBox(height: 16),
            ],
          ),
        );
      }
    );
  }
}
