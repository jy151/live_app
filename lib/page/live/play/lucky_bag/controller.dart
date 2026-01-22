import 'dart:async';
import 'package:get/get.dart';
import 'package:live/api/store/live.dart';
import 'package:live/utils/app_util.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class LuckyBagController extends GetxController {
  final int id;
  Function(bool isSuccess) changeStatus;
  LuckyBagController({required this.id, required this.changeStatus});
  final LuckyBagState state = LuckyBagState();
  var timer;

  @override
  void onInit() async {
    await getLuckyBagInfo();
    super.onInit();
  }

  Future<void> getLuckyBagInfo() async {
    var data = await LiveApi.getLuckyBagInfo(id);
    state.info = data['info'];
    update();
    timer = Timer.periodic(Duration(seconds: 1), (timer) {
      /// 离结束时间还有多少秒
      var time_end =
          ((state.info['end_lucky_bag_time'] ?? 0) * 1000 -
              DateTime.now().millisecondsSinceEpoch) ~/
          1000;
      if (time_end < 0) time_end = 0;
      int minutes = time_end ~/ 60;
      int seconds = time_end % 60;
      state.time = [
        minutes.toString().padLeft(2, '0'),
        seconds.toString().padLeft(2, '0'),
      ];
      update(['lucky_bag_countdown']);
    });
    update();
  }

  Future<void> toParticipate() async {
    try {
      EasyLoading.show(status: '加载中...');
      var id = state.info['id'];
      await LiveApi.luckyBagGrab(id);
      state.applyStatus = 1;
      changeStatus(true);
      update();
      EasyLoading.dismiss();
    } catch (e) {
      state.applyStatus = 0;
      changeStatus(false);
      update();
      EasyLoading.dismiss();
    }
  }
  @override
  void onClose() {
    timer?.cancel();
    super.onClose();
  }
}

class LuckyBagState {
  var info = {};

  var time = ["00", "00"];

  var time_end = 0;

  var applyStatus = -1;  // 0: 未参与 1: 已参与 2: 已开奖


}
