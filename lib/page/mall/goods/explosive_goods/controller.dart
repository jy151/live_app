import 'package:get/get.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/api/store/goods.dart';
import 'package:live/service/user_service.dart';
import 'package:pull_to_refresh/src/smart_refresher.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class ExplosiveGoodsController extends GetxController {
  ExplosiveGoodsState state = ExplosiveGoodsState();
  RefreshController refreshController = RefreshController(initialRefresh: true);
  final UserService userService = Get.find();

  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
  }

  Future<void> getList() async {
    try {
      var data = await GoodsApi.getGoodsList(
        state.page,
        state.limit,
        store_label_id: 5,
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

class ExplosiveGoodsState {
  var list = [];
  var page = 1;
  var limit = 10;
}
