import 'package:get/get.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/api/store/coupons.dart';
import 'package:pull_to_refresh/src/smart_refresher.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class CouponController extends GetxController {
  final CouponState state = CouponState();

  void changeStatus(int i) async {
    state.status = i;
    state.page = 1;
    state.list = [];
    await getUserCouponsNum();
    await getList();
    update();
  }

  Future<void> getUserCouponsNum() async {
    try {
      EasyLoading.show();
      final res = await CouponsApi.getUserCouponsNum();
      state.numObj["not_used"] = res["not_used"];
      state.numObj["used"] = res["used"];
      state.numObj["expired"] = res["expired"];
      EasyLoading.dismiss();
      update();
    } catch (e) {
      showError(e, "获取优惠券数量失败");
    }
  }

  Future<void> getList() async {
    try {
      EasyLoading.show();
      final data = await CouponsApi.getUserCoupons(
        state.page,
        state.limit,
        type: state.status,
      );
      state.list.addAll(data);
      if (data.length < state.limit) {
        state.refreshController.loadNoData();
      } else {
        state.refreshController.loadComplete();
      }
      EasyLoading.dismiss();
    } catch (e) {
      showError(e, "获取优惠券失败");
    }
  }

  void onRefresh() async {
    state.page = 1;
    state.list = [];
    await getUserCouponsNum();
    await getList();
    state.refreshController.refreshCompleted();
  }

  void onLoading() async {
    state.page++;
    await getList();
  }
}

class CouponState {
  int status = 0;
  int page = 1;
  int limit = 10;
  var list = [];

  var numObj = {"not_used": 0, "used": 0, "expired": 0};

  RefreshController refreshController = RefreshController(initialRefresh: true);
}
