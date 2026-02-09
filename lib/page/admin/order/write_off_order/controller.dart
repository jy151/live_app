import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:live/api/store/admin.dart';
import 'package:live/api/store/order.dart';
import 'package:live/router/app_routers.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class WriteOffOrderController extends GetxController {
    OrderState state = OrderState();
  RefreshController refreshController = RefreshController(initialRefresh: true);

  final Logger _logger = Logger();
  @override
  void onInit() {
    var status = Get.arguments['status'];
    var type = Get.arguments['type'];
    if (type != null) {
      state.type = type;
    }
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
    var data = await AdminApi.orderList(
      state.page,
      state.limit,
      status: state.status == -1 ? null : state.status,
      search: state.search,
      type: state.type == 0 ? null : state.type,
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
    //带核销
    if (status == 11) {
      Get.toNamed(AppRouters.mall_order_verify, arguments: {'id': item['order_id'], 'isPoints': state.type == 4, 'isAdmin': true});
    }
    //待发货
    if (status != 11) {
      Get.toNamed(AppRouters.mall_order_verify, arguments: {'id': item['order_id'], 'isPoints': state.type == 4, 'isAdmin': true});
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
  var type = 0;
  var search = '';
}


  