import 'package:get/get.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/api/store/coupons.dart';
import 'package:pull_to_refresh/src/smart_refresher.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class CouponCenterController extends GetxController {
  RefreshController refreshController = RefreshController(initialRefresh: true);
  CouponCenterState state = CouponCenterState();

  Future<void> onRefresh() async {
    state.page = 1;
    state.list = [];
    await getList();
    refreshController.refreshCompleted();
  }

  Future<void> onLoading() async {
    state.page++;
    await getList();
    refreshController.loadComplete();
  }

  Future<void> getList() async {
    try {
      final data = await CouponsApi.getCouponsList(
        state.page,
        state.limit,
        defaultOrder: state.defaultOrder,
        timerOrder: state.timeOrder,
        priceOrder: state.amountOrder,
      );
      state.list.addAll(data['list']);
      if (data.length < state.limit) {
        refreshController.loadNoData();
      } else {
        refreshController.loadComplete();
      }
      update();
    } catch (e) {
      refreshController.loadFailed();
    }
  }

  void onReceiveCoupon(id) async {
    try {
      EasyLoading.show();
      await CouponsApi.receiveCoupons(id);
      EasyLoading.showSuccess('领取成功');
    } catch (e) {
      showError(e, "领取失败");
    }
  }

  void changeDefaultSort() async {
    //其他的为空
    state.timeOrder = null;
    state.amountOrder = null;

    state.defaultOrder = 1;
    await refreshController.requestRefresh();
  }

  void changeTimeSort() async {
    state.defaultOrder = null;
    state.amountOrder = null;
    state.timeOrder = 1;
    await refreshController.requestRefresh();
  }

  void changeAmountSort() async {
    state.defaultOrder = null;
    state.timeOrder = null;
    state.amountOrder = 1;
    await refreshController.requestRefresh();
  }
}

class CouponCenterState {
  var list = [];
  var page = 1;
  var limit = 10;

  //排序规则
  int? defaultOrder = 1;
  int? timeOrder = 0;
  int? amountOrder = 0;
}
