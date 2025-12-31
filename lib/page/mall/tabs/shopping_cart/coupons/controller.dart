import 'package:get/get.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/api/store/coupons.dart';
import 'package:pull_to_refresh/src/smart_refresher.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class CouponsController extends GetxController {
  var state = CouponsState();

  @override
  void onInit() {
    super.onInit();
  }

  Future<void> init() async {
    state.page = 1;
    state.type = 0;
    state.coupons.clear();
    update();

    await getCoupons();
    update();
  }

  Future<void> getCoupons() async {
    try {
      var data = await CouponsApi.getCoupons(
        state.page,
        state.limit,
        type: state.type,
      );

      state.coupons.addAll(data);
      if (data.length < state.limit) {
        state.refreshController.loadNoData();
      } else {
        state.refreshController.loadComplete();
      }
    } catch (e) {
      state.refreshController.loadFailed();
      showError(e, "获取优惠券失败");
    }

    update();
  }

  void onLoadMore() {
    state.page++;
    getCoupons();
  }

  void changeType(int i) {
    state.type = i;
    state.page = 1;
    state.coupons = [];
    getCoupons();
  }

  void useCoupon(item) async {
    if (item["is_use"]) {
      Get.back();
      return;
    }
    try {
      await CouponsApi.receiveCoupons(item["id"]);
      await init();
      EasyLoading.showSuccess("领取优惠券成功");
    } catch (e) {
      showError(e, "领取优惠券失败");
    }
  }
}

class CouponsState {
  var page = 1;
  var limit = 10;
  int type = 0;
  var coupons = [];

  RefreshController refreshController = RefreshController(initialRefresh: true);
}
