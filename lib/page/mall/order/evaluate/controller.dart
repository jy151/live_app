import 'package:get/get.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/api/store/order.dart';
import 'package:live/api/store/common.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class OrderEvaluateController extends GetxController {
  OrderEvaluateState state = OrderEvaluateState();
  @override
  void onInit() async {
    state.unique = Get.arguments;
    await getOrderProduct();
    super.onInit();
  }

  Future<void> getOrderProduct() async {
    try {
      var data = await OrderApi.getOrderProduct(state.unique);
      state.product = data["productInfo"];
      update();
    } catch (e) {
      showError(e, "获取订单商品失败");
    }
  }

  Future<void> uploadImage() async {
    ImagePicker picker = ImagePicker();
    var image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      var data = await CommonApi.uploadImage('pics', image.path);
      state.pics.add(data['url']);
      update();
    }
  }

  void changeReplyScore(int i) {
    state.reply_scorereply_score = i;
    update();
  }

  void deletePic(int index) {
    state.pics.removeAt(index);
    update();
  }

  void submitEvaluate() async {
    try {
      EasyLoading.show(status: "评价中...");
      await OrderApi.submitEvaluate(
        state.unique,
        state.product_score,
        state.service_score,
        state.delivery_score,
        state.comment,
        state.reply_scorereply_score,
        state.pics,
      );
      EasyLoading.dismiss();
      Get.back();
    } catch (e) {
      showError(e, "评价失败");
    }
  }
}

class OrderEvaluateState {
  var unique = "";
  var product = {};

  var pics = [];
  var comment = '';

  var reply_scorereply_score = 1; //1.差 2.一般 3.好

  // 商品评分
  var product_score = 5;

  // 服务评分
  var service_score = 5;

  // 物流评分
  var delivery_score = 5;
}
