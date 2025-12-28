import 'package:get/get.dart';
import 'package:live/api/store/order.dart';
import 'package:pull_to_refresh/src/smart_refresher.dart';

class AfterSaleController extends GetxController {
  RefreshController refreshController = RefreshController(initialRefresh: true);
  var state = AfterSaleState();
  void onRefresh() async {
    state.page = 1;
    state.list = [];
    await getList();
    refreshController.refreshCompleted();
  }

  void onLoading() async {
    state.page++;
    await getList();
  }

  Future<void> getList() async {
    var data = await OrderApi.geRefundList(
      page: state.page,
      limit: state.limit,
      refund_type: state.refund_type == -1 ? null : state.refund_type,
      search: state.search,
    );
    state.list.addAll(data);
    if (data.length < state.limit) {
      refreshController.loadNoData();
    } else {
      refreshController.loadComplete();
    }
    update();
  }

  void setRefundType(int type) async {
    state.refund_type = type;
    await refreshController.requestRefresh();
    update();
  }
}

class AfterSaleState {
  int page = 1;
  int limit = 10;

  var list = [];

  var refund_type = 5;

  var search = '';
}
