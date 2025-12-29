import 'package:get/get.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/api/store/order.dart';
import 'package:live/api/store/common.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:live/page/mall/order/history/controller.dart';

class OrderRefundReasonController extends GetxController {
  var state = OrderRefundState();

  @override
  void onInit() async {
    var arguments = Get.arguments;
    state.id = arguments['id'];
    state.cart_ids = arguments['cart_ids'];
    state.order_id = arguments['order_id'];
    await getRefundReason();
    await getRefundInfo();
    super.onInit();
  }

  Future<void> getRefundReason() async {
    var data = await OrderApi.getRefundReason();
    state.refundReason = data;
    state.refund_reason_wap_explain = data.isNotEmpty ? data[0] : '';
    update();
  }

  Future<void> getRefundInfo() async {
    try {
      EasyLoading.show(status: "加载中...");
      var data = await OrderApi.getRefundCartInfoDetail({
        'id': state.id,
        'cart_ids': state.cart_ids,
      });
      state.cartList = data['cartInfo'];
      state.cartList.forEach((element) {
        state.refund_amount +=
            double.parse(element['truePrice'].toString()) *
            (element['cart_num'] ?? 0);
        state.refund_num += (element['cart_num'] as num).toInt();
      });
      update();
      EasyLoading.dismiss();
    } catch (e) {
      showError(e, "获取退款信息失败");
    }
  }

  Future<void> uploadImage() async {
    ImagePicker picker = ImagePicker();
    var image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      var data = await CommonApi.uploadImage('pics', image.path);
      state.refund_images.add(data['url']);
      update();
    }
  }

  void applyRefund() async {
    try {
      if (state.text == null || state.text == '') {
        EasyLoading.showError("请输入备注说明");
        return;
      }
      EasyLoading.show(status: "加载中...");
      await OrderApi.applyRefund(
        id: state.id,
        text: state.text,
        refund_reason_wap_explain: state.refund_reason_wap_explain,
        refund_reason_wap_img: state.refund_images.join(','),
        refund_type: state.refund_type + 1,
        uni: state.order_id,
        cart_ids: state.cart_ids,
        refund_price: state.refund_amount,
      );
      EasyLoading.showSuccess("申请退款成功");
      Get.back();
      Get.back();
    } catch (e) {
      showError(e, "申请退款失败");
    }
  }

  void selectReason(refundReason) {
    state.refund_reason_wap_explain = refundReason;
    update();
    Get.back();
  }

  void selectReturnType(int i) {
    state.refund_type = i;
    update();
    Get.back();
  }
}

class OrderRefundState {
  int id = 0;
  var cart_ids = [];
  var order_id = '';
  var cartList = [];

  //退款金额
  var refund_amount = 0.0;
  //退款数量
  var refund_num = 0;

  var returnGoods = ['仅退款(无需退货)', '退货退款(快递退回)', '退货退款(到店退货)'];

  //退款图片
  List<String> refund_images = [];

  String text = '';
  String refund_reason_wap_explain = '收货地址错了';

  var refundReason = [];

  var refund_type = 0;
}
