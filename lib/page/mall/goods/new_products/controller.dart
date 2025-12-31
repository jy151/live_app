import 'package:get/get.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/api/store/goods.dart';
import 'package:live/service/user_service.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class NewProductsController extends GetxController {
  NewProductsState state = NewProductsState();

  RefreshController refreshController = RefreshController(initialRefresh: true);

  final UserService userService = Get.find();
  Future<void> getList() async {
    try {
      var data = await GoodsApi.getGoodsList(
        state.page,
        state.limit,
        store_label_id: 4,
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
      refreshController.refreshFailed();
      showError(e, '加载失败');
    }
  }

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
}

class NewProductsState {
  int page = 1;
  int limit = 10;
  var list = [];
}
