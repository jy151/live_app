import 'package:get/get.dart';
import 'package:live/api/store/user.dart';
import 'package:live/utils/app_util.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:live/page/user/balance/controller.dart';

class ConsumptionHistoryController extends GetxController {
  final ConsumptionHistoryState state = ConsumptionHistoryState();
  final RefreshController refreshController = RefreshController(
    initialRefresh: true,
  );
  @override
  void onInit() {
    if (Get.arguments != null) {
      state.type = Get.arguments['type'] ?? 0;
    }

    super.onInit();
  }

  Future<void> getList() async {
    try {
      var data = await UserApi.getMoneyList(
        type: state.type,
        page: state.page,
        limit: state.limit,
      );
      state.times.addAll(data['time']);
      state.total = data['count'];
      state.list.addAll(data['list']);
      if (state.list.length < state.limit) {
        refreshController.loadNoData();
      } else {
        refreshController.loadComplete();
      }
      update();
    } catch (e) {
      showError(e, "获取充值消费记录失败");
      refreshController.loadFailed();
    }
  }

  void onRefresh() async {
    try {
      state.page = 1;
      state.list = [];
      state.times = <dynamic>{};
      state.total = 0;
      await getList();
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

  void changeType(int i) async {
    state.type = i;
    state.page = 1;
    state.list = [];
    state.times = <dynamic>{};
    state.total = 0;
    await refreshController.requestRefresh();
  }
}

class ConsumptionHistoryState {
  var type = 0;
  var page = 1;
  var limit = 10;
  var list = [];

  var times = <dynamic>{};
  var total = 0;
}
