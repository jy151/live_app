import 'package:get/get.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/api/store/address.dart';
import 'package:live/router/app_routers.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class AddressSelectController extends GetxController {
  final refreshController = RefreshController(initialRefresh: true);
  var state = AddressState();

  @override
  void onInit() {
    super.onInit();
  }

  void init(int id) {
    onRefresh();
    state.selectId = id;
    update();
  }

  /// 下拉刷新
  void onRefresh() async {
    try {
      state.page = 1;
      state.addressList = [];
      await getAddressList();
      refreshController.refreshCompleted();
    } catch (e) {
      refreshController.refreshFailed();
    }
  }

  /// 上拉加载
  void onLoading() async {
    state.page++;
    await getAddressList();
  }

  /// 获取地址列表
  Future<void> getAddressList() async {
    try {
      final data = await AddressApi.getAddressList(state.page, state.limit);
      state.addressList.addAll(data);
      if (data.length < state.limit) {
        refreshController.loadNoData();
      } else {
        refreshController.loadComplete();
      }
    } catch (e) {
      refreshController.loadFailed();
      showError(e, "获取地址失败");
    }
    update();
  }

  /// 选择地址
  void selectAddress(var item) {
    state.selectId = item['id'];
    update();
    Get.back(result: item);
  }

  void toDetail() async {
    var res = await Get.toNamed("${AppRouters.user_address}/detail");
    if (res) {
      refreshController.requestRefresh();
    }
  }
}

class AddressState {
  var addressList = [];
  int page = 1;
  int limit = 999;
  int selectId = 0; //当前选中的地址
}
