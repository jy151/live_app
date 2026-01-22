import 'controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/gen/assets.gen.dart';

class LuckyBagView extends StatelessWidget {
  final int id;
  final Function(bool isSuccess) changeStatus;
  LuckyBagView({super.key, required this.id, required this.changeStatus});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<LuckyBagController>(
      init: LuckyBagController(id: id, changeStatus: changeStatus),
      builder: (controller) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 251,
              width: 231,
              decoration: BoxDecoration(
                color: Colors.transparent,
                image: DecorationImage(
                  image: AssetImage(Assets.images.live.luckyBg.path),
                  fit: BoxFit.fill,
                ),
              ),
              child: Column(
                children: [
                  SizedBox(height: 43),
                  GetBuilder<LuckyBagController>(
                    id: 'lucky_bag_countdown',
                    builder: (controller) {
                      if (controller.state.applyStatus != -1) {
                        return SizedBox();
                      }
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
                              color: Color(0xffFFD1BF),
                            ),
                            child: Center(
                              child: Text(
                                controller.state.time[0],
                                style: TextStyle(
                                  color: Color(0xffF74B45),
                      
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
                              color: Color(0xffFFD1BF),
                            ),
                            child: Center(
                              child: Text(
                                controller.state.time[1],
                                style: TextStyle(
                                  color: Color(0xffF74B45),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ),
                          ),
                          Text(
                            "后结束",
                            style: TextStyle(
                           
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
                  SizedBox(height: 10),
                  Assets.images.live.luckOk.image(width: 100, height: 100),
                  SizedBox(height: 22,),
                  Builder(
                    builder: (context) {
                      if ( controller.state.applyStatus == 1) {
                       return  Text("恭喜获得福袋", style: TextStyle(  color: Color(0xffF74B45), fontSize: 16, fontWeight: FontWeight.w600),);
                        
                      }
                      if ( controller.state.applyStatus == 0) {
                        return Text("很遗憾，暂未获得", style: TextStyle(  color: Color(0xffF74B45), fontSize: 16, fontWeight: FontWeight.w600),);
                      }

                      return Column(
                        children: [
                          Text("${controller.state.info['name']}", style: TextStyle(  color: Color(0xffF74B45), fontSize: 16, fontWeight: FontWeight.w600),),
                          Text(
                            "${controller.state.info['total_stock']}个福袋",
                            style: TextStyle(
                              color: Color(0xffF74B45),
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      );
                    }
                  )
                ],
              ),
            ),
            SizedBox(height: 16),
            GestureDetector(
              onTap: () {
                if (controller.state.applyStatus == -1) {
                  controller.toParticipate();
                }else{
                  Get.back(result: controller.state.applyStatus == 1 || controller.state.applyStatus == 0);
                }
              },
              child: Container(
                height: 44,
                width: 185,
                decoration: BoxDecoration(
                  image: DecorationImage(image: AssetImage(Assets.images.live.luckyBut.path), fit: BoxFit.fill),
                ),
                child: Center(
                  child: Builder(
                    builder: (context) {
                      if (controller.state.applyStatus != -1) {
                        return Text("我知道了", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),);
                      }
                      return Text("立即抢福袋", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),);
                    }
                  ),
                ),
              ),
            )
          ],
        );
      },
    );
  }
}
