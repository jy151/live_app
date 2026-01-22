import 'package:get/get.dart';
import 'package:live/api/store/integral.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/api/store/store_integral.dart';
import 'package:pull_to_refresh/src/smart_refresher.dart';

class PointsController extends GetxController {
  PointsState state = PointsState();

  RefreshController refreshController = RefreshController(initialRefresh: true);

  void selectRange(int index) {
    state.categoryId = state.category[index]['id'].toString();
    onRefresh();
    update();
  }

  void onRefresh() async {
    state.page = 1;
    state.list = [];
    await getList();
    await getCategory();
    refreshController.refreshCompleted();

    update();
  }

  Future<void> getCategory() async {
    var data = await IntegralApi.getCategory();
    state.category = data;
    update();
  }
  

  void onLoading() async {
    state.page++;
    await getList();
  }

  Future<void> getList() async {
    var data = await StoreIntegralApi.getIntegralList(
      page: state.page,
      limit: state.limit,
 
      classId: state.categoryId,
    );

    state.list.addAll(data ?? []);
    if (data?.length == state.limit) {
      state.page++;
      refreshController.loadComplete();
    } else {
      refreshController.loadNoData();
    }
  }

  void toGoods(int index) {
    Get.toNamed(
      "${AppRouters.admin}/goods",
      arguments: {"id": state.list[index]['id'], 'isPoints': true, 'new': 1},
    );
  }

  void toHistory() {
    Get.toNamed(AppRouters.mall_order_history, arguments: {'status': -1, 'type': 4});
  }
}

class PointsState {
  var ranges = ["全部", "1-500", "501-1000", "1001-2000"];
  var rangeIndex = 0;
  var list = [];
  var page = 1;
  var limit = 10;
  var category = [];
  var categoryId = '';
}
