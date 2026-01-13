import 'package:get/get.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/api/store/store.dart';
import 'package:live/service/user_service.dart';
import 'package:live/api/store/store_integral.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class PointsGoodsController extends GetxController {
  var state = PointsGoodsState();
  var userService = Get.find<UserService>();
  @override
  void onInit() async {
    await getDetail();
    super.onInit();
  }

  Future<void> getDetail() async {
    try {
      EasyLoading.show(status: "加载商品信息...");
      state.id = Get.arguments['id'];
      var data = await StoreIntegralApi.getGoodsDetail(state.id);
      state.storeInfo = data['storeInfo'] ?? {};
      state.store_label = data['store_label'] ?? [];
      state.productAttr = data['productAttr'] ?? [];
      state.productValue = data['productValue'] ?? {};
      state.sliderImage = state.storeInfo['images'] ?? [];
      EasyLoading.dismiss();
      update();
    } catch (e) {
      showError(e, "加载商品信息失败");
    }

    /// 获取当前门店
    var store = await StoreApi.getStoreDetail(
      storeId: userService.user.value.belongStoreId ?? 0,
    );
  }

  void confirmBuy() {}

  void toReply() {}

  void changeSelectType(int i) {
    state.selectType = i;
    update();
  }

  //选择图片和sku 内容
  void selectSkuImage(dynamic key, dynamic value) async {
    //设置 SKU 价格 和原价
    state.skuIntegral = value['integral'] ?? 0;
    state.skuSales = value['sales'] ?? 0;
    state.skuImage = value['image'] ?? '';
    state.selectType = 2;
    update();
  }
}

class PointsGoodsState {
  var id = -1;

  var storeInfo = {};

  var store_label = [];

  var productAttr = [];

  var productValue = {};

  var skuImage = ""; //当前选择的 sku 图片
  // var skuPrice = "0.00"; //当前选择的 sku 价格
  // var skuOtPrice = "0.00"; //当前选择的 sku 原价
  var skuSales = 0; //当前选择的 sku 已售
  var skuIntegral = 0; //当前选择的 sku 积分

  var selectType = 1; //1:主商品 2：SKU

  var sliderImage = [];

  var integral = "0.00";
}
