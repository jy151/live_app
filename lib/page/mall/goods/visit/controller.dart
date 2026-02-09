import 'package:get/get.dart';
import 'package:live/api/store/goods.dart';
import 'package:pull_to_refresh/src/smart_refresher.dart';

class VisitController extends GetxController {
 var page = 1;
 var limit = 10;
 var list = [];

  late RefreshController refreshController;

  @override
  void onInit() {
        refreshController = RefreshController(initialRefresh: true);
    super.onInit();

  }
 

  Future<void> getList() async {
    var res = await GoodsApi.getVisitList(page: page, limit: limit);
    list.addAll(res['list']);
    if(res['list'].length < limit) {
      refreshController.loadNoData();
    } else {
      refreshController.loadComplete();
    }
    update();
  }

  void onRefresh() {
    page = 1;
    list.clear();
    getList();
     refreshController.refreshCompleted();
  }

  void onLoadMore() {
    page++;
    getList();
  }
}