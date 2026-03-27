import 'package:get/get.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/api/store/address.dart';
import 'package:live/router/app_routers.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class AddressSelectController extends GetxController {
  final refreshController = RefreshController(initialRefresh: false);
  final state = AddressState();
  bool _isRefreshing = false;

  @override
  void onInit() {
    super.onInit();
  }

  Future<void> init(int id) async {
    state.selectId = id;
    await onRefresh();
    update();
  }

  /// 下拉刷新
  Future<void> onRefresh() async {
    if (_isRefreshing) return;
    _isRefreshing = true;
    try {
      state.page = 1;
      state.addressList.clear();
      await getAddressList();
      refreshController.refreshCompleted();
    } catch (e) {
      refreshController.refreshFailed();
    } finally {
      _isRefreshing = false;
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
       update();
    } catch (e) {
      refreshController.loadFailed();
      showError(e, "获取地址失败");
    }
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
     await onRefresh();
    }
  }
}

class AddressState {
  var addressList = [];
  int page = 1;
  int limit = 999;
  int selectId = 0; //当前选中的地址
}
