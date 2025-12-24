import 'package:get/get.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/wigets/address.dart';
import 'package:live/api/store/address.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class AddressDetailController extends GetxController {
  var state = AddressState();

  @override
  void onInit() async {
    state.id = Get.arguments;
    try {
      EasyLoading.show(status: "加载中...");
      if (state.id != null) {
        var data = await AddressApi.getAddressDetail(state.id!);
        state.real_name = data['real_name'];
        state.phone = data['phone'];
        state.detail = data['detail'];
        state.isDefault = data['is_default'];
        state.address = AddressSelectResult(
          province: data['province'],
          city: data['city'],
          district: data['district'],
          street: data['street'],
          cityId: data['city_id'],
        );
      }
      update();
      EasyLoading.dismiss();
    } catch (e) {
      showError(e, "加载失败");
    }

    super.onInit();
  }

  // 更新选中的地址
  void updateSelectedAddress(AddressSelectResult? address) {
    state.address = address;
    update();
  }

  // 获取显示的地址文本
  String get addressText {
    if (state.address == null) {
      return '';
    }
    return state.address!.fullAddress;
  }

  void changeIsDefault(bool value) {
    state.isDefault = state.isDefault == 0 ? 1 : 0;
    update();
  }

  void saveAddress() async {
    try {
      EasyLoading.show(status: "保存中...");
      await AddressApi.saveAddress({
        "real_name": state.real_name,
        "phone": state.phone,
        "detail": state.detail,
        "id": state.id,
        "address": {
          "province": state.address?.province,
          "city": state.address?.city,
          "district": state.address?.district,
          "street": state.address?.street,
          "city_id": state.address?.cityId,
        },
        "is_default": state.isDefault,
      });
      EasyLoading.dismiss();
      Get.back(result: true);
    } catch (e) {
      showError(e, "保存失败");
    }
  }
}

class AddressState {
  String? real_name;
  String? phone;
  String? detail;
  int isDefault = 0;
  AddressSelectResult? address;
  int? id;
}
