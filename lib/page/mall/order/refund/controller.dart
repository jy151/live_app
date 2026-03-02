import 'package:get/get.dart';
import 'package:live/api/store/order.dart';
import 'package:live/router/app_routers.dart';

class OrderRefundController extends GetxController {
  var state = OrderRefundState();

  @override
  void onInit() async {
    var arguments = Get.arguments;
    state.id = int.parse(arguments['id']);
    state.order_id = arguments['order_id'];
    await getRefundInfo();
    super.onInit();
  }

  Future<void> getRefundInfo() async {
    var data = await OrderApi.getOrderRefundCartInfo(state.id);
    state.list = data ?? [];
    state.list.forEach((element) {
      element['old_num'] = element['cart_num'];

      /// 默认选中
      state.selectedIds.add(element['id']);
    });
    update();
  }

  void subCartNum(item) {
    item['cart_num']--;
    update();
  }

  void addCartNum(item) {
    item['cart_num']++;
    update();
  }

  void selectCart(item) {
    if (state.selectedIds.contains(item['id'])) {
      state.selectedIds.remove(item['id']);
    } else {
      state.selectedIds.add(item['id']);
    }
    update();
  }

  void applyRefund() {
    Get.toNamed(
      "${AppRouters.mall_order_detail}/reason",
      arguments: {
        'order_id': state.order_id,
        'id': state.id,
        'cart_ids': state.list
            .where((element) => state.selectedIds.contains(element['id']))
            .map((e) => {'cart_id': e['cart_id'], 'cart_num': e['cart_num']})
            .toList(),
      },
    );
  }
}

class OrderRefundState {
  int id = 0;
  var list = [];
  var selectedIds = [];
  String order_id = '';
}
