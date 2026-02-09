import 'package:get/get.dart';
import 'package:live/api/store/live.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class LuckyListController extends GetxController {
  final state = LuckyListState();

  var refreshController = RefreshController(initialRefresh: true);
  @override
  void onInit() async {

    super.onInit();

  }

  Future<void> getLuckyBagList() async {
    var res = await LiveApi.getLuckyBagList(page: state.page, limit: state.limit);
    state.list.addAll(res['list']);
    state.time.addAll(res['times']);
    state.count = res['count']; 
    state.sum_integral = res['sum_integral']; 
    if (res['times'].length < state.limit) {
      refreshController.loadNoData();
    } else {
      refreshController.loadComplete();
    }
    update();
  }

  void onRefresh() async {
    state.page = 1;
    state.list = [];
    state.time = []; 
    state.count = 0;
    await getLuckyBagList();
    refreshController.refreshCompleted();
  }

  void onLoading() async {
    state.page++;
    await getLuckyBagList();
  }
}

class LuckyListState {
  var list = [];
  var time = [];
  var count = 0;
  int page = 1;
  int limit = 20;
  int sum_integral = 0;
}