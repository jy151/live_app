import 'package:get/get.dart';
import 'package:live/api/store/user.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/api/store/coupons.dart';
import 'package:live/router/app_routers.dart';
import 'package:pull_to_refresh/src/smart_refresher.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class NewUserController extends GetxController {
  NewUserRuleState state = NewUserRuleState();

  RefreshController? refreshController;
  @override
  void onInit() async {
    refreshController = RefreshController(initialRefresh: true);
    await getNewUserRule();
    super.onInit();
  }

  Future<void> getNewUserRule() async {
    var data = await UserApi.getNewUserRule();
    state.rule = data['content'];
    update();
  }

  Future<void> getNewUserProductList() async {
    var data = await UserApi.getNewUserProductList(state.page, state.limit);
    state.productList.addAll(data);
    if (data.length < state.limit) {
      refreshController?.loadComplete();
    } else {
      refreshController?.loadComplete();
    }
    update();
  }

  void onRefresh() async {
    state.page = 1;
    state.productList = [];
    await getNewUserGiftList();
    await getNewUserProductList();
    refreshController?.refreshCompleted();
  }

  void onLoading() async {
    state.page++;
    await getNewUserProductList();
  }

  void toGoodsDetail(id) {
    Get.toNamed(AppRouters.mall_goods_detail, arguments: {'id': id});
  }

  Future<void> getNewUserGiftList() async {
    var data = await UserApi.getNewUserGiftList();
    state.store_register_give_coupon = data['store_register_give_coupon'];
    update();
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
}

class NewUserRuleState {
  String rule = "";
  List productList = [];
  int page = 1;
  int limit = 10;
  var store_register_give_coupon = [];
}
