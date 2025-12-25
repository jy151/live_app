import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:live/utils/app_util.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class OrderCouponController extends GetxController {
  var state = OrderCouponState();
  final _logger = Logger();
  Future<void> init(String selectId, Function getList) async {
    try {
      EasyLoading.show(status: '获取优惠券...');
      state.couponList = getList();

      state.selectId = selectId;
      _logger.d("优惠券列表: ${state.couponList}");
      _logger.d("优惠券 ID: ${state.selectId}");
      update();
      EasyLoading.dismiss();
    } catch (e) {
      showError(e, '获取优惠券失败');
    }
  }

  void select(item) {
    Get.back(result: item);
  }
}

class OrderCouponState {
  var couponList = [];
  var selectId = '0';
}
