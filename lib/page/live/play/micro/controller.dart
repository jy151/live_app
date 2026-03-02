import 'package:get/get.dart';
import 'package:live/api/store/live.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/utils/live_message.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

/// 直播连麦页面控制器
class LivePlayMicroController extends GetxController {

  final state = LinkPlayMicroState();
  @override
  void onInit() {
    super.onInit();
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    super.onClose();
  }

  Future<void> init(var remoteUserList, var liveId) async {


    state.linkMicUserList = remoteUserList;
    state.liveId = liveId; 
    await getList();

    update();
  
  }

  void sendMessage(id) {
    disableClick();
    LiveMessageUtil.sendMessage(
      groupId: state.liveId.toString(),
      message: id.toString(),
      type: 998,
    );
    EasyLoading.showToast("邀请连麦已发出");
    Get.back();
  }

  void cancelLinkMic(id) {
    disableClick();
    LiveMessageUtil.sendMessage(
      groupId: state.liveId.toString(),
      message: id.toString(),
      type: 997,
    );
    EasyLoading.showToast("取消连麦成功");
    Get.back();
  }


  /// 禁止重复点击
  void disableClick() {
    if (state.disableClick) {
      EasyLoading.showToast("操作过于频繁，请稍后再试");
      return;
    };
    state.disableClick = true;
    Future.delayed(Duration(milliseconds: 10000), () async {
      state.disableClick = false;
      update();
    });
    update();
  }

  Future<void> getList() async {
    try {
    EasyLoading.show(status: "加载中...");
    var data = await LiveApi.getUserLive(state.liveId,state.keyword);
    state.list = data;
    EasyLoading.dismiss();
    update();
    } catch (e) {
      showError(e, "获取连麦列表失败");
      
    }
    
  }

  /// 禁言用户
   muteUser(item) async {
    item['is_mute'] = 1;
    update();
  }

  /// 解除禁言
   unmuteUser(item) async {
    item['is_mute'] = 0;
    update();
  }
}

class LinkPlayMicroState {
  var linkMicWaitingList = {};
  var list = [];
  var linkMicUserList = [];
  var liveId = 0;

  /// 已经处理过的消息ID
  var handledMessageList = [];

  /// 禁止重复点击
  var disableClick = false;

  var keyword = '';
}