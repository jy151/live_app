import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:live/api/store/order.dart';
import 'package:live/router/app_routers.dart';
import 'package:pull_to_refresh/src/smart_refresher.dart';

class OrderHistoryController extends GetxController {
  OrderState state = OrderState();
  RefreshController refreshController = RefreshController(initialRefresh: true);

  final Logger _logger = Logger();
  @override
  void onInit() {
    var status = Get.arguments['status'];
    if (status != null) {
      state.status = status;
    }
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
    refreshController.requestRefresh();
  }

  void toDetail(item) {
    var status = item['_status'];
    var type = status['_type'];

    _logger.d("status: $status, type: $type");

    //带核销
    if (type == 5) {
      Get.toNamed(AppRouters.mall_order_verify, arguments: item['id']);
    }
    //待发货
    if (type == 1 ||
        type == 2 ||
        type == 3 ||
        type == -2 ||
        type == 4 ||
        type == 0) {
      Get.toNamed(AppRouters.mall_order_detail, arguments: item['id']);
    }
  }

  void search(String value) {
    state.search = value;
    state.page = 1;
    state.list = [];
    refreshController.requestRefresh();
  }
}

class OrderState {
  int page = 1;
  int limit = 10;

  var list = [];

  var status = -1;

  var search = '';
}
