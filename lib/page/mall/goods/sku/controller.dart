import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/api/store/goods.dart';
import 'package:live/api/store/address.dart';
import 'package:live/service/user_service.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class SkuController extends GetxController {
  SkuState state = SkuState();
  final Logger _logger = Logger();
  var userService = Get.find<UserService>();
  @override
  void onInit() {
    super.onInit();
  }

  /// 供非路由方式（如 BottomSheet）手动初始化使用
  /// [id] 商品ID
  /// [type] 0正常1秒杀2砍价3拼团
  Future<void> initWith(
    int id,
    String type, {
    bool isCart = false,
    time_id,
  }) async {
    try {
      state.id = id;
      state.isCart = isCart;
      state.type = type;
      state.num = 1;
      state.belongStoreId = userService.user.value.belongStoreId ?? 0;
      if (state.id == null || state.id == 0) {
        EasyLoading.showError('商品信息异常');
        Get.back();
        return;
      }
      await EasyLoading.show(status: "加载中...");
      if (state.type == '1') {
        await getSkillDetail(state.id!, state.type!, time_id);
      } else {
        await getStoreInfo(state.id!, state.type!);
      }

      // await getAddressDefault();
      EasyLoading.dismiss();
    } catch (e) {
      showError(e, "商品信息异常");
      Get.back();
    }
  }

  Future<void> getSkillDetail(int id, String type, timeId) async {
    var data = await GoodsApi.getSeckillDetail(id, timeId: timeId);
    _logger.i(data);

    state.storeInfo = data['storeInfo'] ?? {};
    _logger.d('商品基础信息: ${state.storeInfo}');

    state.productAttr = data['productAttr'] ?? [];
    state.selectSku = [];
    //设置默认选中
    for (var i = 0; i < state.productAttr.length; i++) {
      var item = state.productAttr[i];

      var attrValues = item['attr_values'] ?? [];
      state.selectSku.add(attrValues[0]);
    }
    _logger.d('默认选中: ${state.selectSku}');
    state.productValue = data['productValue'] ?? {};
    update();
  }

  // Future<void> getAddressDefault() async {
  //   var data = await AddressApi.getAddressDefault();
  //   if (data.isNotEmpty) {
  //     state.address = data ?? {};
  //   }
  //   update();
  // }

  Future<void> getStoreInfo(int id, String type) async {
    var data = await GoodsApi.getStoreSku(
      id,
      type,
      storeId: userService.user.value.belongStoreId,
    );
    state.storeInfo = data['storeInfo'] ?? {};
    _logger.d('商品基础信息: ${state.storeInfo}');

    state.productAttr = data['productAttr'] ?? [];
    state.selectSku = [];
    //设置默认选中
    for (var i = 0; i < state.productAttr.length; i++) {
      var item = state.productAttr[i];

      var attrValues = item['attr_values'] ?? [];
      state.selectSku.add(attrValues[0]);
    }
    _logger.d('默认选中: ${state.selectSku}');
    state.productValue = data['productValue'] ?? {};
    update();
  }

  //选择 sku
  void selectSku(int index, String attr) {
    state.selectSku[index] = attr;
    _logger.i("当前 SKU${state.currentSku}");
    update();
  }

  void confirm() {
    Get.back(
      result: {
        "sku": state.currentSku,
        'num': state.num,
        'product_id': state.id,
        'relation_id': state.storeInfo['relation_id'], //是否有门店
      },
    );
  }

  void addNum() {
    state.num++;
    update();
  }

  void subNum() {
    state.num--;
    update();
  }
}

class SkuState {
  int? id = 0;
  String? type = '';

  bool isCart = false;

  /// 商品基础信息
  var storeInfo = {};

  /// 规格列表
  var productAttr = [];

  ///可用 sku
  var productValue = {};

  //当前选择sku
  var selectSku = [];

  var belongStoreId = 0;

  //数量
  var num = 1;

  //当前选择sku的索引
  dynamic get currentSku {
    var key = selectSku.join(',');
    return productValue[key] ?? {};
  }

  // var address = {};
}
