import 'package:get/get.dart';
import 'package:live/api/store/live.dart';
import 'package:live/utils/app_util.dart';
import 'package:pull_to_refresh/src/smart_refresher.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

/// 直播连麦页面控制器
class LivePlayMicroController extends GetxController {
  final state = LinkPlayMicroState();

  late RefreshController refreshController;
  @override
  void onInit() {
    super.onInit();

    refreshController = RefreshController();
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    super.onClose();
  }

  Future<void> init(var liveId) async {
    state.liveId = liveId;
    state.nextTimestamp = 0;
    state.list = [];
    await getList();

    update();
  }

  /// 禁止重复点击
  void disableClick() {}

  Future<void> getList() async {
    try {
      EasyLoading.show(status: "加载中...");
      var data = await LiveApi.getUserLive(
        state.liveId,
        state.keyword,
        state.nextTimestamp,
      );
      if (data['NextTimestamp'] == 0) {
        refreshController.loadNoData();
      } else {
        refreshController.loadComplete();
      }
      state.nextTimestamp = data['NextTimestamp'] ?? 0;
      state.list.addAll(data['list']);
      EasyLoading.dismiss();
      update();
    } catch (e) {
      showError(e, "获取连麦列表失败");
    }
  }

  /// 禁言用户
  muteUser(item) async { 
    try {
      EasyLoading.show(status: "禁言中...");
      var is_mute = item['is_mute'] == 1 ? 0 : 1;
      await LiveApi.muteUser(item['Member_Account'], is_mute,state.liveId);
      item['is_mute'] = is_mute; 
      update();
      EasyLoading.dismiss();
      update();
    } catch (e) {
      showError(e, "禁言失败"); 
    }
  }

 

  void setRemoteUser(var value) {
    state.remoteUser = value;
    update();
  }
}

class LinkPlayMicroState {
  var list = [];

  var liveId = 0;
  var nextTimestamp = 0;

  var remoteUser = [].obs;

  /// 禁止重复点击
  var disableClick = false;

  var keyword = '';
}
