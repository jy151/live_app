import 'dart:async';
import 'package:get/get.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/api/store/seckill.dart';
import 'package:pull_to_refresh/src/smart_refresher.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class FlashSaleController extends GetxController {
  final state = FlashSaleState();

  RefreshController refreshController = RefreshController(initialRefresh: true);

  @override
  void onInit() {
    //倒计时
    state.timer = Timer.periodic(Duration(seconds: 1), (timer) {
      update();
    });

    super.onInit();
  }

  void changeTabIndex(int index) async {
    state.currentTabIndex = index;
    state.page = 1;
    state.list = [];
    await refreshController.requestRefresh();
    update();
  }

  void onRefresh() async {
    state.page = 1;
    state.list = [];
    refreshController.resetNoData();
    await getSeckillTime();
    await getSeckillList();
    refreshController.refreshCompleted();
  }

  Future<void> getSeckillList() async {
    try {
      EasyLoading.show(status: "获取秒杀商品列表...");
      var status = state.seckillTime[state.currentTabIndex]['id'] ?? 0;
      var list = await StoreSeckillApi.getList(status, state.page, state.limit);

      state.list.addAll(list);
      if (list.length < state.limit) {
        refreshController.loadNoData();
      } else {
        refreshController.loadComplete();
      }

      EasyLoading.dismiss();
      update();
    } catch (e) {
      showError(e, "获取秒杀商品列表失败");
    }
  }

  Future<void> getSeckillTime() async {
    try {
      EasyLoading.show(status: "获取秒杀时间...");
      var res = await StoreSeckillApi.getIndex();
      state.imgs = res['img'];
      state.seckillTime = res['seckillTime'];
      EasyLoading.dismiss();
      update();
    } catch (e) {
      showError(e, "获取秒杀时间失败");
    }
  }

  void onLoading() {
    state.page++;
    getSeckillList();
    refreshController.loadComplete();
  }

  @override
  void onClose() {
    state.timer?.cancel();
    super.onClose();
  }
}

class FlashSaleState {
  int currentTabIndex = 0;
  var seckillTime = [];
  var list = [];
  var limit = 10;
  var page = 1;
  var imgs = [];

  var timer;
}
