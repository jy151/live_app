import 'package:get/get.dart';
import 'package:live/wigets/view.dart';
import 'package:live/api/store/user.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/api/store/admin.dart';
import 'package:live/api/store/member.dart';
import 'package:live/api/store/store_integral.dart';
import 'package:easy_date_formatter/date_formatter.dart';
import 'package:pull_to_refresh/src/smart_refresher.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class AdminUserController extends GetxController {
  // 用户相关的逻辑

  var state = AdminUserState();

  RefreshController refreshController = RefreshController(initialRefresh: true);

  @override
  void onInit() async {
    super.onInit();
  }

  Future<void> getUserInfo() async {
    var res = await AdminApi.getUserList(
      page: state.page,
      limit: state.limit,
      nickname: state.nickname,
    );
    state.list.addAll(res['list']);
    state.count = res['count'];
    if (res['list'].length < state.limit) {
      refreshController.loadNoData();
    } else {
      refreshController.loadComplete();
    }
    update();
  }

  Future<void> getLevelList() async {
    var res = await MemberApi.getUserLevelList();
    state.levelList = res['list'] ?? [];
    update();
  }

  void onRefresh() async {
    state.page = 1;
    state.list = [];
    await getUserInfo();
    await getLevelList();
    refreshController.refreshCompleted();
  }

  void onLoading() async {
    state.page++;
    await getUserInfo();
    refreshController.loadComplete();
  }

  Future<void> updateLevel(var uid, var levelId) async {
    try {
      await MemberApi.updateUserLevel(uid, levelId);

      onRefresh();
      Get.back();
      EasyLoading.showToast("等级更新成功");
    } catch (e) {
      showError(e, "等级更新失败");
    }
  }

  Future<void> updateIntegral(var uid, var i) async {
    try {
      await MemberApi.updateUserIntegral(uid, i);

      onRefresh();
      EasyLoading.showToast("积分更新成功");
    } catch (e) {
      showError(e, "积分更新失败");
    }
  }

  Future<void> deleteUser(var uid) async {
    try {
      showConfirmDialog(
        context: Get.context!,
        title: "删除用户",
        content: "确定删除该用户吗？",
        onConfirm: () async {
          await MemberApi.deleteUser(uid);
          await refreshController.requestRefresh();
          EasyLoading.showToast("删除成功");
          Get.back();
        },
      );
    } catch (e) {
      showError(e, "删除失败");
    }
  }

  void updateDate(uid, DateTime datetime) async {
    try {
      String formattedDate = DateFormatter.formatDateTime(
    dateTime: datetime,
    outputFormat: 'yyyy-MM-dd',
); 
      await StoreIntegralApi.memberExpirationTimeAdjust(time: formattedDate, uid: uid);
      onRefresh();
      EasyLoading.showToast("更新成功");
    } catch (e) { 
      showError(e, "更新失败");
    }
  }
}

class AdminUserState {
  var list = [];
  var page = 1;
  var limit = 20;
  var levelList = [];
  var count = 0;

  String nickname = "";
}
