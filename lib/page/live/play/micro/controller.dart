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

  Future<void> init( var liveId) async {

    state.liveId = liveId; 
    await getList();

    update();
  
  }

  void sendMessage(id) {
    disableClick();

    EasyLoading.showToast("邀请连麦已发出");
    Get.back();
  }

  void cancelLinkMic(id) {
    disableClick();

    EasyLoading.showToast("取消连麦成功");
    Get.back();
  }


  /// 禁止重复点击
  void disableClick() {
  
  }

  Future<void> getList() async {
    try {
    EasyLoading.show(status: "加载中...");
    var data = await LiveApi.getUserLive(state.liveId,state.keyword);
    state.list = data['list'];
    EasyLoading.dismiss();
    update();
    } catch (e) {
      showError(e, "获取连麦列表失败");
      
    }
    
  }

  /// 禁言用户
   muteUser(item) async {
   
  }

  /// 解除禁言
   unmuteUser(item) async {
  
  }


}

class LinkPlayMicroState {
 
  var list = [];

  var liveId = 0;


  /// 禁止重复点击
  var disableClick = false;

  var keyword = '';
}