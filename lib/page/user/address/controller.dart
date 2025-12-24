import 'package:get/get.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/api/store/address.dart';
import 'package:live/router/app_routers.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class AddressController extends GetxController {
  var refreshController = RefreshController(initialRefresh: true);

  var state = AddressState();

  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
  }

  void onRefresh() {
    try {
      state.page = 1;
      state.addressList = [];
      getAddressList();
      refreshController.refreshCompleted();
    } catch (e) {
      refreshController.refreshFailed();
    }
  }

  void onLoading() {
    state.page++;
    getAddressList();
  }

  void getAddressList() async {
    try {
      var data = await AddressApi.getAddressList(state.page, state.limit);
      state.addressList.addAll(data);
      if (data.length < state.limit) {
        refreshController.loadNoData();
      } else {
        refreshController.loadComplete();
      }
    } catch (e) {
      refreshController.loadFailed();
    }
    update();
  }

  void toDetail(int? id) async {
    var result = await Get.toNamed(
      "${AppRouters.user_address}/detail",
      arguments: id,
    );
    if (result == true) {
      refreshController.requestRefresh();
    }
  }

  void deleteAddress(int id) async {
    try {
      await AddressApi.deleteAddress(id);
      refreshController.requestRefresh();
    } catch (e) {
      showError(e, "删除失败");
    }
  }

  void setAddressDefault(int id) async {
    try {
      EasyLoading.show(status: "设置中...");
      await AddressApi.setAddressDefault(id);
      EasyLoading.dismiss();
      refreshController.requestRefresh();
    } catch (e) {
      showError(e, "设置默认地址失败");
    }
  }
}

class AddressState {
  var addressList = [];

  int page = 1;
  int limit = 10;
}
