import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:live/wigets/view.dart';
import 'package:flutter/material.dart';
import 'package:live/api/store/live.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/service/user_service.dart';
import 'package:pull_to_refresh/src/smart_refresher.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:live/page/mall/tabs/live_list/start/view.dart';
import 'package:live/page/mall/tabs/live_list/start/controller.dart';

class LiveListController extends GetxController {
  RefreshController refreshController = RefreshController(initialRefresh: true);
  LiveListState state = LiveListState();
  UserService userService = Get.find();
  final Logger _logger = Logger();

  void onRefresh() async {
    try {

      state.page = 1;
      state.liveList.clear();
      await getLiveList();
      await getLiveClassList();
      await userService.syncUserInfo();
      refreshController.refreshCompleted();
    } catch (e) {
      refreshController.refreshFailed();
      showError(e.toString(), "刷新失败");
    }
  }

  void onLoading() async {
    try {
      state.page++;
      await getLiveList();
      refreshController.loadComplete();
    } catch (e) {
      refreshController.loadFailed();
      showError(e, "加载失败");
    }
  }

  Future<void> getLiveList() async {
    try {
      var data = await LiveApi.getLiveList(
        state.page,
        state.limit,
        live_status: state.status,
        class_id: state.liveClassId,
        keyword: state.keyword,
      );
      if (data == null || data.isEmpty) {
        refreshController.loadNoData();
        return;
      }
      state.liveList.addAll(data);
      update();
    } catch (e) {
      showError(e, "获取直播列表失败");
    }
  }

  Future<void> getLiveClassList() async {
    try {
      var data = await LiveApi.getLiveClassList();

      state.liveClassList = data;
      state.liveClassList.insert(0, {'id': 100, 'name': '全部'});
      update();
    } catch (e) {
      showError(e, "获取直播分类失败");
    }
  }

  void changeStatus(int id) async {
    state.status = id;
    await refreshController.requestRefresh();
    update();
  }

  void changeLiveClass(int index) {
    state.liveClassId = state.liveClassList[index]['id'];
    refreshController.requestRefresh();
    update();
  }

  void toLivePlay(item) async {
    // if (item['live_status'] != 101 && item['live_status'] != 103) {
    //   EasyLoading.showToast('主播未开播或直播已结束');
    //   return;
    // }

    if (item['live_status'] == 103) {
      Get.toNamed(
        AppRouters.live_playback,
        arguments: {'url': item['url'], 'name': item['name']},
      );
      return;
    }
    if (item['is_encryption'] == 1) {
      var password = "";
      var res = await showCustomConfirmDialog<bool>(
        context: Get.context!,
        title: "请输入密码",
        content: TextField(
          onChanged: (value) {
            password = value;
          },

          decoration: InputDecoration(
            hintText: '请输入密码',
            border: InputBorder.none,
            filled: true,
            fillColor: Colors.grey[200],
            contentPadding: EdgeInsets.all(10),
          ),
        ),
        onConfirm: () {
          Get.back(result: password == item['password']);
        },
      );
      if (res == null) {
        return;
      }

      if (res == false) {
        EasyLoading.showToast('密码错误');
        return;
      }
    }

    var isMic = item['voice_chat'];

    Get.toNamed(
      AppRouters.live_play,
      arguments: {
        'id': item['id'],
        "channelProfile": "interactive_live",
        'isMic': isMic == 1 ? true : false,
        'isAnchor': false,
      },
    );
  }

  /// 预览
  void previewLive(item) {
    Get.toNamed(AppRouters.live_preview);
  }

  void toLiveStart() async {
    final cameraStatus = await Permission.camera.request();
    final micStatus = await Permission.microphone.request();

    if (!Get.context!.mounted) return;

    if (cameraStatus.isDenied || micStatus.isDenied) {
      Get.snackbar('权限不足', '需要相机和麦克风权限才能开始直播');
      return;
    }

    if (cameraStatus.isPermanentlyDenied || micStatus.isPermanentlyDenied) {
      Get.snackbar(
        '权限被永久拒绝',
        '请前往系统设置开启相机和麦克风权限',
        mainButton: TextButton(
          onPressed: () => openAppSettings(),
          child: const Text('去设置', style: TextStyle(color: Colors.white)),
        ),
      );
      return;
    }
    await showAppBottomSheet(
      Get.context!,
      LiveListStartView(),
      initController: () async {
        await Get.find<LiveListStartController>().init();
      },
    );
  }

  Future<void> _requestPermissionsAndInit() async {}
}

class LiveListState {
  List liveList = [];
  int page = 1;
  int limit = 10;
  String keyword = '';

  /// 直播状态
  int status = 100; // 100:全部直播, 101:正在直播, 102:即将开播, 103:直播回放

  List liveClassList = [];
  int liveClassId = 100;
}
