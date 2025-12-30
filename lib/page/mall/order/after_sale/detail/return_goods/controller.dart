import 'package:get/get.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/api/store/order.dart';
import 'package:live/api/store/common.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class ReturnGoodsController extends GetxController {
  final state = ReturnGoodsState();

  @override
  void onInit() async {
    final args = Get.arguments;
    state.orderId = args['order_id'] ?? '';
    state.id = args['id'] ?? 0;
    await _loadDetail();
    super.onInit();
  }

  Future<void> _loadDetail() async {
    if (state.orderId.isEmpty) return;
    final data = await OrderApi.getRefundDetail(state.orderId);
    state.orderInfo = data ?? {};
    state.express_list = data['express_list'] ?? [];

    // 默认选中快递公司：
    // 1. 如果有 refund_express_name，优先按名称匹配
    // 2. 否则默认选中列表第一个
    final refundExpressName = state.orderInfo['refund_express_name'];
    if (state.express_list.isNotEmpty) {
      Map<String, dynamic>? matched;
      if (refundExpressName != null &&
          refundExpressName.toString().isNotEmpty) {
        for (final item in state.express_list) {
          final map = item as Map<String, dynamic>;
          if (map['name'] == refundExpressName) {
            matched = map;
            break;
          }
        }
      }
      state.selectedExpress =
          matched ?? (state.express_list.first as Map<String, dynamic>);
    }

    update();
  }

  /// 选择快递公司
  void selectExpress(Map<String, dynamic> item) {
    state.selectedExpress = item;
    update();
  }

  Future<void> uploadImage() async {
    ImagePicker picker = ImagePicker();
    var image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      var data = await CommonApi.uploadImage('pics', image.path);
      state.refund_img.add(data['url'] ?? '');
      update();
    }
  }

  void submitExpress() async {
    try {
      EasyLoading.show(status: "提交中...");
      await OrderApi.submitExpress(
        refund_express: state.selectedExpress?['express'] ?? '',
        refund_explain: state.refund_explain,
        id: state.id,
        refund_express_name: state.selectedExpress?['name'] ?? '',
        refund_img: state.refund_img.join(','),
      );
      Get.back();
      EasyLoading.showSuccess("提交退货申请成功");
    } catch (e) {
      showError(e, "提交退货申请失败");
    }
  }

  void deleteImage(int index) {
    state.refund_img.removeAt(index);
    update();
  }
}

class ReturnGoodsState {
  int id = 0;
  String orderId = '';
  String refund_explain = '';
  Map<String, dynamic> orderInfo = {};

  /// 快递公司列表
  List<dynamic> express_list = [];

  /// 当前选择的快递公司
  Map<String, dynamic>? selectedExpress;

  List refund_img = [];
}
