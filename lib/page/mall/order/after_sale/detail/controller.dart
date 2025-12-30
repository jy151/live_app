import 'package:get/get.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/api/store/order.dart';
import 'package:live/router/app_routers.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class AfterSalesDetailController extends GetxController {
  var state = AfterSalesDetailState();

  @override
  void onInit() async {
    var arguments = Get.arguments;
    state.orderId = arguments['order_id'];
    await getRefundDetail();
    super.onInit();
  }

  Future<void> getRefundDetail() async {
    var data = await OrderApi.getRefundDetail(state.orderId);
    state.orderInfo = data;
    update();
  }

  Future<void> cancelRefund() async {
    try {
      EasyLoading.show(status: "撤销退款中...");
      await OrderApi.cancelRefund(state.orderId);
      EasyLoading.showSuccess("撤销退款成功");
      Get.back();
      Get.back();
    } catch (e) {
      showError(e, "撤销失败");
    }
    update();
  }

  List statusList({int? type, int? applyType}) {
    if (type == -1) {
      return ['提交申请', '用户已撤销', '退款完成'];
    } else if (type == 3) {
      return ['提交申请', '商家已拒绝', '退款失败'];
    } else if (type == 6 && applyType == 4) {
      return ['提交申请', '平台强制退款', '退款完成'];
    } else if ((type == 0 || type == 6) && applyType == 1) {
      return ['提交申请', '商家审核', '退款完成'];
    } else if ([0, 4, 5, 6].contains(type) && applyType == 2) {
      return ['提交申请', '商家审核', '商品寄回', '退款完成'];
    } else if ([0, 4, 5, 6].contains(type) && applyType == 3) {
      return ['提交申请', '商家审核', '商家收货', '退款完成'];
    } else {
      return ['提交申请', '商家审核', '退款完成'];
    }
  }

  indexActive({int? type, int? applyType}) {
    if (type == -1) {
      return 2;
    } else if (type == 3) {
      return 2;
    } else if (type == 6 && applyType == 4) {
      return 2;
    } else if (applyType == 1) {
      if (type == 0 || type == 1) {
        return 0;
      } else {
        return 2;
      }
    } else if (applyType == 2 || applyType == 3) {
      if (type == 0) {
        return 0;
      } else if (type == 6) {
        return 3;
      } else {
        return 1;
      }
    }
  }

  void returnGoods() async {
    await Get.toNamed(
      '${Get.currentRoute}/return_goods',
      arguments: {'order_id': state.orderId, 'id': state.orderInfo['id']},
    );
    await getRefundDetail();
  }
}

class AfterSalesDetailState {
  var orderId = '';
  var orderInfo = {};
}
