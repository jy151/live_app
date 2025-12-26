import 'package:get/get.dart';
import 'package:live/api/store/order.dart';
import 'package:pull_to_refresh/src/smart_refresher.dart';

class PointsOrderHistoryController extends GetxController {
  PointsOrderHistoryState state = PointsOrderHistoryState();
  RefreshController refreshController = RefreshController(initialRefresh: true);

  Future<void> onRefresh() async {
    state.page = 1;

    state.list = [];
    await getOrderList();
    refreshController.refreshCompleted();
  }

  Future<void> onLoading() async {
    state.page++;
    await getOrderList();
  }

  Future<void> getOrderList() async {
    // var data = await OrderApi.orderList(
    //   state.page,
    //   state.limit,
    //   status: state.type == 0 ? null : state.type,
    //   search: state.search,
    // );
    // state.list.addAll(data);
    // if (data.length < state.limit) {
    //   refreshController.loadNoData();
    // } else {
    //   refreshController.loadComplete();
    // }
    // update();
  }
}

class PointsOrderHistoryState {
  int page = 1;
  int limit = 10;

  var list = [];

  var type = 0;

  var search = '';
}
