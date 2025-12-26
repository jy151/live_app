import 'package:get/get.dart';
import 'package:live/api/store/goods.dart';
import 'package:live/service/user_service.dart';
import 'package:pull_to_refresh/src/smart_refresher.dart';

class PayStatusController extends GetxController {
  RefreshController refreshController = RefreshController(initialRefresh: true);
  UserService userService = Get.find<UserService>();
  var state = PayStatusState();
  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
  }

  Future<void> getList() async {
    var data = await GoodsApi.getGoodsList(
      state.page,
      state.limit,
      storeId: userService.user.value.belongStoreId,
    );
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
