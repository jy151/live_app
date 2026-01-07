import 'dart:ui';
import 'package:get/get.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/api/store/integral.dart';
import 'package:pull_to_refresh/src/smart_refresher.dart';

class PointsDetailController extends GetxController {
  final PointsDetailState state = PointsDetailState();

  RefreshController refreshController = RefreshController(initialRefresh: true);

  @override
  void onInit() {
    super.onInit();
  }

  Future<void> getList() async {
    var data = await IntegralApi.getList(state.page, state.limit);
    state.list.addAll(data['list']);
    state.times.addAll(data['times']);
    state.total = data['count'];
    if (state.list.length < state.total) {
      refreshController.loadComplete();
    } else {
      refreshController.loadNoData();
    }
    update();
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
}

class PointsDetailState {
  var list = [];
  var times = <dynamic>{};
  var page = 1;
  var limit = 10;
  var total = 0;
}
