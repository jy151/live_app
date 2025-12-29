import 'package:get/get.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/api/store/order.dart';

class OrderEvaluateController extends GetxController {
  OrderEvaluateState state = OrderEvaluateState();
  @override
  void onInit() {
    state.unique = Get.arguments;
    super.onInit();
  }

  Future<void> getOrderProduct() async {
    try {
      var data = await OrderApi.getOrderProduct(state.unique);
      state.product = data;
      update();
    } catch (e) {
      showError(e, "获取订单商品失败");
    }
  }

  void uploadImage() {}
}

class OrderEvaluateState {
  var unique = "";
  var product = {};

  var images = [];
}
