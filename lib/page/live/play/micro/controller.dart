import 'package:get/get.dart';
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

  Future<void> init(var args, var linkMicUserList, var liveId) async {
    state.linkMicWaitingList = args;
    /// 创建时间排序
    state.list = args.values.toList();
    state.list.sort((a, b) => a['createTime'].compareTo(b['createTime']));
    state.linkMicUserList = linkMicUserList.toList();
    state.liveId = liveId;
    update();
  
  }

  /// 取消连麦
  void cancelLinkMic(userId) async {
      try{
    EasyLoading.show(status: '取消连麦中...');
    await  LiveMessageUtil.sendMessage(
        groupId: state.liveId.toString(),
        message: userId.toString(),
        type: 996,
    );
      }finally{
        EasyLoading.dismiss();
      }
   
  }

  /// 同意连麦
  void agreeLinkMic(userId,item) async {
    try{
      if(state.handledMessageList.contains(item['messageId'])) {
        EasyLoading.showError('该用户正在处理中...'); 
        return;
      }
      state.handledMessageList.add(item['messageId']);
      // 等待2秒
      if(state.linkMicUserList.contains(userId)) {
        EasyLoading.showError('该用户已在连麦中');
        return;
      }
      EasyLoading.show(status: '同意连麦中...');
      await   LiveMessageUtil.sendMessage( 
      groupId: state.liveId.toString(),
      message: userId.toString(),
      type: 997,
    );
  }finally{
    EasyLoading.dismiss();
  }
  }
}

class LinkPlayMicroState {
  var linkMicWaitingList = {};
  var list = [];
  var linkMicUserList = [];
  var liveId = 0;

  /// 已经处理过的消息ID
  var handledMessageList = [];
}