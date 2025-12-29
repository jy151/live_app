import 'package:get/get.dart';
import 'package:live/api/store/goods.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/service/user_service.dart';
import 'package:pull_to_refresh/src/smart_refresher.dart';

class SearchResultController extends GetxController {
  final state = SearchResultState();
  final UserService _userService = Get.find();
  RefreshController refreshController = RefreshController(initialRefresh: true);
  @override
  void onInit() {
    state.keyword = Get.arguments;
    update();
    super.onInit();
  }

  Future<void> getResult() async {
    var data = await GoodsApi.getGoodsList(
      state.page,
      state.limit,
      keyword: state.keyword,
      storeId: _userService.user.value.belongStoreId,
    );
    state.result.addAll(data);
    if (data.length < state.limit) {
      refreshController.loadNoData();
    } else {
      refreshController.loadComplete();
    }
    update();
  }

  search() {
    Get.back();
    Get.toNamed(AppRouters.search, arguments: state.keyword);
  }

  void onRefresh() async {
    state.page = 1;
    state.result = [];
    await getResult();
    refreshController.refreshCompleted();
  }

  void onLoading() async {
    state.page++;
    await getResult();
  }
}

class SearchResultState {
  String keyword = '';
  var result = [];
  int page = 1;
  int limit = 10;
}
