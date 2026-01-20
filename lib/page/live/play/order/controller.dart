import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:live/api/store/order.dart';
import 'package:live/router/app_routers.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class LivePlayOrderController extends GetxController {
  final state = LivePlayOrderState();
  RefreshController refreshController = RefreshController(initialRefresh: true);

  final Logger _logger = Logger();
  @override
  void onInit() {
    super.onInit();
  }

  Future<void> onRefresh() async {
    state.page = 1;

    state.list = [];
    await getOrderList();
    refreshController.refreshCompleted();
  }

  Future<void> onLoading() async {
    state.page++;
    await getOrderList();
  }

  Future<void> getOrderList() async {
    var data = await OrderApi.orderList(
      state.page,
      state.limit,
      status: state.status == -1 ? null : state.status,
      search: state.search,
    );
    state.list.addAll(data);
    if (data.length < state.limit) {
      refreshController.loadNoData();
    } else {
      refreshController.loadComplete();
    }
    update();
  }

  void setStatus(int status) {
    state.status = status;
    state.page = 1;
    state.list = [];
    getOrderList();
    update();
  }

  void toDetail(item) {
    var status = item['_status'];
    var type = status['_type'];

    _logger.d("status: $status, type: $type");

    //带核销
    if (type == 5) {
      Get.toNamed(AppRouters.mall_order_verify, arguments: {'id': item['id']});
    }
    //待发货
    if (type == 1 ||
        type == 2 ||
        type == 3 ||
        type == -2 ||
        type == 4 ||
        type == 0) {
      Get.toNamed(AppRouters.mall_order_detail, arguments: {'id': item['id']});
    }
  }

  void search(String value) {
    state.search = value;
    state.page = 1;
    state.list = [];
    getOrderList();
    update();
  }

  Future<void> init({required int status}) async {
    state.status = status;
    state.page = 1;
    state.search = '';
    state.list = [];
    await getOrderList();
    update(); 
  }
}

class LivePlayOrderState {
  int page = 1;
  int limit = 10;

  var list = [];

  var status = -1;

  var search = '';
}
