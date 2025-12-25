import 'package:get/get.dart';
import 'package:live/api/store/goods.dart';
import 'package:pull_to_refresh/src/smart_refresher.dart';

class PayStatusController extends GetxController {
  RefreshController refreshController = RefreshController(initialRefresh: true);

  var state = PayStatusState();
  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
  }

  Future<void> getList() async {
    var data = await GoodsApi.getGoodsList(state.page, state.limit);
    state.goodsList.addAll(data);
    if (data.length < state.limit) {
      refreshController.loadNoData();
    } else {
      refreshController.loadComplete();
    }
    update();
  }

  void onRefresh() async {
    state.page = 1;
    state.goodsList = [];
    await getList();
    refreshController.refreshCompleted();
  }

  void onLoading() async {
    state.page++;
    await getList();
  }
}

class PayStatusState {
  var goodsList = [];

  var page = 1;
  var limit = 1;
}
