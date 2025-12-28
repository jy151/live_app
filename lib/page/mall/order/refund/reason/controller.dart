import 'package:get/get.dart';
import 'package:live/api/store/order.dart';
import 'package:live/page/mall/order/history/controller.dart';

class OrderRefundController extends GetxController {
  var state = OrderRefundState();

  @override
  void onInit() async {
    var id = Get.arguments;
    state.id = id;
    await getRefundInfo();
    super.onInit();
  }

  Future<void> getRefundInfo() async {
    var data = OrderApi.getOrderRefundCartInfo(state.id);
  }
}

class OrderRefundState {
  int id = 0;
}
