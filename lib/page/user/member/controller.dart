import 'dart:ui';

import 'package:get/get.dart';
import 'package:live/gen/assets.gen.dart';

class MemberController extends GetxController{
  MemberState state = MemberState();


  void onIndexChanged(int value) {
    state.currentIndex = value;
    update();
  }
}

class MemberState {
  ///等级索引
  int currentIndex = 0;

  /// vip样式
  List vipStyles = [
    {
      "path":Assets.images.member.cardV1.path,
      "color":Color(0xff864F2B),
    },
    {
      "path":Assets.images.member.cardV2.path,
      "color":Color(0xff98a1bb),
    },
  ];
}