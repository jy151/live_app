import 'package:get/get.dart';
import 'package:live/api/store/user.dart';
import 'package:live/api/store/admin.dart';
import 'package:live/api/store/store.dart';
import 'package:pull_to_refresh/src/smart_refresher.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class AdminGoodsListController extends GetxController {
  final state = AdminGoodsListState();

  RefreshController refreshController = RefreshController(initialRefresh: true);
  @override
  void onInit() async {
    super.onInit();
 
  }

  Future<void> getAdminGoodsList() async {
    var res = await StoreApi.getAdminGoodsList(page: state.page, limit: state.limit, type: state.type == -1 ? null : state.type);
    state.list.addAll(res['list']);
    if (res['list'].length < state.limit) {
      refreshController.loadNoData();
    } else {
      refreshController.loadComplete();
    }
    update();
  }

  void onRefresh() async { 
    state.page = 1;
    state.list = [];
    await getAdminGoodsList();
    refreshController.refreshCompleted();
  }

  Future<void> onLoading() async {
    state.page++;
    await getAdminGoodsList();
  }

  void onTakeGoods(item) async { 
    try{
   EasyLoading.show(status: '加载中...');
   await AdminApi.setShowIntegral(id: item['id'], is_show: item['is_show'] == 1 ? 0 : 1);
  
      onRefresh();

    EasyLoading.dismiss();
    }catch(e){
      EasyLoading.showError('操作失败');
    }
 
  }

  void changeType(int i) {
    state.type = i;
    onRefresh();
    update();
  }
}

class AdminGoodsListState {
  var list = [];
  var page = 1;
  var limit = 10;
  var type  = -1;
}
