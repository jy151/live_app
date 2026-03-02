import 'package:get/get.dart';
import 'package:live/api/store/user.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class RedBagListController extends GetxController {
  final RefreshController refreshController = RefreshController(initialRefresh: true);
  final RedBagListState state = RedBagListState();

  @override
  void onInit() {
    super.onInit();
  }

  @override
  void onReady() {
    super.onReady();
  }

  void onRefresh() async {
    state.page = 1;
    state.list = [];
    state.time = [];
    await getList();
    refreshController.refreshCompleted();
  }

  void onLoading() async {
    state.page++;
    await getList();
  }

  Future<void> getList() async { 
    var res = await UserApi.getRedBagList(page: state.page, limit: state.limit);
       state.list.addAll(res['list']);
    state.time.addAll(res['times']);
    state.count = res['count']; 
    state.sum_money = res['sum_money'].toString(); 
    if (res['times'].length < state.limit) {
      refreshController.loadNoData();
    } else {
      refreshController.loadComplete();
    }
    update();
  }
}

class RedBagListState {
  int page = 1;
  int limit = 10; 
  int count = 0;
  var list = [];
  var time = [];
  var sum_money = "0.0";
}