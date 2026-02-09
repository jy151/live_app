import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/page/live/play/red_bag/controller.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart';

class RedBagView extends StatelessWidget {
  final int id;
  final String title;
  final Function(bool isSuccess) changeStatus;
  RedBagView({super.key, required this.id, required this.title, required this.changeStatus});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<RedBagController>(
      init: RedBagController(id: id, changeStatus: changeStatus),
      builder: (controller) {
        return GestureDetector(
          onTap: () {
            controller.applyRedBag();
          },
          child: Builder(
            builder: (context) { 
              if (controller.status == -1) {
                return Stack(
                  children: [
                    Assets.images.live.openRed.image(width: 210,height: 273),
                    Positioned(
                      top: 130,
                      left: 0,
                      right: 0,
                      child: Center(child: Text(title, style: TextStyle(color:  Colors.white, fontSize: 18, fontWeight: FontWeight.w600),)),
                    ),
                  ],
                );
              }
              return Container(
                height: 339,
                width: 255,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage(Assets.images.live.regBg.path),
                    fit: BoxFit.fill,
                  ),
                ),
                child: Column(
                  children: [
                    Builder(
                      builder: (context) {
                        if (!controller.isSuccess) {
                          return Column(children: [
                            SizedBox(height: 84),
                            Assets.images.live.redIcon.image(width: 124,height: 126),
                            SizedBox(height: 21),
                            Text("很抱歉差点就中了，再接再厉！",style: TextStyle(color: Color(0xffF74B45), fontSize: 15, fontWeight: FontWeight.w600),),

                          ],);
                          
                        }
                        return Column(
                          children: [
                            SizedBox(height: 110),
                            Text(
                              "${controller.money} 元",
                              style: TextStyle(
                                color: Color(0xffF74B45),
                                fontSize: 38,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: 51),
                            Column(
                              children: [
                                  Text(
                                  controller.title,
                                  style: TextStyle(
                                    color: Color(0xffF74B45),
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  "恭喜获得红包",
                                  style: TextStyle(
                                    color: Color(0xffF74B45),
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                    Spacer(),
                    GestureDetector(
                      onTap: () {
                        Get.back();
                      },
                      child: Container(
                        height: 44,
                        width: 185,
                        decoration: BoxDecoration(
                          image: DecorationImage(
                            image: AssetImage(Assets.images.live.luckyBut.path),
                            fit: BoxFit.fill,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            "我知道了",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 16),
                  ],
                ),
              );
            }
          ),
        );
      },
    );
  }
}
