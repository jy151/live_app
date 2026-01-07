import 'package:get/get.dart';
import 'package:live/api/store/user.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/api/store/goods.dart';
import 'package:live/service/user_service.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class BalanceController extends GetxController {
  final BalanceState state = BalanceState();
  final UserService userService = Get.find<UserService>();
  final RefreshController refreshController = RefreshController(
    initialRefresh: true,
  );
  @override
  void onInit() {
    super.onInit();
  }

  Future<void> getList() async {
    try {
      var data = await GoodsApi.getGoodsList(
        state.page,
        state.limit,
        storeId: userService.user.value.belongStoreId,
      );
      state.list.addAll(data);
      if (data.length < state.limit) {
        refreshController.loadNoData();
      } else {
        refreshController.loadComplete();
      }
      update();
    } catch (e) {
      refreshController.loadFailed();
      showError(e, "获取商品列表失败");
    }
  }

  Future<void> getUserInfo() async {
    try {
      var data = await UserApi.getUser();
      state.orderStatusSum = data['orderStatusSum'].toString();
      state.recharge = data['recharge'].toString();
      update();
    } catch (e) {
      showError(e, "获取用户信息失败");
    }
  }

  void onRefresh() async {
    try {
      state.page = 0;
      state.list = [];
      await getList();
      await getUserInfo();
      refreshController.refreshCompleted();
    } catch (e) {
      refreshController.refreshFailed();
      showError(e, "刷新失败");
    }
  }

  void onLoading() async {
    state.page++;
    await getList();
  }
}

class BalanceState {
  var list = [];
  var page = 0;
  var limit = 10;

  //累计消费
  var orderStatusSum = "0.00";
  //累计充值
  var recharge = "0.00";
}
